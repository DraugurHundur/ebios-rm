# Le paquet Linux décompressé et lancé sous écran virtuel, pour les essais de l'application fermée
# (essai-paquet.sh, recette-atelier1.sh). À inclure avec « source » après commun.sh, avec PREFIXE défini :
# les photos vont dans build/captures/$PREFIXE-*.png.
ARCHIVE=$(ls "$BUILD"/paquets/ebiosrm-*-linux-x86_64.tar.gz 2>/dev/null | head -1)
[ -n "$ARCHIVE" ] || echec "paquet Linux absent : lancer outils/paquet.sh"
T="$(mktemp -d)"
PID_X= PID_WM= PID_APP=
nettoyer() { for p in $PID_APP $PID_WM $PID_X; do kill "$p" 2>/dev/null || true; done; rm -rf "$T"; }
trap nettoyer EXIT
tar -C "$T" -xzf "$ARCHIVE"
APP=$(ls -d "$T"/ebiosrm-*/)
mkdir -p "$T/maison"
EMPREINTE=$(sha256sum "$APP/Pharo.image" | cut -d' ' -f1)
CAPTURES="$BUILD/captures"; mkdir -p "$CAPTURES"; rm -f "$CAPTURES/$PREFIXE"-*.png

Xvfb -displayfd 3 -screen 0 1280x800x24 -nolisten tcp -noreset 3>"$T/ecran" 2>/dev/null &
PID_X=$!
for _ in $(seq 50); do [ -s "$T/ecran" ] && break; sleep 0.1; done
export DISPLAY=":$(cat "$T/ecran")"
clavier_francais
# Le gestionnaire de fenêtres ferme la fenêtre active avec Alt+F4, comme sous Windows.
cat > "$T/openbox.xml" <<XML
<?xml version="1.0" encoding="UTF-8"?>
<openbox_config xmlns="http://openbox.org/3.4/rc">
  <keyboard><keybind key="A-F4"><action name="Close"/></keybind></keyboard>
  <applications><application class="*"><decor>no</decor><maximized>${AGRANDIE:-yes}</maximized></application></applications>
</openbox_config>
XML
openbox --config-file "$T/openbox.xml" >/dev/null 2>&1 &
PID_WM=$!

photo() { import -window root "$CAPTURES/$PREFIXE-$1.png"; }
# Lecture de la sonde ; entre la suppression et le renommage, le fichier manque un instant.
sonde() {
  local v
  for _ in 1 2 3 4 5; do v=$(grep -s "^$1=" "$T/sonde" | cut -d= -f2); [ -n "$v" ] && break; sleep 0.1; done
  echo "$v"
}
lancer() {
  rm -f "$T/sonde"
  ( cd "$APP" && HOME="$T/maison" EBIOSRM_SONDE="$T/sonde" exec env -u XDG_DATA_HOME "$@" ./ebiosrm >"$T/app.log" 2>&1 ) &
  PID_APP=$!
  for _ in $(seq 120); do grep -q "SystemWindow\|FullscreenMorph" "$T/sonde" 2>/dev/null && break; sleep 0.5; done
  grep -q "FullscreenMorph" "$T/sonde" 2>/dev/null || echec "la fenêtre de l'application ne s'ouvre pas"
  sleep 2
}
vivante() { kill -0 "$PID_APP" 2>/dev/null; }
# repond : l'interface avance et rien d'autre que la fenêtre de l'application n'est ouvert.
repond() {
  local avant; avant=$(sonde interface); sleep 1.5
  vivante || echec "$1 : l'application s'est arrêtée"
  [ "$(sonde interface)" -gt "$avant" ] || echec "$1 : l'interface ne répond plus"
  # Un état passager (onglet qui se redessine, message qui se ferme) est admis ; une fenêtre restée ouverte, non.
  local vu
  for _ in $(seq 12); do vu=$(sonde morphes); [ "$vu" = "$BASE" ] && return 0; sleep 0.25; done
  photo echec; echec "$1 : ouvert en plus : $vu"
}
clic() { xdotool mousemove "$1" "$2"; sleep 0.2; xdotool click "${3:-1}"; sleep 0.6; }
touches() { for k in "$@"; do xdotool key "$k"; sleep 0.4; done; }
# Attend que la sonde décrive l'étude comme le motif (expression régulière étendue), 5 s au plus, et dit le temps mis.
etude_attendue() {
  local vu
  local debut=$SECONDS
  for _ in $(seq 20); do vu=$(sonde etude); [[ "$vu" =~ $2 ]] && { echo "  $1 : $((SECONDS - debut)) s"; return 0; }; sleep 0.25; done
  photo echec; echec "$1 : étude « $vu », attendu « $2 »"
}
