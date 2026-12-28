#!/usr/bin/env bash

DIR=$(dirname "$0")
cd "$DIR"

. ../../scripts/functions.sh

profile_guard

SOURCE="$(pwd -P)"
DESTINATION="$HOME/.local/bin"

info "Linking scripts into $DESTINATION..."

make_dir "$DESTINATION"
find * -not -name "$(basename ${0})" -not -name CONTEXT.md -type f -depth 0 | while read fn; do
    symlink "$SOURCE/$fn" "$DESTINATION/$fn"
done

# macOS ships realpath from 13 on. Before that, link only that one tool from coreutils
REALPATH=""
if [ ! -x /bin/realpath ]; then
    for gnubin in /opt/local/libexec/gnubin /opt/homebrew/opt/coreutils/libexec/gnubin /usr/local/opt/coreutils/libexec/gnubin; do
        [ -x "$gnubin/realpath" ] && REALPATH="$gnubin/realpath" && break
    done
    if [ -n "$REALPATH" ]; then
        symlink "$REALPATH" "$DESTINATION/realpath"
    else
        substep_error "No coreutils realpath found: install coreutils (modules/packages), then rerun"
    fi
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

    case "$target" in
        "$SOURCE/$name") printf 'modules/bin' ;;
        "$HOME_REPO/bedrock/cli/ergo") printf 'modules/ergo' ;;
        "${REALPATH:-none}") printf 'coreutils realpath (modules/bin, macOS before 13)' ;;
        "$HOME/.local/lib/node_modules/@mermaid-js/mermaid-cli/"*) printf 'npm @mermaid-js/mermaid-cli (modules/packages)' ;;
        "$HOME/.local/lib/node_modules/"*) printf 'npm global (~/.local, outside the repo)' ;;
        "${UV_TOOL_DIR:-$HOME/.local/share/uv/tools}/"*) printf 'uv tool (outside the repo)' ;;
        "${UV_PYTHON_INSTALL_DIR:-$HOME/.local/share/uv/python}/"*) printf 'uv Python (outside the repo)' ;;
        *)
            printf 'unknown target: %s' "$target"
            return 1
            ;;
    esac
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
