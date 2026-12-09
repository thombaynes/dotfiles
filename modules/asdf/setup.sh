#!/usr/bin/env bash
#
# Install the runtimes in zsh/runtime-versions/.tool-versions with asdf and its plugins.
# The asdf binary itself comes from the profile's package manager (modules/packages).
# This module only installs plugins and versions.

DIR=$(dirname "$0")
cd "$DIR"

. ../../scripts/functions.sh

profile_guard

TOOLS_FILE="$DOT_REPO/modules/zsh/runtime-versions/.tool-versions"

if ! command -v asdf > /dev/null 2>&1; then
    if dry_run; then
        would "install asdf with $PACKAGE_MANAGER (modules/packages)"
        success "Finished"
        exit 0
    fi
    error "asdf is not installed. Run make packages first."
    exit 1
fi

if [ ! -f "$TOOLS_FILE" ]; then
    error "$TOOLS_FILE not found. Run make zsh first to link the tool versions."
    exit 1
fi

info "Installing asdf runtimes from $TOOLS_FILE"

installed_plugins="$(asdf plugin list 2>/dev/null || true)"

while read -r tool version; do
    [ -n "$tool" ] || continue
    case "$tool" in
        \#*) continue ;;
    esac

    if ! grep -qx "$tool" <<< "$installed_plugins"; then
        if dry_run; then
            would "add asdf plugin $tool"
        else
            substep_info "Adding asdf plugin $tool"
            asdf plugin add "$tool" || { substep_error "Failed to add asdf plugin $tool"; exit 1; }
        fi
    fi

    # asdf 0.20 (the Go rewrite) no longer has `asdf list <tool>`; `asdf list all` is for versions.
    # `asdf where <tool> <version>` succeeds only when that version is installed.
    if asdf where "$tool" "$version" >/dev/null 2>&1; then
        substep_success "$tool $version already installed"
    elif dry_run; then
        would "install $tool $version with asdf"
    else
        substep_info "Installing $tool $version"
        asdf install "$tool" "$version" || { substep_error "Failed to install $tool $version"; exit 1; }
    fi
done < "$TOOLS_FILE"

# `asdf install` shims new binaries; make sure ~/.local/bin is not left with links asdf replaced
clear_broken_symlinks "$HOME/.local/bin"

success "Finished"
