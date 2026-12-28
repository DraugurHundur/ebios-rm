#!/usr/bin/env bash
# Recette de l'atelier 2 (J33) : l'atelier 1 de l'exemple biotech (EbiosRMExempleBiotech) ouvert dans le
# paquet Linux, puis l'atelier 2 du guide (v1.5, p. 37-40) saisi au clavier, avec la souris seulement pour
# les boutons, les onglets, les cases et l'arborescence ; enregistré, et comparé à l'exemple construit par
# le code (ateliers 1 et 2) : aucun écart admis.
# Photos dans build/captures/recette2-*.png ; étude dans build/recette2/biotech-saisie.ebiosrm.
source "$(dirname "$0")/commun.sh"
PREFIXE=recette2
source "$(dirname "$0")/ecran-paquet.sh"
source "$(dirname "$0")/saisie.sh"
SORTIE="$BUILD/recette2"; mkdir -p "$SORTIE"; rm -f "$SORTIE"/*
mkdir -p "$T/maison/Documents"
FICHIER="$T/maison/Documents/Société de biotechnologie (exemple du guide).ebiosrm"

etape "L'atelier 1 de l'exemple, écrit par le code"
image_prete
pharo evaluate "EbiosRMExempleBiotech ecrireDans: '$FICHIER' asFileReference. 'ok'" >/dev/null
[ -s "$FICHIER" ] || echec "exemple de l'atelier 1 absent"

etape "Lancement et ouverture"
lancer env
BASE=$(sonde morphes)
touches ctrl+o; sleep 1.5
# Le fichier au clavier, puis la boîte de version : « Consulter ou poursuivre la version 1.0 », Valider.
touches Down Return; sleep 2; photo version
clic 959 620; sleep 1
etude_attendue "ouverture" '^1a\|Société de biotechnologie \(exemple du guide\)\|1\.0\|'

etape "2a : sources de risque et objectifs visés"
page 216
# Une source : son libellé est ouvert, Tab passe à la catégorie.
source_risque() { clic 560 151; ligne "$@"; pas; }
source_risque "Activiste" "Activiste"
source_risque "Concurrent" "Concurrent"
source_risque "Cybercriminel" "Groupe criminel"
photo 2a-sources
clic 593 121; sleep 0.5
# Un couple : l'objectif est ouvert ; Maj+Tab revient à la source, Tab Tab passe à la catégorie d'objectif.
couple() {
  clic 560 151
  taper "$2"; touches shift+Tab; taper "$1"; touches Tab Tab; taper "$3"; touches Return; sleep 0.5; pas
}
couple SR1 "Saboter la prochaine campagne nationale de vaccination en perturbant la production ou la distribution des vaccins, pour générer un choc psychologique sur la population et discréditer les pouvoirs publics." "Perturbation de l'activité"
couple SR2 "Voler des informations en espionnant les travaux de R&D en vue d'obtenir un avantage concurrentiel." "Vol d'informations"
couple SR1 "Divulguer au grand public des informations sur la façon dont les vaccins sont conçus en collectant des photos et vidéos des tests animaliers afin de rallier l'opinion publique à sa cause." "Atteinte à l'image"
couple SR3 "Menace d'altération de la composition de vaccins distribués lors d'une campagne nationale de vaccination sous couvert de bioterrorisme à des fins d'extorsion d'une rançon." "Gain financier"
photo 2a-couples

etape "2b : évaluation des couples"
page 237
# La première ligne choisie à la souris ; Entrée ouvre la motivation, Tab passe aux ressources, à l'activité,
# à la pertinence (laissée telle quelle : calculée), à la justification ; Bas passe au couple suivant.
clic 470 240
cotation() {
  touches Return; taper "$1"; touches Tab; taper "$2"; touches Tab; taper "$3"; touches Tab Tab
  taper "$4"; touches Return; sleep 0.5; pas; touches Down
}
cotation sig mod mod "Il a été noté un regain d'activité médiatique de groupes d'activistes revendiqués « anti-vaccins » à la reprise du calendrier de la vaccination anti-grippale nationale."
cotation imp sig imp "Dernière publication scientifique de BioTech informant de l'aboutissement imminent de ses recherches concernant le vaccin sur lequel nos concurrents sont en compétition acharnée."
cotation mod faible faible "Deux cas dans l'année écoulée d'activistes s'étant introduit dans des abattoirs pour filmer et dénoncer des maltraitances animales, mais aucun dans un laboratoire."
cotation mod mod faible "Le dernier rapport annuel de l'ANSSI indique une augmentation du nombre d'attaques par rançongiciel, mais avec peu de cas avérés sur un système industriel."
photo 2b-evaluation

etape "2c : couples retenus, cartographie, rapprochement"
page 258
# Le bouton : pertinence élevée en P1, moyenne en P2 ; puis le motif des deux autres (Entrée ouvre la priorité, Tab le motif).
clic 607 151; sleep 0.5
clic 560 280
touches Down Down
motif() { touches Return Tab; taper "Menace jugée moins prégnante (guide, p. 40) : laissée de côté dans un premier temps."; touches Return; sleep 0.5; pas; }
motif; touches Down; motif
photo 2c-selection
clic 547 121; sleep 1.5; photo 2c-cartographie
clic 655 121; sleep 1; photo 2c-rapprochement
# Les cases : ER3 et ER5 pour le couple en P1 (le Concurrent), ER6 pour celui en P2 (l'Activiste qui sabote).
P1=${P1:-850}; P2=${P2:-1051}
clic "$P1" 344; clic "$P1" 421; clic "$P2" 478
photo 2c-rapprochement-coche

etape "Enregistrement"
touches ctrl+s; sleep 2
etude_attendue "enregistrement" "\\|false\\|"
cp "$FICHIER" "$SORTIE/biotech-saisie.ebiosrm"

etape "Comparaison avec l'exemple construit par le code (ateliers 1 et 2)"
pharo evaluate "| etude ecarts |
  etude := EbiosRMFormatEtude new etudeDepuis: '$SORTIE/biotech-saisie.ebiosrm' asFileReference contents.
  ecarts := EbiosRMExempleBiotech ecartsAtelier2Avec: etude.
  '$SORTIE/ecarts.txt' asFileReference ensureDelete; writeStreamDo: [ :s | ecarts do: [ :each | s nextPutAll: each; lf ] ].
  ecarts size" >/dev/null
if [ -s "$SORTIE/ecarts.txt" ]; then cat "$SORTIE/ecarts.txt"; echec "$(grep -c . "$SORTIE/ecarts.txt") écart(s) avec l'exemple"; fi
echo "Étude saisie identique à l'exemple : $(grep -c '"id"' "$SORTIE/biotech-saisie.ebiosrm") éléments."

etape "Exports"
exporter() { page "$1"; touches ctrl+e; sleep 1.5; touches Return; sleep 1.5; touches Return; sleep 2.5; touches Return; sleep 0.5; }
for y in 216 237 258; do exporter $y; done
for f in "$T/maison/Documents"/*.html; do cp "$f" "$SORTIE/"; done
[ "$(ls "$SORTIE"/*.html 2>/dev/null | wc -l)" -eq 3 ] || echec "exports : 3 pages HTML attendues"
# La page 2c porte le radar (image) et la grille de rapprochement, avec son contrôle.
H2C=$(ls "$SORTIE"/*2c*.html 2>/dev/null | head -1)
[ -n "$H2C" ] || H2C=$(grep -l "Rapprochement a priori" "$SORTIE"/*.html | head -1)
grep -q "data:image/png" "$H2C" || echec "export 2c : radar absent"
grep -q "sans couple retenu : ER1, ER2, ER4, ER7" "$H2C" || echec "export 2c : contrôle du rapprochement absent"
echo "Exports : $(ls "$SORTIE"/*.html | wc -l) pages HTML, radar et rapprochement en 2c."

etape "Fermeture"
touches alt+F4
for _ in $(seq 40); do vivante || break; sleep 0.25; done
vivante && { photo echec; echec "Alt+F4 ne ferme pas l'application"; }
[ ! -e "$T/maison/.local/share/EbiosRM/journal.log" ] || { cp "$T/maison/.local/share/EbiosRM/journal.log" "$SORTIE/"; echec "erreurs au journal : voir build/recette2/journal.log"; }
etape "Recette de l'atelier 2 réussie"
