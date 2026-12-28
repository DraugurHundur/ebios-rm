"
I stand for a drawing in the tests of the export engine: I remember what I was asked to write.
"
Class {
	#name : 'EbiosRMEssaiDessinExport',
	#superclass : 'Object',
	#instVars : [
		'fichier',
		'largeur',
		'entete'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'accessing' }
EbiosRMEssaiDessinExport >> entete [

	^ entete
]

{ #category : 'exporting' }
EbiosRMEssaiDessinExport >> exporterPng: aFileReference largeur: aNumber entete: desLignes [

	fichier := aFileReference.
	largeur := aNumber.
	entete := desLignes.
	^ aNumber @ 100
]

{ #category : 'accessing' }
EbiosRMEssaiDessinExport >> fichier [

	^ fichier
]

{ #category : 'accessing' }
EbiosRMEssaiDessinExport >> largeur [

	^ largeur
]

{ #category : 'exporting' }
EbiosRMEssaiDessinExport >> pngLargeur: aNumber [

	largeur := aNumber.
	^ #[ 1 2 3 ]
]
