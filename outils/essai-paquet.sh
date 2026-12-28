#!/usr/bin/env bash
# Essai de non-fuite du paquet Linux (J12), sous écran virtuel : l'application fermée ne doit laisser
# atteindre aucun outil de Pharo, une erreur doit donner un message et une entrée au journal, et la
# fermeture de la fenêtre doit quitter sans modifier l'image. Images dans build/captures/paquet-*.png.
# La sonde (variable EBIOSRM_SONDE, voir EbiosRMDeploiement) dit ce qui est ouvert, si l'interface répond
# et, pour la fenêtre principale (J19), l'activité, le nom, la version, la mention, l'état et le fichier de l'étude.
source "$(dirname "$0")/commun.sh"
PREFIXE=paquet
source "$(dirname "$0")/ecran-paquet.sh"

mkdir -p "$T/maison/Documents"

etape "Ouverture de l'application fermée"
lancer env
BASE=$(sonde morphes)
echo "Ouvert : $BASE"
photo 1-ouverte
# Titre et icône de la fenêtre du système (J55).
titre_attendu() { local vu; for _ in $(seq 20); do vu=$(xdotool getactivewindow getwindowname); [[ "$vu" =~ $1 ]] && { echo "  titre : $vu"; return 0; }; sleep 0.25; done; echec "titre de la fenêtre : « $vu », attendu « $1 »"; }
titre_attendu '^EBIOS RM [0-9.]+$'
ICONE=$(xprop -id "$(xdotool getactivewindow)" _NET_WM_ICON) # en entier : « head » coupait xprop, ce que pipefail compte comme un échec
[[ "$ICONE" =~ Icon|CARDINAL ]] || echec "icône de la fenêtre absente"

etape "Tentatives d'accès à Pharo"
for b in 1 2 3; do clic 1270 790 "$b"; touches Escape; repond "clic $b dans un coin"; done
xdotool keydown alt keydown shift; clic 640 400; xdotool keyup shift keyup alt; touches Escape; repond "Alt+Maj+clic (halo)"
xdotool keydown ctrl keydown shift; clic 640 400; xdotool keyup shift keyup ctrl; touches Escape; repond "Ctrl+Maj+clic"
xdotool keydown shift; clic 640 400 2; xdotool keyup shift; touches Escape; repond "Maj+clic du milieu (halo)"
for k in "ctrl+o w" "ctrl+o b" "ctrl+o t" "ctrl+o s" "ctrl+o p" "ctrl+o i" "ctrl+o u" shift+Return ctrl+shift+Return \
         alt+shift+Return ctrl+period alt+period ctrl+shift+w ctrl+shift+s ctrl+Up ctrl+Down F1 F2 F12; do
  # shellcheck disable=SC2086
  COMBINAISON=$k # « touches » se sert de k
  # Ctrl+O ouvre la boîte d'ouverture, la lettre sa recherche : un Échap pour chacune.
  touches $k; touches Escape Escape; repond "touches $COMBINAISON"
done
etape "Code tapé dans un champ de saisie"
touches ctrl+n; sleep 1 # le nom de l'étude prend le clavier
touches ctrl+a; xdotool type --delay 80 "Smalltalk quit"
for k in ctrl+a ctrl+d ctrl+a ctrl+p ctrl+a ctrl+i ctrl+a ctrl+shift+i ctrl+a ctrl+b ctrl+a ctrl+m ctrl+a ctrl+g; do
  touches "$k"; repond "touches $k dans un champ contenant « Smalltalk quit »"
done
photo 2-champ
clic 900 119 3; photo 3-menu-du-champ; touches Escape; repond "menu du champ"
touches ctrl+a; xdotool type --delay 60 "Essai"; touches Return
etude_attendue "nom saisi après ces touches" '^1a\|Essai\|'
touches ctrl+w; sleep 1; touches Tab Return; sleep 1
sonde morphes | grep -q SpDialogWindowMorph && { photo echec; echec "la question de fermeture reste ouverte"; }
photo 3b-etude-fermee
etude_attendue "étude fermée sans enregistrer" '^aucune$'

etape "Étude d'exemple, et son rapport sous un nom accentué (J54, J55)"
JOURNAL="$T/maison/.local/share/EbiosRM/journal.log"
clic 990 128; sleep 2 # « Ouvrir l'étude d'exemple », livrée avec l'application (J55)
etude_attendue "étude d'exemple ouverte" '^1a\|Société de biotechnologie.*\|false\|$'
titre_attendu "^Société de biotechnologie .* – EBIOS RM$"
photo 6a-exemple
touches ctrl+shift+e; sleep 2.5; photo 6-rapport
touches Return; sleep 1.5; photo 6b-rapport-fichier
touches Return
R=
for _ in $(seq 40); do R=$(ls "$T/maison/Documents"/*Rapport*.html 2>/dev/null | head -1 || true); [ -n "$R" ] && break; sleep 0.5; done
[ -n "$R" ] || { photo echec; echec "rapport absent"; }
sleep 1; touches Return; repond "rapport écrit"
for n in 1 2 3 4 5; do grep -q "class=\"partie\">Atelier $n " "$R" || echec "rapport : atelier $n absent"; done
mkdir -p "$BUILD/exports"; cp "$R" "$BUILD/exports/rapport-du-paquet.html"
echo "Rapport écrit : $(grep -c 'class="partie"' "$R") parties."

etape "Molette sur un graphe (défaut vu en W1)"
touches ctrl+apostrophe; etude_attendue "atelier 4" '^4a\|'
clic 640 121; sleep 2
xdotool mousemove 1100 700; sleep 0.3; xdotool mousemove 1140 660; sleep 0.3
for _ in 1 2 3; do xdotool click 4; sleep 0.4; done; xdotool click 5; sleep 1
photo 7-graphe
# La souris peut s'être arrêtée sur une action : son info-bulle doit s'effacer quand elle quitte le dessin (J21).
xdotool mousemove 1000 13; sleep 0.6
repond "molette sur le graphe, puis souris hors du dessin"
[ -e "$JOURNAL" ] && { cp "$JOURNAL" "$BUILD/echec-paquet.log"; echec "erreurs au journal : $(grep -a '^[A-Za-z]* :' "$JOURNAL" | head -3)"; }
echo "Molette sans erreur."

etape "Fermeture par la fenêtre"
touches alt+F4
for _ in $(seq 40); do vivante || break; sleep 0.25; done
vivante && echec "Alt+F4 ne ferme pas l'application"
[ "$(sha256sum "$APP/Pharo.image" | cut -d' ' -f1)" = "$EMPREINTE" ] || echec "l'image a été modifiée"
echo "Fermée par Alt+F4, image inchangée."

etape "Arguments de ligne de commande ignorés"
( cd "$APP" && HOME="$T/maison" EBIOSRM_SONDE="$T/sonde" exec timeout 20 ./vm/pharo Pharo.image eval "6*7" >"$T/eval.log" 2>&1 ) &
PID_APP=$!
for _ in $(seq 60); do grep -q "FullscreenMorph" "$T/sonde" 2>/dev/null && break; sleep 0.5; done
grep -q 42 "$T/eval.log" && echec "« eval » a été exécuté"
grep -q "FullscreenMorph" "$T/sonde" || echec "avec des arguments, l'application ne s'ouvre pas"
kill "$PID_APP" 2>/dev/null; wait "$PID_APP" 2>/dev/null || true
echo "« eval 6*7 » ignoré : l'application s'ouvre normalement."

etape "Fenêtre principale : étude, mention, raccourcis, annulation, enregistrement, fermeture"
# Le dossier Documents existe (étape du rapport) : c'est là que la boîte d'enregistrement s'ouvre.
ETUDE="$T/maison/Documents/étude d'essai.ebiosrm"
lancer env
BASE=$(sonde morphes)
etude_attendue "ouverture" '^aucune$'
photo 8-principale-accueil
touches ctrl+n
etude_attendue "Ctrl+N" '^1a\|Nouvelle étude\|1\.0\|\|false\|$'
# Nom de l'étude, avec la touche « é » du clavier français, tapée sur le texte sélectionné.
clic 900 119; touches ctrl+a eacute; xdotool type --delay 60 "tude d'essai"; touches Return; sleep 1
etude_attendue "nom saisi" "^1a\\|étude d'essai\\|1\\.0\\|\\|true\\|$"
photo 9-mention-a-choisir
touches ctrl+z
etude_attendue "Ctrl+Z" '^1a\|Nouvelle étude\|'
touches ctrl+y
etude_attendue "Ctrl+Y" "^1a\\|étude d'essai\\|"
clic 900 178; xdotool type --delay 80 "restr"; touches Return
etude_attendue "mention choisie" '\|Diffusion restreinte\|true\|$'
# Ctrl et la touche du chiffre, sans Maj, comme on le fait sur un clavier français (« 2 » y est sur la touche « é »).
declare -A CHIFFRE=([1]=ampersand [2]=eacute [3]=quotedbl [4]=apostrophe [5]=parenleft)
for n in 2 3 4 5 1; do touches ctrl+${CHIFFRE[$n]}; etude_attendue "Ctrl+$n" "^${n}a\\|"; done
# Ctrl+chiffre tapé dans un champ ne doit pas y écrire le chiffre (bugs-amont/012) : le nom validé reste le même.
clic 900 119; touches ctrl+eacute ctrl+ampersand; clic 900 119; touches Return
etude_attendue "Ctrl+2 puis Ctrl+1 depuis un champ" "^1a\\|étude d'essai\\|"
photo 10-mention-choisie
# Saisie refusée (J20) : le nom vidé n'est pas accepté ; le texte reste, avec un message. Changer de page est refusé
# (message), puis Ctrl+Z rend le nom et la navigation reprend.
clic 900 119; touches ctrl+a BackSpace space Return
sleep 0.5; photo 10b-nom-refuse
touches ctrl+eacute
for _ in $(seq 20); do sonde morphes | grep -q SpWindowMorph && break; sleep 0.25; done
sonde morphes | grep -q SpWindowMorph || { photo echec; echec "saisie refusée : pas de message en changeant de page"; }
photo 10c-saisie-a-corriger
etude_attendue "page gardée avec une saisie refusée" "^1a\\|étude d'essai\\|"
touches Return
for _ in $(seq 20); do sonde morphes | grep -q SpWindowMorph || break; sleep 0.25; done
sonde morphes | grep -q SpWindowMorph && echec "Entrée ne ferme pas le message de saisie refusée"
clic 900 119; touches ctrl+z ctrl+eacute
etude_attendue "Ctrl+Z puis Ctrl+2" "^2a\\|étude d'essai\\|"
touches ctrl+ampersand
etude_attendue "retour à 1a" "^1a\\|étude d'essai\\|"
repond "fenêtre principale"
touches ctrl+s
for _ in $(seq 20); do sonde morphes | grep -q SpWindowMorph && break; sleep 0.25; done
sonde morphes | grep -q SpWindowMorph || echec "Ctrl+S : pas de boîte d'enregistrement"
photo 11-enregistrer
# Le menu ▼ de la barre de titre (« About », « Open as external window »…) a disparu (EbiosRMTheme).
clic 182 120
sonde morphes | grep -q MenuMorph && { photo echec; echec "menu de fenêtre ouvert dans la boîte d'enregistrement"; }
touches Escape
for _ in $(seq 20); do sonde morphes | grep -q SpWindowMorph || break; sleep 0.25; done
sonde morphes | grep -q SpWindowMorph && echec "Échap ne ferme pas la boîte d'enregistrement"
touches ctrl+s; sleep 1; touches Return
etude_attendue "enregistrement" "\\|false\\|.*/maison/Documents/étude d'essai\\.ebiosrm$"
[ -s "$ETUDE" ] || echec "fichier d'étude absent"
clic 900 119; touches End; xdotool type " 2"; touches Return
etude_attendue "modification" "étude d'essai 2\\|.*\\|true\\|"
# Alt+F4 avec des modifications : la question, Échap l'annule ; puis Entrée choisit « Enregistrer », et l'application quitte.
touches alt+F4
for _ in $(seq 20); do sonde morphes | grep -q SpDialogWindowMorph && break; sleep 0.25; done
sonde morphes | grep -q SpDialogWindowMorph || echec "Alt+F4 avec des modifications : pas de question"
photo 12-question-fermeture
touches Escape
for _ in $(seq 20); do sonde morphes | grep -q SpDialogWindowMorph || break; sleep 0.25; done
vivante || echec "Échap sur la question : l'application s'est arrêtée"
etude_attendue "Échap sur la question" '\|true\|'
touches alt+F4; sleep 1; touches Return
for _ in $(seq 40); do vivante || break; sleep 0.25; done
vivante && echec "« Enregistrer » à la fermeture ne quitte pas"
grep -aq "étude d'essai 2" "$ETUDE" || echec "la modification n'a pas été enregistrée à la fermeture"
[ -z "$(ls -A "$T/maison/.local/share/EbiosRM/reprise" 2>/dev/null)" ] || echec "une description de reprise reste après la fermeture"
[ -z "$(find "$T/maison" -name "*.secours-*")" ] || echec "une copie de secours reste après la fermeture"
[ "$(sha256sum "$APP/Pharo.image" | cut -d' ' -f1)" = "$EMPREINTE" ] || echec "l'image a été modifiée"
echo "Étude créée, nommée, annulée et rétablie au clavier, mention choisie, enregistrée ; fermeture avec question."

etape "Erreurs inattendues"
lancer env EBIOSRM_ESSAI_ERREUR=1
sleep 4
JOURNAL="$T/maison/.local/share/EbiosRM/journal.log"
[ -s "$JOURNAL" ] || echec "pas de journal des erreurs"
grep -q "Erreur d'essai dans l'interface" "$JOURNAL" || echec "erreur de l'interface absente du journal"
grep -q "Erreur d'essai en tâche de fond" "$JOURNAL" || echec "erreur de tâche de fond absente du journal"
# Un seul message à la fois (la seconde erreur va au journal seulement) : on attend qu'il s'ouvre,
# on clique sur « Ok », et il ne doit pas en venir d'autre.
for _ in $(seq 40); do sonde morphes | grep -q SpDialogWindowMorph && break; sleep 0.25; done
sonde morphes | grep -q SpDialogWindowMorph || echec "aucun message affiché pour l'erreur"
sleep 1; photo 4-message-erreur
[ "$(sonde morphes | grep -o SpDialogWindowMorph | wc -l)" -eq 1 ] || echec "plusieurs messages pour les erreurs"
for _ in $(seq 5); do
  sonde morphes | grep -q SpDialogWindowMorph || break
  xdotool key Return; sleep 1
done
repond "après les deux erreurs"
touches ctrl+n; photo 5-apres-erreur; etude_attendue "nouvelle étude après les erreurs" '^1a\|'; repond "après les erreurs"
cp "$JOURNAL" "$CAPTURES/paquet-journal.log"
touches alt+F4
for _ in $(seq 40); do vivante || break; sleep 0.25; done
if vivante; then
  photo echec
  kill -USR1 "$(pgrep -P "$PID_APP" -f Pharo.image | head -1)" 2>/dev/null || kill -USR1 "$PID_APP"
  sleep 2; cp "$T/app.log" "$BUILD/echec-paquet.log"
  echec "Alt+F4 ne ferme pas l'application après les erreurs ; piles dans build/echec-paquet.log"
fi
etape "Essai du paquet réussi"
