# Saisie d'un scénario opérationnel en liste (J09), fenêtre de 1280x800, au clavier et à la souris :
# ajout d'une action après la 12, saisie de ses cellules, rattachement à l'objectif, boucle refusée, annulation.
clic() { xdotool mousemove "$1" "$2"; sleep 0.2; xdotool click 1; sleep 0.8; }
# cellule x y texte : remplace le contenu de la cellule et valide par Entrée.
cellule() { clic "$1" "$2"; xdotool key ctrl+a; xdotool type --delay 80 "$3"; xdotool key Return; sleep 1.2; }
clic 30 296
clic 515 23; photo 1-action-ajoutee
cellule 250 316 "Exfiltration par un second canal chiffré"
cellule 520 316 "e"
cellule 640 316 "11"
cellule 825 316 "2"
cellule 880 316 "2"; photo 2-action-saisie
cellule 640 336 "12, 13, 6, 8"; photo 3-objectif-relie
cellule 640 76 "13"; photo 4-boucle-refusee
clic 30 156; xdotool key ctrl+z; sleep 1.2; photo 5-annule
