#!/usr/bin/env bash
# Ouvre les études de référence, une par schéma du format, gardées pour toujours (J58) :
# elles doivent s'ouvrir avec des liens justes, sans rien perdre. Celle du schéma courant
# remplit tous les attributs de tous les types ; relue puis réécrite, elle ne change pas.
# Ne jamais modifier un fichier de outils/references : un nouveau schéma en ajoute un.
source "$(dirname "$0")/commun.sh"
image_prete
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
for f in "$RACINE"/outils/references/etude-schema-*.ebiosrm; do
  pharo evaluate "| format etude |
    format := EbiosRMFormatEtude new.
    etude := format etudeDepuis: '$f' asFileReference contents.
    (EbiosRMControleLiens de: etude) estCorrect ifFalse: [ self error: 'liens faux' ].
    '$T/$(basename "$f")' asFileReference writeStreamDo: [ :s | s nextPutAll: (format texteDe: etude) ].
    '$T/types' asFileReference ensureDelete; writeStreamDo: [ :s | format signature do: [ :t | t value do: [ :a | s nextPutAll: t key , ' ' , a; lf ] ] ].
    '$T/schema' asFileReference ensureDelete; writeStreamDo: [ :s | s print: format schemaCourant ]" >/dev/null || echec "$(basename "$f") ne s'ouvre pas"
  [ -s "$T/$(basename "$f")" ] || echec "$(basename "$f") ne s'ouvre pas"
  echo "$(basename "$f") : ouvert, liens justes"
done
COURANT="etude-schema-$(cat "$T/schema").ebiosrm"
[ -f "$RACINE/outils/references/$COURANT" ] || echec "il manque l'étude de référence du schéma courant, $COURANT"
python3 -I - "$RACINE/outils/references/$COURANT" "$T/$COURANT" "$T/types" <<'PY' || echec "l'étude de référence a changé, ou ne couvre pas tout le format"
import json, sys
avant, apres = (json.load(open(p, encoding='utf-8')) for p in sys.argv[1:3])
avant.pop('application'); apres.pop('application')
remplis = {f"{e['type']} {a}" for e in apres['elements'] for a, v in e['attributs'].items() if v not in (None, '', [], False)}
vides = [l for l in open(sys.argv[3], encoding='utf-8').read().split('\n') if l and l not in remplis]
if vides: print('Jamais remplis :', ', '.join(vides))
if avant != apres: print('Relue puis réécrite, l\'étude est différente')
sys.exit(bool(vides) or avant != apres)
PY
echo "$COURANT : tous les attributs du format, relus et réécrits à l'identique"
