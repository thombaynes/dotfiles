#!/usr/bin/env bash
#
# Show someone watching what was just switched to. Run in the background by the hooks in .tmux.conf, so it never delays
# the switch:
#   .tmux-switch-label.sh pane <window id>
#   .tmux-switch-label.sh window <session id>
#   .tmux-switch-label.sh session <session id> <client>
#   - a label ("→ nvim"), over the new pane, or mid-screen for a window or session
#   - a trail in the status bar ("zsh → nvim"), kept in the window option @trail, which outlasts the label
# A newer switch replaces both.
#
# The label is drawn straight onto the terminal, not in a tmux floating pane: opening or closing one of those while
# zoomed unzooms and rezooms the window, which resizes the program in it twice and makes it flicker. A popup would
# capture typing.

LABEL_FRAMES=16 # one every 0.05 seconds or so, about 0.8 seconds in all. Redrawn because programs paint over it.
TRAIL_SECONDS=3

# A newer switch stops this script with a TERM. Exit cleanly, or tmux reports "terminated by signal 15".
trap "exit 0" TERM

kind=$1 target=$2 client=$3
[ -n "$target" ] || exit 0

# One jump can change the pane, window and session together (e.g. from prefix + w). The widest change goes last, so its
# label is the one that stays.
case $kind in
    window) sleep 0.05 ;;
    session) sleep 0.1 ;;
esac

# Sets: window, from, to, and the area to centre the label on (x y w h)
from="" to="" x=0 y=0
case $kind in
    pane)
        window=$target active=""
        previous=$(tmux show -wqv -t "$window" @pane_current)
        while IFS=$'\t' read -r id is_active is_last command left top width height; do
            if [ "$is_active" = 1 ]; then
                active=$id to=$command x=$left y=$top w=$width h=$height
            elif [ "$id" = "$previous" ] || { [ -z "$previous" ] && [ "$is_last" = 1 ]; }; then
                from=$command
            fi
        done < <(tmux list-panes -t "$window" -F "#{pane_id}	#{pane_active}	#{pane_last}	#{pane_current_command}	#{pane_left}	#{pane_top}	#{pane_width}	#{pane_height}")
        [ -n "$active" ] && [ "$active" != "$previous" ] || exit 0
        tmux set -w -t "$window" @pane_current "$active"
        ;;
    window)
        window=""
        previous=$(tmux show -qv -t "$target" @window_current)
        while IFS=$'\t' read -r id is_active is_last width height name; do
            if [ "$is_active" = 1 ]; then
                window=$id to=$name w=$width h=$height
            elif [ "$id" = "$previous" ] || { [ -z "$previous" ] && [ "$is_last" = 1 ]; }; then
                from=$name
            fi
        done < <(tmux list-windows -t "$target" -F "#{window_id}	#{window_active}	#{window_last_flag}	#{window_width}	#{window_height}	#{window_index}:#{window_name}")
        [ -n "$window" ] && [ "$window" != "$previous" ] || exit 0
        tmux set -t "$target" @window_current "$window"
        ;;
    session)
        IFS=$'\t' read -r window w h to < <(tmux display -p -t "$target:" "#{window_id}	#{window_width}	#{window_height}	#{session_name}")
        from=$(tmux display -p -c "$client" '#{client_last_session}')
        [ -n "$window" ] || exit 0
        ;;
    *) exit 0 ;;
esac

# The trail. The id stops an older switch's timer from clearing a newer trail.
older=$(tmux show -gqv @label_pid)
tmux set -g @label_pid "$$" \; \
    set -w -t "$window" @trail "${from:+$from }→ $to" \; \
    set -w -t "$window" @trail_id "$$" \; \
    run-shell -b -d "$TRAIL_SECONDS" "[ \"\$(tmux show -wqv -t '$window' @trail_id)\" = $$ ] && tmux set -wu -t '$window' @trail; true"

# The terminals showing this window, and all of them
clients=() all_clients=()
while read -r client_window tty; do
    all_clients+=("$tty")
    [ "$client_window" = "$window" ] && clients+=("$tty")
done < <(tmux list-clients -F '#{window_id} #{client_tty}')

wipe_labels() {
    for tty in "$@"; do
        tmux refresh-client -t "$tty" 2>/dev/null
    done
}

# Stop an older label that is still up
if [ -n "$older" ] && ps -o command= -p "$older" 2>/dev/null | grep -q tmux-switch-label; then
    kill "$older" 2>/dev/null
    wipe_labels "${all_clients[@]}"
fi

# The label. Skipped when the area is too small for it.
inner=$((${#to} + 10))
if [ "${#clients[@]}" -gt 0 ] && [ "$w" -gt $((inner + 2)) ] && [ "$h" -gt 5 ]; then
    column=$((x + (w - inner - 2) / 2 + 1)) row=$((y + (h - 5) / 2 + 1))
    printf -v bar '%*s' "$inner" ''
    blank="┃${bar}┃"
    lines=("┏${bar// /━}┓" "$blank" "┃    → ${to}    ┃" "$blank" "┗${bar// /━}┛")
    # Save the cursor, draw, restore it
    label=$'\0337\033[0;1;38;2;94;255;108;48;2;26;27;38m'
    for i in 0 1 2 3 4; do
        label+=$'\033['"$((row + i));${column}H${lines[i]}"
    done
    label+=$'\0338'
    for ((frame = 0; frame < LABEL_FRAMES; frame++)); do
        for tty in "${clients[@]}"; do
            printf '%s' "$label" > "$tty"
        done
        sleep 0.04
    done 2>/dev/null
    wipe_labels "${clients[@]}"
fi
exit 0
