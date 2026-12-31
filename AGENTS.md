# Dotfiles

Personal dotfiles for macOS. Everything the `Taskfile.yml` runs lives in `modules/`. Each module is a folder with a `setup.sh` that initialises its own domain (usually by symlinking its files into `~` or `~/.config`). The other root folders are not modules: `scripts/` and `profiles/` are read by the module scripts, `shortcuts/` is generated with `task shortcuts` (no `setup.sh`, not part of `task all`), and `TODO/` is notes. The root `Taskfile.yml` runs the modules and reports their status (see Taskfile below).

Make changes only if requested. Agents DO NOT commit - only humans do. When creating, editing, reviewing or linting `AGENTS.md` or `CONTEXT.md`, use the `context-update` skill.

## Principles

- **Principle of speed.** Nothing may make the user wait or drop keystrokes. See "Keep it VERY FAST" in `modules/nvim/CONTEXT.md`.
- **Principle of viewer clarity.** Someone watching should be able to follow what is happening, even at full speed. When an action changes what is on screen (switching, zooming, opening), show what it changed to, and let that cue linger after the action is done.
- **Principle of least code.** Prefer an abbreviation to a new command or function. Don't wrap another CLI's API in one of our own: use its commands directly, and abbreviate the long ones. Write a script only for logic an abbreviation can't hold.

Speed wins over clarity when they conflict: cues appear alongside the action and never delay it or capture input.

## Folder Structure

The `modules/<name>/` rows are the modules the `Taskfile.yml` runs; keep them and the other root-folder rows alphabetical by path. Install order is in `MODULES` in the `Taskfile.yml`. ✅ means the folder has a `CONTEXT.md`: read it before changing anything there.

| Path | CONTEXT.md | Contents |
| --- | --- | --- |
| `modules/alacritty/` | ❌ | Alacritty config, symlinked. A terminal for older Macs, where it stays fast (no Metal renderer). `setup.sh` also installs its Nerd Font, and on macOS 12 and older builds a version with extra symbols (`build-font.py`). |
| `modules/bin/` | ✅ | Small custom scripts, linked into `~/.local/bin/`. Shell-independent commands go here as bash scripts, not as shell functions. |
| `modules/claude/` | ✅ | Claude Code setup. Change its settings and global instructions here, not in `~/.claude/`. |
| `modules/duti/` | ❌ | Default-app associations: one file per app bundle ID listing the extensions it opens. `setup.sh` applies them with `duti`, and makes the profile's `DEFAULT_BROWSER` the default browser. |
| `modules/ergo/` | ✅ | Builds and links the `ergo` CLI. Its login wrapper is in `modules/zsh/functions.zsh`. |
| `modules/ghostty/` | ✅ | Basic Ghostty config (and shader config for animated cursor movement), all symlinked. The terminal for newer Macs. See `modules/ghostty/CONTEXT.md`. |
| `modules/git/` | ✅ | Git and ssh config, commit signing and identity, chosen by the profile. |
| `modules/hammerspoon/` | ✅ | Global Hyper key and its shortcuts. Needs the left Ctrl to F18 mapping from `modules/key-mappings/`. |
| `modules/key-mappings/` | ✅ | Key remapping per keyboard, reapplied on reconnect. Left Ctrl becomes F18, the Hyper key in `modules/hammerspoon/`. |
| `modules/macos/` | ❌ | macOS preferences. `defaults.yaml` holds the `defaults write` settings; `setup.sh` writes the ones that differ, plus a few that need their own commands (Dock contents, timezone, Spotlight). |
| `modules/nvim/` | ✅ | Neovim config, set up as a full IDE. See `modules/nvim/CONTEXT.md`. |
| `modules/oh-my-pi/` | ✅ | Oh My Pi (`omp`), a terminal coding agent. `personal` profile only. |
| `modules/opencode/` | ❌ | OpenCode TUI settings. `cli.json` is symlinked into `~/.config/opencode/`; provider config in `opencode.json` is managed separately. |
| `modules/packages/` | ✅ | Everything installed by Homebrew or MacPorts. The profile picks which one; never use the other. |
| `modules/rex/` | ❌ | Rex config (a terminal multiplexer with persistent sessions). `init.lua` (key bindings, migrated from tmux) is symlinked to `~/.config/rex/init.lua`, and `setup.sh` skips itself when Rex is not installed, and stops if Tailscale (which Rex needs) is missing. Rex and Tailscale come from the `rex-app` and `tailscale-app` casks in the `Brewfile`, for the `personal` profile only (macOS 15+), and every other profile skips this module. |
| `modules/runtimes/` | ✅ | Language runtimes and version pins, per profile. Read its `CONTEXT.md` before adding a runtime. |
| `modules/skills/` | ✅ | Links shared agent skills into this repo. Edit skills in `~/skillz`, not here. |
| `modules/tmux/` | ✅ | tmux config, plugins and session restore. |
| `modules/vscode/` | ❌ | VS Code `settings.json`, symlinked into the app's User folder. |
| `modules/zsh/` | ✅ | The login shell, set up to feel like fish. |
| `profiles/` | ✅ | Settings per kind of machine. Use these values instead of hard-coding paths or usernames. |
| `scripts/` | ❌ | `functions.sh`, the shared helpers sourced by every `setup.sh`, including the dry run ones. `status.sh` runs each `setup.sh` in a dry run for `task status`. |
| `shortcuts/` | ✅ | Keyboard shortcut cheat sheets. Edit `src/` and run `task shortcuts`; most of the `.md` files are generated. |
| `TODO/` | ❌ | A variety of different TODOs in different mark down files |

## Root files

Root files: `bootstrap.sh` (entry point on a new Mac: installs Homebrew (brew profiles only) and go-task if needed, then ends with `task all`), `Taskfile.yml` (day-to-day running and status, see below), `LICENSE`, `README.md` (usage and customisation), `MANUAL_STEPS.md` (the manual steps no module does: logins, macOS permissions, first runs; add to it when a change needs one).

## Taskfile

`task` lists the public tasks and modules. `task <module>` runs that module's `setup.sh`, `task all` runs them all in the install order kept in `MODULES`, and `task profile` shows or switches the profile. bootstrap.sh installs go-task before `task all` on a new Mac, since the packages module is what normally supplies it.

`task status` is read-only. It runs each `setup.sh` in a dry run (`DOTFILES_DRY_RUN=1`) and prints one line per module: in sync, the number of changes it would make, or skipped by the profile. `task status-<module>` lists each change.

When asked about the state of part of this laptop's config (is something set up, out of date, or would a setup change anything), run `task status` or `task status-<module>` rather than inspecting the files by hand.

A dry run depends on every change in a `setup.sh` going through the helpers in `scripts/functions.sh` (`apply "what" command...` for any single command, `symlink`, `make_dir`, `ensure_mode`, `write_file`, `clear_broken_symlinks`), or being wrapped in `dry_run` with a `would "..."` report in its place. A plain command would run for real during `task status`.

## Secrets

Never in this repo. They live in 1Password (`personal` profile only): a `setup.sh` that needs one calls `read_secret "op://Vault/Item/field"` from `scripts/functions.sh`, never in a dry run, as 1Password may ask for approval.

## Available tools - fzf, fzf-lua, ripgrep and nvim

`FZF_DEFAULT_COMMAND` in `modules/zsh/.zprofile` (an `rg --files` command) is the single source of truth for file listing. The `fzf` binary runs it in the shell and nvim's fzf-lua reads it from the environment (`modules/nvim/lua/plugins/fzf.lua`), so change it there. See `modules/nvim/CONTEXT.md` for the fzf-lua details.

Nvim is also equipped with plugins and key-mapping and LSP integrations to make it a fully functioning IDE. It is the tool of choice for if a diff is requested between files and folders.

## When making changes

When adding new functionality not covered in other modules, make a new folder in `modules/` with a setup.sh and add it to the table above. The setup.sh sources `../../scripts/functions.sh`, calls `profile_guard` and supports dry run (see Taskfile above), and the module goes in `MODULES` in the `Taskfile.yml` at its place in the install order.

