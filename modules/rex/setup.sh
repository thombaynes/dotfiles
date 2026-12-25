#!/usr/bin/env bash
#
# Rex configuration. Rex (a terminal multiplexer with persistent sessions) is installed by the packages module,
# from the rex-app cask in the Brewfile, for the personal profile only. init.lua is symlinked into ~/.config/rex.

DIR=$(dirname "$0")
cd "$DIR"

. ../../scripts/functions.sh

profile_guard

[ -d "/Applications/Rex.app" ] || { info "Rex is not installed, skipping."; exit 0; }

SOURCE="$(pwd -P)"
DESTINATION="$HOME/.config/rex"

info "Setting up Rex..."

make_dir "$DESTINATION"
symlink "$SOURCE/init.lua" "$DESTINATION/init.lua"

success "Finished setting up Rex."
