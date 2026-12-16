# Interactive aliases, sourced by .zshrc before functions.zsh so function bodies are parsed with aliases available.

# Use neovim wherever I type vi
alias vi=nvim

# docker runs podman, where it is installed
command -v podman >/dev/null && alias docker=podman
