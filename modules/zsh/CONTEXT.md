# zsh config

The login shell. `.zprofile` and `.zshrc` are symlinked into `~` and `starship.toml` into `~/.config`; `.zshrc` finds the rest of this folder through its real path. `.zshrc` sets up the non-fish shell pieces, then sources `fish-features.zsh`, which owns the whole fish-style layer.

## What makes it feel like fish

`fish-features.zsh`, sourced last by `.zshrc`. Its header lists every fish-like feature; removing the `source` line leaves a plain zsh.

## Basic configuration

`basics.zsh`: plain zsh setup with nothing fish-like in it.

- **Base editing**: emacs mode, Alt-Left/Right word movement; avoids vi mode from `vi` in `EDITOR`.
- **History**: shared and deduplicated; fish's autosuggestions use it, but it is general shell config.
- **Ctrl-Z**: standard Unix job control; `fg` on empty line, otherwise stash the line. The widget function is in `functions.zsh`.

## Adding things

- **Abbreviation**: add a `name expansion` line to `abbreviations.list` (see the comments at its top), then open a new shell and run `shortcuts/generate.sh`.
- **Command**: a bash script in `bin/` (re-run `bin/setup.sh` to link it), so it works in every shell. Add it to the Scripts section of `shortcuts/src/zsh.txt` and run `shortcuts/generate.sh`.
- **Environment variable or `PATH` entry**: `.zprofile`. It runs for login shells, which is every terminal tab and tmux pane on macOS. It is not `.zshenv` because macOS's `/etc/zprofile` reorders `PATH` after `.zshenv`.

## Folder structure

```
zsh/
├── .zprofile            Login shells: brew and MacPorts on the `PATH`, `~/.local/bin`, locale, `EDITOR`, `FZF_DEFAULT_COMMAND`, and `HOME_REPO`/`DOT_REPO`/`SSH_KEY` from the profile.
├── .zshrc               Interactive shells: sources aliases, functions, runtime inits, basics, then the fish-style layer.
├── basics.zsh           Plain zsh: history, emacs mode, word keys and Ctrl-Z. Sourced by `.zshrc` before the fish layer.
├── fish-features.zsh    The fish-style layer: options, completion, keys, abbreviations, the starship prompt and plugins. Sourced last by `.zshrc`.
├── aliases.zsh          Interactive aliases. Sourced before `functions.zsh` so function bodies parse with aliases available.
├── functions.zsh        Directory, login and ZLE helper functions. Sourced by `.zshrc`. Wrappers named like a binary (`ergo`, `bedrock-login`) win only in interactive zsh; scripts and agents get the binary.
├── command-runtimes.zsh nodenv and rbenv `init` (shell functions and completion). Sourced by `.zshrc` after `functions.zsh`.
├── abbreviations.list   Every abbreviation, one `name expansion` per line.
├── abbreviations.zsh    Reads the list and binds Space/Enter to expand it. Sourced by `fish-features.zsh`.
├── path-runtimes.zsh    Puts the nodenv, rbenv and asdf shim dirs first on `PATH` (in that order). Sourced last by `.zprofile`.
├── runtime-versions/    The runtime managers' version pins (rbenv, nodenv, asdf). Has its own `CONTEXT.md`: read it before adding a runtime.
│   ├── .tool-versions   asdf's global tool versions. Symlinked to `~/.tool-versions`. The `asdf` module installs them.
│   ├── rbenv_version    The global Ruby. Symlinked to `~/.rbenv/version`; `rbenv global` writes through the link.
│   ├── nodenv_version   The global Node. Symlinked to `~/.nodenv/version`; `nodenv global` writes through the link.
│   └── CONTEXT.md       How the runtime managers are split, and how to add one.
├── CONTEXT.md           This file.
├── starship.toml        Prompt config (full path in the directory module). Symlinked to `~/.config/starship.toml`.
└── setup.sh             Symlinks `.zprofile` and `.zshrc` into `~`, `starship.toml` into `~/.config`, and the `runtime-versions/` version files into `~`, `~/.rbenv` and `~/.nodenv`, and makes the package manager's zsh (brew or MacPorts, not `/bin/zsh`) the login shell, adding it to `/etc/shells` first.
```

