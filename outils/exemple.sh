#!/usr/bin/env bash
# Écrit l'exemple biotech du guide (atelier 1, EbiosRMExempleBiotech) dans un fichier .ebiosrm,
# pour les essais sous Windows et les démonstrations.
# Usage : exemple.sh [fichier] (par défaut build/exemples/biotech-atelier1.ebiosrm)
source "$(dirname "$0")/commun.sh"
image_prete
SORTIE="$(realpath -m "${1:-$BUILD/exemples/biotech-atelier1.ebiosrm}")"
etape "Exemple biotech, atelier 1"
pharo evaluate "EbiosRMExempleBiotech ecrireDans: '$SORTIE' asFileReference. 'ok'" >/dev/null
[ -s "$SORTIE" ] || echec "fichier non écrit : $SORTIE"
echo "$SORTIE"
