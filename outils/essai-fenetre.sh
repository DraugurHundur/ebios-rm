#!/usr/bin/env bash
# La taille et la place de la fenêtre sont reprises d'un lancement à l'autre (J56, W4), dans le paquet Linux.
source "$(dirname "$0")/commun.sh"
PREFIXE=fenetre AGRANDIE=no
source "$(dirname "$0")/ecran-paquet.sh"
etape "Taille de la fenêtre gardée"
geometrie() { xdotool getwindowgeometry --shell "$(xdotool getactivewindow)" | sed -n 's/^\(X\|Y\|WIDTH\|HEIGHT\)=//p' | paste -sd ' '; }
placer() { local f; f=$(xdotool getactivewindow); xdotool windowsize "$f" "$3" "$4"; xdotool windowmove "$f" "$1" "$2"; sleep 1.5; }
quitter() {
  touches ctrl+q
  for _ in $(seq 40); do vivante || break; sleep 0.25; done
  vivante && { photo echec; echec "Ctrl+Q ne quitte pas"; }
  return 0
}
lancer env
placer 120 70 1100 690
AVANT=$(geometrie)
[[ "$AVANT" =~ ^12[0-4]\ 7[0-4]\ 1100\ 690$ ]] || echec "fenêtre placée : $AVANT"
quitter
lancer env
APRES=$(geometrie)
photo gardee
[ "$APRES" = "$AVANT" ] || echec "fenêtre au second lancement : $APRES au lieu de $AVANT"
echo "Taille et place gardées d'un lancement à l'autre : $APRES."
# Une fenêtre qui dépassait de l'écran (1 280 x 800) y est ramenée.
placer 400 300 1100 690
quitter
lancer env
APRES=$(geometrie)
photo ramenee
[[ "$APRES" =~ ^1(7[5-9]|80)\ 1(0[5-9]|10)\ 1100\ 690$ ]] || echec "fenêtre ramenée dans l'écran : $APRES au lieu de 180 110 1100 690, à la bordure près"
echo "Fenêtre ramenée dans l'écran : $APRES."
