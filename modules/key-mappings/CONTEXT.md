# Key mappings

Key remapping is done at the HID level with `hidutil`, run by LaunchAgents. There is one plist for global mappings and one plist per keyboard, so each keyboard has its own profile. Usage codes are `0x700000000` + the HID usage ID ([reference](https://developer.apple.com/library/archive/technotes/tn2450/_index.html)).

`setup.sh` symlinks every `com.local.KeyRemapping.*.plist` into `~/Library/LaunchAgents` and loads it. To add a keyboard, find its IDs with `hidutil list`, then copy an existing per-keyboard plist, change the `--matching` `VendorID` and `ProductID`, the Label and the mappings.

Things to know:

* A per-keyboard mapping **replaces** the global one on that device (it does not merge), so every keyboard plist repeats the global rules.
* A matched mapping is lost when a Bluetooth keyboard disconnects or sleeps, so per-keyboard plists use `StartInterval` to re-apply it every 5 seconds.
* Caps Lock maps to Right Control, not Left Control, so it is not caught by the Left Ctrl to F18 rule. Do not also set it in System Settings > Keyboard > Keyboard Shortcuts > Modifier Keys.
* Left Ctrl as F18 is the Hyper key: see `modules/hammerspoon/CONTEXT.md`.

## Global

`com.local.KeyRemapping.global.plist`, applies to all keyboards.

| Key | Becomes |
| --- | --- |
| Left Control | F18 (Hyper key for Hammerspoon, Escape when tapped) |
| Caps Lock | Right Control |

## K68

`com.local.KeyRemapping.k68.plist`, K68 BT5.0 (`0x9aea` / `0x1029`). Esc and backtick sit together on this keyboard, so Esc is made to type backtick.

| Key | Becomes |
| --- | --- |
| Left Control | F18 (as global) |
| Caps Lock | Right Control (as global) |
| Escape | Grave / Tilde |

## K2

`com.local.KeyRemapping.k2.plist`, Keychron K2 (`0x5ac` / `0x24f`). It has a Windows layout, so Alt and Win are swapped to put Command and Option where a Mac keyboard has them. Set its Mac/Win switch to Win, or the swap flips them back.

| Key | Becomes |
| --- | --- |
| Left Control | F18 (as global) |
| Caps Lock | Right Control (as global) |
| Left Alt | Left Command |
| Left Win | Left Option |
| Right Alt | Right Command |
| Right Win | Right Option |
