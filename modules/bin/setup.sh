#!/usr/bin/env bash

DIR=$(dirname "$0")
cd "$DIR"

. ../../scripts/functions.sh

profile_guard

SOURCE="$(pwd -P)"
DESTINATION="$HOME/.local/bin"

if dry_run; then
    info "Checking symlinks in $DESTINATION (no changes)"
else
    info "Setting up symlinks to useful bin files for current user"
fi

make_dir "$DESTINATION"

if dry_run; then
    substep_info "Checking module script symlinks..."
else
    substep_info "Creating symlinks..."
fi
find * -not -name "$(basename ${0})" -not -name CONTEXT.md -type f -depth 0 | while read fn; do
    symlink "$SOURCE/$fn" "$DESTINATION/$fn"
done
if ! dry_run; then
    substep_success "Symlinks created"
fi

# macOS ships realpath from 13 on. We install it and just grab what we need on our PATH
if [ ! -x /bin/realpath ]; then
    if dry_run; then
        substep_info "Checking the coreutils realpath symlink..."
    else
        substep_info "Linking realpath from coreutils (missing before macOS 13)"
    fi
    for GNUBIN in /opt/local/libexec/gnubin /opt/homebrew/opt/coreutils/libexec/gnubin /usr/local/opt/coreutils/libexec/gnubin; do
        if [ -x "$GNUBIN/realpath" ]; then
            symlink "$GNUBIN/realpath" "$DESTINATION/realpath"
            if dry_run; then
                substep_success "coreutils realpath source: $GNUBIN"
            else
                substep_success "realpath linked from $GNUBIN"
            fi
            break
        fi
    done
    [ -x "$GNUBIN/realpath" ] || substep_error "No coreutils realpath found: install coreutils (modules/packages), then rerun"
fi

clear_broken_symlinks "$DESTINATION"

# Names a producer for an entry in ~/.local/bin. Returns 1 for an unknown one. Relative symlinks are
# resolved first so an npm global link such as ../lib/node_modules/... can be matched.
command_producer() {
    local name="$1" target dir
    target="$DESTINATION/$name"
    if [ ! -L "$target" ]; then
        printf 'not a symlink'
        return 1
    fi
    target=$(readlink "$target")
    if [[ $target != /* ]]; then
        target="$DESTINATION/$target"
    fi
    dir=$(dirname "$target")
    if [ -d "$dir" ]; then
        target="$(cd "$dir" && pwd -P)/$(basename "$target")"
    fi

    if [ "$target" = "$SOURCE/$name" ]; then
        printf 'modules/bin'
    elif [ "$name" = ergo ] && [ "$target" = "$HOME_REPO/bedrock/cli/ergo" ]; then
        printf 'modules/ergo'
    elif [ "$name" = realpath ] && [ ! -x /bin/realpath ]; then
        case "$target" in
            /opt/local/libexec/gnubin/realpath|/opt/homebrew/opt/coreutils/libexec/gnubin/realpath|/usr/local/opt/coreutils/libexec/gnubin/realpath)
                printf 'coreutils realpath (modules/bin, macOS before 13)'
                ;;
            *)
                printf 'unknown target: %s' "$target"
                return 1
                ;;
        esac
    elif [[ $target == "$HOME/.local/lib/node_modules/@mermaid-js/mermaid-cli/"* ]]; then
        printf 'npm @mermaid-js/mermaid-cli (modules/packages)'
    elif [[ $target == "$HOME/.local/lib/node_modules/"* ]]; then
        printf 'npm global (~/.local, outside the repo)'
    elif [[ $target == "${UV_TOOL_DIR:-$HOME/.local/share/uv/tools}/"* ]]; then
        printf 'uv tool (outside the repo)'
    elif [[ $target == "${UV_PYTHON_INSTALL_DIR:-$HOME/.local/share/uv/python}/"* ]]; then
        printf 'uv Python (outside the repo)'
    else
        printf 'unknown target: %s' "$target"
        return 1
    fi
}

# A dry run is also the inventory shown by task status-bin. Unknown producers are reported as changes,
# so task status flags them for review instead of silently accepting them.
if dry_run; then
    substep_info "Command producers in $DESTINATION:"
    find "$DESTINATION" -mindepth 1 -maxdepth 1 \( -type f -o -type l \) -exec basename {} \; 2>/dev/null | sort | while read -r name; do
        # Broken links are already reported by clear_broken_symlinks above
        [ -e "$DESTINATION/$name" ] || continue
        if producer=$(command_producer "$name"); then
            substep_success "$name: $producer"
        else
            would "review $name in $DESTINATION ($producer)"
        fi
    done
fi

success "Finished"
