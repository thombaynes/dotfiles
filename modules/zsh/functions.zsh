# Interactive functions, sourced by .zshrc after aliases.zsh. Functions that must change the current shell
# (directory, environment) live here; standalone commands belong in modules/bin/.

# Jump to the home repo, its repos/ folder and this dotfiles repo (paths come from the profile).
home() { cd "${HOME_REPO:?HOME_REPO is not set in the profile}" }
dot() { cd "${DOT_REPO:?DOT_REPO is not set in the profile}" }
repos() { cd "${HOME_REPO:?HOME_REPO is not set in the profile}/repos" }

# Set AWS_BEARER_TOKEN_BEDROCK in this shell
bedrock-login() { eval "$(command bedrock-login "$@")" }

# Bedrock CLI: the login forms export AWS_BEARER_TOKEN_BEDROCK into this shell. claude/opencode run directly
# so they keep the terminal; the binary prints the token line to stdout only for login.
ergo() {
    case "$*" in
        ""|login)
            local line
            line="$(command ergo "$@")" || return
            eval "$line"
            ;;
        *)
            command ergo "$@"
            ;;
    esac
}

# Source a plugin installed by brew or MacPorts. Called and then removed by .zshrc.
_plugin() {
    local dir
    for dir in ${HOMEBREW_PREFIX:-/opt/homebrew}/share /opt/local/share; do
        test -r $dir/$1/$1.zsh && source $dir/$1/$1.zsh && return
    done
    return 1
}

# ZLE widgets. .zshrc binds them after loading plugins.
_prepend_sudo() { [[ $BUFFER == sudo\ * ]] || BUFFER="sudo $BUFFER"; CURSOR=$#BUFFER }
_ctrl_z() {
    if [[ -z $BUFFER ]]; then
        BUFFER=fg
        zle accept-line
    else
        zle push-input
        zle clear-screen
    fi
}
