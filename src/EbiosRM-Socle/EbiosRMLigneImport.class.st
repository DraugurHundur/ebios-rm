"
I am a row of a file to import (EbiosRMDonneesImport): the number of my line in the file, my texts by column, and what the analysis of the import (EbiosRMImport) found:
- #statut: #nouvelle (an element will be created), #doublon (the study already has an element with the same key), #identique (a duplicate that would change nothing), #repetee (same key as an earlier row of the file), #erreur;
- #erreurs: messages for the user, without the line number;
- #element: the element of the study that I duplicate;
- #changements: column -> value read, for the values that differ from those of #element.
"
Class {
	#name : 'EbiosRMLigneImport',
	#superclass : 'Object',
	#instVars : [
		'numero',
		'valeurs',
		'erreurs',
		'erreursLecture',
		'statut',
		'element',
		'lues',
		'changements',
		'remarque'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMLigneImport class >> numero: anInteger [

	^ self new
		  setNumero: anInteger;
		  yourself
]

{ #category : 'accessing' }
EbiosRMLigneImport >> ajouterErreur: aString [
	"An error found by the analysis of the import."

	erreurs add: aString
]

{ #category : 'accessing' }
EbiosRMLigneImport >> ajouterErreurLecture: aString [
	"An error found when reading the file: it stays whatever the analysis."

	erreursLecture add: aString
]

{ #category : 'accessing' }
EbiosRMLigneImport >> changements [

	^ changements
]

{ #category : 'accessing' }
EbiosRMLigneImport >> element [

	^ element
]

{ #category : 'accessing' }
EbiosRMLigneImport >> erreurs [

	^ erreursLecture , erreurs
]

{ #category : 'testing' }
EbiosRMLigneImport >> estEnErreur [

	^ self erreurs notEmpty
]

{ #category : 'initialization' }
EbiosRMLigneImport >> initialize [

	super initialize.
	valeurs := OrderedDictionary new.
	erreurs := OrderedCollection new.
	erreursLecture := OrderedCollection new.
	lues := OrderedDictionary new.
	changements := OrderedDictionary new
]

{ #category : 'accessing' }
EbiosRMLigneImport >> lues [
	"Answer column -> value read (converted by the rule of the column), for the columns imported."

	^ lues
]

{ #category : 'accessing' }
EbiosRMLigneImport >> messages [
	"Answer « Ligne 12 : … » for each error."

	^ self erreurs collect: [ :each | 'Ligne ' , numero printString , ' : ' , each ]
]

{ #category : 'accessing' }
EbiosRMLigneImport >> numero [

	^ numero
]

{ #category : 'accessing' }
EbiosRMLigneImport >> remarque [
	"Answer what the preview tells about me, for the user."

	^ remarque ifNil: [ '' ]
]

{ #category : 'private' }
EbiosRMLigneImport >> reinitialiser [
	"Forget a previous analysis, but not the errors of reading."

	erreurs := OrderedCollection new.
	statut := nil.
	element := nil.
	remarque := nil.
	lues := OrderedDictionary new.
	changements := OrderedDictionary new
]

{ #category : 'initialization' }
EbiosRMLigneImport >> setNumero: anInteger [

	numero := anInteger
]

{ #category : 'private' }
EbiosRMLigneImport >> setStatut: unSymbole element: unElement remarque: aString [

	statut := unSymbole.
	element := unElement.
	remarque := aString
]

{ #category : 'accessing' }
EbiosRMLigneImport >> statut [

	^ statut
]

{ #category : 'accessing' }
EbiosRMLigneImport >> valeurs [
	"Answer column -> text, as in the file."

	^ valeurs
]

{ #category : 'accessing' }
EbiosRMLigneImport >> element: unElement [
	"The element just created for me."

	element := unElement
]

{ #category : 'accessing' }
EbiosRMLigneImport >> ajouterRemarque: unTexte [

	remarque := self remarque isEmpty ifTrue: [ unTexte ] ifFalse: [ self remarque , ' ; ' , unTexte ]
]
