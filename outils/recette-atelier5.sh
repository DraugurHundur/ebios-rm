#!/usr/bin/env bash
# Recette de l'atelier 5 (J53) : les ateliers 1 à 4 de l'exemple biotech (EbiosRMExempleBiotech) ouverts dans le
# paquet Linux, puis l'atelier 5 du guide (v1.5, p. 72-81) saisi au clavier, avec la souris pour les boutons, les
# onglets, l'arborescence et un risque glissé sur la matrice ; enregistré, et comparé à l'exemple construit par le
# code (ateliers 1 à 5) : aucun écart admis.
# Photos dans build/captures/recette5-*.png ; étude dans build/recette5/biotech-saisie.ebiosrm.
# ARRET=5a, 5b, 5c ou 5d : s'arrêter après cette partie, pour mettre la recette au point.
source "$(dirname "$0")/commun.sh"
PREFIXE=recette5
source "$(dirname "$0")/ecran-paquet.sh"
source "$(dirname "$0")/saisie.sh"
SORTIE="$BUILD/recette5"; mkdir -p "$SORTIE"; rm -f "$SORTIE"/*
mkdir -p "$T/maison/Documents"
FICHIER="$T/maison/Documents/Société de biotechnologie (exemple du guide).ebiosrm"
arret() { [ "${ARRET:-}" != "$1" ] || { photo arret; echo "Arrêt après $1"; exit 0; }; }

etape "Les ateliers 1 à 4 de l'exemple, écrits par le code"
image_prete
pharo evaluate "EbiosRMExempleBiotech ecrireAtelier4Dans: '$FICHIER' asFileReference. 'ok'" >/dev/null
[ -s "$FICHIER" ] || echec "exemple des ateliers 1 à 4 absent"

etape "Lancement et ouverture"
lancer env
BASE=$(sonde morphes)
touches ctrl+o; sleep 1.5
touches Down Return; sleep 2
clic 959 620; sleep 1
etude_attendue "ouverture" '^1a\|Société de biotechnologie \(exemple du guide\)\|1\.0\|'

etape "5a : un risque par chemin d'attaque, renommé comme dans le guide (p. 72)"
page 447
clic 636 152; sleep 0.5 # « Un risque par chemin d'attaque »
clic 530 152; sleep 1
photo 5a-crees
clic 430 318 # la première ligne
risque() { touches Return ctrl+a; taper "$1"; touches Return; sleep 0.5; pas; touches Down; }
risque "Un concurrent vole des informations de R&D grâce à un canal d'exfiltration direct"
risque "Un concurrent vole des informations de R&D en exfiltrant celles détenues par le laboratoire"
risque "Un concurrent vole des informations de R&D grâce à un canal d'exfiltration via le prestataire informatique"
risque "Un activiste provoque un arrêt de la production des vaccins en compromettant l'équipement de maintenance du fournisseur de matériel"
risque "Un activiste perturbe la distribution de vaccins en modifiant leur étiquetage"
photo 5a-risques
arret 5a

etape "5b : plan de traitement (p. 77)"
page 468; photo 5b-strategie
clic 537 121; sleep 1
# « Freins et difficultés », masquée au départ, s'affiche par « Colonnes… ».
clic 1035 187; sleep 1; photo 5b-colonnes; clic 1100 313; sleep 1
# Une mesure : son nom est ouvert ; Tab passe à la catégorie, aux risques, au responsable, aux freins, au coût, à la
# charge, à l'échéance, à la priorité, au statut.
mesure() { clic 500 152; ligne "$@"; pas; }
mesure "Sensibilisation renforcée à l'hameçonnage par un prestataire spécialisé" gouv R1 RSSI "Validation du CHSCT" + "" 6 "" "En cours"
mesure "Audit de sécurité technique et organisationnel de l'ensemble du SI bureautique par PASSI" gouv "R1, R5" RSSI "" ↓2 10 "" P1
mesure "Intégration d'une clause de garantie d'un niveau de sécurité satisfaisant dans les contrats avec les prestataires et laboratoires" \
  gouv "R2, R3, R4" "Équipe juridique" "Effectué au fil de l'eau à la renégociation des contrats" ++ "" "18 mois" "" "En cours"
mesure "Mise en place d'une procédure de signalement de tout incident de sécurité ayant lieu chez un prestataire ou un laboratoire" \
  gouv "R2, R3, R4" "RSSI / Équipe juridique" "" ++ "5 j/h" "" P2
mesure "Audit de sécurité organisationnel des prestataires et laboratoires clés. Mise en place et suivi des plans d'action consécutifs" \
  gouv "R2, R3, R4" RSSI "Acceptation de la démarche par les prestataires et laboratoires" ++ "" 6
mesure "Limitation des données transmises aux laboratoires au juste besoin" gouv R2 "Équipe R&D" "" + "" 3 "" "Terminé"
mesure "Protection renforcée des données de R&D sur le SI (pistes : chiffrement, cloisonnement)" prot "R1, R3" DSI "" ↓3 "" 9 "" "En cours"
mesure "Renforcement du contrôle d'accès physique au bureau R&D" prot R1 "Équipe sûreté" "" ++ "" 3 "" "100 %"
mesure "Renforcement de la sécurité du système industriel selon les recommandations de l'ANSSI" prot "R4, R5" "RSSI/DSI" \
  "Stratégie et plan d'action à définir et valider" "" "" 12
mesure "Chiffrement des échanges de données avec les laboratoires" prot "" "" "" +++ "" 9
mesure "Surveillance renforcée des flux entrants et sortants (sonde IDS). Analyse des journaux d'événements à l'aide d'un outil." \
  def R1 DSI "Achat d'un outil, budget à provisionner" ++ "" 9
mesure "Renforcement du plan de continuité d'activité" res "R4, R5" "Équipe continuité d'activité" "" ++ "" 6 "" "En cours"
photo 5b-plan
arret 5b

etape "5c : risques résiduels (p. 80) et fiche de R3 (p. 78)"
page 489; photo 5c-avant
# R1 glissé sur la matrice, de V3 à V2 ; R2 à R4 dans le tableau (Entrée ouvre la gravité, Tab passe à la vraisemblance).
xdotool mousemove 735 340; sleep 0.3; xdotool mousedown 1; sleep 0.3
for x in 725 705 685 665 650; do xdotool mousemove $x 345; sleep 0.15; done
xdotool mouseup 1; sleep 1.5; photo 5c-glisse
clic 425 650
residuel() { touches Return Tab ctrl+a; taper "$1"; touches Return; sleep 0.5; pas; touches Down; }
residuel 1; residuel 3; residuel 1
photo 5c-reevaluation
clic 530 159; sleep 1; photo 5c-fiches
# La fiche de R3 : le premier contenu s'ouvre à la souris, Tab passe aux suivants en sautant ceux de l'étude.
clic 430 353; clic 1000 288; touches ctrl+a
ligne "Un concurrent vole encore des informations de R&D par le prestataire informatique" \
  "La direction maintient ce risque à un niveau élevé malgré les mesures prévues : le prestataire informatique est relativement opposé à leur mise en place." \
  "Droits d'accès élevés du prestataire ; sécurité insuffisante de son système d'information" \
  "Changement profond des méthodes de travail du prestataire" \
  "Entrer dans le capital du prestataire pour modifier la gouvernance en matière de sécurité numérique ; sinon, changer de prestataire"
photo 5c-fiche-r3
arret 5c

etape "5d : cadre de suivi (p. 81)"
page 510; photo 5d-indicateurs
clic 537 121; sleep 1; clic 507 152; sleep 1; photo 5d-cadre
arret 5d

etape "Enregistrement"
touches ctrl+s; sleep 2
etude_attendue "enregistrement" "\\|false\\|"
cp "$FICHIER" "$SORTIE/biotech-saisie.ebiosrm"
grep -q "Comité de pilotage" "$SORTIE/biotech-saisie.ebiosrm" || echec "5d : la trame du guide n'est pas dans l'étude"

etape "Comparaison avec l'exemple construit par le code (ateliers 1 à 5)"
pharo evaluate "| etude ecarts |
  etude := EbiosRMFormatEtude new etudeDepuis: '$SORTIE/biotech-saisie.ebiosrm' asFileReference contents.
  EbiosRMJournal sur: etude.
  ecarts := EbiosRMExempleBiotech ecartsAtelier5Avec: etude.
  '$SORTIE/ecarts.txt' asFileReference ensureDelete; writeStreamDo: [ :s | ecarts do: [ :each | s nextPutAll: each; lf ] ].
  ecarts size" >/dev/null
[ -e "$SORTIE/ecarts.txt" ] || echec "comparaison non faite"
if [ -s "$SORTIE/ecarts.txt" ]; then cat "$SORTIE/ecarts.txt"; echec "$(grep -c . "$SORTIE/ecarts.txt") écart(s) avec l'exemple"; fi
echo "Étude saisie identique à l'exemple : $(grep -c '"id"' "$SORTIE/biotech-saisie.ebiosrm") éléments."

etape "Exports"
exporter() { page "$1"; touches ctrl+e; sleep 1.5; touches Return; sleep 1.5; touches Return; sleep 3; touches Return; sleep 0.5; }
for y in 447 468 489 510; do exporter $y; done
for f in "$T/maison/Documents"/*.html; do cp "$f" "$SORTIE/"; done
[ "$(ls "$SORTIE"/*.html 2>/dev/null | wc -l)" -eq 4 ] || echec "exports : 4 pages HTML attendues"
contient() { grep -q "$2" "$SORTIE"/*"Activité $1"*.html || echec "export $1 : « $2 » absent"; }
contient 5a "Couverture des événements redoutés"
contient 5b '<tr class="groupe"><th colspan="10">Gouvernance</th></tr>'
contient 5c '<section class="fiche"><h2>RR3 — Un concurrent vole encore'
contient 5d "Comité de pilotage"
echo "Exports : 4 pages HTML ; plan de traitement par catégorie, fiches des risques résiduels."

etape "Fermeture"
touches alt+F4
for _ in $(seq 40); do vivante || break; sleep 0.25; done
vivante && { photo echec; echec "Alt+F4 ne ferme pas l'application"; }
[ ! -e "$T/maison/.local/share/EbiosRM/journal.log" ] || { cp "$T/maison/.local/share/EbiosRM/journal.log" "$SORTIE/"; echec "erreurs au journal : voir build/recette5/journal.log"; }
etape "Recette de l'atelier 5 réussie"
