# Fonctions partagées par les scripts. À inclure avec « source ».
set -euo pipefail
RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$RACINE/build"
CACHE="$BUILD/cache"
IMAGE="$BUILD/image/EbiosRM.image"
PHARO="$BUILD/vm/pharo"
source "$RACINE/outils/versions.env"

etape() { printf '\n== %s\n' "$*"; }
echec() { printf 'ÉCHEC : %s\n' "$*" >&2; exit 1; }

# telecharger <url> <empreinte sha256> <nom dans le cache>
# Le nom contient l'empreinte : changer de version ne réutilise jamais une ancienne archive.
en_cache() { echo "$CACHE/${1:0:12}-$2"; }
telecharger() {
  local cible; cible="$(en_cache "$2" "$3")"
  mkdir -p "$CACHE"
  if [ ! -f "$cible" ]; then
    curl -fsSL --retry 3 -o "$cible.partiel" "$1" || echec "téléchargement de $1"
    mv "$cible.partiel" "$cible"
  fi
  echo "$2  $cible" | sha256sum --check --quiet - || echec "empreinte inattendue pour $3"
}

# Pharo écrit PharoDebug.log dans le dossier courant : on se place dans build/.
pharo() { cd "$BUILD" && "$PHARO" --headless "$IMAGE" --no-default-preferences "$@"; }

# Le témoin, écrit en fin de préparation, dit avec quelles versions l'image a été construite.
TEMOIN="$BUILD/image/versions"
versions_attendues() { echo "$PHARO_IMAGE_SHA256 $PHARO_VM_LINUX_SHA256"; }
image_prete() {
  [ -f "$IMAGE" ] || echec "image absente : lancer outils/preparer.sh"
  [ "$(cat "$TEMOIN" 2>/dev/null)" = "$(versions_attendues)" ] \
    || echec "image périmée ou incomplète : lancer outils/preparer.sh"
}

# Clavier français de l'écran virtuel ($DISPLAY). Xvfb doit être lancé avec -noreset : sinon il se
# réinitialise dès que setxkbmap se termine, et le clavier redevient américain. xdotool branchait alors
# chaque lettre accentuée sur une touche fictive, aussitôt débranchée : elle se perdait quand
# l'application était occupée (J09 à J50, docs/bugs-amont/009). Les caractères que ce clavier n'a pas
# (ou seulement avec AltGr) reçoivent une touche libre, une fois pour toutes.
clavier_francais() {
  setxkbmap fr
  xmodmap -e "keycode 97 = Eacute" -e "keycode 93 = oe" -e "keycode 103 = guillemotleft" \
    -e "keycode 120 = guillemotright" -e "keycode 132 = rightarrow"
  setxkbmap -query | grep -q "layout: *fr" || echec "clavier français absent de l'écran virtuel"
}
