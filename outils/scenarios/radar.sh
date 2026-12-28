# Parcours de l'écran radar (J06), fenêtre de 1280x800 : clic, survol, filtre, changement de cartographie.
clic() { xdotool mousemove "$1" "$2"; sleep 0.2; xdotool click 1; sleep 0.8; }
survol() { for d in 0 2 4 6; do xdotool mousemove $(($1 - 6 + d)) "$2"; sleep 0.3; done; sleep 1.5; }
clic 640 438; photo 1-clic-F3
survol 748 490; photo 2-survol-P3
# La souris quitte le dessin d'un coup, sans repasser sur une forme : la bulle doit s'effacer (J21).
xdotool mousemove 1270 795; sleep 0.8; photo 2b-sortie-du-dessin
clic 18 107; photo 3-sans-clients
clic 18 107; sleep 0.5
clic 140 48; xdotool key Down Down Return; sleep 1.2; photo 4-autre-cartographie
