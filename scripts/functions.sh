#!/usr/bin/env bash

PROFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../profiles" && pwd -P)"
# Outside the repo, so each laptop keeps its own choice and a pull never changes it
PROFILE_LINK="$HOME/.config/dotfiles/profile.sh"

# Loads this machine's profile (see profiles/) into the calling script's variables.
# Asks which profile on first run. Pass a profile name to switch to it.
load_profile() {
    if [ -n "$1" ] || [ ! -e "$PROFILE_LINK" ]; then
        local name="$1" names
        names="$(for f in "$PROFILES_DIR"/*.sh; do basename "$f" .sh; done | paste -sd/ -)"
        if [ -z "$name" ]; then
            printf "Profile for this machine (%s): " "$names"
            read name
        fi
        if [ ! -f "$PROFILES_DIR/$name.sh" ]; then
            error "Unknown profile '$name'. Expected $names."
            exit 1
        fi
        mkdir -p "$(dirname "$PROFILE_LINK")"
        symlink "$PROFILES_DIR/$name.sh" "$PROFILE_LINK"
    fi
    . "$PROFILE_LINK"
}

# True unless the loaded profile lists the module in SKIP_MODULES
in_profile() {
    [[ " $SKIP_MODULES " != *" $1 "* ]]
}

# Ends the calling setup.sh when this machine's profile skips its module. Call it right after sourcing this file.
profile_guard() {
    local module
    module="$(basename "$(pwd -P)")"
    load_profile
    if ! in_profile "$module"; then
        info "Skipping $module - not part of the $PROFILE profile."
        exit 0
    fi
}

# Dry run (DOTFILES_DRY_RUN=1, set by scripts/status.sh for task status): each setup.sh reports what it would change
# and changes nothing. Everything a setup.sh changes must go through these helpers or be skipped in a dry run.
dry_run() {
    [ -n "$DOTFILES_DRY_RUN" ]
}

# Reports a change found in a dry run. scripts/status.sh counts these lines
would() {
    coloredEcho "Would $1" 3 "===="
}

# Makes one change, or only reports it in a dry run: apply "install Ruby 3.4.1" rbenv install 3.4.1
apply() {
    local what="$1"
    shift
    if dry_run; then
        would "$what"
        return 0
    fi
    substep_info "Starting: $what"
    if ! "$@"; then
        substep_error "Failed: $what"
        return 1
    fi
    substep_success "Done: $what"
    return 0
}

# mkdir -p, except in a dry run, where the symlinks into the folder report the change
make_dir() {
    dry_run || mkdir -p "$@"
}

# chmod, when the permissions differ: ensure_mode 700 "$HOME/.ssh"
ensure_mode() {
    # macOS's own stat, as coreutils' takes different options
    [ "$(/usr/bin/stat -Lf %Lp "$2" 2>/dev/null)" = "$1" ] || apply "chmod $1 $2" chmod "$1" "$2"
}

# Prints a secret from 1Password, for a setup.sh that needs one: TOKEN="$(read_secret "op://Vault/Item/field")" || exit 1
# 1Password may ask for approval, so never call it in a dry run. Don't print the value or write it into this repo.
read_secret() {
    if ! command -v op > /dev/null 2>&1; then
        error "op (the 1Password CLI) is not installed, so $1 can't be read." >&2
        return 1
    fi
    if ! op read "$1"; then
        error "Couldn't read $1 from 1Password (reason above). For 'No accounts configured', see 1Password in MANUAL_STEPS.md." >&2
        return 1
    fi
}

symlink() {
    # Already linked to the source: nothing to do
    if [ -h "$2" ] && [ "$(readlink "$2")" = "$1" ]; then
        return
    fi
    if dry_run; then
        would "symlink $2 to $1"
        return
    fi
    local overwritten="" backup="$2.bak"
    if [ -h "$2" ]; then
        # An old link: nothing to lose, just replace it
        overwritten="(Replaced old link)"
        if ! rm "$2"; then
            substep_error "Failed to remove existing link at $2."
            return 1
        fi
    elif [ -e "$2" ]; then
        # A real file or directory: move it aside rather than deleting it
        [ -e "$backup" ] && backup="$2.bak.$(date +%Y%m%d%H%M%S)"
        overwritten="(Existing moved to $backup)"
        if ! mv "$2" "$backup"; then
            substep_error "Failed to move existing file(s) at $2 to $backup."
            # Linking anyway would put the link inside an existing folder
            return 1
        fi
    fi
    if ln -s "$1" "$2"; then
        substep_success "Symlinked $2 to $1. $overwritten"
    else
        substep_error "Symlinking $2 to $1 failed."
        return 1
    fi
}

# Writes generated content to a file, when it differs: write_file "$HOME/.example" "$CONTENT"
write_file() {
    if [ ! -h "$1" ] && [ "$(cat "$1" 2>/dev/null)" = "$2" ]; then
        return
    fi
    if dry_run; then
        would "write $1"
        return
    fi
    # Replace a link rather than write through it into the repo
    [ -h "$1" ] && rm "$1"
    if printf '%s\n' "$2" > "$1"; then
        substep_success "Wrote $1."
    else
        substep_error "Failed to write $1."
        return 1
    fi
}

clear_broken_symlinks() {
    dry_run || substep_info "Clearing broken symlinks"
    find -L "$1" -type l 2>/dev/null | while read fn; do
        if dry_run; then
            would "remove broken symlink at $fn"
        elif rm "$fn"; then
            substep_success "Removed broken symlink at $fn."
        else
            substep_error "Failed to remove broken symlink at $fn."
        fi
    done
}

# Took these printing functions from https://github.com/Sajjadhosn/dotfiles
# coloredEcho message color arrow, where color is an ANSI number: 1 red, 2 green, 3 yellow, 4 blue
coloredEcho() {
    tput bold
    tput setaf "$2"
    echo "$3 $1"
    tput sgr0
}

info() {
    coloredEcho "$1" 4 "========>"
}

success() {
    # Every setup.sh ends with a "Finished" message, which isn't true in a dry run
    dry_run && return
    coloredEcho "$1" 2 "========>"
}

error() {
    coloredEcho "$1" 1 "========>"
}

substep_info() {
    coloredEcho "$1" 4 "===="
}

substep_success() {
    coloredEcho "$1" 2 "===="
}

substep_error() {
    coloredEcho "$1" 1 "===="
}
