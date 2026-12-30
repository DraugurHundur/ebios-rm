#!/usr/bin/env python3
"""Tire du fichier STIX d'ATT&CK Enterprise ce dont l'application a besoin : numéros, noms, tactiques (J76).

    python3 -I outils/extraire-attack.py enterprise-attack-XX.Y.json

Le fichier vient de https://github.com/mitre-attack/attack-stix-data (56 Mo, à ne pas mettre dans le dépôt).
Réécrit src/EbiosRM-Modele/EbiosRMAttackDonnees.class.st. À faire ensuite : l'année de la mention de MITRE dans
licences/attack.txt, les tactiques nouvelles dans EbiosRMAttack class>>#phasesDesTactiques, puis les tests.
"""
import json, os, re, sys

objets = json.load(open(sys.argv[1], encoding='utf-8'))['objects']
actif = lambda o: not o.get('revoked') and not o.get('x_mitre_deprecated')
numero = lambda o: next(r['external_id'] for r in o['external_references'] if r['source_name'] == 'mitre-attack')
version = next(o['x_mitre_version'] for o in objets if o['type'] == 'x-mitre-collection')
droits = next(o['definition']['statement'] for o in objets if o['type'] == 'marking-definition' and 'statement' in o.get('definition', {}))
annee = re.search(r'Copyright (?:\d{4}-)?(\d{4}), The MITRE Corporation', droits).group(1)
# La formule que demande la licence d'ATT&CK.
mention = f'© {annee} The MITRE Corporation. This work is reproduced and distributed with the permission of The MITRE Corporation.'
matrice = next(o for o in objets if o['type'] == 'x-mitre-matrix')
par_id = {o['id']: o for o in objets}
tactiques = [par_id[t] for t in matrice['tactic_refs']]
rang = {t['x_mitre_shortname']: i + 1 for i, t in enumerate(tactiques)}
techniques = sorted((o for o in objets if o['type'] == 'attack-pattern' and actif(o)), key=numero)
noms = {numero(o): o['name'] for o in techniques}
lignes = []
for o in techniques:
    n = numero(o)
    assert re.fullmatch(r'T\d{4}(\.\d{3})?', n) and '|' not in o['name'], n
    nom = o['name'] if '.' not in n else noms[n.split('.')[0]] + ': ' + o['name']
    rangs = sorted(rang[k['phase_name']] for k in o['kill_chain_phases'] if k['kill_chain_name'] == 'mitre-attack')
    assert rangs, n
    lignes.append(f"{n}|{nom}|{','.join(map(str, rangs))}")
q = lambda s: "'" + s.replace("'", "''") + "'"
source = f'''"
I am the extract of MITRE ATT&CK Enterprise given with the application (J76): the numbers, names and tactics of its techniques, without their descriptions. Written by outils/extraire-attack.py: do not change me by hand. EbiosRMAttack reads me.

{mention}
"
Class {{
	#name : 'EbiosRMAttackDonnees',
	#superclass : 'Object',
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}}

{{ #category : 'data' }}
EbiosRMAttackDonnees class >> mention [

	^ {q(mention)}
]

{{ #category : 'data' }}
EbiosRMAttackDonnees class >> tactiques [
	"In the order of the matrix."

	^ #( {' '.join(q(t['name']) for t in tactiques)} )
]

{{ #category : 'data' }}
EbiosRMAttackDonnees class >> techniques [
	"One on a line: number, name, ranks of its tactics."

	^ {q(chr(10).join(lignes))}
]

{{ #category : 'data' }}
EbiosRMAttackDonnees class >> version [

	^ {q(version)}
]
'''
cible = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'src', 'EbiosRM-Modele', 'EbiosRMAttackDonnees.class.st')
open(cible, 'w', encoding='utf-8').write(source)
print(f"ATT&CK {version} : {len(techniques)} techniques, {len(tactiques)} tactiques. {mention}")
