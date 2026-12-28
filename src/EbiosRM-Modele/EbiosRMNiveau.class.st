"
I am a level of a scale (EbiosRMEchelle): a title and a description (EXI_M1_11), and a threshold when the scale has some (EXI_M4_12: the threshold of a likelihood level). My value is my rank in the scale; my code is the letter of the scale and that value: G3.
"
Class {
	#name : 'EbiosRMNiveau',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#echelle => EbiosRMAttribut',
		'#libelle => EbiosRMAttribut',
		'#description => EbiosRMAttribut',
		'#seuil => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMNiveau class >> libelle: unLibelle description: uneDescription [

	^ self new
		  libelle: unLibelle;
		  description: uneDescription;
		  yourself
]

{ #category : 'model' }
EbiosRMNiveau class >> nomType [

	^ 'niveau'
]

{ #category : 'accessing' }
EbiosRMNiveau >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMNiveau >> description: aString [

	description := aString
]

{ #category : 'accessing' }
EbiosRMNiveau >> designation [
	"« le niveau G3 « Grave » de l'échelle « Gravité » »."

	^ 'le niveau ' , self texte , ' « ' , self libelle , ' »' , (echelle ifNil: [ '' ] ifNotNil: [ ' de ' , echelle designation ])
]

{ #category : 'accessing' }
EbiosRMNiveau >> echelle [

	^ echelle
]

{ #category : 'accessing' }
EbiosRMNiveau >> libelle [

	^ libelle ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMNiveau >> libelle: aString [

	libelle := aString
]

{ #category : 'printing' }
EbiosRMNiveau >> printOn: aStream [

	aStream nextPutAll: self texte; space; nextPutAll: self libelle
]

{ #category : 'accessing' }
EbiosRMNiveau >> seuil [
	"Answer my threshold, a number, or nil."

	^ seuil
]

{ #category : 'accessing' }
EbiosRMNiveau >> seuil: aNumber [

	seuil := aNumber
]

{ #category : 'initialization' }
EbiosRMNiveau >> setEchelle: uneEchelle [

	echelle := uneEchelle
]

{ #category : 'accessing' }
EbiosRMNiveau >> texte [
	"Answer my code: G3."

	echelle ifNil: [ ^ '?' ].
	^ echelle prefixe , self valeur printString
]

{ #category : 'accessing' }
EbiosRMNiveau >> titre [
	"« G3 – Grave », for the lists."

	^ self texte , ' – ' , self libelle
]

{ #category : 'accessing' }
EbiosRMNiveau >> valeur [
	"Answer my rank in my scale, from 1, or 0 when I am in no scale."

	echelle ifNil: [ ^ 0 ].
	^ echelle rangDe: self
]

{ #category : 'versions' }
EbiosRMNiveau class >> activite [
	"The scales are set when framing the study (page 1a)."

	^ '1a'
]

{ #category : 'accessing' }
EbiosRMNiveau >> couleur [
	"The colour of a severity, as in the table of the guide (v1.5, p. 27): from green, the lowest, to red, the highest, by yellow and orange; nil for the other scales."

	| nombre rang |
	(echelle isNil or: [ echelle code ~= 'gravite' ]) ifTrue: [ ^ nil ].
	nombre := echelle niveaux size.
	rang := nombre < 2 ifTrue: [ 4 ] ifFalse: [ (self valeur - 1 * 3 / (nombre - 1)) rounded + 1 ].
	^ {
		  (Color r: 0.64 g: 0.84 b: 0.60).
		  (Color r: 0.98 g: 0.94 b: 0.49).
		  (Color r: 1.0 g: 0.78 b: 0.51).
		  (Color r: 0.93 g: 0.47 b: 0.52) } at: rang
]
