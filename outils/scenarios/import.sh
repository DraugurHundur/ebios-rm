# Parcours de l'écran d'essai de J24, fenêtre de 1100x640 : l'aperçu de l'import d'un CSV de tableur
# est ouvert ; on choisit de mettre à jour les éléments déjà présents, on importe, on ferme le message,
# puis Ctrl+Z annule l'import d'un seul coup.
clic() { xdotool mousemove "$1" "$2"; sleep 0.2; xdotool click 1; sleep 0.8; }
sleep 1; photo 1-apercu
clic 428 174; photo 2-mise-a-jour
clic 876 590; sleep 0.5; photo 3-importe
xdotool key Return; sleep 0.8; photo 4-base-importee
xdotool key ctrl+z; sleep 0.8
