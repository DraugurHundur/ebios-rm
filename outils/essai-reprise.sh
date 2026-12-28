#!/usr/bin/env bash
# Critère de J17 : après un arrêt forcé (kill -9), la dernière sauvegarde automatique est proposée.
# Une étude est modifiée en continu (une valeur métier toutes les 100 ms, sauvegarde automatique
# chaque seconde) ; Pharo est tué à un instant quelconque, puis relancé. Il doit proposer une reprise,
# identique à la sauvegarde présente sur le disque au moment de l'arrêt, et en retard d'au plus 2 s.
# Usage : essai-reprise.sh [nombre]
source "$(dirname "$0")/commun.sh"
image_prete
NOMBRE="${1:-5}"
TEMP="$(mktemp -d -p "$BUILD")" PID=
nettoyer() { [ -z "$PID" ] || kill -9 "$PID" 2>/dev/null || true; wait 2>/dev/null || true; rm -rf "$TEMP"; }
trap nettoyer EXIT
[ -z "${GARDER:-}" ] || trap - EXIT
export XDG_DATA_HOME="$TEMP/donnees"
F="$TEMP/étude d'essai.ebiosrm"
# Le chemin passe par l'environnement : un fichier .st n'est pas lu en UTF-8.
export ESSAI_FICHIER="$F"
cat > "$TEMP/ecrire.st" <<ST
| session n |
session := EbiosRMSession nouvelle: EbiosRMEssaiModeleEtude format: EbiosRMEssaiModeleFormat new.
session enregistrerSous: (OSEnvironment current at: 'ESSAI_FICHIER') asFileReference.
session demarrerSauvegardeAuto: 1.
n := 0.
"Sans écran, defer: exécute le bloc sur place : la sauvegarde automatique tourne alors dans son propre
 processus. Les ajouts tournent à la même priorité et, sans processPreemptionYields, ne l'interrompent jamais
 entre ses deux passes, comme dans l'application, où tout passe par le processus de l'interface (J31, J54 :
 lien vers un élément absent)."
Smalltalk vm processPreemptionYields: false.
[ [ (Delay forMilliseconds: 100) wait.
    UIManager default defer: [
      n := n + 1.
      session etude ajouter: (EbiosRMEssaiValeurMetier libelle: n printString) dans: #valeurs.
      Stdio stdout nextPutAll: n printString; lf; flush ] ] repeat ] forkAt: Processor userBackgroundPriority.
Semaphore new wait.
ST
cat > "$TEMP/lire.st" <<ST
| abandonnees session |
abandonnees := EbiosRMReprise abandonnees.
abandonnees size = 1 ifFalse: [ self error: 'reprises proposées : ' , abandonnees size printString ].
Stdio stdout nextPutAll: abandonnees first libelle utf8Encoded asString; lf.
session := abandonnees first reprendreAvec: EbiosRMEssaiModeleFormat new.
(session fichier fullName = (OSEnvironment current at: 'ESSAI_FICHIER') asFileReference fullName) ifFalse: [ self error: 'fichier perdu' ].
session estModifiee ifFalse: [ self error: 'reprise marquée comme enregistrée' ].
Stdio stdout nextPutAll: 'valeurs='; print: session etude valeurs size; lf.
session fermer.
EbiosRMReprise toutes isEmpty ifFalse: [ self error: 'description restante' ].
ST
executer() { exec "$PHARO" --headless "$IMAGE" st --no-source --quit "$1"; }
cd "$BUILD"
for i in $(seq "$NOMBRE"); do
  rm -rf "$XDG_DATA_HOME" "$F" "$TEMP"/*.secours-*
  executer "$TEMP/ecrire.st" > "$TEMP/sortie" 2>"$TEMP/erreurs" & PID=$!
  for _ in $(seq 100); do [ -s "$TEMP/sortie" ] && break; sleep 0.1; done
  [ -s "$TEMP/sortie" ] || { cat "$TEMP/erreurs" >&2; echec "aucune modification"; }
  sleep "$((2 + RANDOM % 3)).$(printf %03d $((RANDOM % 1000)))"
  kill -STOP "$PID"
  pgrep -P "$PID" >/dev/null && echec "Pharo n'est pas le processus $PID : essai sans valeur"
  kill -9 "$PID" 2>/dev/null || true; wait "$PID" 2>/dev/null || true; PID=
  derniere="$(grep -aoE '[0-9]+$' "$TEMP/sortie" | tail -1)"
  # À côté de l'étude, et nulle part ailleurs (J58).
  [ -z "$(find "$XDG_DATA_HOME" -name '*.ebiosrm*')" ] || echec "essai $i : une copie de l'étude est dans le dossier de réglages"
  sauvegarde="$(ls "$TEMP"/*.secours-??????.ebiosrm 2>/dev/null | head -1)"
  [ -n "$sauvegarde" ] || echec "essai $i : aucune sauvegarde automatique après $derniere modifications"
  attendu="$(grep -c '"type":"ValeurMetier"' "$sauvegarde")"
  sortie="$(executer "$TEMP/lire.st" 2>&1)" || { echo "$sortie" >&2; echec "essai $i : reprise impossible"; }
  lu="$(echo "$sortie" | grep -oE 'valeurs=[0-9]+' | cut -d= -f2)"
  [ "$lu" = "$attendu" ] || { echo "$sortie" >&2; echec "essai $i : reprise de $lu valeurs, sauvegarde de $attendu"; }
  [ $((derniere - lu)) -le 20 ] || echec "essai $i : sauvegarde en retard de $((derniere - lu)) modifications"
  [ -z "$(ls "$TEMP"/*.secours-* 2>/dev/null)" ] || echec "essai $i : une copie reste après la fermeture"
  echo "essai $i : arrêt après $derniere modifications, reprise de $lu ($(echo "$sortie" | head -1))"
done
echo "Reprise proposée et juste après chacun des $NOMBRE arrêts forcés."
