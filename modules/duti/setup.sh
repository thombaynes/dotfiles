#!/usr/bin/env bash

DIR=$(dirname "$0")
cd "$DIR"

. ../../scripts/functions.sh

profile_guard

if ! command -v duti > /dev/null 2>&1; then
    error "duti is not installed. Install it with the packages module (task packages)."
    exit 1
fi

info "Setting default applications using duti..."

# Bundle IDs aren't case-sensitive, so compare the current one without case
shopt -s nocasematch

# Counts the defaults that failed. The loop reads from a process substitution, not a pipe, so it can set this
PROBLEMS=0

while read fn; do
    # duti -s fails for an app that isn't installed, and a dry run can't tell that from a different default app
    if [ -z "$(mdfind "kMDItemCFBundleIdentifier == '$fn'" | head -1)" ]; then
        substep_info "$fn is not installed, so its extensions were skipped."
        continue
    fi
    while read -r ext || [ -n "$ext" ]; do
        # duti -x prints the current app's name, path and bundle ID
        if [[ "$(duti -x "$ext" 2>/dev/null | sed -n 3p)" == "$fn" ]]; then
            continue
        elif dry_run; then
            would "open $ext with $fn"
        else
            substep_info "Setting default application for extension $ext to $fn..."
            duti -s $fn $ext all || { substep_error "Failed to set $fn as the default for $ext."; PROBLEMS=$((PROBLEMS + 1)); }
        fi
    done < $fn
done < <(find * -not -name "$(basename ${0})" -type f)

# Default browser: the profile's DEFAULT_BROWSER handles web links. Hammerspoon's Hyper + B opens the same app
case "$DEFAULT_BROWSER" in
    chrome) BROWSER_ID=com.google.Chrome ;;
    safari) BROWSER_ID=com.apple.Safari ;;
    firefox) BROWSER_ID=org.mozilla.firefox ;;
    *) BROWSER_ID="" ;;
esac
if [ -z "$BROWSER_ID" ]; then
    substep_error "Unknown DEFAULT_BROWSER '$DEFAULT_BROWSER' in the $PROFILE profile, so the default browser was not set."
    PROBLEMS=$((PROBLEMS + 1))
elif [ -z "$(mdfind "kMDItemCFBundleIdentifier == '$BROWSER_ID'" | head -1)" ]; then
    substep_info "$BROWSER_ID is not installed, so the default browser was not set."
else
    for scheme in http https; do
        # duti -d prints the bundle ID of the current handler
        if [[ "$(duti -d $scheme 2>/dev/null)" == "$BROWSER_ID" ]]; then
            continue
        elif dry_run; then
            would "open $scheme links with $BROWSER_ID"
        else
            # macOS asks to confirm a default browser change
            substep_info "Setting the default browser for $scheme links to $BROWSER_ID..."
            duti -s $BROWSER_ID $scheme || { substep_error "Failed to set $BROWSER_ID as the default for $scheme."; PROBLEMS=$((PROBLEMS + 1)); }
        fi
    done
fi

shopt -u nocasematch

if [ "$PROBLEMS" -eq 0 ]; then
    success "Successfully set all default applications."
else
    error "Finished, but $PROBLEMS failed. See the errors above."
fi
