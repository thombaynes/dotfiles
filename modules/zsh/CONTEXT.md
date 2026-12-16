# zsh config

The login shell. `.zprofile` and `.zshrc` are symlinked into `~` and `starship.toml` into `~/.config`; `.zshrc` finds the rest of this folder through its real path. `.zshrc` sets up the non-fish shell pieces, then sources `fish.zsh`, which owns the whole fish-style layer.

## What makes it feel like fish

`fish.zsh`, sourced last by `.zshrc`. Removing that one line leaves a plain zsh with aliases, functions, PATH, runtimes and prompt intact.

- **Options**: `AUTO_CD`, interactive comments.
- **Abbreviations**: Space/Enter expands `gs` to `git status` in command position; Ctrl-Space inserts a plain space. List: `abbreviations.list`. `@f` calls function `f` in `abbreviations.zsh` (currently only `__abbr_grbm`).
- **Completion**: arrow-key menu, case-insensitive, grouped descriptions.
- **Plugins**, skipped if not installed: zsh-autosuggestions, zsh-syntax-highlighting (typed abbreviations green), zsh-history-substring-search (↑/↓ match anywhere in line; fallback: prefix search).
- **Keys**: Alt-E edits in `$EDITOR`; Alt-S prepends `sudo`.

## Outside the fish layer

- **Base editing**: emacs mode, Alt-Left/Right word movement, set in `.zshrc`; avoids vi mode from `vi` in `EDITOR`.
- **History**: shared and deduplicated in `.zshrc`; fish's autosuggestions use it, but it is general shell config.
- **Prompt**: starship in `starship.toml`, sourced by `.zshrc`; suspended jobs show bold yellow `⏸ N`.
- **Ctrl-Z**: standard Unix job control; `fg` on empty line, otherwise stash the line. Function in `functions.zsh`, binding in `.zshrc`.

## Adding things

- **Abbreviation**: add a `name expansion` line to `abbreviations.list` (see the comments at its top), then open a new shell and run `shortcuts/generate.sh`.
- **Command**: a bash script in `bin/` (re-run `bin/setup.sh` to link it), so it works in every shell. Add it to the Scripts section of `shortcuts/src/zsh.txt` and run `shortcuts/generate.sh`.
- **Environment variable or `PATH` entry**: `.zprofile`. It runs for login shells, which is every terminal tab and tmux pane on macOS. It is not `.zshenv` because macOS's `/etc/zprofile` reorders `PATH` after `.zshenv`.
- **Alias**: `aliases.zsh`. **Function**: `functions.zsh`. Aliases are sourced first because zsh expands them while parsing function definitions; keep function bodies explicit rather than relying on an alias.
- **Fish-style option, key binding or plugin**: `fish.zsh`. Its plugins load after the widgets they wrap; it is the last file sourced by `.zshrc`.
- **Prompt**: `.zshrc`, so it can be changed without changing the fish layer.

## Folder structure

```
zsh/
├── .zprofile            Login shells: brew and MacPorts on the `PATH`, `~/.local/bin`, locale, `EDITOR`, `FZF_DEFAULT_COMMAND`, and `HOME_REPO`/`DOT_REPO`/`SSH_KEY` from the profile.
├── .zshrc               Interactive shells: base emacs mode, history, word keys, aliases, functions, nodenv/rbenv, Ctrl-Z, starship, then the fish-style layer.
├── fish.zsh             The fish-style layer: options, completion, keys, abbreviations and plugins. Sourced last by `.zshrc`.
├── aliases.zsh          Interactive aliases. Sourced before `functions.zsh` so function bodies parse with aliases available.
├── functions.zsh        Directory, login and ZLE helper functions. Sourced by `.zshrc`.
├── abbreviations.list   Every abbreviation, one `name expansion` per line.
├── abbreviations.zsh    Reads the list and binds Space/Enter to expand it. Sourced by `fish.zsh`.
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

