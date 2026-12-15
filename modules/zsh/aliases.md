# Aliases and functions

Defined in `.zshrc`. Everything else is an abbreviation in `abbreviations.list` or a command in `bin/`.

## Directory functions

| Function | Changes directory to |
| --- | --- |
| `home` | `$HOME_REPO` |
| `repos` | `$HOME_REPO/repos` |
| `dot` | `$DOT_REPO` |

These are functions, not `bin/` scripts, because only the current shell can change its own directory.

## Login functions

- `bedrock-login`: evals the `export` line printed by the `bin/` script of the same name, so `AWS_BEARER_TOKEN_BEDROCK` stays in this shell.
- `ergo`: evals the export line from the Bedrock Go CLI for `ergo` and `ergo login`; `ergo claude` and `ergo opencode` run directly so they keep the terminal.

## Aliases

| Alias | Expands to |
| --- | --- |
| `vi` | `nvim` |
| `docker` | `podman`, when podman is installed |
