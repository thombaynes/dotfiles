# shims for runtimes

There are many different ways to manage the shims for runtimes. The most frequently used languages (Ruby and Node) use "first party" managers that are build just for those languages.

Things that are less frequent in use (and in the number of shims available) use asdf. `modules/asdf`
installs the versions in `.tool-versions`, so add a runtime there as well as to this list.

## When making changes

If adding a new plugin or runtime, ask the user how frequently it is going to be used. Based on that, and a search of different options, suggest alternatives. Don't be pushy.


## Python

Python is managed by `uv` (in `modules/packages/`), which needs no shims: `uv tool install` and `uv python install` put their commands in `~/.local/bin`, which is already on the `PATH`, and project environments are used with `uv run` or by activating `.venv`.
