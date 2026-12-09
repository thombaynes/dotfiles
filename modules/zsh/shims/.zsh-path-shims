# nodenv and rbenv shims go ahead of asdf's and Homebrew's node and ruby, and asdf's shims go ahead of Homebrew's. `nodenv init` and `rbenv init` (in .zshrc)
# won't move them if they are already on PATH, which is the case in tmux panes and nested shells. The dedupe
# (typeset -U in .zprofile) keeps this first copy.
#
# Sourced at the end of .zprofile, so nothing before it can put brew's node back in front. On macOS every
# terminal tab and tmux pane is a login shell; a non-login interactive shell (zsh -i) does not source it.
path=(${NODENV_ROOT:-$HOME/.nodenv}/shims(N/) ${RBENV_ROOT:-$HOME/.rbenv}/shims(N/) ${ASDF_DATA_DIR:-$HOME/.asdf}/shims(N/) $path)
