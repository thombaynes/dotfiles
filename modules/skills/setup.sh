#!/usr/bin/env bash
#
# Clone the shared agent skills into ~/skillz. Both OpenCode and Claude Code use them.

DIR=$(dirname "$0")
cd "$DIR"

. ../../scripts/functions.sh

profile_guard

REPO="git@github.com:thombaynes/skillz.git"
DESTINATION="$HOME/skillz"

info "Setting up shared agent skills"

if [ -d "$DESTINATION/.git" ]; then
    :
elif [ -e "$DESTINATION" ]; then
    error "$DESTINATION exists but is not a git checkout. Move it aside and rerun."
    exit 1
elif dry_run; then
    would "clone $REPO to $DESTINATION"
else
    substep_info "Cloning skillz to $DESTINATION"
    if git clone "$REPO" "$DESTINATION"; then
        substep_success "Cloned skillz to $DESTINATION"
    else
        substep_error "Cloning skillz failed."
        exit 1
    fi
fi

success "Finished setting up shared agent skills."