# Skills

Clones the shared [skillz](https://github.com/thombaynes/skillz) repo into `~/skillz` and links the skills for working in this repo. An existing checkout is left alone: pull it yourself for new versions.

## Skills for this repo

`REPO_SKILLS` in `setup.sh` lists them. Each is linked from `~/skillz/skills/` into this repo's `.opencode/skills/`. The links are git-ignored because they hold the machine's home folder, so run `task skills` on each machine.

| Agent | Reads |
| --- | --- |
| OpenCode | `.opencode/skills/` |
| Claude Code | `.claude/skills`, a committed link to `.opencode/skills/` |
| Oh My Pi | Both of the above, so it needs no link of its own |

## Skills for every project

Not set up here. `modules/claude` links Claude Code's into `~/.claude/skills/` (see its `CONTEXT.md`). Oh My Pi doesn't read that folder, and nothing is linked globally for it or OpenCode.
