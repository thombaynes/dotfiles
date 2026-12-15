#!/usr/bin/env bash

DIR=$(dirname "$0")
cd "$DIR"

. ../../scripts/functions.sh

COMMENT=\#*

# PACKAGE_MANAGER picks brew or MacPorts, and the Brewfile reads TERMINAL and LOCAL_CLUSTER from it
profile_guard

# MacPorts installs to /opt/local, which is often not on PATH in a non-login shell
PATH="$PATH:/opt/local/bin"

dry_run || sudo -v

if [ "$PACKAGE_MANAGER" = brew ]; then
    if ! command -v brew > /dev/null 2>&1; then
        error "Profile '$PROFILE' uses Homebrew, but it is not installed. See https://brew.sh"
        exit 1
    fi
    if dry_run; then
        # brew upgrade covers everything installed, not only the Brewfile (dependencies and
        # hand-installed packages too), so upgrades come from brew outdated, with versions.
        # Pinned packages are left out, as brew upgrade skips them.
        outdated="$(brew outdated --verbose 2> /dev/null | grep -v '\[pinned')"
        outdated_names="$(awk '{ name = $1; sub(/.*\//, "", name); print name }' <<< "$outdated")"
        # brew bundle check reports missing and outdated Brewfile entries, one "→ ..." line each.
        # The outdated ones are reported below, so only the missing ones are kept here.
        HOMEBREW_TERMINAL="$TERMINAL" HOMEBREW_LOCAL_CLUSTER="$LOCAL_CLUSTER" brew bundle check --verbose 2>&1 | while read -r line; do
            case "$line" in
                "→ "*" needs to be installed or updated.")
                    line="${line#→ }"
                    line="${line% needs to be installed or updated.}"
                    name="${line##* }"
                    grep -qxF "${name##*/}" <<< "$outdated_names" && continue
                    would "install $line" ;;
                "→ "*)
                    would "fix: ${line#→ }" ;;
            esac
        done
        # Formulae print "name (installed) < latest" and casks "name (installed) != latest"
        outdated_pattern='^([^ ]+) \((.*)\) (<|!=) ([^ ]+)'
        while read -r line; do
            [[ $line =~ $outdated_pattern ]] || continue
            would "upgrade ${BASH_REMATCH[1]} (${BASH_REMATCH[2]} → ${BASH_REMATCH[4]})"
        done <<< "$outdated"
    else
        info "Installing Brewfile packages..."
        HOMEBREW_TERMINAL="$TERMINAL" HOMEBREW_LOCAL_CLUSTER="$LOCAL_CLUSTER" brew bundle
        success "Finished installing Brewfile packages."
        # brew bundle only upgrades Brewfile entries, so this catches their dependencies
        # and anything installed by hand
        info "Upgrading everything else Homebrew has installed..."
        if brew upgrade; then
            success "Finished upgrading Homebrew packages."
        else
            error "brew upgrade failed. See the output above."
        fi
    fi
elif [ "$PACKAGE_MANAGER" = macports ]; then
    if ! command -v port > /dev/null 2>&1; then
        error "Profile '$PROFILE' uses MacPorts, but it is not installed. See https://www.macports.org/install.php"
        exit 1
    fi
    # Casks alongside MacPorts are fine, but brew formulae would clash with ports
    if command -v brew > /dev/null 2>&1 && [ -n "$(brew list --formula 2> /dev/null)" ]; then
        error "Homebrew has formulae installed, which clash with MacPorts. Uninstall them (casks are OK) and try again."
        exit 1
    fi
    dry_run || info "Installing and updating Portlist packages..."
    # One snapshot of the port state instead of a `port` call per Portlist entry:
    # installed says what is missing, outdated says what has an update.
    installed_ports="$(port -q installed < /dev/null 2>/dev/null | awk '{print $1}')"
    outdated_ports="$(port -q outdated < /dev/null 2>/dev/null | awk '{print $1, $2, $4}')"
    updates=""
    while read package; do
        if [[ $package == $COMMENT ]] || [ -z "$package" ]; then
            continue
        fi
        if ! grep -qxF "$package" <<< "$installed_ports"; then
            if dry_run; then
                would "install $package"
            else
                substep_info "Installing $package..."
                if ! sudo port -N install "$package"; then
                    substep_error "Failed to install $package."
                fi
            fi
            continue
        fi
        # port install doesn't upgrade, so an installed port is only a change when outdated
        outdated_line="$(awk -v p="$package" '$1 == p {print $2, $3}' <<< "$outdated_ports")"
        if [ -n "$outdated_line" ]; then
            updates="$updates$package $outdated_line
"
        fi
    done < Portlist
    # Installed on this machine but not listed in Portlist. Only report it: removing a
    # port can take things with it, so that stays a deliberate `sudo port uninstall`.
    if dry_run; then
        portlist_ports="$(grep -vE '^\s*(#|$)' Portlist)"
        while read -r package; do
            [ -n "$package" ] || continue
            if ! grep -qxF "$package" <<< "$portlist_ports"; then
                would "review $package (installed but not in Portlist)"
            fi
        done <<< "$(port -q installed requested < /dev/null 2>/dev/null | awk '{print $1}' | sort -u)"
    fi
    # Updates come after installs, so a first run gets everything in one go
    while read -r package from to; do
        [ -n "$package" ] || continue
        if dry_run; then
            would "upgrade $package ($from → $to)"
            continue
        fi
        substep_info "Upgrading $package..."
        if ! sudo port -N upgrade "$package"; then
            substep_error "Failed to upgrade $package."
        fi
    done <<< "$updates"

    # mermaid-cli has no MacPorts port. Install it into ~/.local rather than using sudo,
    # which would leave root-owned files in the home folder.
    if [ -x "$HOME/.local/bin/mmdc" ]; then
        substep_success "@mermaid-js/mermaid-cli is already installed."
    elif dry_run; then
        would "install @mermaid-js/mermaid-cli for mermaid rendering in nvim"
    else
        substep_info "Installing @mermaid-js/mermaid-cli..."
        if npm install --global --prefix "$HOME/.local" @mermaid-js/mermaid-cli; then
            substep_success "Installed @mermaid-js/mermaid-cli."
        else
            substep_error "Failed to install @mermaid-js/mermaid-cli."
        fi
    fi

    success "Finished installing and updating Portlist packages."
else
    error "Unknown PACKAGE_MANAGER '$PACKAGE_MANAGER' in profile '$PROFILE'. Expected brew or macports."
    exit 1
fi
