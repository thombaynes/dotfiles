#!/usr/bin/env bash
# Claude Code status line: model, directory, connected editor and context window usage.
# Claude Code pipes session JSON on stdin; whatever we print becomes the status line.
# ${ cmd; } (bash 5.3) is $(cmd) without a subshell, as this redraws often.

# Quality degrades with absolute tokens, not window percentage, so a 1M window
# gets no extra headroom. Green until WARN_TOKENS, amber until LIMIT_TOKENS,
# red after that.
WARN_TOKENS=120000
LIMIT_TOKENS=150000

# The bar has one cell per TOKENS_PER_CELL up to LIMIT_TOKENS, plus one overflow
# cell that lights up once usage goes beyond LIMIT_TOKENS.
TOKENS_PER_CELL=10000
BUDGET_CELLS=$((LIMIT_TOKENS / TOKENS_PER_CELL))
BAR_CELLS=$((BUDGET_CELLS + 1))

# True-colour (R;G;B), brighter than the terminal's own ANSI colours. Green is cyberdream's, as used in nvim and tmux
COLOR_GREEN='38;2;94;255;108'   # #5eff6c
COLOR_YELLOW='38;2;255;201;51'  # #ffc933, golden amber
COLOR_RED='38;2;255;64;64'      # #ff4040, alarming red

# Tokens come only from the exact counts in current_usage. used_percentage can be measured against a different window
# than context_window_size reports (a 400k window reported as 1M), so working tokens out from the two overstates usage.
# used_percentage is read only to tell the start of a session (no usage at all yet) from the counts going missing.
# Joined with the unit separator, as read would merge empty fields separated by tabs. Missing values are empty.
IFS=$'\x1f' read -r model used pct session project dir < <(jq -r '[
    .model.display_name // "Claude",
    (.context_window.current_usage | select(.)
        | (.input_tokens // 0) + (.cache_creation_input_tokens // 0) + (.cache_read_input_tokens // 0)) // null,
    .context_window.used_percentage,
    .session_id,
    .workspace.project_dir,
    .workspace.current_dir // .cwd
] | map(. // "" | tostring) | join("\u001f")')

# Paths with the home folder as ~
tilde() {
    if [[ $1/ == "$HOME"/* ]]; then echo "~${1#"$HOME"}"; else echo "$1"; fi
}

# Fish-style shortening: every folder but the last cut to its first letter (keeping a leading dot), ~/tdot/modules/claude -> ~/t/m/claude
fish_path() {
    local path parent short part
    path=${ tilde "$1"; }
    case "$path" in */*) ;; *) echo "$path"; return ;; esac
    parent=${path%/*}
    short=""
    local IFS=/
    for part in $parent; do
        case "$part" in
            "") ;;
            .*) part=${part:0:2} ;;
            *) part=${part:0:1} ;;
        esac
        short="$short$part/"
    done
    echo "$short${path##*/}"
}

# Where we are: the full path with ~, or once moved away from where the session started, the fish-style current path
# followed by the start folder in full, ~/t/m/claude (from ~/tdot)
if [[ $project && $dir && $dir != "$project" ]]; then
    location="${ fish_path "$dir"; } (from ${ tilde "$project"; })"
else
    location=${ tilde "${dir:-$project}"; }
fi

# The editor this session is connected to with /ide, or nothing. Claude Code doesn't include it in its input. Each open
# editor has a lock file named after the port it listens on, but that only means it's available, so look for a connection
# to that port from one of our parent processes (Claude Code is one of them).
connected_ide() {
    local lock pids ports port
    set -- "${CLAUDE_CONFIG_DIR:-$HOME/.claude}"/ide/*.lock
    [ -e "$1" ] || return
    pids=$(ps -axo pid=,ppid= | awk -v pid="$PPID" '
        { parent[$1] = $2 }
        END { while (pid > 1) { printf "%s%s", sep, pid; sep = ","; pid = parent[pid] } }')
    [ -n "$pids" ] || return
    # Only the far end of each connection, so an editor that Claude Code runs inside doesn't count as connected to itself
    ports=$(/usr/sbin/lsof -nP -a -p "$pids" -iTCP -sTCP:ESTABLISHED -Fn 2>/dev/null |
        sed -nE 's/^n.*->(127\.0\.0\.1|\[::1\]):([0-9]+)$/\2/p')
    for lock in "$@"; do
        port=${lock##*/} port=${port%.lock}
        if grep -qxF "$port" <<<"$ports"; then
            jq -r '.ideName // "IDE"' "$lock" 2>/dev/null
            return
        fi
    done
}
ide=${ connected_ide; }
[ -n "$ide" ] && location="$location · $ide"

if [[ ! $used && ! $pct ]]; then
    # Nothing sent yet, as at the start of a session
    # A random emoji, picked from the session id so it stays the same each time the status line redraws
    emojis=(🌱 ✨ 🚀 🌅 🍃 🫧 🌈 🐣 ☕ 🎈)
    if [[ $session =~ ^[0-9a-f]{8} ]]; then pick=$((16#${BASH_REMATCH[0]})); else pick=$RANDOM; fi
    printf '%s · %s · fresh context %s' "$model" "$location" "${emojis[pick % ${#emojis[@]}]}"
    exit 0
elif [[ ! $used ]]; then
    # Usage is reported but the exact counts are gone: Claude Code's input has changed, so check statusline.sh
    printf -v bar '%*s' "$BAR_CELLS" ''
    bar=${bar// /X}
    printf '%s · %s · \033[%sm%s no counts\033[0m' "$model" "$location" "$COLOR_RED" "$bar"
    exit 0
fi
tokens=$used

if [ "$tokens" -ge "$LIMIT_TOKENS" ]; then
    color=$COLOR_RED
elif [ "$tokens" -ge "$WARN_TOKENS" ]; then
    color=$COLOR_YELLOW
else
    color=$COLOR_GREEN
fi

if [ "$tokens" -gt "$LIMIT_TOKENS" ]; then
    filled=$BAR_CELLS
else
    filled=$((tokens / TOKENS_PER_CELL))
fi
printf -v full '%*s' "$filled" ''
printf -v empty '%*s' "$((BAR_CELLS - filled))" ''
bar=${full// /█}${empty// /░}

printf '%s · %s · \033[%sm%s %sk/%sk\033[0m' "$model" "$location" "$color" "$bar" "$((tokens / 1000))" "$((LIMIT_TOKENS / 1000))"
