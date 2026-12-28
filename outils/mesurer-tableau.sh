#!/usr/bin/env bash
# Mesure la fluidité du tableau de 1 000 lignes (J21) sous écran virtuel, dessin compris :
# défilement, frappe dans la recherche, critère, tri. Usage : mesurer-tableau.sh [largeurxhauteur]
# Variables : PPP=120 simule un écran à 125 % ; RAPIDE=1 mesure l'affichage rapide au lieu du net (rendu arrondi en dessous ou au-dessus, J19).
source "$(dirname "$0")/commun.sh"
TAILLE="${1:-1280x800}"
MESURE="$BUILD/mesures/tableau-${TAILLE}-${PPP:-96}${RAPIDE:+-rapide}.txt"
mkdir -p "$BUILD/mesures"; rm -f "$MESURE"
REGLAGE='EbiosRMRendu rapide: false.'
[ -z "${RAPIDE:-}" ] || REGLAGE='EbiosRMRendu rapide: true.'
export MESURE
export AVANT="PharoLightTheme beCurrent. $REGLAGE"
export OUVRIR="EbiosRMFenetre ouvrir: EbiosRMEcranTableau new. [ 3 seconds wait.
  EbiosRMFenetre executerDansInterface: [ '$MESURE' asFileReference writeStreamDo: [ :s | s nextPutAll: EbiosRMMesureAffichage mesurerTableau ] ] ] fork"
export SCENARIO="$RACINE/outils/scenarios/attendre-mesure.sh"
"$RACINE/outils/capturer.sh" EbiosRMEcranTableau "$BUILD/captures/tableau-mesure.png" "$TAILLE"
cat "$MESURE"
