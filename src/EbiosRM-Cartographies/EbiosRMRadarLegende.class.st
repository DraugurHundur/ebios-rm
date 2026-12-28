"
I am a block of the legend of a radar: a title and entries, each one a label with the disc that illustrates it (colour, diameter, border).
"
Class {
	#name : 'EbiosRMRadarLegende',
	#superclass : 'Object',
	#instVars : [
		'titre',
		'entrees'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'instance creation' }
EbiosRMRadarLegende class >> titre: aString [

	^ self new
		  titre: aString;
		  yourself
]

{ #category : 'adding' }
EbiosRMRadarLegende >> ajouter: aString couleur: aColor diametre: aNumber [

	self ajouter: aString couleur: aColor diametre: aNumber critique: false
]

{ #category : 'adding' }
EbiosRMRadarLegende >> ajouter: aString couleur: aColor diametre: aNumber critique: aBoolean [

	entrees add: (EbiosRMRadarPoint new
			 libelle: aString;
			 couleur: aColor;
			 diametre: aNumber;
			 critique: aBoolean;
			 yourself)
]

{ #category : 'accessing' }
EbiosRMRadarLegende >> entrees [
	"Points that are not placed on the radar: only their label, colour, diameter and border are used."

	^ entrees
]

{ #category : 'initialization' }
EbiosRMRadarLegende >> initialize [

	super initialize.
	entrees := OrderedCollection new
]

{ #category : 'accessing' }
EbiosRMRadarLegende >> titre [

	^ titre
]

{ #category : 'accessing' }
EbiosRMRadarLegende >> titre: aString [

	titre := aString
]
