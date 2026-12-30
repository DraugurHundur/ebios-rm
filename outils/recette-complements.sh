#!/usr/bin/env bash
# Recette des nouveautés de la 1.2 (J78), dans le paquet Linux, à la souris et au clavier : écarter un événement
# redouté, ajouter un référentiel fourni, choisir une technique ATT&CK, placer un risque à une étape du plan,
# puis enregistrer et écrire le rapport.
# Photos dans build/captures/recette-complements-*.png ; fichiers dans build/recette-complements.
# ARRET=evenement, referentiel, technique ou etape : s'arrêter après cette partie.
source "$(dirname "$0")/commun.sh"
PREFIXE=recette-complements
source "$(dirname "$0")/ecran-paquet.sh"
source "$(dirname "$0")/saisie.sh"
SORTIE="$BUILD/recette-complements"; mkdir -p "$SORTIE"; rm -f "$SORTIE"/*
D="$T/maison/Documents"; mkdir -p "$D"
FICHIER="$D/etude.ebiosrm"
arret() { [ "${ARRET:-}" != "$1" ] || { photo arret; echo "Arrêt après $1"; exit 0; }; }

etape "L'exemple complet, écrit par le code"
image_prete
pharo evaluate "'$FICHIER' asFileReference writeStreamDo: [ :s | s nextPutAll: (EbiosRMFormatEtude new texteDe: EbiosRMExempleBiotech atelier5) ]. 'ok'" >/dev/null
[ -s "$FICHIER" ] || echec "exemple absent"

etape "Lancement et ouverture"
lancer env
BASE=$(sonde morphes)
touches ctrl+o; sleep 1.5
touches Down Return; sleep 2
clic 959 620; sleep 1; photo ouverture # « Consulter ou poursuivre »

etape "1c : écarter ER3, avec un motif"
page 153; clic 1073 586; sleep 0.8; photo evenement-ecarte
clic 1195 588; sleep 0.5; touches ctrl+a; taper "Traité par une autre étude"; touches Return; sleep 0.8; photo evenement-motif
arret evenement

etape "1d : ajouter un référentiel fourni, dont une exigence sans objet"
page 174; clic 965 122; sleep 1.2; photo referentiel-choix
clic 320 304; sleep 0.5; clic 818 556; sleep 1.2; photo referentiel-ajoute
touches Down Down; clic 680 168; sleep 0.8; photo sans-objet
arret referentiel

etape "4a : choisir une technique ATT&CK"
page 384; clic 880 121; sleep 1.2
clic 425 566; sleep 0.5; clic 995 157; sleep 1.5
taper "attachment"; sleep 0.5; clic 196 304; sleep 0.8; photo technique-choisie
clic 929 685; sleep 1; photo technique-ajoutee
arret technique

etape "5c : une étape par échéance, R4 placé à neuf mois"
page 489; clic 599 161; sleep 1; clic 652 203; sleep 1.5
clic 460 327; touches Escape; sleep 0.8; photo etapes
# ER3 écarté, R1 à R3 n'ont plus de gravité ni de place sur la carte.
xdotool mousemove 979 328; sleep 0.2; xdotool mousedown 1; sleep 0.3
for x in 968 950 930 915 899; do xdotool mousemove $x 328; sleep 0.1; done
xdotool mouseup 1; sleep 1; photo etape-placee
arret etape

etape "Enregistrer et relire"
touches ctrl+s; sleep 2
etude_attendue "enregistrement" "\\|false\\|"
cp "$FICHIER" "$SORTIE/etude.ebiosrm"
pharo evaluate "| e er ae r4 |
  e := EbiosRMFormatEtude new etudeDepuis: '$SORTIE/etude.ebiosrm' asFileReference contents.
  EbiosRMJournal sur: e.
  er := e evenementsRedoutes third. ae := e actionsElementaires detect: [ :a | a reference = 'AE5' ]. r4 := e risques fourth.
  '$SORTIE/constat.txt' asFileReference ensureDelete; writeStreamDo: [ :s |
    { (er retenu ifTrue: [ 'retenu ' ] ifFalse: [ 'écarté ' ]) , er motifNonRetenu.
      'référentiels ' , e referentiels size printString , ', exigences ' , e referentiels last exigences size printString , ', applicables ' , e referentiels last applicables size printString.
      ' ' join: ae techniques.
      '/' join: (e etapesDuPlan collect: [ :x | x mois printString , ' ' , (x vraisemblanceDe: r4) texte ]) } do: [ :l | s nextPutAll: l; lf ] ]" >/dev/null
cat > "$T/attendu.txt" <<'TXT'
écarté Traité par une autre étude
référentiels 4, exigences 22, applicables 21
T1566 T1204 T1566.001
3 V2/6 V2/9 V1/12 V1/18 V1
TXT
diff "$T/attendu.txt" "$SORTIE/constat.txt" || echec "l'étude enregistrée n'est pas celle qui a été saisie"
cat "$SORTIE/constat.txt"

etape "Le rapport"
touches ctrl+shift+e; sleep 2.5; photo rapport
touches Return; sleep 2; touches Return; sleep 8; photo rapport-ecrit; touches Return; sleep 0.5
cp "$D"/*.html "$SORTIE/" 2>/dev/null || echec "rapport absent"
for texte in "Traité par une autre étude" "T1566.001 Phishing: Spearphishing Attachment" "The MITRE Corporation" "Cartographie du risque à T0+9 mois" "Évolution des risques"; do
  grep -q "$texte" "$SORTIE"/*.html || echec "rapport : « $texte » absent"
done
echo "Rapport : événement écarté, techniques et étapes présents."

etape "Fermeture"
touches alt+F4
for _ in $(seq 40); do vivante || break; sleep 0.25; done
vivante && { photo echec; echec "Alt+F4 ne ferme pas l'application"; }
[ ! -e "$T/maison/.local/share/EbiosRM/journal.log" ] || { cp "$T/maison/.local/share/EbiosRM/journal.log" "$SORTIE/"; echec "erreurs au journal : voir build/recette-complements/journal.log"; }
etape "Recette des nouveautés réussie"
