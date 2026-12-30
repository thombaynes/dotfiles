#!/usr/bin/env bash

cd "$(dirname "$0")" || exit 1

. ../../scripts/functions.sh

profile_guard

SOURCE="$(pwd -P)"
# zsh comes from the profile's package manager (see modules/packages), not the older copy macOS ships
if [ "$PACKAGE_MANAGER" = brew ]; then
    ZSH_PATH="$(brew --prefix 2>/dev/null || echo /opt/homebrew)/bin/zsh"
else
    ZSH_PATH=/opt/local/bin/zsh
fi

info "Setting up zsh..."

for file in .zprofile .zshrc; do
    # An existing file (often just an installer's line, like brew's) is set aside as a .bak, which nothing sources
    if [ -f "$HOME/$file" ] && [ ! -h "$HOME/$file" ] && [ ! -e "$HOME/$file.bak" ]; then
        apply "move existing ~/$file to ~/$file.bak" mv "$HOME/$file" "$HOME/$file.bak"
    fi
    symlink "$SOURCE/$file" "$HOME/$file"
done

# The starship prompt reads its config from ~/.config
make_dir "$HOME/.config"
symlink "$SOURCE/starship.toml" "$HOME/.config/starship.toml"

allow_shell() { echo "$ZSH_PATH" | sudo tee -a /etc/shells > /dev/null; }

set_zsh_shell() {
    if [ ! -x "$ZSH_PATH" ]; then
        # The packages module installs it, so on a dry run before that this is a change to report
        if dry_run; then
            would "install zsh with $PACKAGE_MANAGER (expected at $ZSH_PATH) and make it the login shell"
            return
        fi
        substep_error "$ZSH_PATH is not installed. Run task packages first."
        return 1
    fi
    # chsh only accepts shells listed in /etc/shells
    if ! grep -qx "$ZSH_PATH" /etc/shells; then
        apply "add $ZSH_PATH to /etc/shells" allow_shell || return 1
    fi
    # $SHELL is only updated at the next login, so ask Directory Services for the current login shell
    if [ "$(dscl . -read "/Users/$USER" UserShell | awk '{ print $2 }')" = "$ZSH_PATH" ]; then
        substep_success "zsh is already the login shell."
    else
        apply "change the login shell to $ZSH_PATH (used by new terminals)" sudo chsh -s "$ZSH_PATH" "$USER"
    fi
}

if set_zsh_shell; then
    success "Successfully set up zsh."
else
    error "Failed setting up zsh."
fi
