# Parcours de l'écran d'annulation (J04), fenêtre de 1000x640.
clic() { xdotool mousemove "$1" "$2"; sleep 0.2; xdotool click 1; sleep 0.6; }
clic 300 150; photo 1-selection
clic 500 535; xdotool key ctrl+a; xdotool type --delay 40 "Fuite des formules"; sleep 0.4; photo 2-saisie
xdotool key Return; sleep 0.6; photo 3-valide
xdotool type --delay 40 " secretes"; xdotool key ctrl+z; sleep 0.6; photo 4-ctrlz-saisie
xdotool key ctrl+z; sleep 0.6; photo 5-ctrlz-general
xdotool key ctrl+y; sleep 0.6; photo 6-ctrly
clic 160 24; photo 7-supprime
xdotool key ctrl+z; sleep 0.6; photo 8-restaure
clic 500 573; xdotool key ctrl+a; xdotool type --delay 60 "ur 7"; sleep 0.5; xdotool key ctrl+z; sleep 0.6; photo 9-selecteur-saisie
xdotool key ctrl+a; xdotool type --delay 60 "ur 7"; sleep 0.5; xdotool key Return; sleep 0.8; photo a-selecteur-valide
xdotool key ctrl+z; sleep 0.6; photo b-selecteur-annule
clic 60 24; xdotool key ctrl+z; sleep 0.6; xdotool key ctrl+shift+z; sleep 0.6; photo c-ajout-retabli
clic 300 250; xdotool key ctrl+z; sleep 0.6; photo d-depuis-tableau
