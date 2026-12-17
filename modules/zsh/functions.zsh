# Functions that need the live shell: changing its directory or environment, eval-ing a command's output into it,
# or ZLE widgets that edit the command line. Only interactive zsh has them.
# Anything that could run as its own process belongs in modules/bin/ as a script, so it works in every shell.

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

# ZLE widgets. fish-features.zsh binds them when it enables the fish-style layer.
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
