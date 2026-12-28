# Hammerspoon

Hammerspoon gives the Mac a global Hyper key. Left Control is remapped to F18 at the HID level by `modules/key-mappings/` (see its `CONTEXT.md`), and `hyper.lua` binds F18:

* **Held:** pressing F18 enters Hyper mode (a `hs.hotkey.modal`), and every shortcut below is a Hyper + key binding.
* **Released alone:** letting go of F18 without pressing another key sends Escape (`hyper.triggered` stays false). Tapping Left Control is therefore Escape, and holding it is Hyper.

# Hyper key shortcuts

## General
* Hyper + R --> Reload Config
* Hyper + L --> Lock Screen

## Apps (`apps.lua`)
Each opens the profile's app, or brings it to the front if it is running. `profile.lua` reads the profile, and a new value needs its bundle ID in `profiles/apps.json`. A value of `NONE`, or a missing or unknown one, only logs to the Hammerspoon console.
* Hyper + Z --> Terminal (`TERMINAL`)
* Hyper + C --> Chat (`CHAT_APP`)
* Hyper + B --> Browser (`DEFAULT_BROWSER`)

## Clipboard history (`clipboard.lua`)
ClipboardTool Spoon, vendored in `Spoons/` and linked into `~/.hammerspoon/Spoons/` by `setup.sh`. Keeps the last 100 copies, skips password-manager items.
* Hyper + ⌘ + c --> Show/hide clipboard history (Enter copies; paste-on-select toggles inside the chooser)

## Window management
* Hyper + F --> Next fullscreen step: full, 3/4, 1/2, centred. On the built-in screen it leaves the profile's `SCREEN_GAP_RIGHT` points on the right empty
* Hyper + P --> Screenshot the right half of the built-in screen (the broken strip) and open it in Preview. Needs Screen Recording permission
* Hyper + ⏎ --> Toggle Full Screen
* Hyper + I --> Show
* Hyper + d --> Next right step
* Hyper + a --> Next left step
* Hyper + w --> Next up step
* Hyper + s --> Next down step
* Hyper + m --> Minimize window
* Hyper + alt + m --> Unminimize one window

## Monitor management
* Hyper + ⌘ + a --> Next Monitor
* Hyper + ⌘ + d --> Previous Monitor

