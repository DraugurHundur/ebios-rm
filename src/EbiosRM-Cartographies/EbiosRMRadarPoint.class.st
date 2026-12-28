"
I am an element shown on a radar: a stakeholder, or a pair risk source / targeted objective.

My value gives my distance to the centre through the scale of the radar. My diameter and my colour carry two other measures (exposure and cyber reliability on the dangerousness map). A critical element is drawn with a thick border (cahier des charges, EXI_M3_14). I keep the domain object I stand for in objet.
"
Class {
	#name : 'EbiosRMRadarPoint',
	#superclass : 'Object',
	#instVars : [
		'libelle',
		'secteur',
		'sousSecteur',
		'valeur',
		'diametre',
		'couleur',
		'critique',
		'infobulle',
		'objet'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'instance creation' }
EbiosRMRadarPoint class >> libelle: aString secteur: unSecteur valeur: aNumber [

	^ self new
		  libelle: aString;
		  secteur: unSecteur;
		  valeur: aNumber;
		  yourself
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> couleur [

	^ couleur
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> couleur: aColor [

	couleur := aColor
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> critique [

	^ critique
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> critique: aBoolean [

	critique := aBoolean
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> diametre [

	^ diametre
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> diametre: aNumber [

	diametre := aNumber
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> infobulle [

	^ infobulle ifNil: [ libelle ]
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> infobulle: aString [

	infobulle := aString
]

{ #category : 'initialization' }
EbiosRMRadarPoint >> initialize [

	super initialize.
	diametre := 16.
	couleur := Color gray.
	critique := false
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> libelle [

	^ libelle
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> libelle: aString [

	libelle := aString
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> objet [

	^ objet
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> objet: anObject [

	objet := anObject
]

{ #category : 'printing' }
EbiosRMRadarPoint >> printOn: aStream [

	aStream
		nextPutAll: 'Point ';
		nextPutAll: libelle asString
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> secteur [
	"The label of my sector."

	^ secteur
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> secteur: aString [

	secteur := aString
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> sousSecteur [
	"The label of my sub-sector, or nil."

	^ sousSecteur
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> sousSecteur: aString [

	sousSecteur := aString
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> valeur [

	^ valeur
]

{ #category : 'accessing' }
EbiosRMRadarPoint >> valeur: aNumber [

	valeur := aNumber
]
