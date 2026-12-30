#!/usr/bin/env bash
#
# macOS preferences. Most are in defaults.yaml; the ones `defaults write` can't set on its own are below.
# Only writes what differs, so a rerun that changes nothing needs no restart.

cd "$(dirname "$0")" || exit 1

. ../../scripts/functions.sh

profile_guard

info "Setting macOS defaults..."

DOCK_CHANGED=""

# Reads one entry from a preferences domain, by its path in the plist
plist_value() {
    defaults export "$1" - 2>/dev/null | plutil -extract "$2" raw -o - - 2>/dev/null
}

# Compares a current value with a wanted one: booleans read back as 1/0, true/false or YES/NO, and floats can gain digits
same_value() {
    case "$1" in
        '!!bool') case "$2" in 1|true|YES) [ "$3" = true ] ;; 0|false|NO) [ "$3" = false ] ;; *) false ;; esac ;;
        '!!float') [ -n "$2" ] && awk -v a="$2" -v b="$3" 'BEGIN { d = a - b; exit !(d < 0.00001 && d > -0.00001) }' ;;
        *) [ "$2" = "$3" ] ;;
    esac
}

# One line per setting: type|value|scope|domain|key, plus |entry for a setting inside a dictionary
SETTINGS="$(yq '.. | select(kind == "scalar") | tag + "|" + (. | tostring) + "|" + (path | join("|"))' defaults.yaml)"
[ -n "$SETTINGS" ] || { error "Couldn't read defaults.yaml. It needs yq (task packages)."; exit 1; }

while IFS='|' read -r type value scope domain key entry; do
    host=()
    [ "$scope" = current_host ] && host=(-currentHost)
    if [ -n "$entry" ]; then
        current="$(plist_value "$domain" "$key.$entry")"
        target=("$key" -dict-add "$entry")
    else
        current="$(defaults "${host[@]}" read "$domain" "$key" 2>/dev/null)"
        target=("$key")
    fi
    same_value "$type" "$current" "$value" && continue

    case "$type" in
        '!!bool') flag=-bool ;;
        '!!int') flag=-int ;;
        '!!float') flag=-float ;;
        *) flag=-string ;;
    esac
    apply "set $domain $key${entry:+ $entry} to $value (was ${current:-unset})" \
        defaults "${host[@]}" write "$domain" "${target[@]}" "$flag" "$value"
    [ "$domain" = com.apple.dock ] && DOCK_CHANGED=1
done <<< "$SETTINGS"

# Snap icons to a grid. Finder keeps a separate copy for the desktop and its other icon views, so set all three
FINDER_PLIST=~/Library/Preferences/com.apple.finder.plist
for view in DesktopViewSettings FK_StandardViewSettings StandardViewSettings; do
    setting=":$view:IconViewSettings:arrangeBy"
    [ "$(/usr/libexec/PlistBuddy -c "Print $setting" "$FINDER_PLIST" 2>/dev/null)" = grid ] && continue
    apply "snap icons to a grid in Finder's $view" /usr/libexec/PlistBuddy -c "Set $setting grid" "$FINDER_PLIST"
done

# Show ~/Library
[[ "$(ls -ldO ~/Library)" == *hidden* ]] && apply "show ~/Library" chflags nohidden ~/Library

# Empty the Dock except for the Applications folder: no pinned apps, folders or stacks. Finder and the Bin can't be
# removed, and open apps still show while they run. Applications is sorted by name (arrangement 1), shown as a stack
# (displayas 0) that opens in the automatic view (showas 0)
reset_dock() {
    defaults write com.apple.dock persistent-apps -array &&
    defaults write com.apple.dock persistent-others -array &&
    defaults write com.apple.dock persistent-others -array-add \
    '<dict>
        <key>tile-data</key>
        <dict>
            <key>file-data</key>
            <dict>
                <key>_CFURLString</key><string>file:///Applications/</string>
                <key>_CFURLStringType</key><integer>15</integer>
            </dict>
            <key>file-label</key><string>Applications</string>
            <key>file-type</key><integer>2</integer>
            <key>arrangement</key><integer>1</integer>
            <key>displayas</key><integer>0</integer>
            <key>showas</key><integer>0</integer>
        </dict>
        <key>tile-type</key><string>directory-tile</string>
    </dict>'
}
# plutil prints an array's length
if [ "$(plist_value com.apple.dock persistent-apps)" != 0 ] ||
    [ "$(plist_value com.apple.dock persistent-others)" != 1 ] ||
    [ "$(plist_value com.apple.dock persistent-others.0.tile-data.file-data._CFURLString)" != file:///Applications/ ]; then
    apply "reset the Dock to just the Applications folder" reset_dock
    DOCK_CHANGED=1
fi
# The Dock reopens by itself with the new settings
[ -n "$DOCK_CHANGED" ] && ! dry_run && killall Dock

# Where this Mac is now, from its public IP address. Offline, or if the answer isn't a timezone, use the default.
# See `sudo systemsetup -listtimezones` for other values. macOS 12 prints a harmless Error:-99 for both systemsetup commands
DEFAULT_TIMEZONE="America/Vancouver"
TIMEZONE="$(curl -fsS --max-time 2 https://ipinfo.io/timezone 2>/dev/null)"
[[ -n $TIMEZONE && -f /usr/share/zoneinfo/$TIMEZONE ]] || TIMEZONE="$DEFAULT_TIMEZONE"
set_timezone() { sudo systemsetup -settimezone "$TIMEZONE" > /dev/null 2>&1; }
[[ "$(readlink /etc/localtime)" == */"$TIMEZONE" ]] || apply "set the timezone to $TIMEZONE" set_timezone

# Restart automatically after a freeze. Even reading this needs sudo, so it is set every time and a dry run leaves it out
dry_run || sudo systemsetup -setrestartfreeze on 2>/dev/null

# Keep Spotlight from indexing code folders. Constant reindexing while agents edit files uses a lot of CPU.
# A .metadata_never_index file does the same as adding the folder to Spotlight's "Don't index" list, without sudo.
for code_dir in "$HOME_REPO" "$DOT_REPO"; do
    if [ ! -d "$code_dir" ]; then
        substep_info "$code_dir does not exist, so Spotlight indexing was not turned off for it."
    elif [ ! -e "$code_dir/.metadata_never_index" ]; then
        apply "turn off Spotlight indexing for $code_dir" touch "$code_dir/.metadata_never_index"
    fi
done

success "Finished setting macOS defaults. Some changes need a logout or restart to take effect."
