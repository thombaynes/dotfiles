# Claude Code

Sets up `~/.claude/` for Claude Code. Run with `task claude`, after `task skills`.

| File | Lands at | How |
| --- | --- | --- |
| `CLAUDE.md` | `~/.claude/CLAUDE.md` | Symlink. Personal instructions loaded in every session. Lasting preferences go here, not in memory. |
| `statusline.sh` | `~/.claude/statusline.sh` | Symlink. Status line: model, directory and a context usage bar coloured by absolute tokens. |
| `settings.json` | `~/.claude/settings.json` | Merged by `setup.sh`, not linked. The managed subset (status line, shell, retention, auto memory off, denied tools). The reason for each is in the comments in `setup.sh`. |

## settings.json is merged, not linked

Claude Code rewrites `settings.json` itself, so `setup.sh` merges its subset in with `jq`: objects key by key, arrays unioned. Change a managed setting in `modules/claude/settings.json`, not in `~/.claude/settings.json`.

## Skills

No skills live here. `GLOBAL_SKILLS` in `setup.sh` lists skills from the `~/skillz` checkout (see `modules/skills/`) to link into `~/.claude/skills/` for every project. Other skillz skills are installed per repo.
