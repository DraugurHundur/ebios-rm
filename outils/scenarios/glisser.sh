# Scénario de outils/essai-glisser.sh : 12 actions déposées, 13 liens et 3 liens vers l'objectif tirés, puis annuler,
# rétablir, changer de phase, refuser une boucle, retirer un lien, et saisir dans le tableau.
lire() { local v; for _ in $(seq 25); do v=$(grep -s -m1 "^$1=" "$POSITIONS" | cut -d= -f2- || true); [ -n "$v" ] && break; sleep 0.1; done; echo "$v"; }
# attendre <clé> <valeur> : jusqu'à 4 s.
attendre() { local v; for _ in $(seq 40); do v=$(lire "$1"); [ "$v" = "$2" ] && return 0; sleep 0.1; done; photo echec; echec "$1 : « $v » au lieu de « $2 » (aide : $(lire aide))"; }
point() { local v; v=$(lire "$1"); [ -n "$v" ] || { photo echec; echec "$1 absent de l'écran"; }; echo "$v"; }
# Un vrai glisser : appui, trajet en plusieurs pas, relâchement.
glisser() {
  local x1=$1 y1=$2 x2=$3 y2=$4 i
  xdotool mousemove "$x1" "$y1"; sleep 0.1; xdotool mousedown 1; sleep 0.1
  for i in 1 2 3 4 5 6 7 8; do xdotool mousemove $((x1 + (x2 - x1) * i / 8)) $((y1 + (y2 - y1) * i / 8)); sleep 0.04; done
  sleep 0.1; [ -z "${PENDANT:-}" ] || photo "$PENDANT"
  xdotool mouseup 1; sleep 0.5
}
clic() { xdotool mousemove "$1" "$2"; sleep 0.2; xdotool click 1; sleep 0.5; }
# deposer <AE> <colonne> : fait défiler la palette jusqu'à l'élément.
deposer() {
  local n=$(($(lire actions) + 1)) p b
  read -r x y <<<"$(point palette)"; xdotool mousemove "$x" "$y"
  xdotool click --repeat 12 --delay 20 4; sleep 0.3
  for _ in $(seq 12); do p=$(grep -s -m1 "^palette-$1=" "$POSITIONS" | cut -d= -f2 || true); [ -n "$p" ] && break; xdotool click 5; sleep 0.35; done
  [ -n "$p" ] || { photo echec; echec "$1 absent de la palette"; }
  b=$(point "bande-$2")
  # shellcheck disable=SC2086
  glisser $p $b
  attendre actions "$n"; sleep 0.5
}
relier() { # <numéro> <numéro ou objectif> <liens attendus>
  # shellcheck disable=SC2046
  glisser $(point "poignee-$1") $(point "boite-$2"); attendre liens "$3"; sleep 0.5
}
PENDANT=1-depot deposer AE1 1
deposer AE3 1; deposer AE10 2; deposer AE5 2; deposer AE6 2; deposer AE4 2; deposer AE4 2; deposer AE11 2
deposer AE15 3; deposer AE18 3; deposer AE21 4; deposer AE21 4
xdotool mousemove 900 760; photo 2-actions
n=0
for l in "1 3" "1 4" "1 5" "1 6" "2 7" "7 8" "3 9" "4 9" "5 9" "9 10" "10 11" "11 12" "6 objectif" "8 objectif" "12 objectif"; do
  n=$((n + 1)); [ "$l" != "3 9" ] || PENDANT=3-lien
  # shellcheck disable=SC2086
  relier $l $n; PENDANT=
done
photo 4-graphe
[ "$(lire precedents)" = "|||1|1|1|1|2|7|3, 4, 5|9|10|11" ] || echec "liens : $(lire precedents)"
xdotool key ctrl+z; attendre liens 14; xdotool key ctrl+y; attendre liens 15; sleep 0.5
# shellcheck disable=SC2046
PENDANT=5-refus glisser $(point poignee-12) $(point boite-9); attendre liens 15
[[ "$(lire aide)" == *boucle* ]] || echec "refus attendu : $(lire aide)"
# shellcheck disable=SC2046
clic $(point lien-8); sleep 0.3; photo 6-lien-choisi
xdotool key Delete; attendre liens 14; xdotool key ctrl+z; attendre liens 15; sleep 0.5
# shellcheck disable=SC2046
glisser $(point boite-2) $(point bande-3); attendre phases "1,3,2,2,2,2,2,2,3,3,4,4"
xdotool key ctrl+z; attendre phases "1,1,2,2,2,2,2,2,3,3,4,4"; sleep 0.5
photo 7-fin
echo "Exemple biotech construit à la souris : $(lire actions) actions, $(lire liens) liens"
