#!/usr/bin/env bash
# Stop hook: once per session, after real work, ask Claude to save anything
# non-obvious it learned with `bd remember` before it finishes.
#
# Fires at most once per session (marker file keyed by session_id) and only when
# the transcript shows at least BEADWORK_NUDGE_MIN_TOOLS tool calls (default 15),
# so short Q&A sessions are never interrupted.
#
# Fail-safe: never loops (honours stop_hook_active), and exits 0 silently when
# bd/jq are missing, the input is unreadable, or the threshold isn't met.
set -uo pipefail

command -v bd >/dev/null 2>&1 || exit 0
command -v jq >/dev/null 2>&1 || exit 0

input=$(cat)
[ "$(printf '%s' "$input" | jq -r '.stop_hook_active // false' 2>/dev/null)" = "true" ] && exit 0

session=$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null | tr -cd 'A-Za-z0-9._-')
transcript=$(printf '%s' "$input" | jq -r '.transcript_path // empty' 2>/dev/null)
[ -n "$session" ] && [ -n "$transcript" ] && [ -r "$transcript" ] || exit 0

marker_dir="${TMPDIR:-/tmp}/beadwork-remember-nudge"
marker="$marker_dir/$session"
[ -e "$marker" ] && exit 0

min="${BEADWORK_NUDGE_MIN_TOOLS:-15}"
case "$min" in '' | *[!0-9]*) min=15 ;; esac
tools=$(grep -o '"type":"tool_use"' "$transcript" 2>/dev/null | wc -l | tr -d ' ')
[ "${tools:-0}" -ge "$min" ] || exit 0

mkdir -p "$marker_dir" 2>/dev/null && : >"$marker" 2>/dev/null || exit 0

jq -n '{
  decision: "block",
  reason: "Before finishing: did this session teach you anything non-obvious that a future session would otherwise rediscover (a user correction or preference, a gotcha found by trial and error, an environment fact)? If so, save it with `bd remember \"<fact>\" --key <slug>` (check `bd memories <keyword>` first; put it wherever your CLAUDE.md says memories go). If not, just finish — this reminder fires once per session."
}'
exit 0
