"
I am the format of the trial study EbiosRMEssaiEtude, with the history of a format that changed twice:
1. the severity was a text ('G2'), the event named its business asset, whose type was 'Bien';
2. the severity is a number, the type is 'Valeur';
3. the event refers to the business asset by a link.
"
Class {
	#name : 'EbiosRMEssaiFormat',
	#superclass : 'EbiosRMFormat',
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'examples' }
EbiosRMEssaiFormat class >> fichierSchema1 [
	"A file as it was written by the first version. Never change it."

	^ '{"format":"etude-ebios-rm","schema":1,"application":"0.0.1","racine":"e","elements":[
{"id":"e","type":"Etude","attributs":{"valeurs":[{"ref":"v1"},{"ref":"v2"}],"evenements":[{"ref":"a"},{"ref":"b"},{"ref":"c"}]}},
{"id":"v1","type":"Bien","attributs":{"nom":"Recherche et développement"}},
{"id":"v2","type":"Bien","attributs":{"nom":"Fabriquer des vaccins"}},
{"id":"a","type":"Evenement","attributs":{"intitule":"Fuite des informations","gravite":"G3","valeur":"Recherche et développement","consequences":[]}},
{"id":"b","type":"Evenement","attributs":{"intitule":"Arrêt de la production","gravite":"G4","valeur":"Fabriquer des vaccins","consequences":[{"ref":"a"}]}},
{"id":"c","type":"Evenement","attributs":{"intitule":"À préciser","gravite":null,"valeur":null,"consequences":[{"ref":"a"},{"ref":"b"}]}}
]}
'
]

{ #category : 'migration' }
EbiosRMEssaiFormat >> migrerDepuis1: donnees [

	(donnees at: 'elements') do: [ :each |
		(each at: 'type') = 'Bien' ifTrue: [ each at: 'type' put: 'Valeur' ].
		(each at: 'type') = 'Evenement' ifTrue: [
			(each at: 'attributs') at: 'gravite' update: [ :texte | texte ifNotNil: [ texte allButFirst asInteger ] ] ] ]
]

{ #category : 'migration' }
EbiosRMEssaiFormat >> migrerDepuis2: donnees [

	| parNom |
	parNom := Dictionary new.
	(donnees at: 'elements') do: [ :each |
		(each at: 'type') = 'Valeur' ifTrue: [ parNom at: ((each at: 'attributs') at: 'nom') put: (each at: 'id') ] ].
	(donnees at: 'elements') do: [ :each |
		(each at: 'type') = 'Evenement' ifTrue: [
			(each at: 'attributs') at: 'valeur' update: [ :nom | nom ifNotNil: [ Dictionary with: 'ref' -> (parNom at: nom) ] ] ] ]
]

{ #category : 'accessing' }
EbiosRMEssaiFormat >> schemaCourant [

	^ 3
]

{ #category : 'accessing' }
EbiosRMEssaiFormat >> types [

	^ {
		  ('Etude' -> EbiosRMEssaiEtude).
		  ('Valeur' -> EbiosRMEssaiValeur).
		  ('Evenement' -> EbiosRMEssaiEvenement) } asDictionary
]
