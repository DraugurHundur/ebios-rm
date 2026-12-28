"
I am a sector of a radar: a category of the radar (category of stakeholders, of risk sources, of targeted objectives), optionally split into sub-sectors (for instance one sub-sector per risk source of the category).
"
Class {
	#name : 'EbiosRMRadarSecteur',
	#superclass : 'Object',
	#instVars : [
		'libelle',
		'sousSecteurs'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'instance creation' }
EbiosRMRadarSecteur class >> libelle: aString sousSecteurs: aCollection [

	^ self new
		  setLibelle: aString sousSecteurs: aCollection asArray;
		  yourself
]

{ #category : 'accessing' }
EbiosRMRadarSecteur >> libelle [

	^ libelle
]

{ #category : 'initialization' }
EbiosRMRadarSecteur >> setLibelle: aString sousSecteurs: anArray [

	libelle := aString.
	sousSecteurs := anArray
]

{ #category : 'accessing' }
EbiosRMRadarSecteur >> sousSecteurs [

	^ sousSecteurs
]
