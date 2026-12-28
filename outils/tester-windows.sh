#!/usr/bin/env bash
# Sous Windows, dans Git Bash (pipeline GitHub, J59) : image neuve, chargement par Metacello, tous les tests.
source "$(dirname "$0")/commun.sh"
# Git Bash réécrit les chemins donnés aux programmes Windows : curl en a besoin, Pharo non.
pharo_windows() { MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' "$T/vm/PharoConsole.exe" --headless Pharo.image --no-default-preferences "$@"; }
telecharger "$PHARO_IMAGE_URL" "$PHARO_IMAGE_SHA256" image.zip
telecharger "$PHARO_VM_WINDOWS_URL" "$PHARO_VM_WINDOWS_SHA256" vm-windows.zip
T="$BUILD/windows"
# Git Bash n'a pas toujours unzip ; le tar de Windows (pas celui de Git Bash) lit les zip.
dezipper() { "$(cygpath -u "$SYSTEMROOT")/System32/tar.exe" -xf "$1"; }
rm -rf "$T"; mkdir -p "$T/vm" "$T/image" "$T/donnees"
( cd "$T/vm" && dezipper "$(en_cache "$PHARO_VM_WINDOWS_SHA256" vm-windows.zip)" )
( cd "$T/image" && dezipper "$(en_cache "$PHARO_IMAGE_SHA256" image.zip)" && mv ./*.image Pharo.image && mv ./*.changes Pharo.changes )
LOCALAPPDATA="$(cygpath -w "$T/donnees")"; export LOCALAPPDATA
cd "$T/image"
etape "Chargement par Metacello"
pharo_windows eval --save "Metacello new
  baseline: 'EbiosRM';
  repository: 'tonel:///$(cygpath -m "$RACINE")/src';
  load: 'default'.
(Smalltalk globals at: #EbiosRMProduit) titre" | tail -3
etape "Tests"
pharo_windows test --junit-xml-output --fail-on-failure "EbiosRM-.*-Tests" | tee "$T/tests.log"
grep -q " run, .* 0 failures, 0 errors" "$T/tests.log" || echec "des tests échouent, ou n'ont pas été lancés jusqu'au bout"
