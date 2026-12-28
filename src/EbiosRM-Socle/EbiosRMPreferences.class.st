"
I keep the preferences of the user in the folder of the application's data (preferences.json): display mode, last folder, interval of the automatic backup, folder chosen for the backup of a study, columns hidden in each list. A missing or damaged file gives the default values.
"
Class {
	#name : 'EbiosRMPreferences',
	#superclass : 'Object',
	#classVars : [
		'Courantes'
	],
	#instVars : [
		'valeurs'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'accessing' }
EbiosRMPreferences class >> courantes [

	^ Courantes ifNil: [ Courantes := self new lire ]
]

{ #category : 'accessing' }
EbiosRMPreferences class >> oublier [
	"For the tests, and when the folder of the data changes."

	Courantes := nil
]

{ #category : 'accessing' }
EbiosRMPreferences >> affichageRapide [
	"Decision 1 of J14: sharp display (drawn at twice the scale) by default."

	^ (valeurs at: 'affichage' ifAbsent: [ 'net' ]) = 'rapide'
]

{ #category : 'accessing' }
EbiosRMPreferences >> affichageRapide: aBoolean [

	self at: 'affichage' put: (aBoolean ifTrue: [ 'rapide' ] ifFalse: [ 'net' ])
]

{ #category : 'private' }
EbiosRMPreferences >> at: aKey put: aValue [

	valeurs at: aKey put: aValue.
	self ecrire
]

{ #category : 'accessing' }
EbiosRMPreferences >> dernierDossier [

	"The folder of the last study opened or saved, else Documents, else the home folder (a fresh account may have no Documents, J19)."

	| candidats |
	candidats := OrderedCollection new.
	(valeurs at: 'dernierDossier' ifAbsent: [ nil ]) ifNotNil: [ :chemin | candidats add: [ chemin asFileReference ] ].
	candidats
		add: [ FileLocator documents asFileReference ];
		add: [ FileLocator home asFileReference ].
	candidats do: [ :each |
		([ each value ] on: Error do: [ :e | nil ]) ifNotNil: [ :dossier | dossier isDirectory ifTrue: [ ^ dossier ] ] ].
	^ FileLocator home asFileReference
]

{ #category : 'accessing' }
EbiosRMPreferences >> dernierDossier: aFileReference [

	self at: 'dernierDossier' put: aFileReference fullName
]

{ #category : 'private' }
EbiosRMPreferences >> ecrire [
	"Never interrupt the user for a preference: a failure is ignored."

	[
	| fichier temporaire |
	fichier := self fichier.
	fichier parent ensureCreateDirectory.
	temporaire := fichier parent / 'preferences.json.partiel'.
	temporaire ensureDelete.
	temporaire writeStreamDo: [ :flux | flux nextPutAll: (STONJSON toString: valeurs) ].
	fichier ensureDelete.
	temporaire renameTo: fichier basename ]
		on: Error
		do: [ :e |  ]
]

{ #category : 'private' }
EbiosRMPreferences >> fichier [

	^ EbiosRMSysteme dossierDonnees / 'preferences.json'
]

{ #category : 'initialization' }
EbiosRMPreferences >> initialize [

	super initialize.
	valeurs := Dictionary new
]

{ #category : 'private' }
EbiosRMPreferences >> lire [

	valeurs := [
	           | lues |
	           lues := EbiosRMLecteurJson lire: self fichier contents.
	           lues isDictionary
		           ifTrue: [ lues ]
		           ifFalse: [ Dictionary new ] ]
		           on: Error
		           do: [ :e | Dictionary new ]
]

{ #category : 'accessing' }
EbiosRMPreferences >> sauvegardeAuto [
	"Answer the interval of the automatic backup, in seconds."

	| secondes |
	secondes := valeurs at: 'sauvegardeAuto' ifAbsent: [ 60 ].
	^ (secondes isInteger and: [ secondes between: 5 and: 3600 ]) ifTrue: [ secondes ] ifFalse: [ 60 ]
]

{ #category : 'accessing' }
EbiosRMPreferences >> colonnesMasquees: desTitres de: unNom [
	"The titles of the columns hidden in the list unNom (EbiosRMListe>>#cle:)."

	| toutes |
	toutes := (valeurs at: 'colonnesMasquees' ifAbsent: [ nil ]) ifNil: [ Dictionary new ].
	toutes isDictionary ifFalse: [ toutes := Dictionary new ].
	"Kept even empty: all the columns shown is a choice, which the columns hidden by default must not undo (J33)."
	toutes at: unNom put: desTitres asArray.
	self at: 'colonnesMasquees' put: toutes
]

{ #category : 'accessing' }
EbiosRMPreferences >> colonnesMasqueesDe: unNom [
	"Answer the titles of the columns hidden in the list unNom, maybe none. A damaged value hides nothing."

	| toutes titres |
	toutes := valeurs at: 'colonnesMasquees' ifAbsent: [ nil ].
	toutes isDictionary ifFalse: [ ^ #(  ) ].
	titres := toutes at: unNom ifAbsent: [ #(  ) ].
	(titres isArray or: [ titres isKindOf: OrderedCollection ]) ifFalse: [ ^ #(  ) ].
	^ (titres select: [ :each | each isString ]) asArray
]

{ #category : 'columns' }
EbiosRMPreferences >> colonnesMasqueesDe: unNom parDefaut: desTitres [
	"Answer the titles of the columns hidden in the list unNom, or desTitres while the user has chosen nothing for it (J33)."

	(self aUnChoixDeColonnesPour: unNom) ifFalse: [ ^ desTitres asArray ].
	^ self colonnesMasqueesDe: unNom
]

{ #category : 'columns' }
EbiosRMPreferences >> aUnChoixDeColonnesPour: unNom [
	"Whether the user has hidden or shown a column of the list unNom."

	| toutes |
	toutes := valeurs at: 'colonnesMasquees' ifAbsent: [ nil ].
	^ toutes isDictionary and: [ toutes includesKey: unNom ]
]

{ #category : 'accessing' }
EbiosRMPreferences >> fenetre [
	"Answer { size as a Point. whether maximized. position as a Point, or nil } at the last end, or nil; a damaged value is nil (J56). The position came with the version 1.0.1 (W4); on a second screen it may be negative."

	| valeur position |
	valeur := valeurs at: 'fenetre' ifAbsent: [ ^ nil ].
	(valeur isArray and: [ valeur size >= 3 and: [ (valeur first: 2) allSatisfy: [ :n | n isInteger and: [ n between: 100 and: 20000 ] ] ] ]) ifFalse: [ ^ nil ].
	position := (valeur size = 5 and: [ (valeur last: 2) allSatisfy: [ :n | n isInteger and: [ n between: -40000 and: 40000 ] ] ])
		            ifTrue: [ valeur fourth @ valeur fifth ]
		            ifFalse: [ nil ].
	^ { (valeur first @ valeur second). (valeur third == true). position }
]

{ #category : 'accessing' }
EbiosRMPreferences >> fenetre: uneTaille maximisee: aBoolean position: unPoint [

	self at: 'fenetre' put: { uneTaille x. uneTaille y. aBoolean. unPoint x. unPoint y }
]

{ #category : 'accessing' }
EbiosRMPreferences >> sauvegardeAuto: unNombreDeSecondes [

	self at: 'sauvegardeAuto' put: unNombreDeSecondes
]

{ #category : 'backup' }
EbiosRMPreferences >> dossierCopiePour: aFileReference [
	"Answer the folder that the user chose on this computer for the backup of the study aFileReference, or nil: the folder of the study (J58)."

	| tous chemin |
	tous := valeurs at: 'dossiersCopie' ifAbsent: [ nil ].
	tous isDictionary ifFalse: [ ^ nil ].
	chemin := tous at: aFileReference fullName ifAbsent: [ nil ].
	^ (chemin isString and: [ chemin notEmpty ]) ifTrue: [ chemin asFileReference ] ifFalse: [ nil ]
]

{ #category : 'backup' }
EbiosRMPreferences >> dossierCopie: unDossier pour: aFileReference [
	"nil comes back to the folder of the study."

	| tous |
	tous := valeurs at: 'dossiersCopie' ifAbsent: [ nil ].
	tous isDictionary ifFalse: [ tous := Dictionary new ].
	unDossier
		ifNil: [ tous removeKey: aFileReference fullName ifAbsent: [  ] ]
		ifNotNil: [ tous at: aFileReference fullName put: unDossier fullName ].
	self at: 'dossiersCopie' put: tous
]

{ #category : 'knowledge base' }
EbiosRMPreferences >> baseConnaissances [
	"Answer the file of the knowledge base chosen for the new studies, or nil: that of the application (J58)."

	| chemin |
	chemin := valeurs at: 'baseConnaissances' ifAbsent: [ nil ].
	^ (chemin isString and: [ chemin notEmpty ]) ifTrue: [ chemin asFileReference ] ifFalse: [ nil ]
]

{ #category : 'knowledge base' }
EbiosRMPreferences >> baseConnaissances: aFileReference [

	self at: 'baseConnaissances' put: (aFileReference ifNotNil: [ aFileReference fullName ])
]
