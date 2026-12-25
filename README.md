# Dotfiles

## Initial Usage - when running for the first time
1. Restore your backed up SSH key (`~/.ssh/id_ed25519` and `.pub`), or generate a new one and add the `.pub` to GitHub as both an authentication key and a signing key
2. Install git (`xcode-select --install`). For a MacPorts profile (`legacy-personal`), also install [MacPorts](https://www.macports.org/install.php). `bootstrap.sh` installs Homebrew for the others
3. Sign in to the App Store app (brew profiles). `task all` runs `task packages`, which installs the App Store apps with `mas`, and `mas` can't sign in for you
4. Clone this repository
5. Run the `bootstrap.sh` script. It asks which profile this machine uses (`personal`, `legacy-personal` or `auros`, see `profiles/`), or pass it: `./bootstrap.sh personal`
    1. Alternatively, only run specific modules if you don't need everything, e.g. `task nvim` (see `task` and [AGENTS.md](AGENTS.md))
6. Put the SSH key's passphrase in the Keychain, once: `ssh-add --apple-use-keychain ~/.ssh/id_ed25519`. The `~/.ssh/config` the git module links reloads it after every restart, so pushes and commit signing don't ask for it
7. Afterwards, `task status` shows what any `setup.sh` would change, without changing anything
8. Work through [MANUAL_STEPS.md](MANUAL_STEPS.md): the logins, permissions and first runs the modules can't do

## Contents
See [AGENTS.md](AGENTS.md) for what each folder contains. The folders in `modules/` are what `task all` runs.

### Notes from the original authour

For more information about dotfiles, read these posts from his blog.
* [Dotfiles: automating macOS system configuration](https://kalis.me/dotfiles-automating-macos-system-configuration/)
* [Increasing development productivity with repository management](https://kalis.me/increasing-development-productivity-repository-management/)
* [Set up a Hyper Key with Hammerspoon on macOS](https://kalis.me/setup-hyper-key-hammerspoon-macos/)
