# ergo

Builds the Go `ergo` CLI from `$HOME_REPO/bedrock/cli` with the asdf-managed Go toolchain and links it as `~/.local/bin/ergo`.

The interactive wrapper in `modules/zsh/functions.zsh` evals `ergo`/`ergo login` so the Bedrock token stays in the shell; other forms run the binary directly. `ergo opencode` (or `eo`) supplies the token and runs OpenCode with `--standalone`.
