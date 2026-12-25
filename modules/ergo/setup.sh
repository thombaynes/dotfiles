#!/usr/bin/env bash
#
# Build the Ergo Go CLI from the home repo and link it into ~/.local/bin.
# Source: $HOME_REPO/bedrock/cli (profile HOME_REPO). The Go runtime comes from asdf, set up by the runtimes module.

DIR=$(dirname "$0")
cd "$DIR"

. ../../scripts/functions.sh

profile_guard

CLI_DIR="$HOME_REPO/bedrock/cli"
BINARY="$CLI_DIR/ergo"
DESTINATION="$HOME/.local/bin"

info "Setting up the ergo CLI"

if [ ! -d "$CLI_DIR" ]; then
    error "$CLI_DIR not found. Check HOME_REPO in the profile."
    exit 1
fi

make_dir "$DESTINATION"

if ! command -v go > /dev/null 2>&1; then
    if dry_run; then
        would "install Go with asdf (modules/runtimes)"
    else
        error "go is not on the PATH. Run task runtimes first."
        exit 1
    fi
fi

NEWEST_SOURCE=$(find "$CLI_DIR" -name '*.go' -newer "$BINARY" -print -quit 2>/dev/null)

needs_build=false
if [ ! -x "$BINARY" ]; then
    needs_build=true
elif [ -n "$NEWEST_SOURCE" ]; then
    needs_build=true
elif ! "$BINARY" --version > /dev/null 2>&1; then
    needs_build=true
fi

if [ "$needs_build" = true ]; then
    if dry_run; then
        would "build $BINARY from $CLI_DIR"
    else
        substep_info "Building $BINARY"
        if (cd "$CLI_DIR" && go build -o "$BINARY" .); then
            substep_success "Built $BINARY"
        else
            substep_error "go build failed"
            exit 1
        fi
    fi
fi

symlink "$BINARY" "$DESTINATION/ergo"
clear_broken_symlinks "$DESTINATION"

success "Finished"
