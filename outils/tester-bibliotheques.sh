#!/usr/bin/env bash
# Lance les suites de tests des bibliothèques dont dépend l'application.
# À utiliser quand une version change dans versions.env (quelques minutes).
source "$(dirname "$0")/commun.sh"
image_prete
mkdir -p "$BUILD/tests-bibliotheques"
cd "$BUILD/tests-bibliotheques"
rouge=0
for p in 'STON-Tests' 'Microdown.*-Tests' 'Commander.*-Tests' 'Spec2-.*Tests' 'Roassal-.*Tests' \
         'Athens-.*Tests' 'Rubric-Tests' 'Morphic-.*Tests' 'UnifiedFFI-Tests' 'Graphics-Tests' \
         'Text-Tests' 'Kernel.*Tests.*' 'Collections.*Tests.*' 'FileSystem.*Tests.*'; do
  "$PHARO" --headless "$IMAGE" --no-default-preferences test --fail-on-failure "$p" >dernier.log 2>&1 \
    || { rouge=1; cp dernier.log "echec-${p//[^A-Za-z0-9]/_}.log"; }
  printf '%-24s %s\n' "$p" "$(grep -E '^[0-9]+ run' dernier.log || echo 'aucun résultat')"
done
[ "$rouge" = 0 ] || echec "au moins une suite est rouge, voir $PWD"
