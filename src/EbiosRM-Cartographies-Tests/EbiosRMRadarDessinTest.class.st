"
I test the Roassal drawing of the radars and their PNG export.
"
Class {
	#name : 'EbiosRMRadarDessinTest',
	#superclass : 'TestCase',
	#instVars : [
		'fichier'
	],
	#category : 'EbiosRM-Cartographies-Tests',
	#package : 'EbiosRM-Cartographies-Tests'
}

{ #category : 'running' }
EbiosRMRadarDessinTest >> tearDown [

	fichier ifNotNil: [ fichier ensureDelete ].
	super tearDown
]

{ #category : 'tests' }
EbiosRMRadarDessinTest >> testCentPartiesPrenantesEnMoinsDUneSeconde [

	| radar temps |
	radar := EbiosRMExemplesRadar aleatoire: 100 graine: 6.
	temps := [ (EbiosRMRadarDessin radar: radar) dessinerDans: RSCanvas new ] timeToRun.
	self assert: temps < 1 second
]

{ #category : 'tests' }
EbiosRMRadarDessinTest >> testClicSurUnPoint [

	| radar dessin recu point |
	radar := EbiosRMExemplesRadar dangerositeInitiale.
	dessin := EbiosRMRadarDessin radar: radar.
	dessin whenClicDo: [ :each | recu := each ].
	dessin dessinerDans: RSCanvas new.
	point := radar points detect: [ :each | each libelle = 'F3' ].
	(dessin disqueDe: point) announce: (RSMouseClick new
			 shape: (dessin disqueDe: point);
			 yourself).
	self assert: recu identicalTo: point
]

{ #category : 'tests' }
EbiosRMRadarDessinTest >> testExportPng [

	| extent relue rouges |
	fichier := FileLocator imageDirectory / 'essai-radar é.png'.
	extent := (EbiosRMRadarDessin radar: EbiosRMExemplesRadar dangerositeInitiale) exporterPng: fichier largeur: 1600.
	self assert: extent x equals: 1600.
	relue := ImageReadWriter formFromFileNamed: fichier fullName.
	self assert: relue extent equals: extent.
	rouges := 0.
	0 to: relue width - 1 by: 4 do: [ :x |
		0 to: relue height - 1 by: 4 do: [ :y |
			| c |
			c := relue colorAt: x @ y.
			(c red > 0.8 and: [ c green < 0.3 ]) ifTrue: [ rouges := rouges + 1 ] ] ].
	self assert: rouges > 100.
	self assert: (relue colorAt: 1 @ 1) equals: Color white.
	self assert: (relue colorAt: 1 @ (relue height - 2)) equals: Color white.
	self deny: (fichier parent / (fichier basename , '.partiel')) exists
]

{ #category : 'tests' }
EbiosRMRadarDessinTest >> testExportVersUnDossierAbsent [

	self
		should: [
			(EbiosRMRadarDessin radar: EbiosRMExemplesRadar dangerositeInitiale)
				exporterPng: FileLocator imageDirectory / 'dossier-absent' / 'radar.png'
				largeur: 400 ]
		raise: EbiosRMExportImpossible
]

{ #category : 'tests' }
EbiosRMRadarDessinTest >> testPartiesPrenantesCritiquesDistinguees [
	"EXI_M3_14."

	| radar dessin |
	radar := EbiosRMExemplesRadar dangerositeInitiale.
	dessin := EbiosRMRadarDessin radar: radar.
	dessin dessinerDans: RSCanvas new.
	radar points do: [ :each |
		self assert: (dessin disqueDe: each) border width equals: (each critique
				 ifTrue: [ 3 ]
				 ifFalse: [ 1 ]) ]
]

{ #category : 'tests' }
EbiosRMRadarDessinTest >> testUnDisqueParPointVisible [

	| radar canvas modeles |
	radar := EbiosRMExemplesRadar srovParSources.
	radar masquerSecteur: 'Activiste'.
	canvas := (EbiosRMRadarDessin radar: radar) dessinerDans: RSCanvas new.
	modeles := (canvas shapes select: [ :each | each model isKindOf: EbiosRMRadarPoint ]) collect: [ :each | each model ].
	self assert: modeles size equals: radar points size - 3.
	self assert: modeles asIdentitySet equals: radar pointsVisibles asIdentitySet
]
