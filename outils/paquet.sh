#!/usr/bin/env bash
# Fabrique les paquets de l'application fermée (J12), pour Linux et Windows, dans build/paquets/ :
#   ebiosrm-<version>-linux-x86_64.tar.gz et ebiosrm-<version>-windows-x86_64.zip, avec leurs sommes SHA-256.
# L'image livrée est une copie de l'image de développement, fermée par EbiosRMDeploiement puis enregistrée.
# Usage : paquet.sh [classe de la fenêtre] (EbiosRMFenetrePrincipale par défaut).
# Les tests et les prototypes de la phase 1 en sont retirés (J54).
source "$(dirname "$0")/commun.sh"
image_prete
APPLICATION="${1:-EbiosRMFenetrePrincipale}"
SORTIE="$BUILD/paquets"
TRAVAIL="$SORTIE/travail"
rm -rf "$SORTIE"
mkdir -p "$TRAVAIL/image"

etape "Image fermée sur $APPLICATION"
cp "$IMAGE" "$TRAVAIL/image/Pharo.image"
cp "${IMAGE%.image}.changes" "$TRAVAIL/image/Pharo.changes"
cp "$BUILD"/image/*.sources "$TRAVAIL/image/"
# L'image fermée se dit toujours interactive : « evaluate » ne la quitterait plus, elle s'enregistre et quitte d'elle-même.
( cd "$TRAVAIL/image" && timeout 120 "$PHARO" --headless Pharo.image --no-default-preferences evaluate \
    "EbiosRMDeploiement fermerSur: #$APPLICATION.
     EbiosRMDeploiement retirerLeDeveloppement.
     (EbiosRMDeploiement estFerme and: [ (Smalltalk globals includesKey: #$APPLICATION) and: [ EbiosRMDeploiement paquetsDeDeveloppement isEmpty ] ]) ifTrue: [ Stdio stdout nextPutAll: 'IMAGE-FERMEE'; lf; flush ].
     Smalltalk snapshot: true andQuit: true" ) | grep -q IMAGE-FERMEE \
  || echec "l'image n'a pas été fermée, ou $APPLICATION est une classe de test ou de prototype, absente du paquet"
rm -rf "$TRAVAIL/image/pharo-local"
# L'exemple du guide, livré avec l'application (J55) : menu « Aide > Ouvrir l'étude d'exemple ».
mkdir "$TRAVAIL/exemples"
EXEMPLE="$TRAVAIL/exemples/exemple-biotechnologie.ebiosrm"
pharo evaluate "EbiosRMExempleBiotech ecrireAtelier5Dans: '$EXEMPLE' asFileReference. 'ok'" >/dev/null
[ -s "$EXEMPLE" ] || echec "étude d'exemple absente"
VERSION=$(pharo evaluate "EbiosRMProduit version" | tr -d "'\r\n")

# Le guide d'utilisation (J57), en un seul fichier : menu « Aide > Guide d'utilisation ».
command -v pandoc >/dev/null || echec "pandoc absent : il écrit le guide d'utilisation"
mkdir "$TRAVAIL/guide"
( cd "$RACINE/docs/guide" && pandoc guide.md --standalone --embed-resources --toc --toc-depth=2 -V toc-title="Sommaire" \
    --css style.css --metadata date="Version $VERSION" -o "$TRAVAIL/guide/guide.html" ) || echec "guide non écrit"
[ "$(grep -c 'data:image/png' "$TRAVAIL/guide/guide.html")" -ge 1 ] || echec "images absentes du guide"

# Les licences (J58) : la nôtre, celles des bibliothèques, et les mentions de Pharo lues dans son image.
cp -r "$RACINE/licences" "$TRAVAIL/licences"
cp "$RACINE/LICENSE" "$TRAVAIL/licences/LICENSE"
pharo evaluate "'$TRAVAIL/licences/pharo-image.txt' asFileReference writeStreamDo: [ :f | f nextPutAll: (Smalltalk licenseString copyReplaceAll: String cr with: String lf) ]. 'ok'" >/dev/null
grep -q famfamfam "$TRAVAIL/licences/pharo-image.txt" || echec "mentions de Pharo absentes"
# Bibliothèques de Git, de chiffrement et d'essai : l'application ne s'en sert pas, et leurs versions ne sont plus corrigées.
# HarfBuzz, SDL 3 et le bzip2 de Linux (J59) : aucune autre bibliothèque ne les appelle, et rien dans l'image.
alleger() { find "$1" \( -iname 'libgit2*' -o -iname 'libssh2*' -o -iname 'libssl*' -o -iname 'libcrypto*' -o -iname '*SqueakSSL*' -o -iname '*TestLibrary*' -o -name '*.dll.a' -o -iname 'libharfbuzz*' -o -iname 'SDL3*' -o -name 'libbz2.so*' \) -delete; }

etape "Paquet Linux"
NOM_LINUX="ebiosrm-$VERSION-linux-x86_64"
L="$TRAVAIL/$NOM_LINUX"
mkdir -p "$L/vm"
cp -r "$BUILD/vm/bin" "$BUILD/vm/lib" "$BUILD/vm/pharo" "$L/vm/"
cp "$TRAVAIL"/image/Pharo.* "$TRAVAIL"/image/*.sources "$L/"
alleger "$L/vm"
cp -r "$TRAVAIL/exemples" "$TRAVAIL/guide" "$TRAVAIL/licences" "$L/"
cat > "$L/ebiosrm" <<'SH'
#!/bin/sh
# Lance EBIOS RM. Les journaux d'erreurs vont dans ~/.local/share/EbiosRM.
ICI="$(cd "$(dirname "$0")" && pwd)"
cd "$ICI" && exec ./vm/pharo Pharo.image
SH
chmod +x "$L/ebiosrm"
tar -C "$TRAVAIL" -czf "$SORTIE/$NOM_LINUX.tar.gz" "$NOM_LINUX"

etape "Paquet Windows"
NOM_WINDOWS="ebiosrm-$VERSION-windows-x86_64"
telecharger "$PHARO_VM_WINDOWS_URL" "$PHARO_VM_WINDOWS_SHA256" vm-windows.zip
W="$TRAVAIL/$NOM_WINDOWS"
mkdir -p "$W"
# Archive téléchargée : dépliée par Python isolé, dans son propre dossier.
python3 -I -c 'import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])' \
  "$(en_cache "$PHARO_VM_WINDOWS_SHA256" vm-windows.zip)" "$W"
[ -f "$W/Pharo.exe" ] || echec "Pharo.exe absent de la machine virtuelle Windows"
cp "$TRAVAIL"/image/Pharo.* "$TRAVAIL"/image/*.sources "$W/"
alleger "$W"
cp -r "$TRAVAIL/exemples" "$TRAVAIL/guide" "$TRAVAIL/licences" "$W/"
# La machine virtuelle ouvre Pharo.image, à côté d'elle, quand on la lance sans argument.
mv "$W/Pharo.exe" "$W/EBIOS RM.exe"
mv "$W/Pharo.exe.manifest" "$W/EBIOS RM.exe.manifest"
# Son icône et ses propriétés : sans cela, l'Explorateur et le gestionnaire des tâches montrent « Pharo Virtual Machine » (W3).
mkdir "$TRAVAIL/icones"
pharo evaluate "#( 16 32 48 128 256 ) do: [ :c |
  ('$TRAVAIL/icones/' , c printString , '.bgra') asFileReference binaryWriteStreamDo: [ :f | f nextPutAll: (EbiosRMIcone pixels: c) ] ]. 'ok'" >/dev/null
python3 -I "$RACINE/outils/identite-windows.py" "$W/EBIOS RM.exe" "$TRAVAIL/icones" "$VERSION" || echec "icône du programme Windows non remplacée"
# La variante console sert au développement : elle n'a pas sa place dans une application fermée.
rm -f "$W/PharoConsole.exe" "$W/PharoConsole.exe.manifest"
{ printf '\xEF\xBB\xBF'; printf '%s\r\n' "EBIOS RM $VERSION" "" "Guide d'utilisation : guide\\guide.html, aussi dans le menu Aide de l'application." \
  "Licences : dossier licences." "" \
  "Lancer : double-cliquer sur « EBIOS RM.exe »." "" \
  "Au premier lancement, Windows peut afficher « Windows a protégé votre ordinateur » :" \
  "le programme n'est pas encore signé. Cliquer « Informations complémentaires »," \
  "puis « Exécuter quand même ». Si ce bouton reste sans effet, fermer la fenêtre et" \
  "relancer. Ce premier lancement peut prendre une minute (analyse de l'antivirus) ;" \
  "les suivants sont immédiats." "" \
  "Journal des erreurs : %LOCALAPPDATA%\\EbiosRM\\journal.log"; } > "$W/LISEZMOI.txt"
( cd "$TRAVAIL" && zip -qr "$SORTIE/$NOM_WINDOWS.zip" "$NOM_WINDOWS" )

( cd "$SORTIE" && sha256sum ./*.tar.gz ./*.zip > SHA256SUMS )
rm -rf "$TRAVAIL"
etape "Bibliothèques livrées"
python3 -I "$RACINE/outils/verifier-dependances.py" inventaire || echec "les paquets ne correspondent pas à outils/dependances.json"
etape "Paquets prêts"
ls -l "$SORTIE"
cat "$SORTIE/SHA256SUMS"
