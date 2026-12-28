"
I test the graph of an operational scenario (J43, EXI_M4_06): the example of the guide (p. 63) gives the graph of fiche méthode 8 (EbiosRMExemplesGraphe class>>#fiche8): same nodes in the same phases, same links, three operating modes; ET, and an action without phase; the critical points and a missing rating (J46).
"
Class {
	#name : 'EbiosRMGrapheOperationnelTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude',
		'scenario'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'private' }
EbiosRMGrapheOperationnelTest >> graphe [

	^ (EbiosRMGrapheOperationnel scenario: scenario phases: etude phasesAttaque) graphe
]

{ #category : 'private' }
EbiosRMGrapheOperationnelTest >> liensDe: unGraphe [
	"The links as pairs of positions of the nodes, sorted."

	^ (unGraphe arcs collect: [ :arc | (unGraphe noeuds indexOf: arc key) @ (unGraphe noeuds indexOf: arc value) ]) asSortedCollection: [ :a :b |
		  a x < b x or: [ a x = b x and: [ a y <= b y ] ] ]
]

{ #category : 'running' }
EbiosRMGrapheOperationnelTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier4a.
	scenario := etude scenariosOperationnels first
]

{ #category : 'tests' }
EbiosRMGrapheOperationnelTest >> testActionSansPhase [
	"An action without phase is drawn in the first column."

	etude journal executer: 'Sans phase' pendant: [ scenario ajouter: (EbiosRMActionScenario libelle: 'Sans phase') dans: #actions ].
	self assert: (self graphe noeuds detect: [ :n | n objet == scenario actions last ]) phase equals: 1
]

{ #category : 'tests' }
EbiosRMGrapheOperationnelTest >> testEt [

	| neuf |
	neuf := scenario actionNumero: 9.
	etude journal executer: 'ET' pendant: [ neuf operateur: #et ].
	self assert: (self graphe noeuds detect: [ :n | n objet == neuf ]) estEt.
	self deny: (self graphe noeuds detect: [ :n | n objet == (scenario actionNumero: 10) ]) estEt
]

{ #category : 'tests' }
EbiosRMGrapheOperationnelTest >> testFiche8 [
	"The criterion of J43: the graph of fiche méthode 8 reproduced from the scenario entered."

	| graphe fiche |
	graphe := self graphe.
	fiche := EbiosRMExemplesGraphe fiche8.
	self assert: graphe noeuds size equals: fiche noeuds size.
	self assert: (graphe noeuds collect: [ :n | n phase ]) asArray equals: (fiche noeuds collect: [ :n | n phase ]) asArray.
	self assert: (graphe noeuds collect: [ :n | n nature ]) asArray equals: (fiche noeuds collect: [ :n | n nature ]) asArray.
	self assert: (self liensDe: graphe) asArray equals: (self liensDe: fiche) asArray.
	self assert: graphe noeuds last libelle equals: 'Vol et exploitation de données de R&D'.
	self assert: graphe noeuds last objet identicalTo: scenario.
	self assert: graphe phases equals: #( 'Connaître' 'Rentrer' 'Trouver' 'Exploiter' ).
	self assert: (graphe noeuds third libelle) equals: '3. Intrusion via un canal d''accès préexistant'.
	"The three modes of the scenario, in its order, as fiche 8 numbers them."
	self assert: graphe modesOperatoires size equals: 3.
	self assert: (graphe modesOperatoires collect: [ :n | graphe noeuds indexOf: n ]) asArray equals: (fiche modesOperatoires collect: [ :n | fiche noeuds indexOf: n ]) asArray.
	self assert: (graphe libelleMode: 2) equals: 'Corruption d''un salarié de l''équipe R&D'.
	self assert: (graphe modesDe: graphe noeuds first -> (graphe noeuds at: 6)) asArray equals: #( 2 ).
	self assert: (graphe modesDe: (graphe noeuds at: 12) -> graphe noeuds last) asArray equals: #( 1 ).
	"Drawn without error."
	self assert: (EbiosRMGrapheDessin graphe: graphe) notNil
]

{ #category : 'tests' }
EbiosRMGrapheOperationnelTest >> testPointsCritiques [
	"The easiest way is thick and the critical actions are marked; a missing rating leaves no cumulated index, even once drawn."

	| dessiner dessin graphe epaisses |
	etude := EbiosRMExempleBiotech atelier4b.
	scenario := etude scenariosOperationnels first.
	dessiner := [
	            graphe := (EbiosRMGrapheOperationnel scenario: scenario phases: etude phasesAttaque)
		                      methode: etude methodeVraisemblance;
		                      pointsCritiques: scenario calcul;
		                      graphe.
	            dessin := EbiosRMGrapheDessin graphe: graphe.
	            dessin dessinerDans: RSCanvas new.
	            epaisses := dessin lignes count: [ :l | l border width > 2 ] ].
	dessiner value.
	self assert: (scenario texteNumeros: (graphe noeuds select: [ :n | n estCritique ] thenCollect: [ :n | n objet ])) equals: '4, 5, 10, 11'.
	self assert: (graphe arcs select: [ :a | graphe surLeChemin: a ]) size equals: 8.
	"Eight links, and the two segments after a junction (action 9, objective)."
	self assert: epaisses equals: 10.
	self assert: (dessin piedDe: (graphe noeuds at: 4)) equals: 'Critique · Pr 4 (3)'.
	etude journal executer: 'Vider' pendant: [ (scenario actionNumero: 10) probabilite: nil ].
	dessiner value.
	self assert: epaisses equals: 0.
	self assert: (dessin piedDe: graphe noeuds last) isNil.
	self assert: (dessin piedDe: (graphe noeuds at: 4)) equals: 'Pr 4'
]

{ #category : 'tests' }
EbiosRMGrapheOperationnelTest >> testMemesIndicesQueLeCalcul [
	"The rule of ET and OU is written twice, for the drawing (EbiosRM-Cartographies knows no study) and for the likelihood: the legend of each operating mode gives the indices of the computation, with OU, then with ET."

	| exemple so calcul dessin |
	exemple := EbiosRMExempleBiotech atelier4b.
	exemple changerMethodeVraisemblance: 'avancee'.
	so := exemple scenariosOperationnels first.
	#( nil 'et' ) do: [ :operateur |
		exemple journal executer: 'Essai' pendant: [ (so actionNumero: 9) operateur: operateur ].
		calcul := so calcul.
		dessin := (EbiosRMGrapheOperationnel scenario: so phases: exemple phasesAttaque) methode: 'avancee'; graphe.
		so modes doWithIndex: [ :mode :i |
			| voie cumuls |
			voie := calcul voies detect: [ :v | v mode == mode ].
			cumuls := dessin cumulsDuMode: i.
			self assert: cumuls asArray equals: { voie probabilite. voie difficulte } ] ]
]
