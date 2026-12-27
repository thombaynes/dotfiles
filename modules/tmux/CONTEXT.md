## Tmux Setup
`.tmux.conf` is symlinked into `~`. `setup.sh` also clones tpm to `~/.tmux/plugins/tpm` and compiles the `tmux-256color` terminfo into `~/.terminfo`.

Plugins are declared at the bottom of `.tmux.conf` and installed by tpm (`prefix + I`), not by `setup.sh`, so `task status` doesn't track them.

## Switch cues
Honours the principle of viewer clarity (see the root `AGENTS.md`). `.tmux-switch-label.sh`, run in the background by hooks, shows a brief label for the window or session switched to (or the pane, while zoomed) and, for panes, a longer-lasting arrow between the pane names in the status bar. Timings are at the top of the script.

## Session restore
tmux-resurrect saves sessions, windows, panes, their directories and running programs (`prefix + Ctrl-s` save, `prefix + Ctrl-r` restore). Snapshots live in `~/.local/share/tmux/resurrect/`.

tmux-continuum autosaves every 15 minutes and restores when tmux starts, so a reboot only needs `tmux`.

Panes running `claude` restart as `claude --continue` (latest conversation in that directory). Two Claude panes in the same directory both get the same conversation; use `/resume` in one. nvim restarts empty.

## Trying out
tmux-agent-sidebar: a sidebar of agent sessions across tmux (`prefix + e` this window, `prefix + E` everywhere). On trial.
