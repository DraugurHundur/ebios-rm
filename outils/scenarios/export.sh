# Parcours de l'écran d'essai de J23, fenêtre de 1100x640 : Ctrl+E ouvre la boîte d'export, on choisit
# le tableau CSV, puis « Exporter… » ouvre la boîte de fichier, que l'on quitte par Échap.
clic() { xdotool mousemove "$1" "$2"; sleep 0.2; xdotool click 1; sleep 0.8; }
xdotool key ctrl+e; sleep 1.5; photo 1-boite-export
clic 267 260; photo 2-tableau-csv
clic 684 455; sleep 0.7; photo 3-choix-du-fichier
xdotool key Escape; sleep 0.8
