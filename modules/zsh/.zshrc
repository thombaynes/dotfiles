# Interactive shells. PATH and environment variables are in .zprofile. The fish-style layer is in fish.zsh.

# Folder of this file in the repo (it is symlinked into ~), so its neighbours can be sourced
ZSH_CONFIG=${${(%):-%x}:A:h}

# Emacs-style line editing
bindkey -e

# Aliases come before functions because zsh expands aliases while parsing a function definition, not when it runs
source $ZSH_CONFIG/aliases.zsh
source $ZSH_CONFIG/functions.zsh

command -v nodenv >/dev/null && eval "$(nodenv init - zsh)"
command -v rbenv >/dev/null && eval "$(rbenv init - zsh)"

# Shared history with one copy of each command.
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_REDUCE_BLANKS HIST_IGNORE_SPACE

# Alt-Left / Alt-Right move by word.
bindkey '^[[1;3D' backward-word '^[[1;3C' forward-word
bindkey '^[^[[D' backward-word '^[^[[C' forward-word

# Ctrl-Z on an empty line resumes the suspended job (runs fg), so Ctrl-Z in and out of nvim toggles it.
# With text typed it stashes the line for the next prompt instead of suspending.
zle -N _ctrl_z
bindkey '^Z' _ctrl_z

# Prompt
command -v starship >/dev/null && eval "$(starship init zsh)"

# Fish-style options, completion, abbreviations and plugins. Sourced last: it needs the functions above,
# and its syntax-highlighting plugin wraps the widgets that already exist.
source $ZSH_CONFIG/fish.zsh
