#!/usr/bin/env bash
# Recette de l'atelier 1 (J29) : l'exemple biotech du guide (EbiosRMExempleBiotech) saisi dans le paquet
# Linux, au clavier, avec la souris seulement pour les boutons, les onglets et l'arborescence ; puis
# enregistré, et comparé à l'exemple construit par le code : aucun écart admis.
# Photos dans build/captures/recette1-*.png ; étude dans build/recette/biotech-saisie.ebiosrm.
source "$(dirname "$0")/commun.sh"
PREFIXE=recette1
source "$(dirname "$0")/ecran-paquet.sh"
SORTIE="$BUILD/recette"; mkdir -p "$SORTIE"; rm -f "$SORTIE"/*
mkdir -p "$T/maison/Documents"

source "$(dirname "$0")/saisie.sh"


etape "Lancement et nouvelle étude"
lancer env
BASE=$(sonde morphes)
touches ctrl+n
etude_attendue "Ctrl+N" '^1a\|Nouvelle étude\|'

etape "1a : cadre de l'étude"
clic 900 119; touches ctrl+a BackSpace; taper "Société de biotechnologie (exemple du guide)"; touches Return
clic 900 178; taper "restr"; touches Return
clic 735 212; taper "36"; touches Return
clic 1165 212; taper "12"; touches Return
etude_attendue "nom et mention" "^1a\\|Société de biotechnologie \\(exemple du guide\\)\\|1\\.0\\|Diffusion restreinte\\|"
photo 1a-champs
# Onglets du cadre, puis le texte : Entrée va à la ligne.
clic 458 293; clic 640 550
taper "Apprécier les risques numériques pesant sur l'activité de **recherche et de production de vaccins**, afin de :"; touches Return
taper "- définir une stratégie de traitement du risque validée par la direction générale ;"; touches Return
taper "- préparer l'homologation du système d'information de R&D."
photo 1a-objectifs
clic 542 293; sleep 0.5
participant() { clic 481 324; ligne "$@"; }
participant "Directeur général" "Direction" A A A A A
participant "RSSI" "Sécurité des systèmes d'information" R R R R R
participant "DSI" "Direction des systèmes d'information" C C C R C
participant "Pharmacien responsable" "Recherche et développement" C "" C "" I
participant "Responsable production" "Production" C "" C C I
participant "Responsable qualité" "Qualité" I "" C "" I
photo 1a-participants
clic 677 293; clic 640 550
taper "- Durée de l'étude : trois mois, à raison d'un atelier par mois."; touches Return
taper "- Les systèmes de production des fournisseurs ne sont pas audités."; touches Return
taper "- Hypothèse : le socle de sécurité est celui de la fin de l'année précédente."
photo 1a-contraintes
clic 800 293; sleep 0.5
etape_planning() { clic 481 324; ligne "$@"; }
etape_planning "Atelier 1 : cadrage et socle" "12/01/2027" 1
etape_planning "Atelier 2 : sources de risque" "9/2/2027" 2
etape_planning "Ateliers 3 et 4 : scénarios" "09/03/2027" 3
etape_planning "Validation par la direction" "6/4/2027" 5
photo 1a-planning

etape "1b : périmètre métier et technique"
page 132
clic 528 152; ligne "Identifier et fabriquer des vaccins" "Mission principale de la société"
photo 1b-missions
# Valeurs métier : nature et missions choisies par un début de mot ou une référence.
clic 548 121; sleep 0.5
valeur() { clic 550 152; ligne "$@"; }
valeur "Recherche & développement (R&D)" "proc" \
  "Activité de recherche et développement des vaccins nécessitant : l'identification des antigènes, la production des antigènes, l'évaluation préclinique et le développement clinique" \
  "Pharmacien responsable" "M1"
valeur "Fabriquer des vaccins" "proc" \
  "Activité de fabrication des vaccins : remplissage des seringues, conditionnement, contrôle qualité et libération des lots" \
  "Responsable production" "M1"
valeur "Traçabilité et contrôle" "info" "Informations relatives au contrôle qualité et à la libération des lots" "Responsable qualité" "m1"
photo 1b-valeurs-metier
clic 655 121; sleep 0.5
bien() { clic 550 152; ligne "$@"; }
bien "Serveurs bureautiques (internes)" "Stockent l'ensemble des données de R&D" "DSI" "VM1; VM3"
bien "Serveurs bureautiques (externes)" "Stockent une partie des données de R&D" "Laboratoires partenaires" "VM1"
bien "Systèmes de production des antigènes" "Machines et équipements informatiques produisant les antigènes" "Laboratoires" "vm1"
bien "Systèmes de production" "Machines et équipements informatiques fabriquant les vaccins à grande échelle" "DSI et fournisseurs de matériel" "VM2"
bien "Système de contrôle qualité" "Appareils de mesure et logiciel d'enregistrement des résultats" "Responsable qualité" "VM3"
photo 1b-biens-supports
clic 766 121; sleep 1
photo 1b-vue-ensemble

etape "1c : événements redoutés"
page 153
# Le libellé est ouvert ; Maj+Tab revient à la valeur métier, Tab repasse le libellé, puis impacts et gravité.
evenement() {
  local valeur="$1" libelle="$2" impacts="$3" gravite="$4"
  clic 549 122
  taper "$libelle"; touches shift+Tab; taper "$valeur"; touches Tab Tab
  taper "$impacts"; touches Tab; taper "$gravite"; touches Return; sleep 0.5
}
evenement VM1 "Perte ou destruction des informations d'études et recherches conduisant à un fort impact, notamment sur les futures autorisations de mises sur le marché" "missions; coûts; gouvernance" 3
evenement VM1 "Altération des informations d'études et recherches aboutissant à une formule de vaccin erronée" "santé; image; juridiques" 3
evenement VM1 "Fuite des informations d'études et recherches de l'entreprise" "gouvernance; financiers" 3
evenement VM1 "Interruption des phases de tests des vaccins pendant plus d'une semaine" "missions; financiers" 2
evenement VM2 "Fuite du savoir-faire de l'entreprise concernant le processus de fabrication des vaccins et de leurs tests qualité" "financiers" 2
evenement VM2 "Interruption de la production ou de la distribution de vaccins pendant plus d'une semaine pendant un pic d'épidémie" "santé; image; financiers" 4
evenement VM3 "Altération des résultats des contrôles qualité aboutissant à une non-conformité sanitaire" "santé; image; juridiques" G4
photo 1c-evenements

etape "1d : socle de sécurité"
page 174
# Un référentiel : son nom est ouvert, Maj+Tab mène au type ; une exigence : son libellé, puis Tab jusqu'au commentaire.
referentiel() { clic 512 122; taper "$1"; touches shift+Tab; taper "$2"; touches Return; sleep 0.5; pas; }
exigence() {
  clic 693 122; taper "$1"
  if [ -n "${2:-}" ]; then touches Tab; taper "$2"; fi
  touches Return; sleep 0.5; pas
}
cocher() { touches space; sleep 0.5; pas; }
referentiel "Guide d'hygiène informatique de l'ANSSI" "hygiène"
exigence "Règle 1 : former les équipes opérationnelles à la sécurité des systèmes d'information"; cocher
exigence "Règle 8 : identifier nommément chaque personne accédant au système et distinguer les rôles utilisateur/administrateur" \
  "Existence d'un compte admin non nominatif pour l'administration de l'ERP (solution propriétaire ne permettant pas l'administration par un autre compte)"
exigence "Règle 37 : définir et appliquer une politique de sauvegarde des composants critiques" "Politique de sauvegarde en cours de rédaction par un groupe de travail"
exigence "Règle 38 : procéder à des sauvegardes régulières"; cocher
referentiel "Politique de sécurité interne" "internes"
exigence "Chiffrement des postes nomades"; cocher
exigence "Revue annuelle des droits d'accès"; cocher
referentiel "Bonnes pratiques de fabrication (BPF)" "réglementation"
# L'état choisi et sa justification : Entrée ouvre la première cellule modifiable de la ligne (le type), puis Tab.
touches Return; pas; touches Tab; pas; touches Tab; pas; taper "non"; touches Tab; taper "Mise en conformité prévue au second semestre"; touches Return; sleep 0.5
exigence "Annexe 11 : validation des systèmes informatisés" "Validation des systèmes de production à reprendre"
photo 1d-socle

etape "Enregistrement"
touches ctrl+s; sleep 1.5; photo enregistrer; touches Return
FICHIER="$T/maison/Documents/Société de biotechnologie (exemple du guide).ebiosrm"
etude_attendue "enregistrement" "\\|false\\|"
[ -s "$FICHIER" ] || echec "fichier d'étude absent : $FICHIER"
cp "$FICHIER" "$SORTIE/biotech-saisie.ebiosrm"

etape "Comparaison avec l'exemple construit par le code"
image_prete
pharo evaluate "| etude ecarts |
  etude := EbiosRMFormatEtude new etudeDepuis: '$SORTIE/biotech-saisie.ebiosrm' asFileReference contents.
  ecarts := EbiosRMExempleBiotech ecartsAtelier1Avec: etude.
  '$SORTIE/ecarts.txt' asFileReference ensureDelete; writeStreamDo: [ :s | ecarts do: [ :each | s nextPutAll: each; lf ] ].
  ecarts size" >/dev/null
if [ -s "$SORTIE/ecarts.txt" ]; then cat "$SORTIE/ecarts.txt"; echec "$(grep -c . "$SORTIE/ecarts.txt") écart(s) avec l'exemple"; fi
echo "Étude saisie identique à l'exemple : $(grep -c '"id"' "$SORTIE/biotech-saisie.ebiosrm") éléments."

etape "Exports"
# Chaque page en HTML, avec les choix proposés : Entrée sur « Exporter… », puis sur « Enregistrer ».
exporter() {
  page "$1"; touches ctrl+e; sleep 1.5; [ "$2" = 1a ] && photo export-boite
  touches Return; sleep 1.5; [ "$2" = 1a ] && photo export-fichier
  touches Return; sleep 2
  # Le message « Exporté dans … » : Entrée le ferme.
  touches Return; sleep 0.5
}
for p in "111 1a" "132 1b" "153 1c" "174 1d"; do
  # shellcheck disable=SC2086
  exporter $p
done
ls -la "$T/maison/Documents"
for f in "$T/maison/Documents"/*.html; do cp "$f" "$SORTIE/"; done
[ "$(ls "$SORTIE"/*.html | wc -l)" -eq 4 ] || echec "exports : 4 pages HTML attendues"

etape "Import d'exigences dans un référentiel"
page 174
cat > "$T/maison/Documents/exigences internes.csv" <<'CSV'
Exigence;Appliquée;Commentaire ou justification
Sensibilisation annuelle du personnel;oui;
Contrôle des accès physiques aux laboratoires;non;Badges en cours de déploiement
Classement des informations sensibles;peut-être;
CSV
# Tout replier, puis la ligne de RS2 ; Fichier, « Importer dans la page… ».
clic 586 160; sleep 0.8; clic 528 252; sleep 0.5
clic 30 12; sleep 0.8; clic 75 150; sleep 1.5; photo import-fichier
# Le fichier au clavier : Bas, Entrée ; l'aperçu, puis Entrée pour « Importer ».
touches Down Return; sleep 2; photo import-apercu
touches Return; sleep 2; photo import-fait; touches Return; sleep 0.5
touches ctrl+s; sleep 2
etude_attendue "enregistrement après l'import" "\\|false\\|"
cp "$FICHIER" "$SORTIE/biotech-import.ebiosrm"
pharo evaluate "| etude r |
  etude := EbiosRMFormatEtude new etudeDepuis: '$SORTIE/biotech-import.ebiosrm' asFileReference contents.
  r := etude referentiels second.
  '$SORTIE/import.txt' asFileReference ensureDelete; writeStreamDo: [ :s |
    r exigences do: [ :x | s nextPutAll: x libelle; nextPut: \$|; print: x respectee; nextPut: \$|; nextPutAll: (x justification ifNil: [ '' ]); lf ] ]" >/dev/null
cat "$SORTIE/import.txt"
diff <(printf '%s\n' "Chiffrement des postes nomades|true|" "Revue annuelle des droits d'accès|true|" \
  "Sensibilisation annuelle du personnel|true|" "Contrôle des accès physiques aux laboratoires|false|Badges en cours de déploiement") \
  "$SORTIE/import.txt" || echec "import : exigences de RS2 inattendues"
echo "Deux exigences importées dans RS2, la ligne « peut-être » refusée."

etape "Fermeture"
touches alt+F4
for _ in $(seq 40); do vivante || break; sleep 0.25; done
vivante && { photo echec; echec "Alt+F4 ne ferme pas l'application"; }
[ ! -e "$T/maison/.local/share/EbiosRM/journal.log" ] || { cp "$T/maison/.local/share/EbiosRM/journal.log" "$SORTIE/"; echec "erreurs au journal : voir build/recette/journal.log"; }
etape "Recette de l'atelier 1 réussie"
