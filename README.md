# Dotfiles

## Initial Usage - when running for the first time
1. Restore your safely backed up ssh keys to `~/.ssh/`
    1. Alternatively, generate new ssh keys, and add these to your GitHub account
2. Install git (`xcode-select --install`). For a MacPorts profile (`legacy-personal`), also install [MacPorts](https://www.macports.org/install.php). `bootstrap.sh` installs Homebrew for the others
3. Clone this repository
4. Run the `bootstrap.sh` script. It asks which profile this machine uses (`personal`, `legacy-personal` or `auros`, see `profiles/`), or pass it: `./bootstrap.sh personal`
    1. Alternatively, only run specific modules if you don't need everything, e.g. `task nvim` (see `task` and [AGENTS.md](AGENTS.md))
5. Afterwards, `task status` shows what any `setup.sh` would change, without changing anything

## Contents
See [AGENTS.md](AGENTS.md) for what each folder contains. The folders in `modules/` are what `task all` runs.

### Notes from the original authour

For more information about dotfiles, read these posts from his blog.
* [Dotfiles: automating macOS system configuration](https://kalis.me/dotfiles-automating-macos-system-configuration/)
* [Increasing development productivity with repository management](https://kalis.me/increasing-development-productivity-repository-management/)
* [Set up a Hyper Key with Hammerspoon on macOS](https://kalis.me/setup-hyper-key-hammerspoon-macos/)
