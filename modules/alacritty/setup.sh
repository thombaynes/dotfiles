#!/usr/bin/env bash

cd "$(dirname "$0")" || exit 1

. ../../scripts/functions.sh

profile_guard

# Homebrew puts it in /Applications, MacPorts in /Applications/MacPorts
[ -d "/Applications/Alacritty.app" ] || [ -d "/Applications/MacPorts/Alacritty.app" ] || { info "Alacritty is not installed, skipping."; exit 0; }

SOURCE="$(pwd -P)"
DESTINATION="$HOME/.config/alacritty"

info "Setting up Alacritty..."

# Alacritty on macOS only falls back to a fixed list of Apple's fonts, never to ones in ~/Library/Fonts, so Nerd Font
# icons have to be in the main font: JetBrainsMono Nerd Font.
# On macOS 12 and older, none of Apple's fonts have some symbols Claude Code uses, such as its auto mode arrows
# (⏵, U+23F5). There, build a version of the font with them added from Noto Sans Symbols 2. See build-font.py.
FONT_DIR="$HOME/Library/Fonts"
FONT_VERSION="3.5.1"
SYMBOLS_VERSION="2.008"
FONTTOOLS_VERSION="4.60.1"   # The last to support the Python 3.9 that comes with Apple's command line tools
FONT_STYLES=(Regular Bold Italic BoldItalic)

if [ "$(sw_vers -productVersion | cut -d. -f1)" -le 12 ]; then
    ADD_SYMBOLS=1
    FONT_NAME="JetBrainsMono NFM Symbols"
    FONT_FILE="JetBrainsMonoNFMSymbols"
    FONT_CONFIG="font-macos12.toml"
else
    ADD_SYMBOLS=""
    FONT_NAME="JetBrainsMono Nerd Font Mono"
    FONT_FILE="JetBrainsMonoNerdFontMono"
    FONT_CONFIG="font.toml"
fi

# Puts the four faces in $1/ready
download_font() {
    mkdir -p "$1/ready" \
        && curl -fsSL --retry 3 -o "$1/base.zip" "https://github.com/ryanoasis/nerd-fonts/releases/download/v$FONT_VERSION/JetBrainsMono.zip" \
        && unzip -q "$1/base.zip" 'JetBrainsMonoNerdFontMono-*.ttf' -d "$1/base" \
        || return 1
    if [ -n "$ADD_SYMBOLS" ]; then
        add_symbols "$1"
        return
    fi
    local style
    for style in "${FONT_STYLES[@]}"; do
        cp "$1/base/$FONT_FILE-$style.ttf" "$1/ready/" || return 1
    done
}

# fontTools goes in a throwaway Python environment, so nothing but the built font is left behind
add_symbols() {
    local style
    curl -fsSL --retry 3 -o "$1/symbols.zip" "https://github.com/notofonts/symbols/releases/download/NotoSansSymbols2-v$SYMBOLS_VERSION/NotoSansSymbols2-v$SYMBOLS_VERSION.zip" \
        && unzip -q -j "$1/symbols.zip" "NotoSansSymbols2/hinted/ttf/NotoSansSymbols2-Regular.ttf" -d "$1/symbols" \
        && python3 -m venv "$1/venv" \
        && "$1/venv/bin/pip" install --quiet --disable-pip-version-check "fonttools==$FONTTOOLS_VERSION" \
        || return 1
    for style in "${FONT_STYLES[@]}"; do
        "$1/venv/bin/python" build-font.py "$1/base/JetBrainsMonoNerdFontMono-$style.ttf" \
            "$1/symbols/NotoSansSymbols2-Regular.ttf" "$1/ready/$FONT_FILE-$style.ttf" || return 1
    done
}

# Install when a face is missing, or when build-font.py has changed since it was built
FONT_STALE=""
for style in "${FONT_STYLES[@]}"; do
    face="$FONT_DIR/$FONT_FILE-$style.ttf"
    [ -f "$face" ] || FONT_STALE=1
    [ -n "$ADD_SYMBOLS" ] && [ build-font.py -nt "$face" ] && FONT_STALE=1
done
if [ -n "$FONT_STALE" ]; then
    if dry_run; then
        would "install $FONT_NAME in ~/Library/Fonts"
    else
        make_dir "$FONT_DIR"
        TMP_DIR="$(mktemp -d)"
        # Only copied once all four faces are ready
        if download_font "$TMP_DIR" && cp "$TMP_DIR/ready/"*.ttf "$FONT_DIR/"; then
            substep_success "Installed $FONT_NAME in ~/Library/Fonts. Restart Alacritty to use it."
        else
            substep_error "Installing $FONT_NAME failed."
            rm -rf "$TMP_DIR"
            exit 1
        fi
        rm -rf "$TMP_DIR"
    fi
fi

make_dir "$DESTINATION"
# alacritty.toml imports font.toml, so link that first
symlink "$SOURCE/$FONT_CONFIG" "$DESTINATION/font.toml"
symlink "$SOURCE/alacritty.toml" "$DESTINATION/alacritty.toml"

success "Finished setting up Alacritty."
