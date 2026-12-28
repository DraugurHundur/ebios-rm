#!/usr/bin/env bash
# Recette de l'atelier 4 (J48) : les ateliers 1 à 3 de l'exemple biotech (EbiosRMExempleBiotech) ouverts dans le
# paquet Linux, puis l'atelier 4 du guide (v1.5, p. 63-67) et de la fiche méthode n° 8 saisi au clavier, avec la souris
# seulement pour les boutons, les onglets, les listes et l'arborescence ; enregistré, et comparé à l'exemple construit
# par le code (ateliers 1 à 4) : aucun écart admis.
# Photos dans build/captures/recette4-*.png ; étude dans build/recette4/biotech-saisie.ebiosrm.
# ARRET=1b, 4a ou 4b : s'arrêter après cette partie, pour mettre la recette au point.
source "$(dirname "$0")/commun.sh"
PREFIXE=recette4
source "$(dirname "$0")/ecran-paquet.sh"
source "$(dirname "$0")/saisie.sh"
SORTIE="$BUILD/recette4"; mkdir -p "$SORTIE"; rm -f "$SORTIE"/*
mkdir -p "$T/maison/Documents"
FICHIER="$T/maison/Documents/Société de biotechnologie (exemple du guide).ebiosrm"
arret() { [ "${ARRET:-}" != "$1" ] || { photo arret; echo "Arrêt après $1"; exit 0; }; }

# dessine <photo> : la zone du graphe n'est pas vide (essai de J48 : un graphe absent que rien ne signalait).
dessine() {
  local n; n=$(convert "$CAPTURES/$PREFIXE-$1.png" -crop 820x250+430+490 +repage -format %k info:)
  [ "$n" -gt 20 ] || echec "$1 : graphe vide ($n couleurs)"
}

etape "Les ateliers 1 à 3 de l'exemple, écrits par le code"
image_prete
pharo evaluate "EbiosRMExempleBiotech ecrireAtelier3Dans: '$FICHIER' asFileReference. 'ok'" >/dev/null
[ -s "$FICHIER" ] || echec "exemple des ateliers 1 à 3 absent"

etape "Lancement et ouverture"
lancer env
BASE=$(sonde morphes)
touches ctrl+o; sleep 1.5
touches Down Return; sleep 2; photo version
clic 959 620; sleep 1
etude_attendue "ouverture" '^1a\|Société de biotechnologie \(exemple du guide\)\|1\.0\|'

etape "1b : les biens supports visés par l'atelier 4"
page 132
clic 655 121; sleep 0.5
bien() { clic 550 152; ligne "$@"; pas; }
bien "Postes de travail" "Postes des salariés, dont ceux de la R&D et du service RH ; l'un d'eux est relié directement à Internet" "DSI" "VM1"
bien "Messagerie" "Messagerie de l'entreprise" "DSI" "VM1"
bien "Réseaux internes" "Réseaux bureautique et IT du site de Paris, réseau local de la R&D" "DSI" "VM1"
bien "Personnel" "Salariés et prestataires présents sur le site, dont l'équipe R&D et le personnel d'entretien des locaux" "DSI" "VM1"
photo 1b-biens-supports
arret 1b

etape "4a : scénarios opérationnels, actions et modes opératoires"
page 384
# Un scénario : son nom est ouvert ; Tab passe au scénario stratégique (rempli par le chemin), au chemin, à
# l'objectif visé, à la description. Vide : la cellule n'est pas touchée.
scenario() { clic 461 121; sleep 0.5; clic 520 151; ligne "$1" "" "$2" "$3" "$4"; pas; }
scenario "Vol des travaux de R&D par un canal d'exfiltration direct" CA1 "Vol et exploitation de données de R&D" \
  "Un concurrent vole des travaux de recherche en créant un canal d'exfiltration de données portant directement sur le système d'information de la R&D."
photo 4a-scenario
clic 574 121; sleep 1
# Une action, après la précédente : son nom est ouvert ; Tab passe à l'action élémentaire, à la phase (celle de
# l'action élémentaire), au bien support, aux actions qui précèdent, à l'objectif.
action() { clic 503 186; ligne "$1" "$2" "" "$3" "$4" "${5:-}"; pas; }
action "Reconnaissance externe sources ouvertes" AE1 "" ""
action "Reconnaissance externe avancée" AE3 "" ""
action "Intrusion via un canal d'accès préexistant" AE10 BS8 1
action "Intrusion via mail d'hameçonnage sur service RH" AE5 BS7 1
action "Intrusion via le site du comité d'entreprise (point d'eau)" AE6 BS6 1
action "Corruption d'un personnel de l'équipe R&D" AE4 BS9 1 oui
action "Corruption d'un prestataire d'entretien des locaux" AE4 BS9 2
action "Clé USB piégée connectée sur un poste de R&D" AE11 BS6 7 oui
action "Reconnaissance interne réseaux bureautique & IT site de Paris" AE15 BS8 "3, 4, 5"
action "Latéralisation vers réseau LAN R&D" AE18 BS8 9
action "Exploitation maliciel de collecte et d'exfiltration" AE21 BS1 10
action "Création et maintien d'un canal d'exfiltration via un poste Internet" AE21 BS6 11 oui
photo 4a-actions; dessine 4a-actions
clic 711 121; sleep 1
mode() { clic 530 186; ligne "$@"; pas; }
mode "Intrusion par la messagerie RH, le site du comité d'entreprise ou un canal caché" "1, 3, 4, 5, 9, 10, 11, 12" \
  "L'attaquant s'introduit dans le système d'information par une attaque ciblée sur la messagerie du service des ressources humaines en piégeant le site du comité d'entreprise ou en exploitant un canal caché préexistant. Il accède ensuite aux données stratégiques de R&D du fait notamment de l'absence de cloisonnement entre les réseaux internes puis les exfiltre en utilisant le canal caché voire un canal légitime."
mode "Corruption d'un salarié de l'équipe R&D" "1, 6" \
  "L'attaquant corrompt un salarié de l'équipe R&D qui récupère ensuite facilement les informations depuis son poste de travail, dans la mesure où aucune action de supervision n'est réalisée."
mode "Clé USB piégée par le personnel d'entretien" "2, 7, 8" \
  "L'attaquant corrompt un personnel d'entretien des locaux et lui demande de brancher une clé USB préalablement piégée sur un poste de travail de R&D. Cette opération est facilitée par le fait que l'entretien des locaux est réalisé en dehors des heures ouvrées, que le personnel d'entretien a accès librement au bureau d'études et que les ports USB ne sont soumis à aucune restriction."
photo 4a-modes
scenario "Vol de travaux de R&D par le laboratoire" CA2 "" "Un concurrent vole des travaux de recherche en créant un canal d'exfiltration de données sur le système d'information du laboratoire, qui détient une partie des travaux."
scenario "Vol des travaux de R&D par le prestataire informatique" CA3 "" "Le prestataire dispose de droits d'accès élevés sur le système d'information de la société, et la sécurité du sien est faible."
scenario "Arrêt de la production par l'équipement de maintenance" CA4 "" "Un activiste provoque un arrêt de la production industrielle par compromission de l'équipement de maintenance du fournisseur de matériel."
scenario "Perturbation de la distribution par l'étiquetage" CA5 "" "Un activiste perturbe la distribution de vaccins en modifiant leur étiquetage."
photo 4a-scenarios
arret 4a

etape "4b : cotation, vraisemblance, synthèse"
page 405
# La méthode, tapée dans sa liste.
methode() { clic 700 122; touches ctrl+a; taper "$1"; touches Return; sleep 1; }
methode "avanc"
photo 4b-methode
# Les cotes de la fiche n° 8 : la première ligne à la souris ; Entrée ouvre la probabilité, Tab passe à la difficulté.
# L'Entrée du pavé numérique valide (W3 : elle ouvrait la case sans la valider).
clic 600 242
cote() { touches Return; taper "$1"; touches Tab; taper "$2"; touches KP_Enter; sleep 0.5; pas; touches Down; }
cote 3 1; cote 2 2; cote 2 1; cote 4 1; cote 4 1; cote 1 2; cote 3 2; cote 3 1; cote 3 2; cote 4 3; cote 4 1; cote 3 3
photo 4b-cotation
clic 548 159; sleep 1; photo 4b-vraisemblance-avancee
clic 658 159; sleep 1.5; photo 4b-points-critiques; dessine 4b-points-critiques
clic 459 159; sleep 1
methode "expr"
# La table de la p. 67 : le scénario 1, ses trois modes opératoires (non cotés), puis les scénarios 2 à 5.
clic 600 230
directe() { touches Return; taper "$1"; touches Return; sleep 0.5; pas; }
directe 3; photo 4b-expresse-debut; touches Down Down Down Down
directe 2; touches Down
directe 4; touches Down
directe 2; touches Down
directe 1
photo 4b-expresse
clic 1025 159; sleep 1; photo 4b-synthese
arret 4b

etape "Enregistrement"
touches ctrl+s; sleep 2
etude_attendue "enregistrement" "\\|false\\|"
cp "$FICHIER" "$SORTIE/biotech-saisie.ebiosrm"

etape "Comparaison avec l'exemple construit par le code (ateliers 1 à 4)"
pharo evaluate "| etude ecarts |
  etude := EbiosRMFormatEtude new etudeDepuis: '$SORTIE/biotech-saisie.ebiosrm' asFileReference contents.
  ecarts := EbiosRMExempleBiotech ecartsAtelier4Avec: etude.
  '$SORTIE/ecarts.txt' asFileReference ensureDelete; writeStreamDo: [ :s | ecarts do: [ :each | s nextPutAll: each; lf ] ].
  ecarts size" >/dev/null
if [ -s "$SORTIE/ecarts.txt" ]; then cat "$SORTIE/ecarts.txt"; echec "$(grep -c . "$SORTIE/ecarts.txt") écart(s) avec l'exemple"; fi
echo "Étude saisie identique à l'exemple : $(grep -c '"id"' "$SORTIE/biotech-saisie.ebiosrm") éléments."

etape "Exports"
exporter() { page "$1"; touches ctrl+e; sleep 1.5; touches Return; sleep 1.5; touches Return; sleep 3; touches Return; sleep 0.5; }
for y in 384 405; do exporter $y; done
for f in "$T/maison/Documents"/*.html; do cp "$f" "$SORTIE/"; done
[ "$(ls "$SORTIE"/*.html 2>/dev/null | wc -l)" -eq 2 ] || echec "exports : 2 pages HTML attendues"
# 4a : les actions et le graphe de SO1 ; 4b : la synthèse du guide (p. 67).
H4A=$(grep -l "Scénario opérationnel SO1" "$SORTIE"/*.html | head -1)
[ -n "$H4A" ] || echec "export 4a : graphe de SO1 absent"
H4B=$(grep -l "Synthèse des scénarios opérationnels" "$SORTIE"/*.html | head -1)
[ -n "$H4B" ] || echec "export 4b : synthèse absente"
grep -q "<td>V4 Quasi certain</td>" "$H4B" || echec "export 4b : vraisemblance de SO3 absente"
echo "Exports : $(ls "$SORTIE"/*.html | wc -l) pages HTML ; graphe en 4a, synthèse en 4b."

etape "Fermeture"
touches alt+F4
for _ in $(seq 40); do vivante || break; sleep 0.25; done
vivante && { photo echec; echec "Alt+F4 ne ferme pas l'application"; }
[ ! -e "$T/maison/.local/share/EbiosRM/journal.log" ] || { cp "$T/maison/.local/share/EbiosRM/journal.log" "$SORTIE/"; echec "erreurs au journal : voir build/recette4/journal.log"; }
etape "Recette de l'atelier 4 réussie"
