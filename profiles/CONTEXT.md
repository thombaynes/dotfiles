# Profiles

Because this repo is being used on at least two laptops, there are profiles to store the major difference between them. This prevents the need to hard code any usernames or install paths. Use values from the loaded profile whenever possible.

| Profile | Laptop | Terminal | Packages |
| --- | --- | --- | --- |
| `auros` | Work, Apple silicon | Ghostty | Homebrew |
| `legacy-personal` | 2015 MacBook Pro | Alacritty | MacPorts |
| `personal` | Newer personal Macs | Ghostty | Homebrew |

The profiles live in this folder as `<name>.sh`, which are plain shell assignments. The active one for the local environment is `~/.config/dotfiles/profile.sh`, a symlink outside the repo, so a pull never changes which profile a laptop uses. 

`load_profile` (in `scripts/functions.sh`) creates it on first run by asking, or switches it when given a name (`./bootstrap.sh personal`, `modules/git/setup.sh auros`, `task profile NAME=auros`), then sources it.

- Every `setup.sh` calls `profile_guard` right after sourcing `scripts/functions.sh`. It uses the profile's `SKIP_MODULES` list and if the module is present, logs a skip message and exits.
- Setup scripts call `load_profile` when they need a value before the guard (`modules/git/setup.sh`, to switch profile first).
- `modules/zsh/.zprofile` sources it too and exports `HOME_REPO`, `DOT_REPO` and `SSH_KEY`.
- `modules/hammerspoon/profile.lua` parses it for `TERMINAL`, `CHAT_APP` and `DEFAULT_BROWSER`, the apps on Hyper + Z, C and B. `NONE` means no app on that laptop.
- `modules/hammerspoon/spectacle.lua` reads `SCREEN_GAP_RIGHT`, the points on the right of the built-in screen that Hyper + F leaves empty.
- `modules/duti/setup.sh` makes `DEFAULT_BROWSER` the macOS default browser, so the OS and the profile agree.
- `modules/git/setup.sh` uses `GIT_IDENTITY` to pick the name and email file. Both personal profiles share one.
- `modules/git/setup.sh` uses `SSH_AGENT` to pick the ssh config and what signs commits: `1password` or `keychain`.
- `modules/runtimes/` has a folder of version files per profile, named after it (`modules/runtimes/<name>/`).
- `apps.json` maps the app names a profile can use to bundle IDs, for `modules/hammerspoon` and `modules/duti`. A new app needs an entry.
- A new value goes in every profile. A new profile also needs its own `modules/runtimes/<name>/` folder.
