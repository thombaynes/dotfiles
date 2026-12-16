# TODO: Review command routing in zsh

Review note, written 2026-12-15 on the `personal` (MacPorts) profile. Decisions reviewed 2026-12-16: abbreviations are mostly out of scope for now, Claude Code intentionally does not get interactive shell state, and PATH order stays as it is. Aliases and functions are split into their own sourced files.

Goal: make it predictable, for both humans and agents, where a new command should live and how to work out where an existing one comes from. The current sources are spread across zsh startup files, repo modules, package managers, runtime version managers, and installers that write into `~/.local/bin` outside this repo.

## The short version

A name typed in the shell can resolve to a zsh builtin/keyword, alias, function, or executable. It may also be an abbreviation that is expanded by ZLE before command lookup; an abbreviation is **not** a command and is invisible to `command -v`, `whence`, and `type`.

The current routing guidance is split between `AGENTS.md` (`modules/bin`: shell-independent commands go there, not shell functions) and `modules/zsh/CONTEXT.md` (`Adding things`: aliases/bindings in `.zshrc`, commands in `bin/`). The following inventory shows the gaps and overlaps those rules need to cover.

## 1. Shell-level command forms

Defined or loaded in `modules/zsh/.zshrc`, so they are for interactive zsh, not a plain `zsh -c` script invocation. Aliases and functions have moved into `modules/zsh/aliases.zsh` and `modules/zsh/functions.zsh`, sourced by `.zshrc` in that order. There is no general zsh problem with separate files; the ordering rule is explained below.

| Source | Names | Important behaviour |
| --- | --- | --- |
| `abbreviations.list`, read by `abbreviations.zsh` | `gs`, `gco`, `k`, `t`, `wtc`, ... | Space or Enter expands only in command position. `type gs` finds nothing because there is no `gs` command. History holds the expanded text. |
| `abbreviations.list` entries of the form `@fn` | `grbm` -> `git rebase <default-branch>`, via `__abbr_grbm` in `abbreviations.zsh` | The expansion is the output of a zsh function. The function itself is defined in `abbreviations.zsh`, not `.zshrc`. |
| `aliases.zsh` aliases | `vi=nvim`; `docker=podman` only when `podman` is installed | Simple text substitution. `zsh` also supplies defaults such as `run-help=man` and `which-command=whence`. |
| `functions.zsh` functions | `home`, `dot`, `repos` | Change the current shell's directory. `HOME_REPO`/`DOT_REPO` come from the profile via `.zprofile`. They cannot be independent scripts. |
| `functions.zsh` wrapper functions | `bedrock-login`, `ergo` | Call the executable of the same name and, for login forms, `eval` the printed export line in the current shell. `command bedrock-login` or `command ergo` bypasses the wrapper. |
| `.zshrc` ZLE/helper functions | `_prepend_sudo`, `_ctrl_z`, `_plugin`, abbreviation widgets | Shell plumbing, not user commands. `_plugin` is removed at the end of `.zshrc`. |
| `eval "$(rbenv init - zsh)"` in `.zshrc` | `rbenv` | Produces a shell function in front of `/opt/local/bin/rbenv`. The equivalent `nodenv init` is conditional on `nodenv` existing; it is currently absent on this machine. |
| zsh builtins and reserved words | `cd`, `eval`, `command`, `type`, `whence`, `builtin`, ... | Always available, independent of the repo and package manager. `command` and `builtin` also matter when diagnosing or bypassing a same-name function. |

`modules/git/.githelpers` is not sourced by zsh and is not a general command source; its functions are for Git-related use.

## 2. PATH order in a normal login shell

`modules/zsh/.zprofile` runs for login shells. macOS runs `/etc/zprofile` first, which uses `path_helper`; then `.zprofile` sets `typeset -U PATH path` and builds the custom order. `.zsh-path-runtimes` is sourced last on purpose.

The resulting precedence is:

1. `~/.nodenv/shims` (`$NODENV_ROOT` honoured), only if the directory exists.
2. `~/.rbenv/shims` (`$RBENV_ROOT` honoured), only if it exists.
3. `~/.asdf/shims` (`$ASDF_DATA_DIR` honoured), only if it exists.
4. `~/.opencode/bin`, only if it exists.
5. `/opt/local/bin` then `/opt/local/sbin` (MacPorts).
6. `~/.local/bin`.
7. Homebrew's paths when `/opt/homebrew/bin/brew` exists, from `brew shellenv` (not this Mac).
8. The inherited/system path: `/usr/local/bin`, `/usr/bin`, `/bin`, `/usr/sbin`, `/sbin`, plus entries from `/etc/paths.d` (`/Library/Apple/usr/bin`, `/usr/local/share/dotnet`, `~/.dotnet/tools`) and anything inherited from the terminal, tmux, or calling application.

Consequences worth reviewing:

- nodenv beats rbenv, which beats asdf, which beats the curl-installed opencode, which beats MacPorts, which beats `~/.local/bin`, which beats Homebrew.
- A non-login interactive `zsh -i` does **not** source `.zprofile`; it inherits its parent's PATH. PATH and command resolution can therefore differ between an existing shell, a fresh tmux pane, and a tool spawned by an agent.
- Claude Code is configured with `CLAUDE_CODE_SHELL=/bin/zsh` in `modules/claude/settings.json`. This is intentional: an agent invocation does not get `.zshrc` functions, aliases, or abbreviations, and `modules/claude` must not be changed to add them. A plain `zsh -lc` gets PATH but still does not source `.zshrc`.
- PATH order is accepted as it is. Runtimes (nodenv, rbenv, asdf, in that order) are already at the top because `.zsh-path-runtimes` is sourced last by `.zprofile`, after everything else has built PATH.
- Installing something in a long-running shell can leave zsh's command hash pointing at an old location. Use `rehash` before assuming a new command is not installed.

## 3. Everything that can put executables in `~/.local/bin`

`~/.local/bin` is shared writable space, not a directory owned only by `modules/bin`.

| Producer | Commands / notes |
| --- | --- |
| `modules/bin/setup.sh` symlinks every regular file in `modules/bin/` except `setup.sh` and `CONTEXT.md` | `bedrock-login`, `code`, `emptytrash`, `histprune`, `kyverno-policy-reporter`, `pubkey`, `tat`, `week`, `worktree-cleanup`, `ytaudio`. This is the intended home for shell-independent custom commands. |
| `modules/bin/setup.sh` | `realpath`, only on macOS before 13, linked from coreutils' `gnubin` (this Mac has that link). Not the whole `gnubin`, which would shadow BSD tools. |
| `modules/ergo/setup.sh` | `ergo`, a symlink to the Go build in `$HOME_REPO/bedrock/cli`. |
| `modules/packages/setup.sh` MacPorts branch | `mmdc`, via `npm install --global --prefix "$HOME/.local" @mermaid-js/mermaid-cli`. |
| `uv`, documented in `modules/zsh/runtime-versions/CONTEXT.md` | Commands installed by `uv tool install` and `uv python install`; Python itself needs no shims. |
| Anything installed manually or by another tool with a `~/.local` prefix | Not tracked by the repo. Do not assume every entry in `~/.local/bin` came from `modules/bin`. |

## 4. Package managers and runtime managers as command sources

- **MacPorts / Homebrew** (`modules/packages/Portlist`, `modules/packages/Brewfile`): third-party commands such as `nvim`, `git`, `ripgrep`, `fzf`, `tmux`, `jq`, and the `rbenv`/`asdf` binaries. A package listed in those files is not necessarily installed: installation can be pending or can have failed (the recent `gh` install failed here because `sudo` needed a terminal).
- **rbenv shims** (`~/.rbenv/shims`, first by precedence): currently expose commands including `ruby`, `gem`, `bundle`, `rake`, and others. `rbenv init` also makes `rbenv` itself a shell function.
- **asdf shims** (`~/.asdf/shims`): currently expose `go`, `gofmt`, `terraform`, `terragrunt`, and `tofu`, driven by `modules/zsh/runtime-versions/.tool-versions` and `modules/asdf`.
- **nodenv shims** (`~/.nodenv/shims`): configured first in `.zsh-path-runtimes`, but `nodenv` is not currently on PATH.
- **opencode's curl installer**: currently `~/.opencode/bin/opencode`. Its dedicated PATH entry comes before MacPorts and Homebrew, so it wins over a package-manager `opencode` even if one is added.
- **macOS applications and system paths**: for example `code` is a repo script that execs the VS Code app's own `bin/code`; `realpath` may come from coreutils; `/usr/bin`, `/bin`, `/usr/sbin`, and `/sbin` supply the base tools.

## 5. Verified collisions and surprises

| Name | What actually happens | Routing lesson |
| --- | --- | --- |
| `bedrock-login` | Interactive: zsh function evals the output of `~/.local/bin/bedrock-login`. The bin script is the executable behind it. | A command can be both a function and a file with different jobs. Changes must preserve the stdout/eval contract. |
| `ergo` | Interactive: zsh function evals login forms, runs the binary for other forms. Binary is `~/.local/bin/ergo`, built by `modules/ergo`. | Same-name wrapper and binary; `modules/ergo/CONTEXT.md` and `modules/zsh/CONTEXT.md` must stay in sync. |
| `rbenv` | Interactive zsh resolves the init-generated function first, then `/opt/local/bin/rbenv`. | Package-manager binaries can be wrapped by runtime-manager init. |
| `vi` | Interactive: alias `vi=nvim`. Plain `zsh -c`: no alias, resolves to `/usr/bin/vi` here. | Never infer an interactive alias from a non-interactive agent shell. |
| `docker` | Alias exists only if `podman` is installed. On this machine `podman` and `docker` are both currently absent. | Conditional routing means the documented alias may not exist at all. |
| `home`, `dot`, `repos` | Interactive functions only; absent in `zsh -c` and `zsh -lc`. | An agent cannot execute directory jumps through a normal non-interactive subprocess. |
| `gs`, `grbm`, `wtc`, `kpr` | `gs` expands to `git status`; `grbm` calls `__abbr_grbm`; `wtc` expands to `worktree-cleanup`; `kpr` expands to `kyverno-policy-reporter`. None is an executable by that name. | `command -v` is not enough to find the user's commands. `t` is different again: it expands to `bin/utt`, a path relative to the current directory, unlike the global `tat` script. |

## 6. Proposed routing rules for review

These are the rules to validate, not changes already made:

1. **Changes shell state** (`cd`, `eval`, environment variables): a zsh function in `functions.zsh`. Keep a same-name binary's output machine-safe and its human messages off stdout.
2. **Standalone, shell-independent command**: an executable in `modules/bin`, symlinked to `~/.local/bin`, and listed in `shortcuts/src/zsh.txt`. Do not put its only usable form in `.zshrc`.
3. **Simple interactive shortcut for an existing command**: an alias in `aliases.zsh`. Never rely on an alias for an agent-facing command. Abbreviations are out of scope for this review for now; an agent only needs to know that interactive abbreviations live in `abbreviations.list` and are not commands.
4. **Third-party CLI**: the profile's package manager (`Portlist` or `Brewfile`), or a runtime manager (rbenv/nodenv/asdf) when it is a language tool. Do not add a duplicate wrapper in `bin/` unless it changes the command's behaviour.
5. **Installers that must write into `~/.local/bin`** (uv, npm global, curl installers): document the producer in the owning module's `CONTEXT.md`; treat `~/.local/bin` as shared, not repo-owned.
6. **One canonical name per implementation**: where a wrapper and executable intentionally share a name (`ergo`, `bedrock-login`, `rbenv`), document which wins in interactive vs non-interactive shells. Avoid introducing new ambiguous collisions.

## 7. Separate alias and function files

`aliases.zsh` and `functions.zsh` are sourced by `.zshrc`, in that order. Separate files are fine; zsh has no general problem with them. The only caveat is when alias expansion happens:

- Aliases are substituted while zsh parses a function definition, not when the function runs.
- A function defined in `functions.zsh` must not rely on an alias defined later in `aliases.zsh`; it would see the literal unexpanded word. This is why aliases are sourced first.
- The same caveat applies within a single file, so it is not an argument against separate files.
- Keep function bodies explicit (`ls -lhA`, not `ll`) rather than making them depend on aliases, even with the safe source order.

## 8. Questions to resolve

- Is `t -> bin/utt` intentionally repo-relative while `tat` is a global `bin/` script? Should any abbreviation expand to a bare relative `bin/...` path? Deferred with the rest of the abbreviation review.
- Should the `docker -> podman` alias have a fallback, or stay absent when podman is absent?
- PATH precedence is accepted, including the runtimes at the top; no further action.
- Should `~/.local/bin` get a generated inventory or a `task status` check that reports each symlink's producer and flags unexpected entries?
- Would a single command-routing doc (for example `modules/zsh/commands.md`, linked from `CONTEXT.md`, `AGENTS.md`, and the `context-update` skill) be better than the current split between `AGENTS.md`, zsh `CONTEXT.md`, bin `CONTEXT.md`, and package docs?
- Should there be a helper for humans and agents to diagnose a name (interactive login zsh, aliases, functions, abbreviations, PATH, and all `type -a` results), rather than relying on `which` or `command -v`?

## Diagnosis recipe

Use this to check the current machine, not to infer what a config file says:

```zsh
# Interactive login shell: closest to a normal tmux pane/tab
zsh -lic '
type -a -- NAME
whence -v -- NAME
whence -a -- NAME
print -r -- "PATH:" $path
(( $+aliases[NAME] )) && print -r -- "alias: $aliases[NAME]"
(( $+functions[NAME] )) && print -r -- "function: defined"
(( $+ABBRS[NAME] )) && print -r -- "abbreviation: $ABBRS[NAME]"
(( $+ABBR_FUNCTIONS[NAME] )) && print -r -- "function abbreviation: $ABBR_FUNCTIONS[NAME]"
'
```

Also check `ls -l ~/.local/bin` and `~/.rbenv/shims`, `~/.asdf/shims`, `~/.nodenv/shims`. For an agent context, repeat with the same non-interactive invocation the agent actually uses; a login shell alone does not prove `.zshrc` names will be available.
