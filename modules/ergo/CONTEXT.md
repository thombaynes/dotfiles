# ergo

Builds the Go `ergo` CLI from `$HOME_REPO/bedrock/cli` (the profile's `HOME_REPO`) and links it as `~/.local/bin/ergo`. The CLI uses only the Go standard library. It wraps the Bedrock setup: `ergo`/`ergo login` gets a Bedrock token through `bedrock-login`, `ergo opencode` runs `opencode/opencode-ergo.sh`, `ergo claude` starts the LiteLLM proxy if needed then runs `claude/claude-ergo.sh`, and `ergo help` prints a `task status`-style summary of the commands.

The build runs from `bedrock/cli` with `go`, which the `asdf` module installs from `modules/zsh/runtime-versions/.tool-versions`. The binary is `bedrock/cli/ergo` (git-ignored there) and is rebuilt when a `.go` file is newer. `task status` reports a missing or stale build without building.

The interactive `ergo` shell function is in `modules/zsh/.zshrc`; only the login forms (`ergo` and `ergo login`) are evaled so the token lands in the current shell. The CLI prints its export line on stdout and a human confirmation on stderr, so the message is shown but never evaled. The `el` and `eo` abbreviations in `modules/zsh/abbreviations.list` expand to `ergo login` and `ergo opencode`.

Run `ergo opencode` (or `eo`), not `opencode` directly. The wrapper supplies the Bedrock token and starts OpenCode with `--standalone`, which is required because a shared server doesn't have that token.
