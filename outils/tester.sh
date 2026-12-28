#!/usr/bin/env bash
# Lance tous les tests du projet, en deux processus de durées voisines (J56).
# Chacun a son dossier de données. Sort en erreur si un test est rouge, après avoir tout lancé.
source "$(dirname "$0")/commun.sh"
image_prete
etape "Tests"
rm -rf "$BUILD/tests"; mkdir -p "$BUILD/tests/donnees-1" "$BUILD/tests/donnees-2"
cd "$BUILD/tests"
lot() {
  XDG_DATA_HOME="$BUILD/tests/donnees-$1" "$PHARO" --headless "$IMAGE" --no-default-preferences \
    test --junit-xml-output --fail-on-failure "$2" >"$BUILD/tests/lot-$1.log" 2>&1
}
lot 1 "EbiosRM-(IHM|Modele)-Tests" & UN=$!
lot 2 "EbiosRM-(Robustesse|Socle|Cartographies|Correctifs|Deploiement|Prototypes)-Tests" & DEUX=$!
CODE=0
# Un paquet de tests ajouté plus tard doit être dans un des deux lots.
for p in "$RACINE"/src/*-Tests; do
  [[ "$(basename "$p")" =~ ^EbiosRM-(IHM|Modele|Robustesse|Socle|Cartographies|Correctifs|Deploiement|Prototypes)-Tests$ ]] || { echo "ÉCHEC : $(basename "$p") n'est dans aucun lot de tester.sh"; CODE=1; }
done
wait "$UN" || CODE=1
wait "$DEUX" || CODE=1
cat "$BUILD/tests/lot-1.log" "$BUILD/tests/lot-2.log"
[ "$(grep -c ' run, ' "$BUILD"/tests/lot-?.log | awk -F: '{s+=$2} END {print s}')" -eq 2 ] || echec "un des deux lots n'est pas allé au bout"
exit "$CODE"
