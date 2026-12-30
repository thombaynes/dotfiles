#!/usr/bin/env bash
#
# First step on a new Mac: sets the profile, installs the package manager and go-task, then runs every module.
#
# Bash 3.2 only: a new Mac has nothing newer until the packages module installs bash 5. So no associative arrays,
# mapfile, ${var,,} or ${ cmd; } here, or in what runs before then: scripts/functions.sh, scripts/status.sh and
# modules/packages/setup.sh. The other modules can use bash 5.

cd "$(dirname "$0")" || exit 1

. scripts/functions.sh

# Ask for this machine's profile (personal/legacy-personal/auros, see profiles/) up front, before the long installs. Every setup.sh reads it
load_profile "$1"

info "Prompting for sudo password..."
if sudo -v; then
    # Keep-alive: update existing `sudo` time stamp until `setup.sh` has finished
    while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &
    success "Sudo credentials updated."
else
    error "Failed to obtain sudo credentials."
fi

info "Installing XCode command line tools..."
if xcode-select --print-path &>/dev/null; then
    success "XCode command line tools already installed."
elif xcode-select --install &>/dev/null; then
    # The installer is a GUI that runs after this command returns, and later steps need git and a compiler
    success "Started installing XCode command line tools. Run bootstrap.sh again once the installer has finished."
    exit 0
else
    error "Failed to install XCode command line tools."
fi

# Homebrew's official installer, for profiles that use it. MacPorts has a different installer per macOS version, so that stays a manual step
if [ "$PACKAGE_MANAGER" = brew ]; then
    # A fresh install isn't on the PATH until a new login shell reads .zprofile. Apple silicon uses /opt/homebrew, Intel /usr/local
    load_brew() {
        local brew_bin
        for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew; do
            [ -x "$brew_bin" ] && eval "$("$brew_bin" shellenv)" && return
        done
        return 1
    }
    if command -v brew > /dev/null 2>&1 || load_brew; then
        success "Homebrew already installed."
    else
        info "Installing Homebrew..."
        # NONINTERACTIVE skips its "press RETURN" prompt and uses the sudo credentials from above
        NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        load_brew || { error "Failed to install Homebrew. See https://brew.sh"; exit 1; }
        success "Installed Homebrew."
    fi
fi

# First on the PATH, so the modules after packages run on its bash 5 rather than macOS's 3.2
[ "$PACKAGE_MANAGER" = macports ] && PATH="/opt/local/bin:/opt/local/sbin:$PATH"

# The modules run through Task (go-task). The packages module keeps it installed, but the first run needs it before task all.
if ! command -v task > /dev/null 2>&1; then
    info "Installing go-task..."
    case "$PACKAGE_MANAGER" in
        brew)
            brew install go-task || { error "Failed to install go-task with Homebrew."; exit 1; }
            ;;
        macports)
            sudo port -N install go-task || { error "Failed to install go-task with MacPorts."; exit 1; }
            ;;
        *)
            error "Unknown PACKAGE_MANAGER '$PACKAGE_MANAGER' in profile '$PROFILE'. Expected brew or macports."
            exit 1
            ;;
    esac
fi

# Every module's setup.sh, in the install order kept in Taskfile.yml
task all

success "Finished installing Dotfiles"
