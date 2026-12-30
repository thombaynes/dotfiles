
Ideas borrowed from chezmoi (compared on 2026-12-24; switching to it isn't worth it, but this fills a gap):
- NODENV ON MACPORTS - nodenv and node-build have no port, so on MacPorts they are a manual git checkout (see the bottom of modules/packages/Portlist). modules/runtimes/setup.sh could clone them, as modules/tmux/setup.sh does for tmux plugins.

My own ideas:
- COMMAND METRICS - Maybe record how the dotfiles commands get used: `task` runs (which module, how long, whether it failed) and the scripts in modules/bin/, to see what is worth keeping and what breaks. The setup.sh ones could go through scripts/functions.sh, which every setup.sh sources; skip dry runs, so `task status` stays read-only. Keep the data outside the repo. The nvim side is in TODO/nvim-metrics.md, and could share a format and report.
