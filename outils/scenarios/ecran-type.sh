# Parcours de l'écran type, à inclure par capturer.sh (SCENARIO) dans une fenêtre de 1280x800.
clic() { xdotool mousemove "$1" "$2"; sleep 0.2; xdotool click 1; sleep 0.6; }
clic 700 300; xdotool key End; sleep 0.8; photo fin-de-liste
clic 700 52; xdotool type --delay 60 "etudes"; sleep 1; photo filtre
clic 700 695; xdotool type --delay 60 "contr"; sleep 1; xdotool key Down; sleep 0.4; photo saisie
xdotool key Return; sleep 0.6
clic 1231 695; xdotool mousemove 700 740; for _ in 1 2 3; do xdotool click 5; sleep 0.1; done; sleep 0.4; photo molette
xdotool key Escape; sleep 0.4
