#!/usr/bin/env bash
#
# Clone the shared agent skills into ~/skillz, and link the ones this repo uses into .opencode/skills. Both OpenCode and
# Claude Code use them (.claude/skills links to .opencode/skills).

DIR=$(dirname "$0")
cd "$DIR"

. ../../scripts/functions.sh

profile_guard

# HTTPS, as a new Mac may not have its SSH key yet. Pushes go over SSH
REPO="https://github.com/thombaynes/skillz.git"
PUSH_REPO="git@github.com:thombaynes/skillz.git"
DESTINATION="$HOME/skillz"

info "Setting up shared agent skills"

if [ -d "$DESTINATION/.git" ]; then
    :
elif [ -e "$DESTINATION" ]; then
    error "$DESTINATION exists but is not a git checkout. Move it aside and rerun."
    exit 1
elif dry_run; then
    would "clone $REPO to $DESTINATION"
else
    substep_info "Cloning skillz to $DESTINATION"
    if git clone "$REPO" "$DESTINATION" && git -C "$DESTINATION" remote set-url --push origin "$PUSH_REPO"; then
        substep_success "Cloned skillz to $DESTINATION"
    else
        substep_error "Cloning skillz failed."
        exit 1
    fi
fi

# Skills for working in this repo. The links are git-ignored, since they hold this machine's home folder
REPO_SKILLS=(context-update)
SKILLS_DIR="$(cd ../.. && pwd -P)/.opencode/skills"
make_dir "$SKILLS_DIR"
for skill in "${REPO_SKILLS[@]}"; do
    symlink "$DESTINATION/skills/$skill" "$SKILLS_DIR/$skill"
done

success "Finished setting up shared agent skills."
