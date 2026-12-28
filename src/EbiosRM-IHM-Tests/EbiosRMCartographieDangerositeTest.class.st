"
I test the map of initial dangerousness built from a study (J36, EXI_M3_13, EXI_M3_14, EXI_M3_17): the figure of the guide (v1.5, p. 47).
"
Class {
	#name : 'EbiosRMCartographieDangerositeTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'running' }
EbiosRMCartographieDangerositeTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier3a
]

{ #category : 'tests' }
EbiosRMCartographieDangerositeTest >> testFiltres [

	| carte |
	carte := EbiosRMCartographieDangerosite etude: etude.
	carte critiquesSeulement: true.
	self assert: (carte radar points collect: [ :p | p libelle ]) asArray equals: #( 'P3' 'F2' 'F3' ).
	self assert: carte categories asArray equals: #( 'Partenaires' 'Prestataires' ).
	carte critiquesSeulement: false; categorie: 'Clients'.
	self assert: (carte radar secteursVisibles collect: [ :s | s libelle ]) asArray equals: #( 'Clients' ).
	carte categorie: nil; nature: 'Interne'.
	self assert: carte radar isNil.
	self assert: carte nonPlaces equals: 0.
	carte nature: 'Externe'.
	self assert: carte radar titre equals: 'Cartographie de dangerosité initiale – parties prenantes externes'
]

{ #category : 'tests' }
EbiosRMCartographieDangerositeTest >> testFigureDuGuide [
	"Sectors: the three categories; the points: the stakeholders, critical ones with a thick border; size by exposure, colour by cyber reliability, with the classes of the guide."

	| radar f3 c1 |
	radar := (EbiosRMCartographieDangerosite etude: etude) radar.
	self assert: radar titre equals: 'Cartographie de dangerosité initiale'.
	self assert: (radar secteurs collect: [ :s | s libelle ]) asArray equals: #( 'Clients' 'Partenaires' 'Prestataires' ).
	self assert: radar points size equals: 9.
	f3 := radar points detect: [ :p | p libelle = 'F3' ].
	c1 := radar points first.
	self assert: f3 critique.
	self deny: c1 critique.
	self assert: f3 valeur equals: 3.
	self assert: f3 diametre equals: 28.
	self assert: c1 diametre equals: 10.
	self assert: f3 couleur equals: (Color fromHexString: '6A51A3').
	self assert: (radar echelle zoneDe: f3 valeur) equals: #danger.
	self assert: (f3 infobulle includesSubstring: 'Dangerosité 3, danger, critique').
	self assert: (radar legendes collect: [ :l | l titre ]) asArray equals: #( 'Exposition' 'Fiabilité cyber' 'Partie prenante' )
]

{ #category : 'tests' }
EbiosRMCartographieDangerositeTest >> testSansDangerosite [

	| carte |
	etude journal executer: 'Effacer' pendant: [ etude partiesPrenantes first confiance: nil ].
	carte := EbiosRMCartographieDangerosite etude: etude.
	self assert: carte radar points size equals: 8.
	self assert: carte nonPlaces equals: 1.
	etude journal executer: 'Forcer' pendant: [ etude partiesPrenantes first dangerositeForcee: 40 ].
	self assert: carte radar points size equals: 9.
	self assert: carte radar echelle maximum equals: 50
]
