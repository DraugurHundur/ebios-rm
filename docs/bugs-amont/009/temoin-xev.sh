#!/usr/bin/env bash
# Witness: the same 100 keys, in the same kind of X server, reach a plain X client (xev).
# Prints the number of KeyPress events and of those that give "é". Expected: 100 and 100.
# Needs: Xvfb, xev, xdotool, setxkbmap. Display :77 must be free.
Xvfb :77 -screen 0 800x600x24 -noreset >/dev/null 2>&1 & X=$!
sleep 1; export DISPLAY=:77; setxkbmap fr
xev -geometry 400x300+0+0 > /tmp/xev.out 2>&1 & E=$!
sleep 1
W=$(xdotool search --name "Event Tester" | head -1)
xdotool windowfocus $W; xdotool mousemove 100 100; sleep 0.5
for i in $(seq 100); do xdotool key eacute; done
sleep 1
kill $E $X
grep -c "KeyPress.*" /tmp/xev.out; grep -A4 "KeyPress" /tmp/xev.out | grep -c 'XLookupString gives 2 bytes: (c3 a9) "é"'
