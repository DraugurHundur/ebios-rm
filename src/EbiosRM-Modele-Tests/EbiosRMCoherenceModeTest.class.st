"
I test the check of the operating modes (EbiosRMCoherenceMode) on the graph of the guide (v1.5, p. 63), with the case that showed the need for it: « 1, 6, 8 ».
"
Class {
	#name : 'EbiosRMCoherenceModeTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude',
		'scenario'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMCoherenceModeTest >> coherence: desNumeros [

	^ EbiosRMCoherenceMode scenario: scenario actions: (desNumeros collect: [ :n | scenario actionNumero: n ])
]

{ #category : 'private' }
EbiosRMCoherenceModeTest >> complements: desNumeros [

	^ scenario texteNumeros: (self coherence: desNumeros) complements
]

{ #category : 'private' }
EbiosRMCoherenceModeTest >> messages: desNumeros [

	^ (self coherence: desNumeros) messages
]

{ #category : 'running' }
EbiosRMCoherenceModeTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier4b.
	scenario := etude scenariosOperationnels first
]

{ #category : 'tests' }
EbiosRMCoherenceModeTest >> testActionManquante [
	"Action 8 without 7, while 1 and 6 are an attack of their own."

	self assert: (self messages: #( 1 6 8 )) equals: #( 'l''action 8 doit être précédée de 7, absente du mode' 'les actions 1, 6 forment déjà une attaque complète, sans lien avec 8 : séparez-les en deux modes opératoires' ).
	self assert: (self messages: #( 1 9 10 11 12 )) equals: #( 'l''action 9 doit être précédée de l''une des actions 3, 4, 5, absentes du mode' 'l''action 1 s''arrête avant l''objectif visé : il manque la suite (l''une des actions 3, 4, 5, 6)' )
]

{ #category : 'tests' }
EbiosRMCoherenceModeTest >> testComplements [
	"Only where there is no choice."

	self assert: (self complements: #( 1 6 8 )) equals: '2, 7'.
	self assert: (self complements: #( 1 4 12 )) equals: '9, 10, 11'.
	self assert: (self complements: #( 1 9 )) equals: '10, 11, 12'.
	self assert: (self complements: #( 1 6 )) equals: ''
]

{ #category : 'tests' }
EbiosRMCoherenceModeTest >> testConjonction [
	"With ET, all the actions that lead to one are needed."

	self assert: (self messages: #( 1 4 9 10 11 12 )) isEmpty.
	etude journal executer: 'Essai' pendant: [ (scenario actionNumero: 9) operateur: #et ].
	self assert: (self messages: #( 1 4 9 10 11 12 )) equals: #( 'l''action 9 doit être précédée de 3, 5, absentes du mode' ).
	self assert: (self complements: #( 1 4 9 10 11 12 )) equals: '3, 5'
]

{ #category : 'tests' }
EbiosRMCoherenceModeTest >> testEffetSurLaVraisemblance [
	"« 1, 6, 8 » gave V3 instead of V2 by the advanced method."

	etude changerMethodeVraisemblance: 'avancee'.
	self assert: scenario vraisemblance texte equals: 'V2'.
	scenario basculer: (scenario actionNumero: 7) dansLeMode: scenario modes last.
	self assert: scenario modesIncoherents equals: { scenario modes last }.
	self assert: scenario vraisemblance isNil.
	scenario basculer: (scenario actionNumero: 7) dansLeMode: scenario modes last.
	self assert: (scenario texteNumeros: scenario modes last actions) equals: '2, 7, 8'.
	self assert: scenario vraisemblance texte equals: 'V2'
]

{ #category : 'tests' }
EbiosRMCoherenceModeTest >> testExempleDuGuide [

	self assert: scenario modes size equals: 3.
	self assert: scenario modesIncoherents isEmpty
]

{ #category : 'tests' }
EbiosRMCoherenceModeTest >> testSansSuite [

	self assert: (self messages: #( 1 3 )) equals: #( 'l''action 3 s''arrête avant l''objectif visé : il manque la suite (action 9)' ).
	self assert: (self messages: #( 2 7 8 1 6 )) equals: #( 'les actions 1, 6 forment déjà une attaque complète, sans lien avec 2, 7, 8 : séparez-les en deux modes opératoires' )
]
