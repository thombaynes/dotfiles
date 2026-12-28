# packages

Older Macs use MacPorts (`Portlist`) and newer Macs use Homebrew (`Brewfile`). The profile's `PACKAGE_MANAGER` picks one, and `setup.sh` installs from it. Both then upgrade everything installed, not only the list, so dependencies and hand-installed packages too: Homebrew with `brew upgrade`, MacPorts with `port selfupdate` (refreshes the ports tree) then `port upgrade outdated`. The dry run reports upgrades from `brew outdated` or `port outdated`, without refreshing the ports tree.

## Adding or removing a package

- When installing packages, check which laptop you are running on (the active profile's `PACKAGE_MANAGER`, see `profiles/`) and use that manager only. Don't install with the other one.
- Consider both managers. If it isn't clear whether a package belongs in one or both, ask the user.
- MacPorts has a narrower range than Homebrew. Check whether the package exists there (`port search`, or https://ports.macports.org) and tell the user what you found, so they can decide. Port names often differ or are versioned (`terraform-1.17`, `helm-4.3`). Packages with no port go in the "No port" comments at the bottom of `Portlist`.
- Some npm CLIs, like `@mermaid-js/mermaid-cli` for nvim, are installed by `setup.sh` into `~/.local`, and a dry run checks for them.
- Kubernetes tools are Homebrew only (see the comment in `Portlist`).

## Variables that change what installs

`setup.sh` passes profile values to brew as `HOMEBREW_*`, because brew drops other variables. The Brewfile reads them:

- `HOMEBREW_PROFILE` (from `PROFILE`): `auros` adds the work-only packages and `personal` adds 1Password and its CLI (`1password`, `1password-cli`), the Google Cloud CLI (`gcloud-cli`), Rex (`rex-app`), Tailscale (`tailscale-app`), which Rex needs, and Oh My Pi (`omp`, from the `can1357/tap` tap). Unset skips them.
- `HOMEBREW_TERMINAL` (from `TERMINAL`): `alacritty` or `ghostty` installs only that terminal.
- `HOMEBREW_LOCAL_CLUSTER` (from `LOCAL_CLUSTER`): `false` skips the Kubernetes tools. Unset installs everything, as in a hand-run `brew bundle`.
