#!/usr/bin/env bash
# Recette de l'atelier 3 (J40) : les ateliers 1 et 2 de l'exemple biotech (EbiosRMExempleBiotech) ouverts dans le
# paquet Linux, puis l'atelier 3 du guide (v1.5, p. 44-55, et fiche méthode n° 5) saisi au clavier, avec la souris
# seulement pour les boutons, les onglets, les cases et l'arborescence ; enregistré, et comparé à l'exemple construit
# par le code (ateliers 1 à 3) : aucun écart admis.
# Photos dans build/captures/recette3-*.png ; étude dans build/recette3/biotech-saisie.ebiosrm.
# ARRET=3a (ou 3b) : s'arrêter après cette activité, pour mettre la recette au point.
source "$(dirname "$0")/commun.sh"
PREFIXE=recette3
source "$(dirname "$0")/ecran-paquet.sh"
source "$(dirname "$0")/saisie.sh"
SORTIE="$BUILD/recette3"; mkdir -p "$SORTIE"; rm -f "$SORTIE"/*
mkdir -p "$T/maison/Documents"
FICHIER="$T/maison/Documents/Société de biotechnologie (exemple du guide).ebiosrm"
arret() { [ "${ARRET:-}" != "$1" ] || { photo arret; echo "Arrêt après $1"; exit 0; }; }

etape "Les ateliers 1 et 2 de l'exemple, écrits par le code"
image_prete
pharo evaluate "EbiosRMExempleBiotech ecrireAtelier2Dans: '$FICHIER' asFileReference. 'ok'" >/dev/null
[ -s "$FICHIER" ] || echec "exemple des ateliers 1 et 2 absent"

etape "Lancement et ouverture"
lancer env
BASE=$(sonde morphes)
touches ctrl+o; sleep 1.5
touches Down Return; sleep 2; photo version
clic 959 620; sleep 1
etude_attendue "ouverture" '^1a\|Société de biotechnologie \(exemple du guide\)\|1\.0\|'

etape "3a : parties prenantes, dangerosité, parties prenantes critiques"
page 300
# Une partie prenante : son nom est ouvert, Tab passe à la catégorie. « É » se tape dans un champ vidé (Suppr).
partie() { clic 557 151; [ "${1:0:1}" != "É" ] || touches Delete; ligne "$1" "$2"; pas; }
partie "Établissements de santé" "Clients"
partie "Pharmacies" "Clients"
partie "Dépositaires et grossistes répartiteurs" "Clients"
partie "Universités" "Partenaires"
partie "Régulateurs" "Partenaires"
partie "Laboratoires" "Partenaires"
partie "Fournisseurs industriels chimistes" "Prestataires"
partie "Fournisseurs de matériel de production" "Prestataires"
partie "Prestataire informatique" "Prestataires"
photo 3a-parties
# La cotation de la fiche n° 5 : la première ligne choisie à la souris ; Entrée ouvre la dépendance, Tab passe à la
# pénétration, à la maturité cyber, à la confiance ; Espace coche « Critique » ; Bas passe à la suivante.
clic 592 121; sleep 1
clic 430 272
cotation() {
  touches Return; taper "$1"; touches Tab; taper "$2"; touches Tab; taper "$3"; touches Tab; taper "$4"; touches Return; sleep 0.5
  [ "${5:-}" != critique ] || touches space
  pas; touches Down
}
cotation 1 1 1 3
cotation 1 1 2 3
cotation 1 2 2 3
cotation 2 1 1 2
cotation 2 1 2 4
cotation 3 3 2 2 critique
cotation 4 2 2 3
cotation 4 3 2 3 critique
cotation 3 4 2 2 critique
photo 3a-dangerosite
clic 688 121; sleep 1.5; photo 3a-cartographie
arret 3a

etape "3b : scénarios stratégiques, chemins d'attaque, événements"
page 321
# Un scénario : son nom est ouvert ; Tab passe au couple (« OV2 »), puis à la description.
scenario() { clic 461 121; sleep 0.5; clic 515 151; ligne "$1" "$2" "$3"; pas; }
# Un chemin : son nom est ouvert ; Maj+Tab revient au scénario (« SS1 »).
chemin() { clic 568 121; sleep 0.5; clic 538 151; taper "$2"; touches shift+Tab; taper "$1"; touches Return; sleep 0.5; pas; }
# Un événement, après le précédent : son nom est ouvert ; Tab passe à la partie prenante (intermédiaire),
# Tab encore à l'événement redouté.
intermediaire() { clic 518 515; ligne "$1" "$2"; pas; }
redoute() { clic 518 515; ligne "$1" "" "$2"; pas; }
scenario "Vol des travaux de R&D par un concurrent" OV2 "Un concurrent vole des travaux de recherche en créant un canal d'exfiltration de données."
chemin SS1 "Canal d'exfiltration direct sur le SI de la R&D"
redoute "Vol des informations de R&D" ER3
chemin SS1 "Canal d'exfiltration par le laboratoire"
intermediaire "Canal d'exfiltration sur le SI du laboratoire" P3
redoute "Vol d'une partie des informations de R&D" ER3
chemin SS1 "Canal d'exfiltration par le prestataire informatique"
intermediaire "Canal d'exfiltration passant par le prestataire informatique" F3
redoute "Vol des informations de R&D" ER3
scenario "Perturbation de la production ou de la distribution des vaccins" OV1 "Un activiste perturbe la production ou la distribution de vaccins."
chemin SS2 "Arrêt de la production industrielle"
intermediaire "Compromission de l'outil de maintenance" F2
redoute "Défaillance et arrêt de la ligne de production" ER6
chemin SS2 "Altération de l'étiquetage des vaccins"
redoute "Altération de l'étiquetage" ER6
photo 3b-chemins
clic 461 121; sleep 1; photo 3b-scenarios
clic 665 121; sleep 1.5; photo 3b-graphe
arret 3b

etape "3c : mesures de sécurité sur l'écosystème et niveaux cibles"
page 342
# Une mesure : son nom est ouvert ; Maj+Tab revient à la partie prenante, Tab Tab passe aux chemins, Tab à la description.
mesure() {
  clic 517 151
  taper "$2"; touches shift+Tab; taper "$1"; touches Tab Tab; taper "$3"; touches Tab; taper "$4"; touches Return; sleep 0.5; pas
}
mesure F2 "Réduire le risque de piégeage des équipements de maintenance utilisés sur le système industriel" CA4 "Dotation de matériels de maintenance administrés par la DSI et mis à disposition du prestataire sur site (réduit la pénétration des fournisseurs de 3 à 2)."
mesure F3 "Accroître la maturité cyber du prestataire (2 → 3)" CA3 "Audit de sécurité (à inclure dans le contrat) ; suivi du plan d'action interne."
mesure F3 "Renforcer la protection des données de R&D" CA3 "Solutions à investiguer : chiffrement, cloisonnement du réseau R&D."
mesure P3 "Diminuer la pénétration des laboratoires (3 → 2)" CA2 "Limitation des données transmises au laboratoire au juste besoin (mauvaise habitude actuelle de tout diffuser)."
photo 3c-mesures
# Les niveaux cibles : la première ligne à la souris ; Bas jusqu'à P3 ; Entrée ouvre la dépendance, Tab passe au critère.
clic 548 121; sleep 1
clic 430 272
touches Down Down Down Down Down
touches Return Tab; taper 2; touches Return; sleep 0.5; pas
touches Down Down
touches Return Tab; taper 2; touches Return; sleep 0.5; pas
touches Down
touches Return Tab Tab; taper 3; touches Return; sleep 0.5; pas
photo 3c-cibles
clic 648 121; sleep 1.5; photo 3c-cartographie

etape "Enregistrement"
touches ctrl+s; sleep 2
etude_attendue "enregistrement" "\\|false\\|"
cp "$FICHIER" "$SORTIE/biotech-saisie.ebiosrm"

etape "Comparaison avec l'exemple construit par le code (ateliers 1 à 3)"
pharo evaluate "| etude ecarts |
  etude := EbiosRMFormatEtude new etudeDepuis: '$SORTIE/biotech-saisie.ebiosrm' asFileReference contents.
  ecarts := EbiosRMExempleBiotech ecartsAtelier3Avec: etude.
  '$SORTIE/ecarts.txt' asFileReference ensureDelete; writeStreamDo: [ :s | ecarts do: [ :each | s nextPutAll: each; lf ] ].
  ecarts size" >/dev/null
if [ -s "$SORTIE/ecarts.txt" ]; then cat "$SORTIE/ecarts.txt"; echec "$(grep -c . "$SORTIE/ecarts.txt") écart(s) avec l'exemple"; fi
echo "Étude saisie identique à l'exemple : $(grep -c '"id"' "$SORTIE/biotech-saisie.ebiosrm") éléments."

etape "Exports"
exporter() { page "$1"; touches ctrl+e; sleep 1.5; touches Return; sleep 1.5; touches Return; sleep 2.5; touches Return; sleep 0.5; }
for y in 300 321 342; do exporter $y; done
for f in "$T/maison/Documents"/*.html; do cp "$f" "$SORTIE/"; done
[ "$(ls "$SORTIE"/*.html 2>/dev/null | wc -l)" -eq 3 ] || echec "exports : 3 pages HTML attendues"
# 3b : la synthèse du guide (p. 52) et un graphe par scénario ; 3c : la synthèse des mesures (p. 54) et la cartographie résiduelle.
H3B=$(grep -l "Scénario stratégique SS2" "$SORTIE"/*.html | head -1)
[ -n "$H3B" ] || echec "export 3b : graphe de SS2 absent"
grep -q "<td>G4 Critique</td>" "$H3B" || echec "export 3b : gravité de SS2 absente"
H3C=$(grep -l "Mesures de sécurité sur l'écosystème" "$SORTIE"/*.html | head -1)
[ -n "$H3C" ] || echec "export 3c : synthèse des mesures absente"
grep -q "Cartographie de dangerosité résiduelle" "$H3C" || echec "export 3c : cartographie résiduelle absente"
echo "Exports : $(ls "$SORTIE"/*.html | wc -l) pages HTML ; synthèses et graphes en 3b et 3c."

etape "Fermeture"
touches alt+F4
for _ in $(seq 40); do vivante || break; sleep 0.25; done
vivante && { photo echec; echec "Alt+F4 ne ferme pas l'application"; }
[ ! -e "$T/maison/.local/share/EbiosRM/journal.log" ] || { cp "$T/maison/.local/share/EbiosRM/journal.log" "$SORTIE/"; echec "erreurs au journal : voir build/recette3/journal.log"; }
etape "Recette de l'atelier 3 réussie"
