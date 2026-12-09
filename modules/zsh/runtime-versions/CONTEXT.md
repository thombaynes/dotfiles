# runtime versions

The version pins for the runtime managers. `.tool-versions` is asdf's global versions, `rbenv_version` and `nodenv_version` are the globals for Ruby and Node. `zsh/setup.sh` symlinks all three into `~` (as `~/.tool-versions`, `~/.rbenv/version` and `~/.nodenv/version`), so `rbenv global` and `nodenv global` write their changes straight back into this folder.

There are many different ways to manage the shims for runtimes. The most frequently used languages (Ruby and Node) use "first party" managers that are build just for those languages.

Things that are less frequent in use (and in the number of shims available) use asdf. `modules/asdf`
installs the versions in `.tool-versions`, so add a runtime there as well as to this list. The shim dirs go on the `PATH` in `../.zsh-path-runtimes`.

## When making changes

If adding a new plugin or runtime, ask the user how frequently it is going to be used. Based on that, and a search of different options, suggest alternatives. Don't be pushy.


## Python

Python is managed by `uv` (in `modules/packages/`), which needs no shims: `uv tool install` and `uv python install` put their commands in `~/.local/bin`, which is already on the `PATH`, and project environments are used with `uv run` or by activating `.venv`.
