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
		'ecriture'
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
	^ ({ nom } , synonymes) anySatisfy: [ :each | (self class normaliser: each) = cle ]
]

{ #category : 'actions' }
EbiosRMColonneImport >> ecrire: uneValeur dans: unElement [

	ecriture value: unElement value: uneValeur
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
