"
I test the graph of a strategic scenario (J38, EXI_M3_23): the figures of the guide (v1.5, p. 50-51).
"
Class {
	#name : 'EbiosRMGrapheScenarioTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'tests' }
EbiosRMGrapheScenarioTest >> testFigureDuGuide [

	| etude graphe libelles png |
	etude := EbiosRMExempleBiotech atelier3b.
	graphe := (EbiosRMGrapheScenario scenario: etude scenariosStrategiques first) graphe.
	self assert: graphe phases asArray equals: #( 'Écosystème' 'Objet de l''étude' ).
	libelles := graphe noeuds collect: [ :n | n libelle ].
	self assert: libelles first equals: 'SR2 Concurrent'.
	self assert: (libelles second beginsWith: 'OV2 Voler des informations').
	self assert: (libelles includes: 'Canal d''exfiltration sur le SI du laboratoire (P3)').
	self assert: (libelles includes: 'Vol des informations de R&D (ER3, VM1)').
	self assert: graphe noeuds size equals: 7.
	self assert: graphe modesOperatoires size equals: 3.
	self assert: graphe nomModes equals: 'Chemin d''attaque'.
	self assert: ((graphe noeuds select: [ :n | n phase = 1 and: [ n estSource not ] ]) collect: [ :n | n objet partiePrenante reference ]) asArray equals: #( 'P3' 'F3' ).
	png := (EbiosRMGrapheDessin graphe: graphe) pngLargeur: 900.
	self assert: png size > 1000
]
