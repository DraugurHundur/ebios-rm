# Scenario for outils/capturer.sh (sourced, DISPLAY already set): click into the text field
# at the top of the window, then send 100 "é" with no pause between them.
sleep 2; xdotool mousemove 300 20; sleep 0.3; xdotool click 1; sleep 0.5
for i in $(seq 100); do xdotool key eacute; done
sleep 3
