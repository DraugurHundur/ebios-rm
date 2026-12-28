#!/usr/bin/env bash
# Reconstruit l'image de développement depuis le dépôt et les versions figées.
source "$(dirname "$0")/commun.sh"

etape "Téléchargement et vérification"
telecharger "$PHARO_IMAGE_URL" "$PHARO_IMAGE_SHA256" image.zip
telecharger "$PHARO_VM_LINUX_URL" "$PHARO_VM_LINUX_SHA256" vm-linux.zip

etape "Décompression"
rm -rf "$BUILD/vm" "$BUILD/image"
mkdir -p "$BUILD/vm" "$BUILD/image"
unzip -q "$(en_cache "$PHARO_VM_LINUX_SHA256" vm-linux.zip)" -d "$BUILD/vm"
unzip -q "$(en_cache "$PHARO_IMAGE_SHA256" image.zip)" -d "$BUILD/image"
mv "$BUILD/image/"*.image "$IMAGE"
mv "$BUILD/image/"*.changes "${IMAGE%.image}.changes"

etape "Chargement du code"
pharo evaluate --save "Metacello new
  baseline: 'EbiosRM';
  repository: 'tonel://$RACINE/src';
  load: 'default'.
(Smalltalk globals at: #EbiosRMProduit) titre"

etape "Vérification du chargement"
# Tonel écarte sans rien dire un fichier qu'il ne sait pas lire : la classe
# manque alors à l'image (docs/bugs-amont/008). On vérifie que chaque
# fichier de classe du dépôt a donné sa classe.
noms=$(find "$RACINE/src" \( -name '*.class.st' -o -name '*.trait.st' \) -exec grep -h "^\s*#name : '" {} + \
  | sed "s/.*#name : '\([^']*\)'.*/#\1/" | tr '\n' ' ')
manquantes=$(pharo evaluate "| m | m := #( $noms ) reject: [ :n | Smalltalk hasClassNamed: n ]. m isEmpty ifTrue: [ 'aucune' ] ifFalse: [ ' ' join: m ]" | tr -d "'")
if [ "$manquantes" != "aucune" ]; then
  echo "Classes absentes de l'image (fichier .st illisible ?) : $manquantes" >&2
  exit 1
fi
versions_attendues > "$TEMOIN"
