# Shell integration for the runtime managers: each one's init adds its shell function and completion.
# Interactive only, so it lives here and not with the shim PATH in path-runtimes.zsh.

command -v nodenv >/dev/null && eval "$(nodenv init - zsh)"
command -v rbenv >/dev/null && eval "$(rbenv init - zsh)"
