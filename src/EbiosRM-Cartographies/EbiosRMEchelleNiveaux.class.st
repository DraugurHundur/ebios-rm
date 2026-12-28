"
I am the scale of the risk source / targeted objective radar (workshop 2, fiche méthode 4): a few levels of relevance, the highest nearest to the centre, each one a band of the same width. The bands start at a tenth of the radius, so that the points of the highest level have room around the centre.
"
Class {
	#name : 'EbiosRMEchelleNiveaux',
	#superclass : 'EbiosRMEchelleRadiale',
	#instVars : [
		'libelles'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'instance creation' }
EbiosRMEchelleNiveaux class >> libelles: anArray [
	"The labels of the levels, from the lowest to the highest."

	anArray ifEmpty: [ EbiosRMRadarInvalide signal: 'Il faut au moins un niveau.' ].
	^ self new
		  setLibelles: anArray asArray;
		  yourself
]

{ #category : 'accessing' }
EbiosRMEchelleNiveaux >> cercles [

	^ (1 to: libelles size) collect: [ :i |
		  EbiosRMRadarCercle
			  de: (self versRayon: i - 1 / libelles size)
			  a: (self versRayon: i / libelles size)
			  libelle: nil
			  couleur: Color gray ]
]

{ #category : 'converting' }
EbiosRMEchelleNiveaux >> fractionDe: aLevel [
	"aLevel is from 1 to the number of levels."

	| n |
	aLevel ifNil: [ ^ nil ].
	n := libelles size.
	^ self versRayon: n - ((aLevel max: 1) min: n) + (1 / 2) / n
]

{ #category : 'accessing' }
EbiosRMEchelleNiveaux >> graduations [

	^ (1 to: libelles size) collect: [ :i | (self fractionDe: i) -> (libelles at: i) ]
]

{ #category : 'accessing' }
EbiosRMEchelleNiveaux >> libelles [

	^ libelles
]

{ #category : 'initialization' }
EbiosRMEchelleNiveaux >> setLibelles: anArray [

	libelles := anArray
]

{ #category : 'private' }
EbiosRMEchelleNiveaux >> versRayon: aFraction [
	"From a fraction of the bands to a fraction of the radius."

	^ 1 / 10 + (9 / 10 * aFraction)
]
