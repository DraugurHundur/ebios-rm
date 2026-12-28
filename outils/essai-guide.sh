#!/usr/bin/env bash
# Suit le chapitre 3 du guide d'utilisation (docs/guide/guide.md, J57) dans le paquet Linux, avec les gestes qu'il
# décrit : souris, texte, Entrée, Tab. L'étude obtenue doit être celle que le guide annonce. Les photos
# build/captures/guide-*.png servent d'images au guide (outils/essai-guide.sh images les y copie).
# ARRET=1 à 6 : s'arrêter après cette étape.
source "$(dirname "$0")/commun.sh"
PREFIXE=guide
source "$(dirname "$0")/ecran-paquet.sh"
source "$(dirname "$0")/saisie.sh"
mkdir -p "$T/maison/Documents"
arret() { photo "etape-$1"; [ "${ARRET:-}" != "$1" ] || { echo "Arrêt après l'étape $1"; exit 0; }; }
valide() { taper "$1"; touches Return; sleep 0.6; }
cellule() { clic "$1" "$2"; touches ctrl+a; valide "$3"; }

# Un faux navigateur note l'adresse demandée par « Aide > Guide d'utilisation ».
mkdir "$T/bin"; printf '#!/bin/sh\necho "$1" > "%s/adresse"\n' "$T" > "$T/bin/xdg-open"; chmod +x "$T/bin/xdg-open"
lancer env PATH="$T/bin:$PATH"
photo accueil
etape "Le guide, depuis le menu Aide"
clic 310 12; sleep 0.6; photo menu-aide; clic 340 32; sleep 1.5; photo guide-ouvert
python3 -I - "$(cat "$T/adresse")" <<'PY' || echec "le menu Aide n'ouvre pas le guide"
import sys, urllib.parse, urllib.request
page = urllib.request.urlopen(sys.argv[1]).read().decode()
assert "Votre première étude" in page and page.count("data:image/png") >= 5, "page incomplète"
print("Guide ouvert : %d Ko, images comprises." % (len(page) // 1024))
PY
touches Return; sleep 0.5
etape "Étape 1 – Créer l'étude"
clic 520 126; sleep 1
touches ctrl+a; valide "Boutique en ligne"
clic 900 178; valide "restreinte"
touches ctrl+s; sleep 1.2; touches Return
etude_attendue "étude enregistrée" '^1a\|Boutique en ligne\|1\.0\|Diffusion restreinte\|false\|.*/Documents/Boutique en ligne\.ebiosrm$'
arret 1

etape "Étape 2 – Dire ce qui compte"
page 132; clic 548 121; sleep 0.5
clic 500 152; taper "Vente en ligne"; touches Tab; valide "Processus"
clic 655 121; sleep 0.5; clic 500 152; valide "Site de vente"
page 153; clic 549 122; valide "Site indisponible plusieurs jours"
photo avant-cellules
cellule 500 280 VM1
cellule 1035 280 3
photo evenement
arret 2

etape "Étape 3 – Choisir qui pourrait attaquer"
page 216; clic 500 151; taper "Rançonneur"; touches Tab; valide "Groupe criminel"
clic 593 121; sleep 0.5; clic 520 151; valide "Obtenir une rançon en bloquant le site"
page 237; photo 2b
cellule 760 240 Importante; cellule 860 240 Significative; cellule 950 240 Significative
photo 2b-fait
page 258; clic 560 151; sleep 0.8; photo couple
arret 3

etape "Étape 4 – Raconter l'attaque"
page 321; clic 500 151; taper "Blocage du site contre rançon"; touches Tab; valide "OV1"
clic 568 121; sleep 0.5; clic 520 151; valide "Attaque directe du site"
clic 500 515; valide "Chiffrement des serveurs du site"
photo 3b-evenement
cellule 1050 565 ER1
clic 665 121; sleep 1.5; photo graphe
arret 4

etape "Étape 5 – Traiter le risque"
page 447; clic 510 152; sleep 1; photo 5a
page 468; sleep 0.5; photo 5b
clic 537 121; sleep 0.5; clic 480 152; valide "Sauvegardes hors ligne testées chaque mois"
photo 5b-plan
cellule 806 309 R1
page 489; sleep 0.5; photo 5c-avant
cellule 993 560 2
photo residuel
arret 5

etape "Étape 6 – Produire le rapport"
touches ctrl+shift+e; sleep 2.5; touches Return; sleep 1.5; touches Return
R=
for _ in $(seq 40); do R=$(ls "$T/maison/Documents"/*Rapport*.html 2>/dev/null | head -1 || true); [ -n "$R" ] && break; sleep 0.5; done
[ -n "$R" ] || { photo echec; echec "rapport absent"; }
sleep 1; touches Return; sleep 0.5; touches ctrl+s; sleep 2
etude_attendue "enregistrée à la fin" '\|false\|'
arret 6

etape "L'étude est celle que le guide annonce"
cp "$T/maison/Documents/Boutique en ligne.ebiosrm" "$BUILD/guide-etude.ebiosrm"
VU=$(pharo evaluate "| e r | e := EbiosRMFormatEtude new etudeDepuis: '$BUILD/guide-etude.ebiosrm' asFileReference contents. EbiosRMJournal sur: e. r := e risques first.
  ' ' join: { e valeursMetier first reference. e evenementsRedoutes first valeurMetier reference. e evenementsRedoutes first gravite texte. e couples first pertinence. e couples first priorite.
    e scenariosStrategiques first couple designationCourte. (e cheminsAttaque first evenementsRedoutes collect: [ :x | x reference ]) first. r reference. r gravite texte. r vraisemblance texte. r niveauDeRisque.
    e mesures first risques first reference. r vraisemblanceResiduelle texte. r niveauResiduel }" | tr -d "'\r\n")
echo "$VU"
[ "$VU" = "VM1 VM1 G3 Élevée P1 SR1 / OV1 ER1 R1 G3 V3 Élevé R1 V2 Moyen" ] || echec "étude différente de celle du guide"
[ ! -e "$T/maison/.local/share/EbiosRM/journal.log" ] || echec "erreurs au journal"
if [ "${1:-}" = images ]; then
  for i in accueil evenement couple graphe residuel; do convert "$CAPTURES/guide-$i.png" -colors 128 "$RACINE/docs/guide/images/$i.png"; done
fi
etape "Le guide se suit sans écart"
