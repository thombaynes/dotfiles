#!/usr/bin/env bash
#
# Build the Ergo Go CLI from the home repo and link it into ~/.local/bin.
# Source: $HOME_REPO/bedrock/cli (profile HOME_REPO). The Go runtime comes from asdf, set up by the runtimes module.

cd "$(dirname "$0")" || exit 1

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

build_ergo() { (cd "$CLI_DIR" && go build -o "$BINARY" .); }

# Build when it is missing, older than any source file, or doesn't run
if [ ! -x "$BINARY" ] ||
    [ -n "$(find "$CLI_DIR" -name '*.go' -newer "$BINARY" -print -quit 2>/dev/null)" ] ||
    ! "$BINARY" --version > /dev/null 2>&1; then
    apply "build $BINARY from $CLI_DIR" build_ergo || exit 1
fi

symlink "$BINARY" "$DESTINATION/ergo"
clear_broken_symlinks "$DESTINATION"

success "Finished"
