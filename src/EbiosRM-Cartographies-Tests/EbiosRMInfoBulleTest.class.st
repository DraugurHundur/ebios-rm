"
I test the tooltip of the drawings (J21): in the world, inside the screen, one at a time, removed when the mouse leaves.
"
Class {
	#name : 'EbiosRMInfoBulleTest',
	#superclass : 'TestCase',
	#instVars : [
		'canvas',
		'fenetre',
		'a',
		'b'
	],
	#category : 'EbiosRM-Cartographies-Tests',
	#package : 'EbiosRM-Cartographies-Tests'
}

{ #category : 'private' }
EbiosRMInfoBulleTest >> annoncer: uneClasse sur: uneForme [

	uneForme announce: (uneClasse new
			 canvas: canvas;
			 shape: uneForme;
			 position: 0 @ 0;
			 yourself)
]

{ #category : 'running' }
EbiosRMInfoBulleTest >> setUp [

	super setUp.
	canvas := RSCanvas new.
	a := RSBox new
		     model: 'Premier';
		     size: 40;
		     yourself.
	b := RSBox new
		     model: 'Second
sur deux lignes';
		     size: 40;
		     position: 100 @ 0;
		     yourself.
	canvas
		add: a;
		add: b.
	{ a. b } do: [ :each | each @ (EbiosRMInfoBulle texte: [ :modele | 'Info : ' , modele ]) ].
	fenetre := canvas openWithTitle: 'Essai d''info-bulle'
]

{ #category : 'running' }
EbiosRMInfoBulleTest >> tearDown [

	EbiosRMInfoBulle effacer.
	fenetre ifNotNil: [ fenetre delete ].
	super tearDown
]

{ #category : 'tests' }
EbiosRMInfoBulleTest >> testDansLEcran [
	"Below right of the mouse when there is room, else above or to the left; never outside."

	| zone bulle |
	zone := 0 @ 0 corner: 1000 @ 800.
	bulle := 0 @ 0 extent: 200 @ 60.
	self assert: (EbiosRMInfoBulle placer: bulle pres: 100 @ 100 dans: zone) equals: 112 @ 120.
	self assert: (EbiosRMInfoBulle placer: bulle pres: 950 @ 780 dans: zone) equals: 738 @ 712.
	self assert: (EbiosRMInfoBulle placer: (0 @ 0 extent: 1200 @ 900) pres: 500 @ 400 dans: zone) equals: 0 @ 0
]

{ #category : 'tests' }
EbiosRMInfoBulleTest >> testSortieDuDessin [
	"The mouse left the drawing without leaving the shape (fast mouse, window closed): the next step removes the tooltip."

	| bulle |
	self annoncer: RSMouseEnter sur: a.
	bulle := EbiosRMInfoBulle affichee.
	self assert: bulle notNil.
	self currentHand position: fenetre bounds bottomRight + (50 @ 50).
	bulle step.
	self assert: EbiosRMInfoBulle affichee isNil.
	self assert: bulle world isNil
]

{ #category : 'tests' }
EbiosRMInfoBulleTest >> testUneSeuleALaFois [

	| bulles |
	self annoncer: RSMouseEnter sur: a.
	self assert: EbiosRMInfoBulle affichee source identicalTo: a.
	self assert: EbiosRMInfoBulle affichee world identicalTo: fenetre world.
	self annoncer: RSMouseMove sur: a.
	self annoncer: RSMouseEnter sur: b.
	bulles := fenetre world submorphs select: [ :each | each isKindOf: EbiosRMInfoBulleMorph ].
	self assert: bulles size equals: 1.
	self assert: bulles first source identicalTo: b.
	self assert: (bulles first submorphs collect: [ :each | each contents ]) asArray equals: #( 'Info : Second' 'sur deux lignes' ).
	self annoncer: RSMouseLeave sur: b.
	self assert: EbiosRMInfoBulle affichee isNil.
	self annoncer: RSMouseEnter sur: a.
	self annoncer: RSMouseClick sur: a.
	self assert: EbiosRMInfoBulle affichee isNil
]
