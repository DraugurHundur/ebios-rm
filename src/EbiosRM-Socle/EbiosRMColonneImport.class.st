"
I am a column that an import (EbiosRMModeleImport) knows: its name, other names accepted in a file, the rule that reads its texts (EbiosRMRegleSaisie), how to read and to write the value in an element.

The names are compared without case, accents nor extra spaces (EbiosRMCleTexte).
"
Class {
	#name : 'EbiosRMColonneImport',
	#superclass : 'Object',
	#instVars : [
		'nom',
		'synonymes',
		'regle',
		'lecture',
		'ecriture',
		'condition',
		'reconnaissance'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMColonneImport class >> nom: aString regle: uneRegle lire: unBloc ecrire: unAutreBloc [

	^ self new
		  setNom: aString regle: uneRegle lire: unBloc ecrire: unAutreBloc;
		  yourself
]

{ #category : 'converting' }
EbiosRMColonneImport class >> normaliser: aString [
	"Answer the key of a name or of a text: without case, accents, nor spaces at the ends or repeated."

	^ ' ' join: ((EbiosRMCleTexte de: aString) substrings: (String with: Character space with: Character tab with: Character lf with: Character cr))
]

{ #category : 'testing' }
EbiosRMColonneImport >> accepte: unNomDeColonne [

	| cle |
	cle := self class normaliser: unNomDeColonne.
	(reconnaissance notNil and: [ reconnaissance value: cle ]) ifTrue: [ ^ true ].
	^ ({ nom } , synonymes) anySatisfy: [ :each | (self class normaliser: each) = cle ]
]

{ #category : 'actions' }
EbiosRMColonneImport >> ecrire: uneValeur dans: unElement [

	(self estVerification not and: [ self estModifiableDans: unElement ]) ifTrue: [ ecriture value: unElement value: uneValeur ]
]

{ #category : 'testing' }
EbiosRMColonneImport >> estObligatoire [

	^ regle estObligatoire
]

{ #category : 'accessing' }
EbiosRMColonneImport >> lire: unElement [

	^ lecture value: unElement
]

{ #category : 'accessing' }
EbiosRMColonneImport >> nom [

	^ nom
]

{ #category : 'accessing' }
EbiosRMColonneImport >> regle [

	^ regle
]

{ #category : 'initialization' }
EbiosRMColonneImport >> setNom: aString regle: uneRegle lire: unBloc ecrire: unAutreBloc [

	nom := aString.
	regle := uneRegle.
	lecture := unBloc.
	ecriture := unAutreBloc.
	synonymes := #(  )
]

{ #category : 'accessing' }
EbiosRMColonneImport >> synonymes: desNoms [
	"Other names of the column accepted in a file, such as Probabilité for Pr."

	synonymes := desNoms
]

{ #category : 'accessing' }
EbiosRMColonneImport >> texteDe: uneValeur [

	^ regle texteDe: uneValeur
]

{ #category : 'testing' }
EbiosRMColonneImport >> estModifiableDans: unElement [

	^ condition isNil or: [ condition value: unElement ]
]

{ #category : 'testing' }
EbiosRMColonneImport >> estVerification [
	"Whether I only check that the row and the element of the study are the same thing."

	^ ecriture isNil
]

{ #category : 'accessing' }
EbiosRMColonneImport >> modifiableSi: unBloc [
	"In the elements where unBloc answers false, my value is computed: it is not imported."

	condition := unBloc
]

{ #category : 'accessing' }
EbiosRMColonneImport >> reconnaitreSi: unBloc [
	"unBloc receives the normalized name of a column of the file, and answers whether it is mine: for a heading whose text varies."

	reconnaissance := unBloc
]

{ #category : 'testing' }
EbiosRMColonneImport >> verifie: uneValeur dans: unElement [
	"Whether uneValeur is what unElement has, without case nor accents; an empty cell checks nothing."

	| cle |
	cle := self class normaliser: (self texteDe: uneValeur).
	^ cle isEmpty or: [ cle = (self class normaliser: (self texteDe: (self lire: unElement))) ]
]

{ #category : 'instance creation' }
EbiosRMColonneImport class >> verification: aString lire: unBloc [
	"A column that is not imported, but whose text must be that of the element found by its reference: « SR1 / OV1 » of another study is another couple."

	^ self nom: aString regle: EbiosRMRegleSaisie texte lire: unBloc ecrire: nil
]
