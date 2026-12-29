#!/usr/bin/env bash
# Ctrl+1 in a text field, on X11. Expected: nothing is typed; with the bug, "1" is.
# Usage: PHARO=/path/to/pharo reproduire.sh /path/to/Pharo.image     Needs: Xvfb, xdotool.
set -eu
D="$(cd "$(dirname "$0")" && pwd)"; T="$(mktemp -d)"; export ZZ_OUT="$T/out"
Xvfb -displayfd 3 -screen 0 1024x768x24 -nolisten tcp -noreset 3>"$T/display" 2>/dev/null & X=$!
P=; trap 'kill $P $X 2>/dev/null || true; rm -rf "$T"' EXIT
until [ -s "$T/display" ]; do sleep 0.1; done; export DISPLAY=":$(cat "$T/display")"
"$PHARO" "$1" --interactive st --no-source "$D/ouvrir.st" >"$T/log" 2>&1 & P=$!
for _ in $(seq 60); do [ -s "$T/out" ] && break; sleep 0.5; done; sleep 3
xdotool key a; sleep 1; xdotool key ctrl+1; sleep 2
R="$(cat "$T/out")"; echo "after a then Ctrl+1: $R"
case "$R" in "text=[a]") echo OK ;; "text=[a1]") echo BUG ;; *) echo "UNCLEAR"; head -5 "$T/log" ;; esac
