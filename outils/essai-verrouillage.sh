#!/usr/bin/env bash
# Le déverrouillage de la session de Windows (W4) : Pharo détruit alors la fenêtre et en crée une autre.
# Le même redémarrage est demandé ici au paquet Linux. La nouvelle fenêtre doit garder le titre, l'icône,
# la taille, la place et la taille minimale, et demander avant de fermer une étude modifiée.
source "$(dirname "$0")/commun.sh"
PREFIXE=verrouillage AGRANDIE=no
source "$(dirname "$0")/ecran-paquet.sh"
etape "Fenêtre recréée par Pharo"
fenetre() { xdotool getactivewindow; }
icone() { xprop -id "$1" -notype 32c _NET_WM_ICON | sha256sum | cut -c1-16; }
minimum() { xprop -id "$1" WM_NORMAL_HINTS | sed -n 's/.*minimum size: //p'; }
geometrie() { xdotool getwindowgeometry --shell "$1" | grep -E '^(X|Y|WIDTH|HEIGHT)=' | paste -sd ' '; }
etat() { echo "titre « $(xdotool getwindowname "$1") » ; icône $(icone "$1") ; minimum $(minimum "$1") ; $(geometrie "$1")"; }
lancer env
A=$(fenetre)
xdotool windowsize "$A" 1100 690; xdotool windowmove "$A" 60 40; sleep 1.5
# La souris hors de la fenêtre : aucune bulle d'aide ne s'ouvre pendant l'essai.
xdotool mousemove 1270 790; sleep 1
BASE=$(sonde morphes)
touches ctrl+n; sleep 1
xdotool type --delay 60 "Essai"; touches Tab; sleep 1
AVANT=$(etat "$A")
touch "$T/redemarrer"
# Le numéro de la fenêtre active change, puis reste le même pendant une seconde et demie.
B= STABLE=0
for _ in $(seq 60); do
  sleep 0.25; C=$(fenetre 2>/dev/null) || C=
  if [ -n "$C" ] && [ "$C" != "$A" ] && [ "$C" = "$B" ]; then STABLE=$((STABLE + 1)); else STABLE=0; fi
  B="$C"; [ "$STABLE" -lt 6 ] || break
done
[ "$STABLE" -ge 6 ] || { photo echec; echec "la fenêtre n'a pas été recréée"; }
sleep 1
APRES=$(etat "$B")
photo apres
[ "$APRES" = "$AVANT" ] || echec "la nouvelle fenêtre diffère :
  avant : $AVANT
  après : $APRES"
repond "après le redémarrage"
touches alt+F4; sleep 1.5
photo fermeture
vivante || echec "la fermeture quitte sans demander d'enregistrer"
[ "$(sonde morphes)" != "$BASE" ] || echec "aucune question à la fermeture"
echo "Fenêtre recréée à l'identique ; la fermeture demande toujours d'enregistrer."
echo "  $APRES"
