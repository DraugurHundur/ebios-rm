"
I test the radar of the couples SR/OV (J32, EXI_M2_09) on the example of the guide v1.5 (p. 39-40): the two visions, the filters, the couples without relevance.
"
Class {
	#name : 'EbiosRMCartographieCouplesTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude',
		'carte'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'running' }
EbiosRMCartographieCouplesTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier2.
	carte := EbiosRMCartographieCouples etude: etude
]

{ #category : 'tests' }
EbiosRMCartographieCouplesTest >> testFiltres [

	| radar |
	carte retenusSeulement: true.
	radar := carte radar.
	self assert: (radar points collect: [ :p | p objet ]) asArray equals: (etude couples first: 2).
	self assert: carte categories asArray equals: #( 'Concurrent' 'Activiste' ).
	carte categorie: 'Concurrent'.
	radar := carte radar.
	self assert: (radar secteursVisibles collect: [ :s | s libelle ]) asArray equals: #( 'Concurrent' ).
	self assert: (radar pointsVisibles collect: [ :p | p objet ]) asArray equals: { etude couples second }
]

{ #category : 'tests' }
EbiosRMCartographieCouplesTest >> testSansPertinence [

	etude journal executer: 'Effacer' pendant: [ etude couples do: [ :c | c ressources: nil ] ].
	self assert: carte radar isNil.
	self assert: carte nonPlaces equals: 4.
	etude journal executer: 'Coter' pendant: [ etude couples first ressources: 'Importante' ].
	self assert: carte radar points size equals: 1.
	self assert: carte nonPlaces equals: 3
]

{ #category : 'tests' }
EbiosRMCartographieCouplesTest >> testVisionParObjectifs [

	| radar |
	radar := (carte vision: #objectifs) radar.
	self assert: radar titre equals: 'Couples SR/OV, vision par objectifs visés'.
	self assert: (radar secteurs collect: [ :s | s libelle ]) asArray equals: #( 'Vol d''informations' 'Perturbation de l''activité' 'Gain financier' 'Atteinte à l''image' ).
	self assert: (radar points collect: [ :p | p libelle ]) asArray equals: #( 'SR1' 'SR2' 'SR1' 'SR3' ).
	self assert: (radar points allSatisfy: [ :p | p sousSecteur isNil ])
]

{ #category : 'tests' }
EbiosRMCartographieCouplesTest >> testVisionParSources [
	"The guide (fiche méthode 4): sectors by category of risk source, the risk sources inside, the relevance gives the distance to the centre."

	| radar points |
	radar := carte radar.
	self assert: radar titre equals: 'Couples SR/OV, vision par sources de risque'.
	self assert: (radar secteurs collect: [ :s | s libelle -> s sousSecteurs asArray ]) asArray equals: {
			('Groupe criminel' -> #( 'SR3' )).
			('Concurrent' -> #( 'SR2' )).
			('Activiste' -> #( 'SR1' )) }.
	points := radar points.
	self assert: (points collect: [ :p | p libelle -> p valeur ]) asArray equals: {
			('OV1' -> 2).
			('OV2' -> 3).
			('OV3' -> 1).
			('OV4' -> 1) }.
	self assert: points second couleur equals: (EbiosRMCartographieCouples couleurRetenu: true).
	self assert: points third couleur equals: (EbiosRMCartographieCouples couleurRetenu: false).
	self assert: (points second infobulle includesSubstring: 'Pertinence Élevée, retenu en P1').
	self assert: carte nonPlaces equals: 0
]
