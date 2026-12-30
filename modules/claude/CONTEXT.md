# Claude Code

Sets up `~/.claude/` for Claude Code. Run with `task claude`, after `task skills`.

| File | Lands at | How |
| --- | --- | --- |
| `CLAUDE.md` | `/Library/Application Support/ClaudeCode/CLAUDE.md` | Root-owned copy. Personal instructions loaded in every session. Lasting preferences go here, not in memory. An edit takes effect once the user runs `task claude` and approves the diff with their password. |
| `statusline.sh` | `~/.claude/statusline.sh` | Symlink. Status line: model, directory, the editor connected with `/ide` (found with `lsof`, as Claude Code does not pass it in) and a context usage bar coloured by absolute tokens. |
| `settings.jsonc` | `~/.claude/settings.json` | Merged by `setup.sh`, not linked. The managed subset (status line, shell, retention, auto memory off, git instructions off, denied tools, skills turned off). Each setting's reason is a comment beside it. |

## settings.jsonc is merged, not linked

Claude Code rewrites `settings.json` itself, so `setup.sh` strips the `//` comment lines and merges the subset in with `jq`: objects key by key, arrays unioned. It also replaces `@BASH@` with the path of the package manager's bash. Comments must be on their own line. Change a managed setting in `modules/claude/settings.jsonc`, not in `~/.claude/settings.json`.

## Minimal tooling

Unused tools (`permissions.deny`) and bundled skills (`skillOverrides`) are turned off to trim the system prompt. Not strongly held: re-enable anything once it's needed (e.g. the `docs` skill).

## Skills

No skills live here. `GLOBAL_SKILLS` in `setup.sh` lists skills from the `~/skillz` checkout (see `modules/skills/`) to link into `~/.claude/skills/` for every project. Other skillz skills are installed per repo.
