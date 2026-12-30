#!/usr/bin/env bash
#
# Oh My Pi (omp), a terminal coding agent forked from pi. omp is installed by the packages module, from the
# can1357/tap tap in the Brewfile, for the personal profile only. Its user config lives in ~/.omp/agent.

cd "$(dirname "$0")" || exit 1

. ../../scripts/functions.sh

profile_guard

command -v omp >/dev/null 2>&1 || { info "Oh My Pi (omp) is not installed, skipping."; exit 0; }

SOURCE="$(pwd -P)"
DESTINATION="$HOME/.omp/agent"

info "Setting up Oh My Pi..."

make_dir "$DESTINATION"
# No config is symlinked yet. Add symlink "$SOURCE/<file>" "$DESTINATION/<file>" lines here as files are added.

success "Finished setting up Oh My Pi."
