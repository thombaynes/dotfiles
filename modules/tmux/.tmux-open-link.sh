#!/usr/bin/env bash
#
# Pick a link from a pane with fzf and open it in the default browser. Run by prefix + u in .tmux.conf:
#   .tmux-open-link.sh <pane id> <client name>
# Lists the newest link first, from the screen and the last 2000 lines of scrollback.

pane=$1 client=$2

# -J joins lines that tmux wrapped. A program that wraps its own text (nvim, Claude Code) can still cut a link short.
# Punctuation after a link isn't part of it, nor is a closing bracket, unless the link has an opening one.
links=$(tmux capture-pane -p -J -S -2000 -t "$pane" |
    grep -oE 'https?://[A-Za-z0-9._~:/?#@!$&()*+,;=%-]+' |
    sed -E -e 's/[.,;:!?]+$//' -e '/\(/!s/\).*$//' |
    awk '{ link[NR] = $0 } END { for (i = NR; i > 0; i--) if (!seen[link[i]]++) print link[i] }')

if [ -z "$links" ]; then
    tmux display-message -c "$client" "No links in this pane"
    exit 0
fi

# --exact, as almost any few letters fuzzy match a long link. -l shows the link as it is, as tmux would expand a # in it
tmux display-popup -c "$client" -E -w 80% -h 50% -T ' Open link ' -e LINKS="$links" -e CLIENT="$client" '
    link=$(printf "%s\n" "$LINKS" | fzf --reverse --exact --no-sort) || exit 0
    open "$link" && tmux display-message -c "$CLIENT" -d 2000 -l "Opened $link"'
exit 0
