#!/usr/bin/env bash

DIR=$(dirname "$0")
cd "$DIR"

. ../../scripts/functions.sh

profile_guard

SOURCE="$(pwd -P)"
DESTINATION="$HOME/.config/opencode"

info "Setting up OpenCode..."

make_dir "$DESTINATION"
symlink "$SOURCE/cli.json" "$DESTINATION/cli.json"

success "Finished setting up OpenCode."
