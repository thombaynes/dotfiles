#!/usr/bin/env bash
#
# Show someone watching what was just switched to. Run in the background by the hooks in .tmux.conf, so it never delays
# the switch:
#   .tmux-switch-label.sh pane <window id>
#   .tmux-switch-label.sh window <session id>
#   .tmux-switch-label.sh session <session id>
#   - a label mid-screen ("nvim"). For a pane, only while zoomed: otherwise the pane borders show the move.
#   - for a pane, an arrow between the pane names in the status bar, pointing the way we moved. It outlasts the label.
#     .tmux.conf draws it from @arrow (the character) and @arrow_at (the pane it goes in front of, as "@window.index")
# A newer switch replaces both: it puts its own id in @switch, and older runs of this script stop when they see that.
#
# The label is drawn straight onto the terminal, not in a tmux floating pane: opening or closing one of those while
# zoomed unzooms and rezooms the window, which resizes the program in it twice and makes it flicker. A popup would
# capture typing.

LABEL_FRAMES=16 # one every 0.05 seconds or so, about 0.8 seconds in all. Redrawn because programs paint over it.
ARROW_SECONDS=1.5

kind=$1 target=$2 arrow="" arrow_at=""

# One jump can change the pane, window and session together (e.g. from prefix + w). The widest change goes last, so its
# label is the one that stays.
case $kind in
    pane) name='#{pane_current_command}' ;;
    window) name='#{window_index}:#{window_name}'; sleep 0.05 ;;
    session) name='#{session_name}'; sleep 0.1 ;;
    *) exit 0 ;;
esac
read -r window zoomed width height name < <(tmux display -p -t "$target" "#{window_id} #{window_zoomed_flag} #{window_width} #{window_height} $name")
[ -n "$window" ] || exit 0

if [ "$kind" = pane ]; then
    # The index of the new pane, then of the one we came from (missing if that has closed)
    read -r to from < <(tmux display -p -t "$window" '#{pane_index} #{P:#{?#{==:#{pane_id},#{@pane_current}},#{pane_index},}}' \; \
        set -wF -t "$window" @pane_current '#{pane_id}')
    [ "$to" != "$from" ] || exit 0
    if [ -n "$from" ]; then
        # In the gap beside the new pane, on the side we came from
        if [ "$from" -lt "$to" ]; then arrow=→ arrow_at=$window.$to; else arrow=← arrow_at=$window.$((to + 1)); fi
    fi
fi

# The terminals showing this window. If there are none, leave the current label and arrow alone.
ttys=$(tmux list-clients -f "#{==:#{window_id},$window}" -F '#{client_tty}')
[ -n "$ttys" ] || exit 0

tmux set -g @switch $$ \; set -g @arrow "$arrow" \; set -g @arrow_at "$arrow_at"
is_newest() { [ "$(tmux show -gqv @switch)" = $$ ]; }
sleep "$ARROW_SECONDS" & # the arrow's timer, waited for at the end

# The label. Skipped when the screen is too small for it.
inner=$((${#name} + 8))
if { [ "$kind" != pane ] || [ "$zoomed" = 1 ]; } && [ "$width" -gt $((inner + 2)) ] && [ "$height" -gt 5 ]; then
    printf -v bar '%*s' "$inner" ''
    row=$(((height - 5) / 2 + 1)) column=$(((width - inner - 2) / 2 + 1))
    # Save the cursor, draw, restore it
    label=$'\0337\033[0;1;38;2;94;255;108;48;2;26;27;38m'
    for line in "┏${bar// /━}┓" "┃${bar}┃" "┃    ${name}    ┃" "┃${bar}┃" "┗${bar// /━}┛"; do
        label+=$'\033['"$((row++));${column}H$line"
    done
    label+=$'\0338'
    for ((frame = 0; frame < LABEL_FRAMES; frame++)); do
        is_newest || break
        for tty in $ttys; do printf '%s' "$label" > "$tty"; done
        sleep 0.04
    done 2>/dev/null
    # Wipe it
    for tty in $ttys; do tmux refresh-client -t "$tty" 2>/dev/null; done
fi

wait
is_newest && tmux set -gu @arrow_at
exit 0
