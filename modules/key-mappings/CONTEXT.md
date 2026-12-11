# Key mappings

Key remapping is done at the HID level with `hidutil`. `keyboards.json` is the one place the mappings live: a `global` list for all keyboards, plus a profile per keyboard (its `vendor` and `product` IDs and its own `mappings`). Keys are written by name (`leftctrl`, `capslock`, `f18`...); the names are listed in `keyboard-remap.swift`.

`keyboard-remap.swift` is a small daemon, run by the `com.local.KeyRemapping` LaunchAgent (`KeepAlive`). It applies every mapping at login, then listens for IOKit to announce a new keyboard and applies them again. `hidutil` mappings are lost when a keyboard disconnects or a Bluetooth keyboard wakes, so this puts them back as soon as it reconnects. It needs no Input Monitoring permission, because it watches the device registry and does not read key presses. `swift keyboard-remap.swift keyboards.json --once` applies the mappings once and exits. Its log is `/tmp/key-remap.log`.

`setup.sh` symlinks the script and `keyboards.json` into `~/.config/key-mappings/` and the plist into `~/Library/LaunchAgents`. Edit `keyboards.json`, then run `task key-mappings` to restart the daemon with the changes. To add a keyboard, find its IDs with `hidutil list` and add an entry.

Things to know:

* A per-keyboard mapping **replaces** the global one on that device (it does not merge). The daemon merges the global rules into each keyboard's own, so you only list what is different. A keyboard's own rule wins over a global one for the same key.
* Caps Lock maps to Right Control, not Left Control, so it is not caught by the Left Ctrl to F18 rule. Do not also set it in System Settings > Keyboard > Keyboard Shortcuts > Modifier Keys.
* Left Ctrl as F18 is the Hyper key: see `modules/hammerspoon/CONTEXT.md`.

The tables below describe each profile in `keyboards.json`, with the global rules already included.

## Global

The `global` list, applies to all keyboards.

| Key | Becomes |
| --- | --- |
| Left Control | F18 (Hyper key for Hammerspoon, Escape when tapped) |
| Caps Lock | Right Control |

## K68

The `K68` profile, K68 BT5.0 (`0x9aea` / `0x1029`). Esc and backtick sit together on this keyboard, so Esc is made to type backtick.

| Key | Becomes |
| --- | --- |
| Left Control | F18 (as global) |
| Caps Lock | Right Control (as global) |
| Escape | Grave / Tilde |

## K2

The `K2` profile, Keychron K2 (`0x5ac` / `0x24f`). It has a Windows layout, so Alt and Win are swapped to put Command and Option where a Mac keyboard has them. Set its Mac/Win switch to Win, or the swap flips them back.

| Key | Becomes |
| --- | --- |
| Left Control | F18 (as global) |
| Caps Lock | Right Control (as global) |
| Left Alt | Left Command |
| Left Win | Left Option |
| Right Alt | Right Command |
| Right Win | Right Option |

## Kinesis

The `Kinesis` profile, KB800 Kinesis Freestyle (`0x58f` / `0x9410`), connected over USB. It has no mappings of its own yet, so it gets only the global rules.

| Key | Becomes |
| --- | --- |
| Left Control | F18 (as global) |
| Caps Lock | Right Control (as global) |
