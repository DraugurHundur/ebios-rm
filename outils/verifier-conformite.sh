#!/usr/bin/env bash
# docs/conformite.md (J55) : les 91 exigences fonctionnelles y figurent une fois, et chaque test ou script cité existe.
source "$(dirname "$0")/commun.sh"
M="$RACINE/docs/conformite.md"
N=$(grep -o '^| EXI_M[1-5]_[0-9][0-9]' "$M" | sort -u | wc -l)
[ "$N" -eq 91 ] || echec "conformité : $N exigences au lieu de 91"
DOUBLES=$(grep -o '^| EXI_M[1-5]_[0-9][0-9]' "$M" | sort | uniq -d | tr -d '|\n')
[ -z "$DOUBLES" ] || echec "conformité : exigences en double :$DOUBLES"
for t in $(grep -o '`test[A-Za-z0-9]*`' "$M" | tr -d '`' | sort -u); do
  grep -rqE ">> $t( |\$)" "$RACINE"/src/*-Tests || echec "conformité : le test $t n'existe pas"
done
for f in $(grep -o '`outils/[a-z0-9-]*\.sh`' "$M" | tr -d '`' | sort -u); do [ -f "$RACINE/$f" ] || echec "conformité : $f n'existe pas"; done
echo "Matrice de conformité : 91 exigences, $(grep -o '`test[A-Za-z0-9]*`' "$M" | sort -u | wc -l) tests cités, tous présents."
