#!/usr/bin/env bash

cd "$(dirname "$0")" || exit 1

. ../../scripts/functions.sh

profile_guard

SOURCE="$(pwd -P)"
DESTINATION="$HOME"

info "Setting up Neovim..."

make_dir "$DESTINATION/.config"
symlink "$SOURCE" "$DESTINATION/.config/nvim"

# <leader>rp renders mermaid with mermaid-cli (from modules/packages), which doesn't ship the headless Chrome it needs.
# Each release wants one exact Chrome version, so this also catches an upgrade that needs a new one.
if [ "$PACKAGE_MANAGER" = brew ]; then
    MERMAID_CLI="$(brew --prefix mermaid-cli 2> /dev/null)/libexec/lib/node_modules/@mermaid-js/mermaid-cli"
else
    MERMAID_CLI="$HOME/.local/lib/node_modules/@mermaid-js/mermaid-cli"
fi
PUPPETEER="$MERMAID_CLI/node_modules/.bin/puppeteer"
if [ -x "$PUPPETEER" ]; then
    # If this can't be read, nothing below matches and puppeteer's installer decides (it skips a version it already has)
    CHROME_VERSION="$(sed -n "s/.*'chrome-headless-shell': '\([^']*\)'.*/\1/p" \
        "$MERMAID_CLI/node_modules/puppeteer-core/lib/puppeteer/revisions.js" 2> /dev/null)"
    # Look for the binary, as an interrupted download can leave the folder without it
    if ! compgen -G "$HOME/.cache/puppeteer/chrome-headless-shell/*-$CHROME_VERSION/*/chrome-headless-shell" > /dev/null; then
        apply "install chrome-headless-shell ${CHROME_VERSION:-(unknown version)} for mermaid rendering" \
            "$PUPPETEER" browsers install chrome-headless-shell
    fi
else
    substep_info "mermaid-cli is not installed (see modules/packages), so skipping its headless Chrome."
fi

success "Finished setting up Neovim."
