#!/usr/bin/env bash

cd "$(dirname "$0")" || exit 1

. ../../scripts/functions.sh

profile_guard

SOURCE="$(pwd -P)"
DESTINATION="$HOME"

info "Setting up Tmux..."

for fn in .tmux*; do
    symlink "$SOURCE/$fn" "$DESTINATION/$fn"
done

# tpm and the plugins .tmux.conf lists. tpm is cloned rather than installed through brew or MacPorts, so both machines
# use the same path. Its own installer only clones too, but needs a tmux server, and starting one can restore sessions.
PLUGINS="$HOME/.tmux/plugins"
for plugin in tmux-plugins/tpm $(sed -n "s/^set -g @plugin '\([^']*\)'.*/\1/p" .tmux.conf); do
    [ -d "$PLUGINS/${plugin##*/}" ] && continue
    apply "install tmux plugin $plugin" git clone --quiet --single-branch --recursive "https://github.com/$plugin" "$PLUGINS/${plugin##*/}"
done

# macOS's own terminfo has no tmux-256color, so anything using the system ncurses redraws wrongly inside tmux.
# Compile the entry from brew's or MacPorts' ncurses into ~/.terminfo with the system tic: a newer tic writes a format the system ncurses can't read.
if /usr/bin/infocmp tmux-256color >/dev/null 2>&1; then
    :
elif dry_run; then
    would "compile tmux-256color terminfo into ~/.terminfo"
else
    INFOCMP="$(command -v brew >/dev/null && echo "$(brew --prefix ncurses 2>/dev/null)/bin/infocmp")"
    [ -x "$INFOCMP" ] || INFOCMP="$(command -v infocmp)"
    make_dir "$HOME/.terminfo"
    TERMINFO_SOURCE="$(mktemp)"
    if "$INFOCMP" -x tmux-256color > "$TERMINFO_SOURCE" 2>/dev/null && /usr/bin/tic -x -o "$HOME/.terminfo" "$TERMINFO_SOURCE" 2>/dev/null; then
        substep_success "Compiled tmux-256color terminfo into ~/.terminfo"
    else
        substep_error "Could not compile tmux-256color terminfo. Install ncurses (see modules/packages/)."
    fi
    rm -f "$TERMINFO_SOURCE"
fi

success "Finished setting up Tmux."
