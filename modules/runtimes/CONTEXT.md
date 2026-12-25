# runtimes

Language runtimes and their version pins. The managers' binaries come from `modules/packages` (`rbenv`, `nodenv`, `asdf`, plus `ruby-build` and `node-build`, which add the `install` command). On MacPorts there is no nodenv port, so this module reports it missing (see the `Portlist` comment). `asdf`'s MacPorts build pulls in the `go` port as a build dependency.

## Which manager

The most used languages, Ruby and Node, use "first party" managers built just for them: rbenv and nodenv. Less used runtimes (fewer shims too) use asdf. Each profile pins its own: see `<profile>/.tool-versions` for what a profile uses.

Python is not here: `uv` (in `modules/packages`) needs no shims. `uv tool install` and `uv python install` put their commands in `~/.local/bin`, which is already on the `PATH`, and project environments are used with `uv run` or by activating `.venv`.

## Files

Each profile has its own folder of version files (`auros/`, `legacy-personal/`, `personal/`), named after the profile, so machines can pin different versions. `setup.sh` uses the folder for this machine's `$PROFILE` and stops with an error when there is none. A new profile needs a folder here too: copy an existing one. In every folder:

| File | Linked to | Pins |
| --- | --- | --- |
| `rbenv_version` | `~/.rbenv/version` | The global Ruby. `rbenv global` writes through the link, so changes show up in this profile's folder. |
| `nodenv_version` | `~/.nodenv/version` | The global Node. `nodenv global` writes through the link. |
| `.tool-versions` | `~/.tool-versions` | asdf's global versions, one `tool version` per line. |

`setup.sh` links each file, then installs what's missing: the rbenv and nodenv versions, and for each `.tool-versions` line the asdf plugin and then the version. It also removes any asdf plugin the profile's `.tool-versions` doesn't name, with every version installed under it, so deleting a line uninstalls that tool. Removed versions of a tool that stays (after a version bump) are not uninstalled, and neither are old rbenv and nodenv versions: those stay until `asdf uninstall`, `rbenv uninstall` or `nodenv uninstall`. `task status-runtimes` reports a missing link, plugin or version, and a plugin it would remove, without changing anything.

It runs after `packages` and `zsh`, before `nvim` (whose markdown-preview plugin builds with Node) and `ergo` (which builds with Go). The shims go on the `PATH` in `modules/zsh/path-runtimes.zsh`, and `rbenv init` / `nodenv init` run in `modules/zsh/command-runtimes.zsh`.

## When making changes

If adding a new plugin or runtime, ask the user how frequently it is going to be used. Based on that, and a search of different options, suggest alternatives. Don't be pushy. An asdf runtime is one new line in `.tool-versions`.
