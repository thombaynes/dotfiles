#!/usr/bin/env bash

cd "$(dirname "$0")" || exit 1

. ../../scripts/functions.sh

profile_guard

[ -d "/Applications/Visual Studio Code.app" ] || { info "VS Code is not installed, skipping."; exit 0; }

SOURCE="$(pwd -P)"
DESTINATION="$HOME/Library/Application Support/Code/User"

info "Setting up Visual Studio Code..."

substep_info "Creating Visual Studio Code folders..."
make_dir "$DESTINATION"

for fn in *.json; do
    symlink "$SOURCE/$fn" "$DESTINATION/$fn"
done

success "Finished setting up Visual Studio Code"
