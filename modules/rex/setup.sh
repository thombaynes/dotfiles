#!/usr/bin/env bash
#
# Rex configuration. Rex (a terminal multiplexer with persistent sessions) is installed by the packages module,
# from the rex-app cask in the Brewfile, for the personal profile only. No config to link yet.

DIR=$(dirname "$0")
cd "$DIR"

. ../../scripts/functions.sh

profile_guard

[ -d "/Applications/Rex.app" ] || { info "Rex is not installed, skipping."; exit 0; }

info "Setting up Rex"

success "Finished"
