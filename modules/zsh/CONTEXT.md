# zsh config

The login shell, set up to feel like fish. `.zprofile` and `.zshrc` are symlinked into `~` and `starship.toml` into `~/.config`; `.zshrc` finds the rest of this folder through its real path.

## What makes it feel like fish

- **Abbreviations** (`abbreviations.zsh`): Space or Enter expands `gs` to `git status` in command position, so history holds the full command. Ctrl-Space inserts a plain space. The list is `abbreviations.list`, read on every shell start and by the cheat sheet generator. They are abbreviations, not aliases, so every command stays visible. The idea comes from fish. An `x @f` line calls the zsh function `f`, which must be defined in `abbreviations.zsh` (currently only `__abbr_grbm`).
- **Plugins**, from brew or MacPorts (`modules/packages/`), each skipped if not installed: zsh-autosuggestions (grey history suggestion, → accepts), zsh-syntax-highlighting (with a regexp rule so typed abbreviations show as valid), zsh-history-substring-search (↑/↓ match what's typed anywhere in the line; without it ↑/↓ fall back to zsh's built-in prefix search).
- **Aliases and functions** (`.zshrc`): `home`, `repos` and `dot` are functions that `cd` to `$HOME_REPO`, `$HOME_REPO/repos` and `$DOT_REPO` (they cannot be `bin/` scripts, which cannot change the shell's directory). `bedrock-login` is a function that evals the `export` line printed by the `bin/` script of the same name, and `ergo` is a function that evals the export line from the Ergo Go CLI for its login forms (`ergo`, `ergo login`) while running `ergo claude`/`ergo opencode` directly so they keep the terminal. `vi` is nvim, and `docker` is podman when podman is installed. Everything else is an abbreviation.
- **Prompt**: starship, configured in `starship.toml`. Suspended jobs show as a bold yellow `⏸ N`.
- **Completion**: an arrow-key menu, case-insensitive, grouped under descriptions.
- **Keys**: emacs mode (set explicitly: zsh would pick vi mode because `EDITOR` is nvim), Alt-E edits the line in `$EDITOR`, Alt-S prepends `sudo`, Alt-Left/Right move by word, Ctrl-Z on an empty line runs `fg`.

## Adding things

- **Abbreviation**: add a `name expansion` line to `abbreviations.list` (see the comments at its top), then open a new shell and run `shortcuts/generate.sh`.
- **Command**: a bash script in `bin/` (re-run `bin/setup.sh` to link it), so it works in every shell. Add it to the Scripts section of `shortcuts/src/zsh.txt` and run `shortcuts/generate.sh`.
- **Environment variable or `PATH` entry**: `.zprofile`. It runs for login shells, which is every terminal tab and tmux pane on macOS. It is not `.zshenv` because macOS's `/etc/zprofile` reorders `PATH` after `.zshenv`.
- **Alias, option, key binding**: `.zshrc`. Bindings must come before the plugins are loaded, because zsh-syntax-highlighting wraps the widgets that exist when it loads.

## Folder structure

```
zsh/
├── .zprofile            Login shells: brew and MacPorts on the `PATH`, `~/.local/bin`, locale, `EDITOR`, `FZF_DEFAULT_COMMAND`, and `HOME_REPO`/`DOT_REPO`/`SSH_KEY` from the profile.
├── .zshrc               Interactive shells: history, options, nodenv/rbenv, completion, key bindings, starship, plugins.
├── abbreviations.list   Every abbreviation, one `name expansion` per line.
├── abbreviations.zsh    Reads the list and binds Space/Enter to expand it. Sourced by `.zshrc`.
├── .zsh-path-runtimes   Puts the nodenv, rbenv and asdf shim dirs first on `PATH` (in that order). Sourced last by `.zprofile`.
├── runtime-versions/    The runtime managers' version pins (rbenv, nodenv, asdf). Has its own `CONTEXT.md`: read it before adding a runtime.
│   ├── .tool-versions   asdf's global tool versions. Symlinked to `~/.tool-versions`. The `asdf` module installs them.
│   ├── rbenv_version    The global Ruby. Symlinked to `~/.rbenv/version`; `rbenv global` writes through the link.
│   ├── nodenv_version   The global Node. Symlinked to `~/.nodenv/version`; `nodenv global` writes through the link.
│   └── CONTEXT.md       How the runtime managers are split, and how to add one.
├── CONTEXT.md           This file.
├── starship.toml        Prompt config (full path in the directory module). Symlinked to `~/.config/starship.toml`.
└── setup.sh             Symlinks `.zprofile` and `.zshrc` into `~`, `starship.toml` into `~/.config`, and the `runtime-versions/` version files into `~`, `~/.rbenv` and `~/.nodenv`, and makes the package manager's zsh (brew or MacPorts, not `/bin/zsh`) the login shell, adding it to `/etc/shells` first.
```

