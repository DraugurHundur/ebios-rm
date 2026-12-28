"
I test the model of the attack graphs and the cumulated indices of fiche méthode 8.
"
Class {
	#name : 'EbiosRMGrapheAttaqueTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Cartographies-Tests',
	#package : 'EbiosRM-Cartographies-Tests'
}

{ #category : 'private' }
EbiosRMGrapheAttaqueTest >> noeud: aString dans: unGraphe [

	^ unGraphe noeuds detect: [ :each | each libelle beginsWith: aString ]
]

{ #category : 'tests' }
EbiosRMGrapheAttaqueTest >> testBoucleRefusee [

	| g a b c |
	g := EbiosRMGrapheAttaque titre: 'Boucle'.
	a := g ajouter: (EbiosRMNoeudAttaque action: 'A' phase: 1).
	b := g ajouter: (EbiosRMNoeudAttaque action: 'B' phase: 2).
	c := g ajouter: (EbiosRMNoeudAttaque action: 'C' phase: 3).
	g relier: a a: b; relier: b a: c.
	self should: [ g relier: c a: a ] raise: EbiosRMGrapheInvalide.
	self should: [ g relier: a a: a ] raise: EbiosRMGrapheInvalide.
	g relier: a a: b.
	self assert: g arcs size equals: 2
]

{ #category : 'tests' }
EbiosRMGrapheAttaqueTest >> testCumulsDeLaFiche8 [
	"The cumulated indices printed in brackets on the figures of fiche méthode 8."

	| g attendus |
	g := EbiosRMExemplesGraphe fiche8.
	g cumuler.
	attendus := {
		            ('Reconnaissance externe sources' -> #( 3 1 )).
		            ('Intrusion via un canal' -> #( 2 1 )).
		            ('Intrusion via mail' -> #( 3 1 )).
		            ('Intrusion via le site' -> #( 3 1 )).
		            ('Corruption d''un personnel' -> #( 1 2 )).
		            ('Corruption d''un prestataire' -> #( 2 2 )).
		            ('Clé USB' -> #( 2 2 )).
		            ('Reconnaissance interne' -> #( 3 2 )).
		            ('Latéralisation' -> #( 3 3 )).
		            ('Exploitation maliciel' -> #( 3 3 )).
		            ('Création et maintien' -> #( 3 3 )).
		            ('Vol et exploitation' -> #( 3 2 )) }.
	attendus do: [ :each |
		| n |
		n := self noeud: each key dans: g.
		self assert: { n probabiliteCumulee. n difficulteCumulee } equals: each value ]
]

{ #category : 'tests' }
EbiosRMGrapheAttaqueTest >> testEt [
	"ET: the lowest probability and the highest difficulty of the predecessors."

	| g admin |
	g := EbiosRMExemplesGraphe avecEt.
	g cumuler.
	admin := self noeud: 'Compte' dans: g.
	self assert: admin probabiliteCumulee equals: 2.
	self assert: admin difficulteCumulee equals: 3.
	admin operateur: #ou.
	g cumuler.
	self assert: admin probabiliteCumulee equals: 3.
	self assert: admin difficulteCumulee equals: 2
]

{ #category : 'tests' }
EbiosRMGrapheAttaqueTest >> testIndiceManquant [

	| g |
	g := EbiosRMExemplesGraphe mairie.
	g cumuler.
	self assert: (self noeud: 'Vol des informations' dans: g) probabiliteCumulee isNil
]

{ #category : 'tests' }
EbiosRMGrapheAttaqueTest >> testObjectifEnDernierePhase [

	| g |
	g := EbiosRMExemplesGraphe fiche8.
	self assert: (self noeud: 'Vol et exploitation' dans: g) phase equals: 4.
	self should: [ g ajouter: (EbiosRMNoeudAttaque action: 'X' phase: 5) ] raise: EbiosRMGrapheInvalide
]

{ #category : 'tests' }
EbiosRMGrapheAttaqueTest >> testOrdreTopologique [

	| g ordre |
	g := EbiosRMExemplesGraphe mairie.
	ordre := g ordreTopologique.
	self assert: ordre size equals: g noeuds size.
	g arcs do: [ :arc | self assert: (ordre indexOf: arc key) < (ordre indexOf: arc value) ]
]

{ #category : 'tests' }
EbiosRMGrapheAttaqueTest >> testModesOperatoiresDeLaFiche8 [
	"The three paths of fiche méthode 8 and the indices of its table: path 1 Pr 3 Diff 3, path 2 Pr 1 Diff 2, path 3 Pr 2 Diff 2."

	| g modes |
	g := EbiosRMExemplesGraphe fiche8.
	g cumuler.
	modes := g modesOperatoires.
	self assert: (modes collect: [ :n | { n probabiliteCumulee. n difficulteCumulee } ]) equals: #( #( 3 3 ) #( 1 2 ) #( 2 2 ) ).
	g arcs do: [ :arc |
		| attendu |
		attendu := (arc key libelle beginsWith: 'Reconnaissance externe sources')
			           ifTrue: [
				           (arc value libelle beginsWith: 'Corruption')
					           ifTrue: [ #( 2 ) ]
					           ifFalse: [ #( 1 ) ] ]
			           ifFalse: [ nil ].
		attendu ifNotNil: [ self assert: (g modesDe: arc) asArray equals: attendu ] ].
	self assert: (g modesDe: (g arcs detect: [ :arc | arc key libelle beginsWith: 'Clé USB' ])) asArray equals: #( 3 )
]

{ #category : 'tests' }
EbiosRMGrapheAttaqueTest >> testModesPartages [
	"In the mairie example, the corruption of an agent serves modes 1 and 2."

	| g |
	g := EbiosRMExemplesGraphe mairie.
	self assert: g modesOperatoires size equals: 3.
	self
		assert: (g modesDe: (g arcs detect: [ :arc | arc value libelle beginsWith: 'Corruption' ])) asArray
		equals: #( 1 2 )
]

{ #category : 'tests' }
EbiosRMGrapheAttaqueTest >> testCumulsDesModes [
	"W3: the indices of an operating mode only follow its own actions, those of its last action may come from another mode."

	| g a b c objectif |
	g := EbiosRMGrapheAttaque titre: 'Modes'.
	a := g ajouter: ((EbiosRMNoeudAttaque action: 'A' phase: 1) probabilite: 4; difficulte: 1; yourself).
	b := g ajouter: ((EbiosRMNoeudAttaque action: 'B' phase: 1) probabilite: 1; difficulte: 3; yourself).
	c := g ajouter: ((EbiosRMNoeudAttaque action: 'C' phase: 2) probabilite: 3; difficulte: 2; yourself).
	objectif := g ajouter: (EbiosRMNoeudAttaque objectif: 'But').
	g relier: a a: c; relier: b a: c; relier: c a: objectif.
	g mode: 'Par A' noeuds: { a. c }.
	g mode: 'Par B' noeuds: { b. c }.
	g mode: 'Sans issue' noeuds: { a }.
	g cumuler.
	self assert: (g cumulsDuMode: 1) equals: #( 3 2 ).
	self assert: (g cumulsDuMode: 2) equals: #( 1 3 ).
	self assert: (g cumulsDuMode: 3) isNil.
	c operateur: #et.
	g cumuler.
	self assert: c probabiliteCumulee equals: 1.
	self assert: (g cumulsDuMode: 1) equals: #( 3 2 ).
	a probabilite: nil.
	self assert: (g cumulsDuMode: 1) first isNil.
	g sansCumul.
	self assert: (g cumulsDuMode: 2) isNil
]
