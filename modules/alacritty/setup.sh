#!/usr/bin/env bash

DIR=$(dirname "$0")
cd "$DIR"

. ../../scripts/functions.sh

profile_guard

# Homebrew puts it in /Applications, MacPorts in /Applications/MacPorts
[ -d "/Applications/Alacritty.app" ] || [ -d "/Applications/MacPorts/Alacritty.app" ] || { info "Alacritty is not installed, skipping."; exit 0; }

SOURCE="$(pwd -P)"
DESTINATION="$HOME/.config/alacritty"

info "Setting up Alacritty..."

# Keep the font with the Alacritty module: Homebrew's font casks and MacPorts only have the
# Symbols-only fonts, which Alacritty on macOS does not reliably use as a fallback. Install a full
# Nerd Font (text plus icons) from the official release, matching ttf-nerd-fonts-symbols's version.
FONT_DIR="$HOME/Library/Fonts"
FONT_VERSION="3.5.1"
FONT_FACES=(JetBrainsMonoNerdFontMono-Regular.ttf JetBrainsMonoNerdFontMono-Bold.ttf JetBrainsMonoNerdFontMono-Italic.ttf JetBrainsMonoNerdFontMono-BoldItalic.ttf)
FONT_MISSING=""
for face in "${FONT_FACES[@]}"; do
    [ -f "$FONT_DIR/$face" ] || FONT_MISSING=1
done
if [ -n "$FONT_MISSING" ]; then
    if dry_run; then
        would "install JetBrainsMono Nerd Font Mono $FONT_VERSION in ~/Library/Fonts"
    else
        make_dir "$FONT_DIR"
        TMP_DIR="$(mktemp -d)"
        if ! curl -fsSL --retry 3 -o "$TMP_DIR/JetBrainsMono.zip" "https://github.com/ryanoasis/nerd-fonts/releases/download/v$FONT_VERSION/JetBrainsMono.zip"; then
            substep_error "Downloading JetBrainsMono Nerd Font failed."
            rm -rf "$TMP_DIR"
            exit 1
        fi
        # Only the Mono variants are needed. The archive also has proportional and NL variants.
        if ! unzip -q "$TMP_DIR/JetBrainsMono.zip" 'JetBrainsMonoNerdFontMono-*.ttf' -d "$TMP_DIR/fonts"; then
            substep_error "Extracting JetBrainsMono Nerd Font failed."
            rm -rf "$TMP_DIR"
            exit 1
        fi
        for face in "${FONT_FACES[@]}"; do
            if cp "$TMP_DIR/fonts/$face" "$FONT_DIR/$face"; then
                substep_success "Installed $face."
            else
                substep_error "Installing $face failed."
            fi
        done
        rm -rf "$TMP_DIR"
    fi
fi

# A fallback for Unicode symbols that neither the Nerd Font nor macOS 12's own fonts have, such as
# Claude Code's auto mode arrows (⏵, U+23F5) and context icon (⛁, U+26C1). No MacPorts port, so it
# comes from the official Noto release. macOS picks it up as a fallback, no config needed.
SYMBOLS_VERSION="2.008"
SYMBOLS_FACE="NotoSansSymbols2-Regular.ttf"
if [ ! -f "$FONT_DIR/$SYMBOLS_FACE" ]; then
    if dry_run; then
        would "install Noto Sans Symbols 2 $SYMBOLS_VERSION in ~/Library/Fonts"
    else
        make_dir "$FONT_DIR"
        TMP_DIR="$(mktemp -d)"
        if curl -fsSL --retry 3 -o "$TMP_DIR/symbols.zip" "https://github.com/notofonts/symbols/releases/download/NotoSansSymbols2-v$SYMBOLS_VERSION/NotoSansSymbols2-v$SYMBOLS_VERSION.zip" \
            && unzip -q -j "$TMP_DIR/symbols.zip" "NotoSansSymbols2/hinted/ttf/$SYMBOLS_FACE" -d "$TMP_DIR" \
            && cp "$TMP_DIR/$SYMBOLS_FACE" "$FONT_DIR/$SYMBOLS_FACE"; then
            substep_success "Installed $SYMBOLS_FACE."
        else
            substep_error "Installing Noto Sans Symbols 2 failed."
        fi
        rm -rf "$TMP_DIR"
    fi
fi

make_dir "$DESTINATION"
symlink "$SOURCE/alacritty.toml" "$DESTINATION/alacritty.toml"

success "Finished setting up Alacritty."
