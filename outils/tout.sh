#!/usr/bin/env bash
# La commande unique : reconstruire, tester, capturer.
source "$(dirname "$0")/commun.sh"
"$RACINE/outils/verifier-conformite.sh"
"$RACINE/outils/preparer.sh"
"$RACINE/outils/tester.sh"
# L'écran type (J03), en fenêtre unique : deux tailles, puis un écran à 200 %.
export OUVRIR='EbiosRMFenetre ouvrir: EbiosRMEcranType new' AVANT='PharoLightTheme beCurrent.'
capture() { "$RACINE/outils/capturer.sh" EbiosRMEcranType "$BUILD/captures/ecran-type-$1.png" "$2"; }
SCENARIO="$RACINE/outils/scenarios/ecran-type.sh" capture 1280 1280x800
capture 1920 1920x1080
PPP=192 capture 200pc 2560x1600
# L'annulation (J04), au clavier et à la souris : le parcours échoue si une erreur survient.
OUVRIR='EbiosRMFenetre ouvrir: EbiosRMEcranAnnulation new' SCENARIO="$RACINE/outils/scenarios/annulation.sh" \
  "$RACINE/outils/capturer.sh" EbiosRMEcranAnnulation "$BUILD/captures/annulation.png" 1000x640
# Le radar (J06) : clic, survol, filtre, puis les quatre exemples exportés en PNG.
OUVRIR='EbiosRMFenetre ouvrir: EbiosRMEcranRadar new' SCENARIO="$RACINE/outils/scenarios/radar.sh" \
  "$RACINE/outils/capturer.sh" EbiosRMEcranRadar "$BUILD/captures/radar.png" 1280x800
pharo evaluate "#( #dangerositeInitiale #dangerositeResiduelle #srovParSources #srovParObjectifs ) do: [ :each |
  (EbiosRMRadarDessin radar: (EbiosRMExemplesRadar perform: each)) exporterPng: ('$BUILD/captures/radar-' , each , '.png') asFileReference largeur: 1600 ]"
# La matrice de risque (J07) : glisser à la souris, annuler, rétablir, saisie au tableau, saisie refusée.
OUVRIR='EbiosRMFenetre ouvrir: EbiosRMEcranMatrice new' SCENARIO="$RACINE/outils/scenarios/matrice.sh" \
  "$RACINE/outils/capturer.sh" EbiosRMEcranMatrice "$BUILD/captures/matrice.png" 1280x800
pharo evaluate "(EbiosRMMatriceDessin matrice: EbiosRMMatriceDessinTest guide) exporterPng: '$BUILD/captures/matrice-initiale.png' asFileReference largeur: 1200.
  (EbiosRMMatriceDessin matrice: EbiosRMMatriceDessinTest residuelleDuGuide) exporterPng: '$BUILD/captures/matrice-residuelle.png' asFileReference largeur: 1200"
# Le graphe d'attaque (J08) : clic, OU devenu ET, survol, vue d'ensemble, déplacement, autres exemples.
OUVRIR='EbiosRMFenetre ouvrir: EbiosRMEcranGraphe new' SCENARIO="$RACINE/outils/scenarios/graphe.sh" \
  "$RACINE/outils/capturer.sh" EbiosRMEcranGraphe "$BUILD/captures/graphe.png" 1280x800
pharo evaluate "#( #fiche8 #mairie #avecEt ) do: [ :each |
  (EbiosRMGrapheDessin graphe: (EbiosRMExemplesGraphe perform: each)) exporterPng: ('$BUILD/captures/graphe-' , each , '.png') asFileReference largeur: 2000 ]"
# La saisie du graphe en liste (J09) : ajout d'une action au clavier, rattachement, boucle refusée, annulation.
OUVRIR='EbiosRMFenetre ouvrir: (EbiosRMEcranSaisieGraphe sur: EbiosRMEssaiScenario fiche8)' SCENARIO="$RACINE/outils/scenarios/saisie-graphe.sh" \
  "$RACINE/outils/capturer.sh" EbiosRMEcranSaisieGraphe "$BUILD/captures/saisie-graphe.png" 1280x800
# Le texte mis en forme (J10) : saisie, boutons, export HTML, puis la page vue par un navigateur.
rm -f "$BUILD/image/texte.html"
OUVRIR='EbiosRMFenetre ouvrir: EbiosRMEcranTexte new' SCENARIO="$RACINE/outils/scenarios/texte.sh" \
  "$RACINE/outils/capturer.sh" EbiosRMEcranTexte "$BUILD/captures/texte.png" 1100x520
[ -s "$BUILD/image/texte.html" ] || echec "l'export HTML du texte n'a rien écrit"
if command -v chromium >/dev/null; then
  timeout 60 chromium --headless --no-sandbox --disable-gpu --hide-scrollbars --window-size=560,420 \
    --screenshot="$BUILD/captures/texte-html.png" "file://$BUILD/image/texte.html" >/dev/null 2>&1 \
    || echec "Chromium n'a pas photographié l'export HTML"
else
  echo "Chromium absent : la page HTML n'est pas photographiée."
fi
# Les versions de l'étude (J18) : la question posée à l'ouverture, puis la synthèse.
OUVRIR='EbiosRMFenetre ouvrir: (EbiosRMDemandeVersion on: EbiosRMEssaiModeleEtude exempleVersions)' \
  "$RACINE/outils/capturer.sh" EbiosRMDemandeVersion "$BUILD/captures/version-ouverture.png" 900x560
OUVRIR='EbiosRMFenetre ouvrir: (EbiosRMSyntheseVersions on: EbiosRMEssaiModeleEtude exempleVersions)' \
  "$RACINE/outils/capturer.sh" EbiosRMSyntheseVersions "$BUILD/captures/version-synthese.png" 1200x300
# Les échelles et les valeurs forcées (J22) : retrait d'un niveau utilisé, revenir au calcul, annulation.
OUVRIR='EbiosRMFenetre ouvrir: EbiosRMEssaiEcranValeurs new' SCENARIO="$RACINE/outils/scenarios/valeurs.sh" \
  "$RACINE/outils/capturer.sh" EbiosRMEssaiEcranValeurs "$BUILD/captures/valeurs.png" 1000x680
# Les exports (J11) : rapport HTML en un seul fichier et deux CSV, puis le rapport imprimé en PDF par
# Chromium ; chaque page doit porter la mention de protection, la version et son numéro.
EXPORTS="$BUILD/exports"
rm -rf "$EXPORTS"
pharo evaluate "EbiosRMRapportEssai ecrireDans: '$EXPORTS' asFileReference"
for f in rapport.html actions.csv mesures.csv; do [ -s "$EXPORTS/$f" ] || echec "export absent : $f"; done
if command -v chromium >/dev/null && command -v pdftotext >/dev/null; then
  etape "Impression du rapport"
  timeout 90 chromium --headless --no-sandbox --disable-gpu --no-pdf-header-footer \
    --print-to-pdf="$EXPORTS/rapport.pdf" "file://$EXPORTS/rapport.html" >/dev/null 2>&1 \
    || echec "Chromium n'a pas imprimé le rapport"
  PAGES=$(pdfinfo "$EXPORTS/rapport.pdf" | awk '/^Pages:/ { print $2 }')
  for p in $(seq "$PAGES"); do
    TEXTE=$(pdftotext -f "$p" -l "$p" "$EXPORTS/rapport.pdf" -)
    for attendu in "DIFFUSION RESTREINTE" "version 1.0" "Page $p / $PAGES"; do
      grep -qF "$attendu" <<<"$TEXTE" || echec "page $p du rapport imprimé : « $attendu » manque"
    done
  done
  echo "$PAGES pages, chacune avec la mention, la version et son numéro."
  pdftoppm -r 60 -png "$EXPORTS/rapport.pdf" "$BUILD/captures/rapport-page"
else
  echo "Chromium ou pdftotext absent : le rapport n'est pas imprimé."
fi
# Le moteur d'export (J23) : l'écran d'essai en HTML, CSV et PNG, le tableau filtré sur une phase.
# Imprimé par Chromium, chaque page porte la mention, la version et son numéro ; imprimé comme par
# Firefox (sans cases de marge), chaque page porte l'en-tête de secours, une seule fois.
pharo evaluate "EbiosRMEssaiEcranExport ecrireDans: '$EXPORTS/ecran' asFileReference"
for f in ecran.html ecran-actions.csv ecran-radar.png ecran-graphe.png ecran-firefox.html; do
  [ -s "$EXPORTS/ecran/$f" ] || echec "export de l'écran d'essai absent : $f"
done
head -c 60 "$EXPORTS/ecran/ecran-actions.csv" | grep -q "Mention de protection;DIFFUSION RESTREINTE" \
  || echec "le CSV de l'écran d'essai ne commence pas par la mention"
# Le rapport complet de l'exemple (J54), pour Chromium et comme Firefox l'imprime.
pharo evaluate "| rapport |
  rapport := EbiosRMRapport session: (EbiosRMSession etude: EbiosRMExempleBiotech atelier5 format: EbiosRMFormatEtude new fichier: nil).
  rapport ecrireDans: '$EXPORTS/ecran/etude.html' asFileReference.
  rapport html simulerFirefox; ecrireDans: '$EXPORTS/ecran/etude-firefox.html' asFileReference"
for f in etude.html etude-firefox.html; do [ -s "$EXPORTS/ecran/$f" ] || echec "rapport de l'étude absent : $f"; done
grep -q "^Filtre;Phase = Rentrer" "$EXPORTS/ecran/ecran-actions.csv" || echec "le CSV de l'écran d'essai ne dit pas son filtre"
if command -v chromium >/dev/null && command -v pdftotext >/dev/null; then
  etape "Impression de l'écran d'essai et du rapport de l'étude"
  for nom in ecran ecran-firefox etude etude-firefox; do
    timeout 90 chromium --headless --no-sandbox --disable-gpu --no-pdf-header-footer \
      --print-to-pdf="$EXPORTS/ecran/$nom.pdf" "file://$EXPORTS/ecran/$nom.html" >/dev/null 2>&1 \
      || echec "Chromium n'a pas imprimé $nom.html"
    PAGES=$(pdfinfo "$EXPORTS/ecran/$nom.pdf" | awk '/^Pages:/ { print $2 }')
    for p in $(seq "$PAGES"); do
      TEXTE=$(pdftotext -f "$p" -l "$p" "$EXPORTS/ecran/$nom.pdf" -)
      grep -qF "version 1.0" <<<"$TEXTE" || echec "$nom, page $p : « version 1.0 » manque"
      N=$(grep -o "DIFFUSION RESTREINTE" <<<"$TEXTE" | wc -l)
      if [ "${nom%-firefox}" = "$nom" ]; then
        [ "$N" -eq 2 ] || echec "$nom, page $p : la mention figure $N fois au lieu de 2 (haut et bas)"
        grep -qF "Page $p / $PAGES" <<<"$TEXTE" || echec "$nom, page $p : numéro de page absent"
      else
        [ "$N" -eq 1 ] || echec "$nom, page $p : la mention figure $N fois au lieu d'une"
      fi
    done
    echo "$nom : $PAGES pages, chacune avec la mention et la version."
  done
  pdftoppm -r 60 -png "$EXPORTS/ecran/etude.pdf" "$BUILD/captures/rapport-etude"
  pdftoppm -r 60 -png "$EXPORTS/ecran/ecran-firefox.pdf" "$BUILD/captures/export-firefox-page"
fi
# La boîte d'export de l'écran d'essai : choix du format, puis du tableau.
OUVRIR='EbiosRMFenetre ouvrir: EbiosRMEssaiEcranExport new' SCENARIO="$RACINE/outils/scenarios/export.sh" \
  "$RACINE/outils/capturer.sh" EbiosRMEssaiEcranExport "$BUILD/captures/export.png" 1100x640
# Le moteur d'import (J24) : le CSV exporté ci-dessus, puis un CSV de tableur (Windows-1252) et un JSON,
# chacun avec des erreurs localisées par ligne ; chaque import s'annule d'un seul coup.
pharo evaluate "EbiosRMEssaiEcranImport essayer: '$EXPORTS/ecran/ecran-actions.csv' dans: '$EXPORTS/imports' asFileReference"
RAPPORT="$EXPORTS/imports/rapport.txt"
while IFS= read -r attendu; do
  grep -qxF "$attendu" "$RAPPORT" || echec "import : ligne attendue absente du rapport : $attendu"
done <<'ATTENDU'
ecran-actions.csv : 6 lignes lues : 4 ajoutée(s), 1 mise(s) à jour, 1 déjà présente(s), identique(s).
ecran-actions.csv : après annulation, 3 actions
actions-tableur.csv : 6 lignes lues : 2 ajoutée(s), 1 mise(s) à jour, 3 en erreur, non importée(s).
Ligne 4 : Probabilité : La valeur doit être comprise entre 1 et 4.
Ligne 5 : Action élémentaire : Ce champ est obligatoire.
Ligne 6 : Phase : Valeur attendue parmi : Connaître, Rentrer, Trouver, Exploiter.
actions-tableur.csv : après annulation, 3 actions
actions.json : 3 lignes lues : 2 ajoutée(s), 1 en erreur, non importée(s).
Ligne 3 : Pr : Nombre entier attendu, de 1 à 4.
actions.json : après annulation, 3 actions
ATTENDU
# L'aperçu de l'import du CSV de tableur, la mise à jour choisie, l'import, puis son annulation.
OUVRIR="EbiosRMEssaiEcranImport ouvrirAvecApercuDe: '$EXPORTS/imports/actions-tableur.csv'" SCENARIO="$RACINE/outils/scenarios/import.sh" \
  "$RACINE/outils/capturer.sh" EbiosRMEssaiEcranImport "$BUILD/captures/import.png" 1100x640
# Les études des schémas passés et du schéma courant s'ouvrent toujours (J58).
"$RACINE/outils/essai-format.sh"
# La reprise après un arrêt forcé (J17) : kill -9 pendant la saisie, puis la sauvegarde proposée.
etape "Reprise après arrêt forcé"
"$RACINE/outils/essai-reprise.sh" 5
# Les paquets (J12) : application fermée pour Linux et Windows, puis essai de non-fuite du paquet Linux.
"$RACINE/outils/paquet.sh"
"$RACINE/outils/essai-paquet.sh"
"$RACINE/outils/essai-fenetre.sh"
"$RACINE/outils/essai-verrouillage.sh"
"$RACINE/outils/essai-guide.sh"
"$RACINE/outils/essai-metacello.sh"
etape "Terminé sans erreur"
