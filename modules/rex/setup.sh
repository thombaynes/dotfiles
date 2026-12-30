#!/usr/bin/env bash
#
# Rex configuration. Rex (a terminal multiplexer with persistent sessions) is installed by the packages module,
# from the rex-app cask in the Brewfile, for the personal profile only. init.lua is symlinked into ~/.config/rex.

cd "$(dirname "$0")" || exit 1

. ../../scripts/functions.sh

profile_guard

[ -d "/Applications/Rex.app" ] || { info "Rex is not installed, skipping."; exit 0; }

# Rex needs Tailscale, the tailscale-app cask in the Brewfile
if [ ! -d "/Applications/Tailscale.app" ]; then
    if dry_run; then
        would "install Tailscale, which Rex needs (task packages)"
    else
        error "Tailscale is not installed, and Rex needs it. Run task packages first."
        exit 1
    fi
fi

SOURCE="$(pwd -P)"
DESTINATION="$HOME/.config/rex"

info "Setting up Rex..."

make_dir "$DESTINATION"
symlink "$SOURCE/init.lua" "$DESTINATION/init.lua"

success "Finished setting up Rex."
