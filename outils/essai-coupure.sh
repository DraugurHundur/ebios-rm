#!/usr/bin/env bash
# Enregistre une étude en boucle, coupe à un instant quelconque, puis vérifie qu'elle se rouvre entière.
# Usage : essai-coupure.sh [nombre] [programme|courant]
#   programme : arrêt forcé de Pharo (kill -9)
#   courant   : coupure de courant simulée sur un disque ext4 d'essai (demande sudo) ;
#               tout ce qui n'était pas encore écrit sur le disque est perdu.
source "$(dirname "$0")/commun.sh"
image_prete
NOMBRE="${1:-20}" MODE="${2:-programme}"
TEMP="$(mktemp -d -p "$BUILD")" ETUDES= PID=
demonter() { mountpoint -q "$TEMP/disque" && sudo umount "$TEMP/disque" || true; }
nettoyer() { [ -z "$PID" ] || kill -9 "$PID" 2>/dev/null || true; wait 2>/dev/null || true; demonter; rm -rf "$TEMP"; }
trap nettoyer EXIT
monter() { sudo mount -o loop "$TEMP/disque.img" "$TEMP/disque"; }
mkdir "$TEMP/disque"
if [ "$MODE" = courant ]; then
  truncate -s 64M "$TEMP/disque.img"; /sbin/mkfs.ext4 -q "$TEMP/disque.img"; monter; sudo chown "$(id -u)" "$TEMP/disque"
fi
F="$TEMP/disque/essai.ebiosrm"
# Chaque enregistrement porte son numéro dans tous ses éléments : un mélange de deux versions se verrait.
cat > "$TEMP/ecrire.st" <<ST
| etude fichier n |
fichier := EbiosRMFichier sur: '$F' asFileReference format: EbiosRMEssaiFormat new.
etude := EbiosRMEssaiEtude avecValeurs: 100 evenements: 400.
n := ('$TEMP/confirme' asFileReference ifExists: [ :f | f contents trimBoth asInteger ] ifAbsent: [ 0 ]).
[ n := n + 1.
  etude evenements , etude valeurs do: [ :e | (e isKindOf: EbiosRMEssaiValeur) ifTrue: [ e nom: n asString ] ifFalse: [ e intitule: n asString ] ].
  fichier enregistrer: etude.
  Stdio stdout nextPutAll: n asString; lf; flush ] repeat.
ST
cat > "$TEMP/lire.st" <<ST
| etude versions |
etude := (EbiosRMFichier sur: '$F' asFileReference format: EbiosRMEssaiFormat new) lire.
versions := ((etude valeurs collect: #nom) , (etude evenements collect: #intitule)) asSet.
(versions size = 1 and: [ etude evenements size = 400 ]) ifFalse: [ self error: 'étude mélangée' ].
Stdio stdout nextPutAll: versions anyOne; lf.
ST
executer() { exec "$PHARO" --headless "$IMAGE" st --no-source --quit "$1"; }
cd "$BUILD"
reculs=0 restes=0
for i in $(seq "$NOMBRE"); do
  executer "$TEMP/ecrire.st" > "$TEMP/sortie" 2>"$TEMP/erreurs" & PID=$!
  for _ in $(seq 100); do [ -s "$TEMP/sortie" ] && break; sleep 0.1; done
  [ -s "$TEMP/sortie" ] || { cat "$TEMP/erreurs" >&2; echec "aucun enregistrement"; }
  sleep "0.$(printf %03d $((RANDOM % 600)))"
  # Figé avant la coupure : sinon il annoncerait des enregistrements que le disque a déjà refusés.
  kill -STOP "$PID"
  if [ "$MODE" = courant ]; then
    # EXT4_IOC_SHUTDOWN sans vider le journal : équivaut à une coupure de courant.
    sudo python3 -I -c 'import fcntl,os,struct,sys
fcntl.ioctl(os.open(sys.argv[1],os.O_RDONLY),0x8004587D,struct.pack("I",2))' "$TEMP/disque"
  fi
  pgrep -P "$PID" >/dev/null && echec "Pharo n'est pas le processus $PID : essai sans valeur"
  kill -9 "$PID" 2>/dev/null || true; wait "$PID" 2>/dev/null || true; PID=
  grep -aoE '[0-9]+$' "$TEMP/sortie" | tail -1 > "$TEMP/confirme"
  [ "$MODE" != courant ] || { demonter; monter; }
  [ -e "$F.nouveau" ] && restes=$((restes + 1))
  lue="$(executer "$TEMP/lire.st" 2>&1 | tail -1)"
  [[ "$lue" =~ ^[0-9]+$ ]] || echec "essai $i : étude perdue ($lue)"
  confirmee="$(cat "$TEMP/confirme")"
  [ "$lue" -ge "$confirmee" ] || { reculs=$((reculs + 1)); echo "essai $i : enregistrement $confirmee confirmé, $lue relu"; }
done
etape "$NOMBRE coupures ($MODE) : étude toujours entière ; $restes pendant l'écriture ; $reculs retours en arrière"
