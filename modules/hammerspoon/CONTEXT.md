# Hammerspoon

Hammerspoon gives the Mac a global Hyper key. Left Control is remapped to F18 at the HID level by `modules/key-mappings/` (see its `CONTEXT.md`), and `hyper.lua` binds F18:

* **Held:** pressing F18 enters Hyper mode (a `hs.hotkey.modal`), and every shortcut below is a Hyper + key binding.
* **Released alone:** letting go of F18 without pressing another key sends Escape (`hyper.triggered` stays false). Tapping Left Control is therefore Escape, and holding it is Hyper.

# Hyper key shortcuts

## General
* Hyper + R --> Reload Config
* Hyper + L --> Lock Screen

## Apps (`apps.lua`)
Each opens the app, or brings it to the front if it is running. The terminal and browser come from the profile's `TERMINAL` and `DEFAULT_BROWSER`, read by `profile.lua`, and a new value needs its bundle ID in `apps.lua`.
* Hyper + Z --> Terminal
* Hyper + C --> Slack
* Hyper + B --> Browser

## Window management
* Hyper + F --> Next fullscreen step
* Hyper + ⏎ --> Toggle Full Screen
* Hyper + I --> Show
* Hyper + d --> Next right step
* Hyper + a --> Next left step
* Hyper + w --> Next up step
* Hyper + s --> Next down step
* Hyper + m --> Minimize window
* Hyper + alt + m --> Minimize all windows

## Monitor management
* Hyper + ⌘ + d --> Next Monitor
* Hyper + ⌘ + a --> Previous Monitor

