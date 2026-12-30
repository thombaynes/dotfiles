#!/usr/bin/env bash

cd "$(dirname "$0")" || exit 1

. ../../scripts/functions.sh

profile_guard

[ -d "/Applications/Hammerspoon.app" ] || { info "Hammerspoon is not installed, skipping."; exit 0; }

SOURCE="$(pwd -P)"
DESTINATION="$HOME/.hammerspoon"

info "Setting up Hammerspoon..."

substep_info "Creating Hammerspoon folder..."
make_dir $DESTINATION

# Spoons are linked as whole folders below, so skip the files inside them here
find * -path Spoons -prune -o \( -name "*.lua" -o -name "*.applescript" -o -name "*.js" \) -print | while read fn; do
    symlink "$SOURCE/$fn" "$DESTINATION/$fn"
done

# Bundle IDs of the apps a profile can name, shared with modules/duti
symlink "$PROFILES_DIR/apps.json" "$DESTINATION/apps.json"

substep_info "Linking Spoons..."
make_dir "$DESTINATION/Spoons"
for spoon in Spoons/*.spoon; do
    symlink "$SOURCE/$spoon" "$DESTINATION/$spoon"
done
clear_broken_symlinks "$DESTINATION"

success "Finished setting up Hammerspoon."
