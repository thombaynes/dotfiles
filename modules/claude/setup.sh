#!/usr/bin/env bash

cd "$(dirname "$0")" || exit 1

. ../../scripts/functions.sh

profile_guard

SOURCE="$(pwd -P)"
DESTINATION="$HOME/.claude"
SETTINGS="$DESTINATION/settings.json"

info "Setting up Claude Code..."

make_dir "$DESTINATION"
symlink "$SOURCE/statusline.sh" "$DESTINATION/statusline.sh"

# Personal instructions for every session, as a root-owned copy in the machine-wide folder Claude Code reads. An edit to
# the repo's file, by an agent say, does nothing until it is approved here with a password.
INSTRUCTIONS="/Library/Application Support/ClaudeCode/CLAUDE.md"
USER_INSTRUCTIONS="$DESTINATION/CLAUDE.md"
install_instructions() {
    # -k asks for the password even if sudo was used recently
    sudo -k /bin/bash -c 'install -d -m 755 "$(dirname "$2")" && install -m 644 "$1" "$2"' _ "$SOURCE/CLAUDE.md" "$INSTRUCTIONS"
}
if ! cmp -s "$INSTRUCTIONS" "$SOURCE/CLAUDE.md"; then
    substep_info "Changes to your global instructions, waiting for approval:"
    diff -uN "$INSTRUCTIONS" "$SOURCE/CLAUDE.md"
    apply "install them in $INSTRUCTIONS (enter your password to approve)" install_instructions
fi
# ~/.claude/CLAUDE.md would load as well, without approval. Remove the link this module used to make, once there is an
# approved copy to replace it, and report anything else
if [ "$(readlink "$USER_INSTRUCTIONS")" = "$SOURCE/CLAUDE.md" ]; then
    if dry_run || [ -f "$INSTRUCTIONS" ]; then
        apply "remove the old link at $USER_INSTRUCTIONS" rm "$USER_INSTRUCTIONS"
    fi
elif [ -e "$USER_INSTRUCTIONS" ] || [ -h "$USER_INSTRUCTIONS" ]; then
    if dry_run; then
        would "review $USER_INSTRUCTIONS (not made by this repo, and loaded in every session)"
    else
        substep_error "$USER_INSTRUCTIONS was not made by this repo, and is loaded in every session. Review it, then delete it."
    fi
fi

# Skills from the shared ~/skillz checkout (cloned by modules/skills) that should work in every project, linked whole
# into ~/.claude/skills. Other skillz skills are installed per repo.
SKILLZ="$HOME/skillz/skills"
GLOBAL_SKILLS=(session-to-transcript)
make_dir "$DESTINATION/skills"
for skill in "${GLOBAL_SKILLS[@]}"; do
    if [ -d "$SKILLZ/$skill" ]; then
        symlink "$SKILLZ/$skill" "$DESTINATION/skills/$skill"
    else
        substep_error "$SKILLZ/$skill is missing. Run task skills first."
    fi
done

# settings.json is changed by Claude Code with every model change, so we merge the subset in ./settings.jsonc into it
# rather than symlinking over it. Objects merge key by key and arrays are unioned, so anything else in the file is kept.
# The reason for each managed setting is in a comment beside it in settings.jsonc. JSON has no comments, so whole-line
# // comments are stripped before jq parses it.
MANAGED_SETTINGS="$(grep -v '^[[:space:]]*//' "$SOURCE/settings.jsonc")"

# Claude Code's shell is the profile's package manager's bash (see modules/packages), or macOS's until that is installed
if [ "$PACKAGE_MANAGER" = brew ]; then
    BASH_PATH="$(brew --prefix 2>/dev/null || echo /opt/homebrew)/bin/bash"
else
    BASH_PATH=/opt/local/bin/bash
fi
if [ ! -x "$BASH_PATH" ]; then
    substep_error "$BASH_PATH is not installed, so Claude Code will use /bin/bash. Run task packages, then task claude."
    BASH_PATH=/bin/bash
fi
MANAGED_SETTINGS="${MANAGED_SETTINGS//@BASH@/$BASH_PATH}"

# Merge into a temp file and only write when that changes something. A missing settings.json merges as an empty one.
CURRENT="$(cat "$SETTINGS" 2>/dev/null || echo '{}')"
MERGED="$(mktemp)"
if ! jq --argjson managed "$MANAGED_SETTINGS" '
    def merge($new):
        if type == "object" and ($new | type) == "object" then
            reduce ($new | keys_unsorted[]) as $key (.; .[$key] |= merge($new[$key]))
        elif type == "array" and ($new | type) == "array" then
            . + ($new - .)
        else
            $new
        end;
    merge($managed)' \
    <<< "$CURRENT" > "$MERGED"; then
    substep_error "Failed to merge the managed settings."
elif [ -f "$SETTINGS" ] && cmp -s <(jq -S . "$SETTINGS") <(jq -S . "$MERGED"); then
    substep_success "$SETTINGS already has the managed settings."
elif dry_run; then
    would "merge the managed settings into $SETTINGS"
# Written in place rather than moved, so the file keeps its permissions
elif cat "$MERGED" > "$SETTINGS"; then
    substep_success "Merged managed settings into $SETTINGS."
else
    substep_error "Failed to update $SETTINGS."
fi
rm -f "$MERGED"

success "Finished setting up Claude Code."
