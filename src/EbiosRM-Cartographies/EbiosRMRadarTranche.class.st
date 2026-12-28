"
I am the angular slice given to a sector or a sub-sector of a radar. Angles are in radians, measured clockwise on the screen from the right; the first sector starts at the top.
"
Class {
	#name : 'EbiosRMRadarTranche',
	#superclass : 'Object',
	#instVars : [
		'libelle',
		'debut',
		'fin',
		'tranches'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'instance creation' }
EbiosRMRadarTranche class >> libelle: aString de: debut a: fin [

	^ self new
		  setLibelle: aString debut: debut fin: fin;
		  yourself
]

{ #category : 'testing' }
EbiosRMRadarTranche >> contientAngle: anAngle [
	"Whether anAngle, in radians, is in the slice (modulo a full turn)."

	| a |
	a := anAngle - debut \\ Float twoPi.
	^ a <= (fin - debut + 1.0e-9)
]

{ #category : 'accessing' }
EbiosRMRadarTranche >> debut [

	^ debut
]

{ #category : 'accessing' }
EbiosRMRadarTranche >> fin [

	^ fin
]

{ #category : 'accessing' }
EbiosRMRadarTranche >> libelle [

	^ libelle
]

{ #category : 'accessing' }
EbiosRMRadarTranche >> milieu [

	^ debut + fin / 2
]

{ #category : 'initialization' }
EbiosRMRadarTranche >> setLibelle: aString debut: aNumber fin: otherNumber [

	libelle := aString.
	debut := aNumber.
	fin := otherNumber.
	tranches := #(  )
]

{ #category : 'accessing' }
EbiosRMRadarTranche >> tranches [
	"The slices of my sub-sectors."

	^ tranches
]

{ #category : 'accessing' }
EbiosRMRadarTranche >> tranches: anArray [

	tranches := anArray
]
