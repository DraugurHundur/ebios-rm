# Parcours de l'écran d'essai de J22, fenêtre de 1000x680 : retrait d'un niveau utilisé par une valeur forcée
# (question, Annuler), revenir au calcul, puis Ctrl+Z.
clic() { xdotool mousemove "$1" "$2"; sleep 0.2; xdotool click 1; sleep 0.8; }
clic 30 228; xdotool key Delete; sleep 1.2; photo 1-retrait-niveau-utilise
xdotool key Return; sleep 1; photo 2-retrait-annule
clic 938 467; photo 3-revenu-au-calcul
xdotool key ctrl+z; sleep 1; photo 4-ctrl-z
