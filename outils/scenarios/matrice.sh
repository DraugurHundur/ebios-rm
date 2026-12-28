# Parcours de la matrice de risque (J07), fenêtre de 1280x800 : glisser à la souris, annuler, rétablir,
# saisie dans le tableau, saisie refusée, lâcher hors de la matrice.
clic() { xdotool mousemove "$1" "$2"; sleep 0.2; xdotool click 1; sleep 0.8; }
# glisser x1 y1 x2 y2 [photo pendant le glisser] : bouton enfoncé, dix pas, puis lâché.
glisser() {
  xdotool mousemove "$1" "$2"; sleep 0.3; xdotool mousedown 1; sleep 0.2
  for k in 1 2 3 4 5 6 7 8 9 10; do
    xdotool mousemove $(($1 + ($3 - $1) * k / 10)) $(($2 + ($4 - $2) * k / 10)); sleep 0.05
  done
  sleep 0.4; [ -z "${5:-}" ] || photo "$5"
  xdotool mouseup 1; sleep 1.2
}
glisser 1036 466 916 472 1-pendant-glisser; photo 2-R1-reevalue
xdotool key ctrl+z; sleep 1; photo 3-annule
xdotool key ctrl+y; sleep 1; photo 4-retabli
clic 1110 118; xdotool type --delay 60 "2"; xdotool key Return; sleep 1.2; photo 5-saisie-R3
clic 1220 98; xdotool type --delay 60 "7"; xdotool key Return; sleep 1.2; photo 6-saisie-refusee
glisser 796 402 760 760; photo 7-lache-hors-matrice
