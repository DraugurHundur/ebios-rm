"
I write elements of a study as a file of linked tables (EbiosRMSchemaLie, J66), which EbiosRMImportLie reads back, in this study or in another one.

	(EbiosRMExportLie de: etude) texte.
	(EbiosRMExportLie de: etude) sections: #( #sourcesRisque #couples ); texte.

Empty fields are left out. The names make the links; a name that several elements share is replaced by the reference, or for an attack path by « scenario > path ».
"
Class {
	#name : 'EbiosRMExportLie',
	#superclass : 'Object',
	#instVars : [
		'etude',
		'schema',
		'sections',
		'avecCadre'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMExportLie class >> de: uneEtude [

	^ self new setEtude: uneEtude
]

{ #category : 'initialization' }
EbiosRMExportLie >> setEtude: uneEtude [

	etude := uneEtude.
	schema := EbiosRMSchemaLie pour: uneEtude.
	sections := EbiosRMSchemaLie sections.
	avecCadre := true
]

{ #category : 'accessing' }
EbiosRMExportLie >> sections: desNoms [

	"Only these lists, without the frame."

	sections := desNoms.
	avecCadre := false
]

{ #category : 'writing' }
EbiosRMExportLie >> document [

	| document cadre |
	document := OrderedDictionary new.
	document at: 'format' put: EbiosRMImportLie format.
	document at: 'version' put: 1.
	avecCadre ifTrue: [
		cadre := self objet: etude champs: schema cadre proprietaire: nil.
		cadre ifNotEmpty: [ document at: 'cadre' put: cadre ] ].
	EbiosRMSchemaLie sections do: [ :nom |
		| elements type |
		type := schema type: nom.
		elements := (sections includes: nom) ifTrue: [ type candidats ] ifFalse: [ #(  ) ].
		elements ifNotEmpty: [
			document at: nom asString put: (elements collect: [ :e | self objet: e champs: type champs proprietaire: nil ]) asArray ] ].
	^ document
]

{ #category : 'writing' }
EbiosRMExportLie >> texte [

	^ (STONJSON toStringPretty: self document) withUnixLineEndings
]

{ #category : 'private' }
EbiosRMExportLie >> objet: unElement champs: desChamps proprietaire: unProprietaire [

	| objet |
	objet := OrderedDictionary new.
	desChamps do: [ :champ |
		| valeur |
		valeur := champ lire: unElement.
		(valeur isNil or: [ valeur isCollection and: [ valeur isEmpty ] ]) ifFalse: [
			objet at: champ nom put: (self valeur: valeur champ: champ element: unElement proprietaire: unProprietaire) ] ].
	^ objet
]

{ #category : 'private' }
EbiosRMExportLie >> valeur: uneValeur champ: unChamp element: unElement proprietaire: unProprietaire [

	| genre type |
	genre := unChamp genre.
	genre = #valeur ifTrue: [
		(uneValeur isNumber or: [ uneValeur isKindOf: Boolean ]) ifTrue: [ ^ uneValeur ].
		^ unChamp regle texteDe: uneValeur ].
	genre = #textes ifTrue: [ ^ uneValeur copy ].
	genre = #roles ifTrue: [ ^ uneValeur collect: [ :r | r ifNil: [ '' ] ] ].
	type := schema type: unChamp cible.
	genre = #composants ifTrue: [ ^ (uneValeur collect: [ :e | self objet: e champs: type champs proprietaire: unElement ]) asArray ].
	genre = #freres ifTrue: [
		| actions |
		actions := (unProprietaire ifNil: [ unElement ]) actions.
		^ (uneValeur collect: [ :e | self nom: e type: type parmi: actions ]) asArray ].
	genre = #lien ifTrue: [ ^ self nom: uneValeur type: type parmi: type candidats ].
	^ (uneValeur collect: [ :e | self nom: e type: type parmi: type candidats ]) asArray
]

{ #category : 'private' }
EbiosRMExportLie >> nom: unElement type: unType parmi: desElements [

	| nom cle |
	nom := unType nomDe: unElement.
	cle := EbiosRMColonneImport normaliser: nom.
	(cle notEmpty and: [ (desElements count: [ :e | (EbiosRMColonneImport normaliser: (unType nomDe: e)) = cle ]) = 1 ]) ifTrue: [ ^ nom ].
	unType nom = #actions ifTrue: [ ^ desElements identityIndexOf: unElement ].
	(unType nom = #chemins and: [ cle notEmpty ]) ifTrue: [ ^ (etude scenarioDe: unElement) libelle , ' > ' , nom ].
	^ unElement reference
]
