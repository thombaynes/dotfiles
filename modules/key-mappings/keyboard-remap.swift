// Applies the key mappings in keyboards.json with hidutil, now and whenever a keyboard connects.
//
// hidutil mappings are lost when a keyboard disconnects, so this stays running and listens for IOKit
// to announce a new keyboard (no Input Monitoring permission needed: it reads the device registry,
// not key presses). Run by the com.local.KeyRemapping LaunchAgent. See CONTEXT.md.
//
// Usage: swift keyboard-remap.swift <keyboards.json> [--once]
import Foundation
import IOKit
import IOKit.hid

// Key names usable in keyboards.json -> HID usage IDs (0x700000000 + usage)
let keys: [String: UInt64] = [
    "capslock": 0x39, "escape": 0x29, "grave": 0x35, "f18": 0x6D,
    "leftctrl": 0xE0, "leftshift": 0xE1, "leftalt": 0xE2, "leftgui": 0xE3,
    "rightctrl": 0xE4, "rightshift": 0xE5, "rightalt": 0xE6, "rightgui": 0xE7,
]

func log(_ message: String) {
    print(message)
    fflush(stdout)
}

// Everything lives in static members: IOKit's callback is a C function pointer, which can't capture
// the script's top-level variables.
enum Remap {
    static let workQueue = DispatchQueue(label: "com.local.KeyRemapping.work", qos: .utility)
    static var config: [String: Any] = [:]
    static var pending: DispatchWorkItem?
    static var iterator: io_iterator_t = 0

    // Builds hidutil's {"UserKeyMapping":[...]} JSON from a name -> name dictionary
    static func mappingJSON(_ mappings: [String: String]) -> String? {
        var entries: [String] = []
        for (src, dst) in mappings.sorted(by: { $0.key < $1.key }) {
            guard let s = keys[src], let d = keys[dst] else {
                log("Unknown key in mapping \(src) -> \(dst)")
                return nil
            }
            let hex = { (v: UInt64) in "0x7" + String(format: "%08llX", v) }
            entries.append("{\"HIDKeyboardModifierMappingSrc\":\(hex(s)),\"HIDKeyboardModifierMappingDst\":\(hex(d))}")
        }
        return "{\"UserKeyMapping\":[\(entries.joined(separator: ","))]}"
    }

    static func hidutil(matching: String?, _ json: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/hidutil")
        var arguments = ["property"]
        if let matching = matching { arguments += ["--matching", matching] }
        arguments += ["--set", json]
        process.arguments = arguments
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        // Wait for each call: the global one must land before the per-keyboard ones, or it overwrites them
        do {
            try process.run()
            process.waitUntilExit()
        } catch {
            log("Failed to run hidutil: \(error)")
        }
    }

    // A keyboard's mapping replaces the global one on that device, so it gets the global rules plus its own
    static func applyAll() {
        let global = config["global"] as? [String: String] ?? [:]
        if let json = mappingJSON(global) { hidutil(matching: nil, json) }
        let keyboards = config["keyboards"] as? [String: [String: Any]] ?? [:]
        for (name, keyboard) in keyboards.sorted(by: { $0.key < $1.key }) {
            guard let vendor = keyboard["vendor"] as? String, let product = keyboard["product"] as? String else {
                log("\(name): needs vendor and product")
                continue
            }
            let own = keyboard["mappings"] as? [String: String] ?? [:]
            guard let json = mappingJSON(global.merging(own) { _, new in new }) else { continue }
            hidutil(matching: "{\"VendorID\":\(vendor),\"ProductID\":\(product)}", json)
        }
        log("Applied key mappings")
    }

    // A new device's HID service may not be ready the instant IOKit announces it, so apply again shortly after.
    // Runs on workQueue, not the main queue: IOKit and hidutil callbacks must never block each other.
    static func scheduleApply() {
        pending?.cancel()
        let work = DispatchWorkItem {
            applyAll()
            workQueue.asyncAfter(deadline: .now() + 3) { applyAll() }
        }
        pending = work
        workQueue.asyncAfter(deadline: .now() + 1, execute: work)
    }

    static func keyboardsAppeared(_ refcon: UnsafeMutableRawPointer?, _ iter: io_iterator_t) {
        var service = IOIteratorNext(iter)
        var found = false
        while service != 0 {
            found = true
            IOObjectRelease(service)
            service = IOIteratorNext(iter)
        }
        if found {
            log("Keyboard connected")
            scheduleApply()
        }
    }

    static func run() {
        let args = CommandLine.arguments
        guard args.count >= 2,
              let data = FileManager.default.contents(atPath: args[1]),
              let parsed = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            log("Usage: keyboard-remap.swift <keyboards.json> [--once]")
            exit(1)
        }
        config = parsed

        applyAll()
        if args.contains("--once") { exit(0) }

        let matching = IOServiceMatching("IOHIDDevice") as NSMutableDictionary
        matching["PrimaryUsagePage"] = 1  // Generic Desktop
        matching["PrimaryUsage"] = 6      // Keyboard

        guard let port = IONotificationPortCreate(kIOMainPortDefault) else {
            log("Failed to create IOKit notification port")
            exit(1)
        }
        IONotificationPortSetDispatchQueue(port, workQueue)
        IOServiceAddMatchingNotification(port, kIOFirstMatchNotification, matching, { refcon, iter in Remap.keyboardsAppeared(refcon, iter) }, nil, &iterator)
        // Drain the existing devices so the callback fires only for new ones
        while case let service = IOIteratorNext(iterator), service != 0 { IOObjectRelease(service) }

        log("Watching for keyboards")
        dispatchMain()
    }
}

Remap.run()
