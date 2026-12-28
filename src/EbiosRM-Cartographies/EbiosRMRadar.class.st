"
I describe a radar map of EBIOS RM, independently of any drawing: the sectors, the radial scale, the points and the legend.

The same description serves the three radars of the method: risk source / targeted objective pairs (workshop 2, EXI_M2_09), initial and residual dangerousness of the stakeholders (workshop 3, EXI_M3_13, EXI_M3_14, EXI_M3_26). Masked sectors are left out of the drawing (filter by category, EXI_M2_09 option).
"
Class {
	#name : 'EbiosRMRadar',
	#superclass : 'Object',
	#instVars : [
		'titre',
		'secteurs',
		'points',
		'echelle',
		'legendes',
		'masques',
		'libellesDedans'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'instance creation' }
EbiosRMRadar class >> titre: aString echelle: uneEchelle [

	^ self new
		  titre: aString;
		  echelle: uneEchelle;
		  yourself
]

{ #category : 'filtering' }
EbiosRMRadar >> afficherSecteur: aString [

	masques remove: aString ifAbsent: [  ]
]

{ #category : 'adding' }
EbiosRMRadar >> ajouterLegende: uneLegende [

	^ legendes add: uneLegende
]

{ #category : 'adding' }
EbiosRMRadar >> ajouterPoint: unPoint [

	| secteur |
	secteur := self secteurNomme: unPoint secteur.
	(unPoint sousSecteur isNil or: [ secteur sousSecteurs includes: unPoint sousSecteur ]) ifFalse: [
		EbiosRMRadarInvalide signal: 'Sous-secteur inconnu : ' , unPoint sousSecteur asString , '.' ].
	^ points add: unPoint
]

{ #category : 'adding' }
EbiosRMRadar >> ajouterSecteur: aString [

	^ self ajouterSecteur: aString sousSecteurs: #(  )
]

{ #category : 'adding' }
EbiosRMRadar >> ajouterSecteur: aString sousSecteurs: aCollection [

	(secteurs anySatisfy: [ :each | each libelle = aString ]) ifTrue: [
		EbiosRMRadarInvalide signal: 'Secteur en double : ' , aString , '.' ].
	^ secteurs add: (EbiosRMRadarSecteur libelle: aString sousSecteurs: aCollection)
]

{ #category : 'accessing' }
EbiosRMRadar >> echelle [

	^ echelle
]

{ #category : 'accessing' }
EbiosRMRadar >> echelle: uneEchelle [

	echelle := uneEchelle
]

{ #category : 'filtering' }
EbiosRMRadar >> estMasque: aString [

	^ masques includes: aString
]

{ #category : 'initialization' }
EbiosRMRadar >> initialize [

	super initialize.
	secteurs := OrderedCollection new.
	points := OrderedCollection new.
	legendes := OrderedCollection new.
	masques := Set new.
	libellesDedans := false
]

{ #category : 'accessing' }
EbiosRMRadar >> legendes [

	^ legendes
]

{ #category : 'accessing' }
EbiosRMRadar >> libellesDedans [
	"Whether the labels are written inside the discs rather than beside them."

	^ libellesDedans
]

{ #category : 'accessing' }
EbiosRMRadar >> libellesDedans: aBoolean [

	libellesDedans := aBoolean
]

{ #category : 'filtering' }
EbiosRMRadar >> masquerSecteur: aString [

	self secteurNomme: aString.
	masques add: aString
]

{ #category : 'accessing' }
EbiosRMRadar >> points [

	^ points
]

{ #category : 'filtering' }
EbiosRMRadar >> pointsVisibles [
	"The points of the visible sectors which have a value."

	^ points select: [ :each | each valeur notNil and: [ (self estMasque: each secteur) not ] ]
]

{ #category : 'accessing' }
EbiosRMRadar >> secteurNomme: aString [

	^ secteurs
		  detect: [ :each | each libelle = aString ]
		  ifNone: [ EbiosRMRadarInvalide signal: 'Secteur inconnu : ' , aString asString , '.' ]
]

{ #category : 'accessing' }
EbiosRMRadar >> secteurs [

	^ secteurs
]

{ #category : 'filtering' }
EbiosRMRadar >> secteursVisibles [

	^ secteurs reject: [ :each | self estMasque: each libelle ]
]

{ #category : 'accessing' }
EbiosRMRadar >> titre [

	^ titre
]

{ #category : 'accessing' }
EbiosRMRadar >> titre: aString [

	titre := aString
]
