# Parcours de l'écran du graphe d'attaque (J08), fenêtre de 1280x800 : clic sur une action,
# passage de OU à ET, survol, vue d'ensemble, déplacement de la vue, autres exemples.
clic() { xdotool mousemove "$1" "$2"; sleep 0.2; xdotool click 1; sleep 0.8; }
survol() { for d in 0 2 4 6; do xdotool mousemove $(($1 - 6 + d)) "$2"; sleep 0.3; done; sleep 1.5; }
clic 1040 312; photo 1-clic-reconnaissance-interne
clic 145 775; sleep 0.5; photo 2-et-au-lieu-de-ou
survol 610 455; photo 3-survol-corruption
clic 81 82; sleep 0.5; photo 4-vue-ensemble
clic 219 82; sleep 0.5
xdotool mousemove 1000 700; sleep 0.2; xdotool mousedown 1; sleep 0.2
for k in 1 2 3 4 5 6 7 8 9 10; do xdotool mousemove $((1000 - 60 * k)) 700; sleep 0.05; done
xdotool mouseup 1; sleep 1; photo 5-vue-deplacee
clic 145 48; xdotool key Down Return; sleep 1.2; photo 6-club-ebios
clic 145 48; xdotool key Down Return; sleep 1.2; photo 7-exemple-et
