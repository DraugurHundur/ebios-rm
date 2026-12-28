#!/usr/bin/env bash
# Ouvre un présentateur Spec sous écran virtuel et en fait une capture.
# Usage : capturer.sh <ClassePresentateur> <fichier.png> [largeurxhauteur]
# Variables : PPP=192 simule un écran à 200 % ; AVANT='code Pharo' s'exécute avant l'ouverture ;
# OUVRIR='expression Pharo' remplace l'ouverture ordinaire, par exemple en fenêtre unique.
# SANS_GESTIONNAIRE=1 laisse la fenêtre redimensionnable par xdotool.
# SCENARIO=<script bash> pilote la fenêtre (xdotool, fonction photo <nom>) avant la capture finale.
# CLAVIER=us change la disposition du clavier (« fr » par défaut).
source "$(dirname "$0")/commun.sh"
image_prete
CLASSE="${1:?classe du présentateur}"
SORTIE="$(realpath -m "${2:?fichier png}")"
TAILLE="${3:-1280x800}"
ATTENTE="${ATTENTE:-60}"
[ -z "${SCENARIO:-}" ] || SCENARIO="$(realpath "$SCENARIO")"
TEMP="$(mktemp -d)"
PID_X= PID_WM= PID_PHARO=
nettoyer() {
  for p in $PID_PHARO $PID_WM $PID_X; do kill "$p" 2>/dev/null || true; done
  [ -n "${GARDER:-}" ] && cp "$TEMP"/*.log "$BUILD/" ; rm -rf "$TEMP"
}
trap nettoyer EXIT

rm -f "$SORTIE" # une capture ratée ne doit pas laisser l'ancienne
etape "Capture de $CLASSE en $TAILLE"
Xvfb -displayfd 3 -screen 0 "${TAILLE}x24" -dpi "${PPP:-96}" -nolisten tcp -noreset 3>"$TEMP/ecran" 2>"$TEMP/xvfb.log" &
PID_X=$!
for _ in $(seq 50); do [ -s "$TEMP/ecran" ] && break; sleep 0.1; done
[ -s "$TEMP/ecran" ] || echec "Xvfb ne démarre pas"
export DISPLAY=":$(cat "$TEMP/ecran")"
# Disposition du clavier de l'écran virtuel (CLAVIER, « fr » par défaut). Sans elle, xdotool
# remappe une touche à la volée pour chaque lettre accentuée, et une lettre se perd parfois.
if [ "${CLAVIER:-fr}" = fr ]; then clavier_francais; else setxkbmap "$CLAVIER"; fi
if [ -z "${SANS_GESTIONNAIRE:-}" ]; then
  openbox --config-file "$RACINE/outils/openbox.xml" >/dev/null 2>&1 &
  PID_WM=$!
fi

cd "$BUILD"
# L'image signale elle-même que la fenêtre est affichée : pas d'attente au hasard.
MAXIMISER='World defer: [ fenetre maximize ].'
[ -z "${OUVRIR:-}" ] || MAXIMISER=
# Toute construction de fenêtre passe par le processus d'interface (voir EbiosRMFenetre).
cat > "$TEMP/ouvrir.st" <<ST
| fenetre |
World systemWindows do: [ :each | each delete ].
${AVANT:-}
[ [ | debogueur |
  debogueur := World systemWindows detect: [ :w | (w model respondsTo: #presenter) and: [ w model presenter isKindOf: StDebugger ] ] ifNone: [ nil ].
  debogueur ifNotNil: [
    '$TEMP/erreur' asFileReference ensureDelete; writeStreamDo: [ :s | s nextPutAll: debogueur label asString ] ].
  300 milliSeconds wait ] repeat ] fork.
fenetre := ${OUVRIR:-EbiosRMFenetre executerDansInterface: [ $CLASSE new open ]}.
[ 1 second wait.
  $MAXIMISER
  1 second wait.
  '$TEMP/pret' asFileReference writeStreamDo: [ :s | s nextPutAll: 'ok' ] ] fork.
ST
# Sans --interactive, la machine virtuelle n'ouvre aucune fenêtre.
"$PHARO" "$IMAGE" --interactive --no-default-preferences st --no-source "$TEMP/ouvrir.st" >"$TEMP/pharo.log" 2>&1 &
PID_PHARO=$!
for _ in $(seq $((ATTENTE * 5))); do
  [ -s "$TEMP/pret" ] && break
  kill -0 "$PID_PHARO" 2>/dev/null || { cat "$TEMP/pharo.log" >&2; echec "Pharo s'est arrêté"; }
  sleep 0.2
done
if [ ! -s "$TEMP/pret" ]; then
  # Échec rare, vu une fois en J05 et non reproduit : garder de quoi le comprendre.
  import -window root "$BUILD/echec-capture.png" || true
  kill -USR1 "$PID_PHARO" 2>/dev/null && sleep 2 # la machine virtuelle écrit ses piles d'appels
  cp "$TEMP/pharo.log" "$BUILD/echec-capture.log"
  cat "$TEMP/pharo.log" >&2
  echec "fenêtre absente après $ATTENTE s ; voir build/echec-capture.*"
fi
sleep 1
mkdir -p "$(dirname "$SORTIE")"
photo() { import -window root "${SORTIE%.png}-$1.png"; }
if [ -n "${SCENARIO:-}" ]; then source "$SCENARIO"; fi
import -window root "$SORTIE"
# Une erreur pendant l'affichage ou le parcours ouvre un débogueur : la capture ne vaut rien.
[ ! -s "$TEMP/erreur" ] || echec "erreur dans l'application : $(head -1 "$TEMP/erreur")"
[ "$(identify -format %k "$SORTIE")" -gt 10 ] || echec "capture vide ou uniforme"
echo "$SORTIE"
