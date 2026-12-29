#!/usr/bin/env bash
# Prototype de J63 : le scénario opérationnel de l'exemple biotech construit avec une vraie souris (xdotool), dans la
# fenêtre principale ; page 4a remplacée par EbiosRMPageGlisser dans ce processus seulement (l'image n'est pas enregistrée).
# L'application écrit les positions à l'écran dans un fichier, lu par outils/scenarios/glisser.sh.
source "$(dirname "$0")/commun.sh"
export POSITIONS="$BUILD/positions.txt" XDG_DATA_HOME="$BUILD/tests/cible"
rm -f "$POSITIONS"; mkdir -p "$BUILD/captures"
export AVANT="PharoLightTheme beCurrent.
EbiosRMPageScenariosOperationnels class compile: 'activite ^ nil'.
EbiosRMPageGlisser class compile: 'activite ^ ''4a'''."
export OUVRIR="EbiosRMPageGlisser ouvrirPourEssai: '$POSITIONS'"
export SCENARIO="$RACINE/outils/scenarios/glisser.sh"
"$RACINE/outils/capturer.sh" EbiosRMPageGlisser "$BUILD/captures/glisser.png" 1280x800
