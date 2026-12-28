"
I am a risk shown in a risk matrix: a short label (R1), a severity and a likelihood level.

My #couleur fills my shape, white when nil: a risk whose strategy is not that of its cell (J49).

When the risk was moved, as on the residual risk map, I also know its initial levels: the matrix then shows where it came from.
"
Class {
	#name : 'EbiosRMMatricePoint',
	#superclass : 'Object',
	#instVars : [
		'libelle',
		'gravite',
		'vraisemblance',
		'graviteInitiale',
		'vraisemblanceInitiale',
		'infobulle',
		'couleur',
		'objet'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'instance creation' }
EbiosRMMatricePoint class >> libelle: aString gravite: g vraisemblance: v [

	^ self new
		  libelle: aString;
		  gravite: g;
		  vraisemblance: v;
		  yourself
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> depuisGravite: g vraisemblance: v [
	"Set the initial levels, from which the risk was moved."

	graviteInitiale := g.
	vraisemblanceInitiale := v
]

{ #category : 'testing' }
EbiosRMMatricePoint >> estDeplace [

	^ graviteInitiale notNil and: [ graviteInitiale ~= gravite or: [ vraisemblanceInitiale ~= vraisemblance ] ]
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> gravite [

	^ gravite
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> gravite: anInteger [

	gravite := anInteger
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> graviteInitiale [

	^ graviteInitiale
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> infobulle [

	^ infobulle ifNil: [ libelle ]
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> infobulle: aString [

	infobulle := aString
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> libelle [

	^ libelle
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> libelle: aString [

	libelle := aString
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> objet [
	"The object of the application that I show, given back on a click or a move."

	^ objet
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> objet: anObject [

	objet := anObject
]

{ #category : 'printing' }
EbiosRMMatricePoint >> printOn: aStream [

	aStream
		nextPutAll: libelle asString;
		nextPutAll: ' G';
		print: gravite;
		nextPutAll: ' V';
		print: vraisemblance
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> vraisemblance [

	^ vraisemblance
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> vraisemblance: anInteger [

	vraisemblance := anInteger
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> vraisemblanceInitiale [

	^ vraisemblanceInitiale
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> couleur [

	^ couleur
]

{ #category : 'accessing' }
EbiosRMMatricePoint >> couleur: uneCouleur [

	couleur := uneCouleur
]
