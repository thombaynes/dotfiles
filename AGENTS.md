# Dotfiles

Personal dotfiles for macOS. Everything the `Taskfile.yml` runs lives in `modules/`. Each module is a folder with a `setup.sh` that initialises its own domain (usually by symlinking its files into `~` or `~/.config`). The other root folders are not modules: `scripts/` and `profiles/` are read by the module scripts, `shortcuts/` is generated with `task shortcuts` (no `setup.sh`, not part of `task all`), and `TODO/` is notes. The root `Taskfile.yml` runs the modules and reports their status (see Taskfile below).

Make changes only if requested. Agents DO NOT commit - only humans do. When creating, editing, reviewing or linting `AGENTS.md` or `CONTEXT.md`, use the `context-update` skill.

## Principles

- **Principle of speed.** Nothing may make the user wait or drop keystrokes. See "Keep it VERY FAST" in `modules/nvim/CONTEXT.md`.
- **Principle of viewer clarity.** Someone watching should be able to follow what is happening, even at full speed. When an action changes what is on screen (switching, zooming, opening), show what it changed to, and let that cue linger after the action is done.

Speed wins when they conflict: cues appear alongside the action and never delay it or capture input.

## Folder Structure

The `modules/<name>/` rows are the modules the `Taskfile.yml` runs; keep them and the other root-folder rows alphabetical by path. Install order is in `MODULES` in the `Taskfile.yml`.

| Path | CONTEXT.md | Contents |
| --- | --- | --- |
| `modules/alacritty/` | ❌ | Basic Alacritty config, symlinked. A terminal for older Macs, where it stays fast (no Metal renderer). |
| `modules/bin/` | ✅ | Small custom scripts, symlinked into `~/.local/bin/` (on the zsh `PATH`). Shell-independent commands go here as bash scripts, not as shell functions. |
| `modules/claude/` | ✅ | Claude Code setup: personal `CLAUDE.md`, status line, merged `settings.json`, and links to global skills from `~/skillz`. See `modules/claude/CONTEXT.md`. |
| `modules/duti/` | ❌ | Default-app associations: one file per app bundle ID listing the extensions it opens. `setup.sh` applies them with `duti`. |
| `modules/ergo/` | ✅ | Builds the Go `ergo` CLI from `$HOME_REPO/bedrock/cli` and links it as `~/.local/bin/ergo`. The login forms are evaled by the zsh `ergo` function. |
| `modules/ghostty/` | ✅ | Basic Ghostty config (and shader config for animated cursor movement), all symlinked. The terminal for newer Macs. See `modules/ghostty/CONTEXT.md`. |
| `modules/git/` | ✅ | Git config and defaults, symlinked into `~`. `setup.sh` generates `~/.gitconfig-local` from the profile and links the ssh config for its `SSH_AGENT` to `~/.ssh/config`. |
| `modules/hammerspoon/` | ✅ | Hammerspoon Lua config. Used for making a global hyper key, which is like a new modifier for things only this user wants. See `modules/hammerspoon/CONTEXT.md` for the shortcuts. |
| `modules/key-mappings/` | ✅ | Key remapping with `hidutil`. `keyboards.json` holds a global mapping and a profile per keyboard (left Ctrl as F18 for Hammerspoon and Caps Lock as Right Ctrl, K68: Escape as backtick, K2: Alt/Win swap). `keyboard-remap.swift` is a daemon, run by a LaunchAgent, that applies them and re-applies when a keyboard connects. See `modules/key-mappings/CONTEXT.md`. |
| `modules/macos/` | ❌ | macOS preferences. `defaults.yaml` holds the `defaults write` settings; `setup.sh` writes the ones that differ, plus a few that need their own commands (Dock contents, timezone, Spotlight). |
| `modules/nvim/` | ✅ | Neovim config, with the whole folder symlinked to `~/.config/nvim`. lazy.nvim with `config/` files (options keymaps and autocmds) and `plugins/` specs. See `modules/nvim/CONTEXT.md` for file map. Its `setup.sh` does the symlink. |
| `modules/oh-my-pi/` | ✅ | Oh My Pi (`omp`, a terminal coding agent forked from pi), for the `personal` profile only. Uses Bedrock models through ergo's LiteLLM proxy. See `modules/oh-my-pi/CONTEXT.md`. |
| `modules/opencode/` | ❌ | OpenCode TUI settings. `cli.json` is symlinked into `~/.config/opencode/`; provider config in `opencode.json` is managed separately. |
| `modules/packages/` | ✅ | `Brewfile` of Homebrew formulae and casks, and `Portlist`, the MacPorts equivalent. `setup.sh` uses the profile's `PACKAGE_MANAGER` to choose between them. |
| `modules/rex/` | ❌ | Rex config (a terminal multiplexer with persistent sessions). `init.lua` (key bindings, migrated from tmux) is symlinked to `~/.config/rex/init.lua`, and `setup.sh` skips itself when Rex is not installed, and stops if Tailscale (which Rex needs) is missing. Rex and Tailscale come from the `rex-app` and `tailscale-app` casks in the `Brewfile`, for the `personal` profile only (macOS 15+), and every other profile skips this module. |
| `modules/runtimes/` | ✅ | Language runtimes and their version pins: Ruby and Node with rbenv and nodenv, the less used ones with asdf (see a profile's `.tool-versions` for which). One folder of version files per profile; links this profile's into `~`, installs the versions and removes asdf plugins the profile doesn't pin. The managers come from `modules/packages`. Read its `CONTEXT.md` before adding a runtime. |
| `modules/skills/` | ✅ | Clones the shared [skillz](https://github.com/thombaynes/skillz) skills into `~/skillz` for the coding agents to share, and links the ones for working in this repo into its agent skills folder (git-ignored). See `modules/skills/CONTEXT.md`. |
| `modules/tmux/` | ✅ | `.tmux.conf`, symlinked into `~`. `setup.sh` also clones tpm; plugins install with `prefix + I`. Sessions survive reboots (resurrect + continuum, Claude panes reopen). See `modules/tmux/CONTEXT.md`. |
| `modules/vscode/` | ❌ | VS Code `settings.json`, symlinked into the app's User folder. |
| `modules/zsh/` | ✅ | The login shell. `.zprofile` and `.zshrc`, symlinked into `~`, set up to feel like fish: aliases (`aliases.zsh`), functions (`functions.zsh`), abbreviations (`abbreviations.list`), autosuggestions, syntax highlighting, substring history search. `setup.sh` also sets zsh as the login shell. |
| `profiles/` | ✅ | One file of settings per kind of machine (`auros.sh`, `legacy-personal.sh`, `personal.sh`). `load_profile` links the active one. |
| `scripts/` | ❌ | `functions.sh`, the shared helpers sourced by every `setup.sh`, including the dry run ones. `status.sh` runs each `setup.sh` in a dry run for `task status`. |
| `shortcuts/` | ✅ | One-stop keyboard shortcut cheat sheets (`neovim.md`, `rex.md`, `tmux.md`, `zsh.md`, `claude.md`) in a two-column markdown table that prints nicely. Also `workflows.md`, a hand-written file of how-tos that combine them. No `setup.sh`: `task shortcuts` regenerates the sheets (it runs `shortcuts/generate.sh`), and it is not part of `task all` or `bootstrap.sh`. |
| `TODO/` | ❌ | A variety of different TODOs in different mark down files |

## Root files

Root files: `bootstrap.sh` (entry point on a new Mac: installs Homebrew (brew profiles only) and go-task if needed, then ends with `task all`), `Taskfile.yml` (day-to-day running and status, see below), `LICENSE`, `README.md` (usage and customisation), `MANUAL_STEPS.md` (the manual steps no module does: logins, macOS permissions, first runs; add to it when a change needs one).

## Taskfile

`task` lists the public tasks and modules. `task <module>` runs that module's `setup.sh`, `task all` runs them all in the install order kept in `MODULES`, and `task profile` shows or switches the profile. bootstrap.sh installs go-task before `task all` on a new Mac, since the packages module is what normally supplies it.

`task status` is read-only. It runs each `setup.sh` in a dry run (`DOTFILES_DRY_RUN=1`) and prints one line per module: in sync, the number of changes it would make, or skipped by the profile. `task status-<module>` lists each change.

When asked about the state of part of this laptop's config (is something set up, out of date, or would a setup change anything), run `task status` or `task status-<module>` rather than inspecting the files by hand.

A dry run depends on every change in a `setup.sh` going through the helpers in `scripts/functions.sh` (`apply "what" command...` for any single command, `symlink`, `make_dir`, `write_file`, `clear_broken_symlinks`), or being wrapped in `dry_run` with a `would "..."` report in its place. A plain command would run for real during `task status`.

## Secrets

Never in this repo. They live in 1Password (`personal` profile only): a `setup.sh` that needs one calls `read_secret "op://Vault/Item/field"` from `scripts/functions.sh`, never in a dry run, as 1Password may ask for approval.

## Available tools - fzf, fzf-lua, ripgrep and nvim

`FZF_DEFAULT_COMMAND` in `modules/zsh/.zprofile` (an `rg --files` command) is the single source of truth for file listing. The `fzf` binary runs it in the shell and nvim's fzf-lua reads it from the environment (`modules/nvim/lua/plugins/fzf.lua`), so change it there. See `modules/nvim/CONTEXT.md` for the fzf-lua details.

Nvim is also equipped with plugins and key-mapping and LSP integrations to make it a fully functioning IDE. It is the tool of choice for if a diff is requested between files and folders.

## When making changes

When adding new functionality not covered in other modules, make a new folder in `modules/` with a setup.sh and add it to the table above. The setup.sh sources `../../scripts/functions.sh`, calls `profile_guard` and supports dry run (see Taskfile above), and the module goes in `MODULES` in the `Taskfile.yml` at its place in the install order.

