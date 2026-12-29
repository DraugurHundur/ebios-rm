#!/usr/bin/env bash
# Recette du robot et des imports (J73), dans le paquet Linux, à la souris et au clavier : préparer une demande et la
# copier, reprendre une réponse lue dans un fichier, écarter une ligne, annuler, valider,
# importer plusieurs tableaux, écrire une base de connaissances.
# Aucun robot n'est appelé : la réponse est écrite ici.
# Photos dans build/captures/recette-robot-*.png ; fichiers dans build/recette-robot.
# ARRET=demande, reponse, valider, tableaux ou base : s'arrêter après cette partie.
source "$(dirname "$0")/commun.sh"
PREFIXE=recette-robot
source "$(dirname "$0")/ecran-paquet.sh"
source "$(dirname "$0")/saisie.sh"
SORTIE="$BUILD/recette-robot"; mkdir -p "$SORTIE"; rm -f "$SORTIE"/*
D="$T/maison/Documents"; mkdir -p "$D"
FICHIER="$D/etude.ebiosrm"
arret() { [ "${ARRET:-}" != "$1" ] || { photo arret; echo "Arrêt après $1"; exit 0; }; }
menu_etude() { clic 163 12; sleep 0.5; clic 236 "$1"; sleep 1.5; }

etape "Les ateliers 1 et 2 de l'exemple, écrits par le code"
image_prete
pharo evaluate "'$FICHIER' asFileReference writeStreamDo: [ :s | s nextPutAll: (EbiosRMFormatEtude new texteDe: EbiosRMExempleBiotech atelier3a) ]. 'ok'" >/dev/null
[ -s "$FICHIER" ] || echec "exemple absent"

etape "Lancement et ouverture"
lancer env
BASE=$(sonde morphes)
touches ctrl+o; sleep 1.5
touches Down Return; sleep 2
clic 959 620; sleep 1; photo ouverture # « Consulter ou poursuivre »

etape "Demander : 1c, avec les valeurs métier, puis Copier"
page 153
menu_etude 53; photo demande
clic 87 245; clic 87 276; photo demande-cochee
clic 1035 726; photo demande-copiee
clic 1148 726; sleep 0.5
arret demande

etape "La demande collée par erreur à la place de la réponse est refusée ; la réponse se lit dans un fichier"
cat > "$D/reponse.txt" <<'TXT'
Voici mes propositions :
```json
{ "evenementsRedoutes": [
  { "libelle": "Vol de souches de référence", "valeurMetier": "VM1", "impacts": ["Impacts financiers"], "gravite": "G3", "justification": "Hypothèse : les souches ne sont pas dupliquées." },
  { "libelle": "Écarté à la relecture", "valeurMetier": "VM2", "gravite": "G2" },
  { "libelle": "Rattaché à rien", "valeurMetier": "VM9", "gravite": "G2" },
] }
```
TXT
menu_etude 71
clic 294 650; clic 876 650; sleep 1; photo demande-refusee
clic 390 650; sleep 1.5; touches Down Return; sleep 1.5; photo reponse-fichier
clic 876 650; sleep 1.5; photo apercu
# La deuxième ligne, décochée.
clic 162 312; sleep 1; photo ligne-ecartee
clic 981 726; sleep 1.5; photo importee
touches Return; sleep 1; photo page-marquee
etude_attendue "import de la réponse" "\\|true\\|"
arret reponse

etape "Annuler puis rétablir l'import, enregistrer, valider"
touches ctrl+z; sleep 1; photo annule
etude_attendue "annulation" "\\|false\\|"
touches ctrl+y; sleep 1; touches ctrl+s; sleep 2
etude_attendue "enregistrement" "\\|false\\|"
cp "$FICHIER" "$SORTIE/a-valider.ebiosrm"
menu_etude 89; photo propositions
clic 875 610; clic 983 610; touches ctrl+s; sleep 2
cp "$FICHIER" "$SORTIE/validee.ebiosrm"
compte() { grep -c "\"type\":\"$1\"" "$SORTIE/$2" || true; }
[ "$(compte Proposition a-valider.ebiosrm)" = 1 ] || echec "une proposition à valider attendue"
[ "$(compte Proposition validee.ebiosrm)" = 0 ] || echec "la proposition reste à valider"
[ "$(compte EvenementRedoute validee.ebiosrm)" = 8 ] || echec "un seul événement ajouté attendu"
grep -q "Vol de souches de référence" "$SORTIE/validee.ebiosrm" || echec "accents de la réponse"
echo "Une proposition reprise, une écartée, une refusée ; annulée, rétablie, validée."
arret valider

etape "Importer plusieurs tableaux"
rm "$D/reponse.txt"
cat > "$D/tableaux.json" <<'JSON'
{ "missions": [ { "libelle": "Former les laboratoires" } ],
  "valeursMetier": [ { "libelle": "Supports de formation", "nature": "Information", "missions": [ "Former les laboratoires" ] } ],
  "biensSupports": [ { "libelle": "Plateforme de cours", "valeursMetier": [ "Supports de formation" ] } ] }
JSON
clic 30 12; sleep 0.8; clic 75 161; sleep 1.5; photo tableaux-fichier
touches Down Return; sleep 2; photo tableaux-apercu
touches Return; sleep 2; photo tableaux-fait; touches Return; sleep 0.5
touches ctrl+s; sleep 2; cp "$FICHIER" "$SORTIE/tableaux.ebiosrm"
[ "$(compte Mission tableaux.ebiosrm)" = 2 ] && grep -q "Plateforme de cours" "$SORTIE/tableaux.ebiosrm" || echec "import de plusieurs tableaux"
arret tableaux

etape "Écrire une base de connaissances"
rm "$D/tableaux.json"
page 552; photo options
arret base
clic 970 264; sleep 1.5; photo base-fichier
touches Return; sleep 2; photo base-ecrite; touches Return; sleep 0.5
[ -s "$D/Base de connaissances.json" ] || echec "base non écrite"
cp "$D/Base de connaissances.json" "$SORTIE/"
pharo evaluate "| b | b := EbiosRMBaseConnaissances lire: '$SORTIE/Base de connaissances.json' asFileReference.
  '$SORTIE/base.txt' asFileReference ensureDelete; writeStreamDo: [ :s | s print: (b section: 'actions') size ]" >/dev/null
[ "$(cat "$SORTIE/base.txt")" = 26 ] || echec "base écrite : $(cat "$SORTIE/base.txt") actions, 26 attendues"

etape "Fermeture"
touches alt+F4
for _ in $(seq 40); do vivante || break; sleep 0.25; done
vivante && { photo echec; echec "Alt+F4 ne ferme pas l'application"; }
[ ! -e "$T/maison/.local/share/EbiosRM/journal.log" ] || { cp "$T/maison/.local/share/EbiosRM/journal.log" "$SORTIE/"; echec "erreurs au journal : voir build/recette-robot/journal.log"; }
etape "Recette du robot et des imports réussie"
