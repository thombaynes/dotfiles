#!/usr/bin/env bash

cd "$(dirname "$0")" || exit 1

. ../../scripts/functions.sh

profile_guard

SOURCE="$(pwd -P)"
DESTINATION="$HOME/.config/opencode"

info "Setting up OpenCode..."

make_dir "$DESTINATION"
symlink "$SOURCE/cli.json" "$DESTINATION/cli.json"

success "Finished setting up OpenCode."
