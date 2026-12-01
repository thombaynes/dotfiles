#!/usr/bin/env bash
# Claude Code status line: model, directory and context window usage.
# Claude Code pipes session JSON on stdin; whatever we print becomes the status line.

# Quality degrades with absolute tokens, not window percentage, so a 1M window
# gets no extra headroom. Green until WARN_TOKENS, amber until LIMIT_TOKENS,
# red after that.
WARN_TOKENS=120000
LIMIT_TOKENS=150000
DEFAULT_WINDOW_SIZE=200000

# The bar has one cell per TOKENS_PER_CELL up to LIMIT_TOKENS, plus one overflow
# cell that lights up once usage goes beyond LIMIT_TOKENS.
TOKENS_PER_CELL=10000
BUDGET_CELLS=$((LIMIT_TOKENS / TOKENS_PER_CELL))
BAR_CELLS=$((BUDGET_CELLS + 1))

# True-colour (R;G;B), brighter than the terminal's own ANSI colours. Green is cyberdream's, as used in nvim and tmux
COLOR_GREEN='38;2;94;255;108'   # #5eff6c
COLOR_YELLOW='38;2;255;201;51'  # #ffc933, golden amber
COLOR_RED='38;2;255;64;64'      # #ff4040, alarming red

input=$(cat)

IFS=$'\t' read -r model pct size dir < <(echo "$input" | jq -r --argjson size "$DEFAULT_WINDOW_SIZE" '[
    .model.display_name // "Claude",
    .context_window.used_percentage // "-",
    .context_window.context_window_size // $size,
    .workspace.current_dir // .cwd // ""
] | @tsv')

if [ "$pct" = "-" ]; then
    printf '%s · %s · ctx --' "$model" "${dir##*/}"
    exit 0
fi

pct=$(printf '%.0f' "$pct")
tokens=$((size * pct / 100))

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
bar=""
i=0
while [ "$i" -lt "$BAR_CELLS" ]; do
    if [ "$i" -lt "$filled" ]; then bar="${bar}█"; else bar="${bar}░"; fi
    i=$((i + 1))
done

printf '%s · %s · \033[%sm%s %sk/%sk\033[0m' "$model" "${dir##*/}" "$color" "$bar" "$((tokens / 1000))" "$((LIMIT_TOKENS / 1000))"
