#!/usr/bin/env bash

DIR=$(dirname "$0")
cd "$DIR"

. ../../scripts/functions.sh

profile_guard

info "Setting up symlinks to useful bin files for current user"

substep_info "Declaring variables"
SOURCE="$(pwd -P)"
DESTINATION="$HOME/.local/bin"
substep_success "Variables declared"

substep_info "Creating destination folder for current user at $DESTINATION"
make_dir "$DESTINATION"
substep_success "Destination folder created"

substep_info "Creating symlinks..."
find * -not -name "$(basename ${0})" -not -name CONTEXT.md -type f -depth 0 | while read fn; do
    symlink "$SOURCE/$fn" "$DESTINATION/$fn"
done
substep_success "Symlinks created"

# macOS ships realpath from 13 on. We install it and just grab what we need on our PATH
if [ ! -x /bin/realpath ]; then
    substep_info "Linking realpath from coreutils (missing before macOS 13)"
    for GNUBIN in /opt/local/libexec/gnubin /opt/homebrew/opt/coreutils/libexec/gnubin /usr/local/opt/coreutils/libexec/gnubin; do
        if [ -x "$GNUBIN/realpath" ]; then
            symlink "$GNUBIN/realpath" "$DESTINATION/realpath"
            substep_success "realpath linked from $GNUBIN"
            break
        fi
    done
    [ -x "$GNUBIN/realpath" ] || substep_error "No coreutils realpath found: install coreutils (modules/packages), then rerun"
fi

clear_broken_symlinks "$DESTINATION"

success "Finished"
