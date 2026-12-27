# Interactive shells. PATH and environment variables are in .zprofile. The fish-style layer is in fish-features.zsh.

# Folder of this file in the repo (it is symlinked into ~), so its neighbours can be sourced
ZSH_CONFIG=${${(%):-%x}:A:h}

# A parent process (terminal, tmux server) started before a brew zsh upgrade exports a stale FPATH naming the removed
# Cellar/zsh/<old version> folder. zsh trusts it over its built-in default, so autoloaded functions (compinit,
# add-zsh-hook, is-at-least) go missing. brew's version-free `opt/zsh` link always points at the current one.
typeset -U fpath
fpath=(${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/opt/zsh/share/zsh/functions(N/)} $fpath)

# Aliases come before functions because zsh expands aliases while parsing a function definition, not when it runs
source $ZSH_CONFIG/aliases.zsh
source $ZSH_CONFIG/functions.zsh

source $ZSH_CONFIG/command-runtimes.zsh

source $ZSH_CONFIG/basics.zsh

# Fish-style options, completion, abbreviations, starship prompt and plugins. Sourced last: it needs the functions above,
# and its syntax-highlighting plugin wraps the widgets that already exist.
source $ZSH_CONFIG/fish-features.zsh
