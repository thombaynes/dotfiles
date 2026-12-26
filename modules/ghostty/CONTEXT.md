## Ghostty Setup
`config.ghostty` and `shaders/` are symlinked by `setup.sh`. The reason for each setting is in the config's comments.

## Cursor trail
Honours the principle of viewer clarity (see the root `AGENTS.md`). A shader makes the cursor glide between positions, so it is easy to follow across nvim splits and tmux panes. Tuning values are at the top of `shaders/cursor_warp.glsl`.
