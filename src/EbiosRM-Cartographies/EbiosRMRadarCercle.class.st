"
I am a circle or a band of a radial scale, given by fractions of the radius (0 is the centre, 1 the edge). As a circle, only fin is used. As a band (a zone), I am filled between debut and fin.
"
Class {
	#name : 'EbiosRMRadarCercle',
	#superclass : 'Object',
	#instVars : [
		'debut',
		'fin',
		'libelle',
		'couleur'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'instance creation' }
EbiosRMRadarCercle class >> de: debut a: fin libelle: aString couleur: aColor [

	^ self new
		  setDebut: debut fin: fin libelle: aString couleur: aColor;
		  yourself
]

{ #category : 'accessing' }
EbiosRMRadarCercle >> couleur [

	^ couleur
]

{ #category : 'accessing' }
EbiosRMRadarCercle >> debut [

	^ debut
]

{ #category : 'accessing' }
EbiosRMRadarCercle >> fin [

	^ fin
]

{ #category : 'accessing' }
EbiosRMRadarCercle >> libelle [

	^ libelle
]

{ #category : 'initialization' }
EbiosRMRadarCercle >> setDebut: aNumber fin: otherNumber libelle: aString couleur: aColor [

	debut := aNumber.
	fin := otherNumber.
	libelle := aString.
	couleur := aColor
]
