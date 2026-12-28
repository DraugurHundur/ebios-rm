#!/usr/bin/env bash
# Suit le README (« Lancer depuis une image Pharo », J57) : ses commandes, lues dans le fichier, sont exécutées dans une
# image Pharo 14 neuve. L'application doit s'ouvrir, et la croix de sa fenêtre demander quoi faire des modifications.
# Le clone du dépôt est remplacé par une copie des sources présentes. Photos : build/captures/metacello-*.png.
source "$(dirname "$0")/commun.sh"
T="$(mktemp -d)"; PID_X= PID_WM= PID_P=
nettoyer() { for p in $PID_P $PID_WM $PID_X; do kill "$p" 2>/dev/null || true; done; rm -rf "$T"; }
trap nettoyer EXIT
bloc() { awk -v n="$1" '/^ *```smalltalk/ { i++; dedans = (i == n); next } /^ *```/ { dedans = 0 } dedans' "$RACINE/README.md"; }
etape "Image neuve, chargement par Metacello"
mkdir -p "$T/clone" "$T/maison" "$BUILD/captures"; cp -r "$RACINE/src" "$T/clone/"
unzip -q "$(en_cache "$PHARO_IMAGE_SHA256" image.zip)" -d "$T/image"
mv "$T"/image/*.image "$T/image/Pharo.image"; mv "$T"/image/*.changes "$T/image/Pharo.changes"
export HOME="$T/maison"; cd "$T/image"
CHARGER=$(bloc 1 | sed "s#/chemin/du/clone#$T/clone#"); OUVRIR=$(bloc 2)
[[ "$CHARGER" == *"$T/clone/src"* && "$OUVRIR" == *EbiosRMFenetrePrincipale* ]] || echec "commandes introuvables dans le README"
VU=$("$PHARO" --headless Pharo.image eval --save "$CHARGER ((PackageOrganizer default packages select: [ :p | p name beginsWith: 'EbiosRM-' ]) collect: [ :p | p name ]) size" 2>/dev/null | tail -1)
[ "$VU" = 6 ] || echec "paquets chargés : $VU au lieu de 6"
etape "Ouverture"
Xvfb -displayfd 3 -screen 0 1280x800x24 -nolisten tcp -noreset 3>"$T/ecran" 2>/dev/null & PID_X=$!
for _ in $(seq 50); do [ -s "$T/ecran" ] && break; sleep 0.1; done
export DISPLAY=":$(cat "$T/ecran")"; clavier_francais
openbox --config-file "$RACINE/outils/openbox.xml" >/dev/null 2>&1 & PID_WM=$!
# Depuis le processus de l'interface, comme un Playground.
cat > "$T/ouvrir.st" <<ST
UIManager default defer: [ $OUVRIR ].
[ [ (Delay forMilliseconds: 300) wait.
  '$T/etat' asFileReference ensureDelete; writeStreamDo: [ :s | World systemWindows do: [ :w | s nextPutAll: w label asString; nextPutAll: ' | ' ] ] ] repeat ] fork.
ST
"$PHARO" Pharo.image --interactive --no-default-preferences st --no-source "$T/ouvrir.st" >"$T/log" 2>&1 & PID_P=$!
photo() { import -window root "$BUILD/captures/metacello-$1.png"; }
fenetres() { for _ in $(seq 60); do grep -q "$1" "$T/etat" 2>/dev/null && return 0; sleep 0.5; done; photo echec; echec "attendu « $1 », ouvert : $(cat "$T/etat" 2>/dev/null)"; }
fenetres "EBIOS RM"; sleep 2; photo ouverte
xdotool key ctrl+n; sleep 1.5; fenetres "Nouvelle étude.*EBIOS RM\|Nouvelle .tude"
xdotool key ctrl+a; xdotool type --delay 60 "Essai"; xdotool key Return; sleep 1
read -r X Y <<<"${CROIX:-1264 31}"; xdotool mousemove "$X" "$Y" click 1; sleep 1.5; photo croix
fenetres "Essai"; [ "$(tr -cd '|' < "$T/etat" | wc -c)" -ge 3 ] || echec "la croix n'a rien demandé : $(cat "$T/etat")"
kill -0 "$PID_P" || echec "Pharo s'est arrêté"
etape "Le README se suit sans écart"
