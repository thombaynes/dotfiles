# Plain zsh setup: history, emacs line editing, word keys and Ctrl-Z.

# Shared history with one copy of each command.
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_REDUCE_BLANKS HIST_IGNORE_SPACE

# Emacs-style line editing. Comes before the other bindings: it selects the keymap they are added to.
bindkey -e

# Alt-Left / Alt-Right move by word.
bindkey '^[[1;3D' backward-word '^[[1;3C' forward-word
bindkey '^[^[[D' backward-word '^[^[[C' forward-word

# Ctrl-Z on an empty line resumes the suspended job (runs fg), so Ctrl-Z in and out of nvim toggles it.
# With text typed it stashes the line for the next prompt instead of suspending.
zle -N _ctrl_z
bindkey '^Z' _ctrl_z
