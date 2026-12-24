#!/usr/bin/env bash
#
# Language runtimes: Ruby and Node with rbenv and nodenv, everything else with asdf (see CONTEXT.md).
# Links each manager's global version file from the profile's folder into ~, then installs those versions.
# The rbenv, nodenv and asdf binaries come from the profile's package manager (modules/packages).

DIR=$(dirname "$0")
cd "$DIR"

. ../../scripts/functions.sh

profile_guard

# Each profile pins its own versions, in a folder named after it
SOURCE="$(pwd -P)/$PROFILE"
if [ ! -d "$SOURCE" ]; then
    error "No $SOURCE for profile '$PROFILE'. Copy another profile's folder to start it."
    exit 1
fi

info "Setting up runtimes..."

# Reports a missing manager. Returns 1, so the caller skips that manager's versions.
check_manager() {
    local manager="$1" what="$2"
    command -v "$manager" > /dev/null 2>&1 && return 0
    if dry_run; then
        would "install $manager with $PACKAGE_MANAGER (modules/packages), then $what"
    else
        substep_error "$manager is not installed, so $what is not either. Run task packages first."
    fi
    return 1
}

# Ruby and Node: links <manager>_version to ~/.<manager>/version, then installs that version.
# rbenv global and nodenv global write the version file with a plain redirect, which follows the link,
# so a change made with them shows up in the repo.
setup_env_runtime() {
    local manager="$1" language="$2"
    local version_file="$SOURCE/${manager}_version"
    local version
    version="$(cat "$version_file")"

    make_dir "$HOME/.$manager"
    symlink "$version_file" "$HOME/.$manager/version"

    check_manager "$manager" "$language $version" || return 1

    if "$manager" versions --bare 2>/dev/null | grep -qxF "$version"; then
        substep_success "$language $version is already installed."
    elif dry_run; then
        would "install $language $version with $manager"
    else
        substep_info "Installing $language $version with $manager..."
        if "$manager" install "$version"; then
            substep_success "Installed $language $version."
        else
            substep_error "Failed to install $language $version."
            return 1
        fi
    fi
}

# Everything else: links .tool-versions to ~/.tool-versions (asdf's global versions), then adds
# the plugin and installs the version for each line, and removes plugins no line names.
setup_asdf() {
    local tools_file="$SOURCE/.tool-versions"
    symlink "$tools_file" "$HOME/.tool-versions"

    check_manager asdf "the versions in .tool-versions" || return 1

    local installed_plugins tool version result=0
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
                substep_info "Adding asdf plugin $tool..."
                if ! asdf plugin add "$tool"; then
                    substep_error "Failed to add asdf plugin $tool."
                    result=1
                    continue
                fi
            fi
        fi

        # asdf 0.20 (the Go rewrite) no longer has `asdf list <tool>`; `asdf list all` is for versions.
        # `asdf where <tool> <version>` succeeds only when that version is installed.
        if asdf where "$tool" "$version" > /dev/null 2>&1; then
            substep_success "$tool $version is already installed."
        elif dry_run; then
            would "install $tool $version with asdf"
        else
            substep_info "Installing $tool $version with asdf..."
            if asdf install "$tool" "$version"; then
                substep_success "Installed $tool $version."
            else
                substep_error "Failed to install $tool $version."
                result=1
            fi
        fi
    done < "$tools_file"

    # A plugin the profile no longer pins only leaves shims behind that fail with "No version is set",
    # so remove it. `asdf plugin remove` also deletes every version installed with it.
    local pinned_tools plugin
    pinned_tools="$(awk '$1 !~ /^#/ && NF { print $1 }' "$tools_file")"
    while read -r plugin; do
        [ -n "$plugin" ] || continue
        grep -qxF "$plugin" <<< "$pinned_tools" && continue
        if dry_run; then
            would "remove asdf plugin $plugin and its installed versions (not in .tool-versions)"
        else
            substep_info "Removing asdf plugin $plugin (not in .tool-versions)..."
            if asdf plugin remove "$plugin"; then
                substep_success "Removed asdf plugin $plugin."
            else
                substep_error "Failed to remove asdf plugin $plugin."
                result=1
            fi
        fi
    done <<< "$installed_plugins"

    # `asdf install` shims new binaries; make sure ~/.local/bin is not left with links asdf replaced
    clear_broken_symlinks "$HOME/.local/bin"
    return "$result"
}

failed=0
setup_env_runtime rbenv Ruby || failed=1
setup_env_runtime nodenv Node || failed=1
setup_asdf || failed=1

if [ "$failed" = 0 ] || dry_run; then
    success "Finished setting up runtimes."
else
    error "Some runtimes are not set up. See the output above."
fi
