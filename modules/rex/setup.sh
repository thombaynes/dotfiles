#!/usr/bin/env bash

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
