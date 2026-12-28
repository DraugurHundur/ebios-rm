"
I test the workarounds about drawing. Each one is to be removed with its workaround.
"
Class {
	#name : 'EbiosRMRenduTest',
	#superclass : 'TestCase',
	#instVars : [
		'facteur'
	],
	#category : 'EbiosRM-Correctifs-Tests',
	#package : 'EbiosRM-Correctifs-Tests'
}

{ #category : 'running' }
EbiosRMRenduTest >> setUp [

	super setUp.
	facteur := OSWorldRenderer canvasScaleFactor
]

{ #category : 'running' }
EbiosRMRenduTest >> tearDown [

	OSWorldRenderer canvasScaleFactor: facteur.
	super tearDown
]

{ #category : 'tests' }
EbiosRMRenduTest >> testAffichageRapide [
	"Decision 1 of J14: the fast display draws at the integer scale below."

	[
	EbiosRMRendu rapide: true.
	{ 0.8 -> 1. 1 -> 1. 1.25 -> 1. 1.5 -> 1. 1.9999999 -> 2. 2.0 -> 2. 2.25 -> 2 } do: [ :each |
		OSWorldRenderer canvasScaleFactor: each key.
		self assert: OSWorldRenderer canvasScaleFactor equals: each value ] ] ensure: [ EbiosRMRendu rapide: false ]
]

{ #category : 'tests' }
EbiosRMRenduTest >> testEchelleFractionnaireArrondieAuDessus [
	"See docs/bugs-amont/003."

	{ 0.8 -> 1. 1 -> 1. 1.0000001 -> 1. 1.25 -> 2. 1.5 -> 2. 2.0 -> 2. 2.25 -> 3 } do: [ :each |
		OSWorldRenderer canvasScaleFactor: each key.
		self assert: OSWorldRenderer canvasScaleFactor equals: each value ]
]

{ #category : 'tests' }
EbiosRMRenduTest >> testUneSeulePresentationParImage [
	"See docs/bugs-amont/002."

	| rendu |
	rendu := EbiosRMRenduCompteur new.
	rendu deferUpdatesWhile: [ rendu deferUpdatesWhile: [  ] ].
	self assert: rendu presentations equals: 1.
	rendu deferUpdatesWhile: [  ].
	self assert: rendu presentations equals: 2
]

{ #category : 'tests' }
EbiosRMRenduTest >> testLargeurFixeNeDecalePasLeContenu [
	"See docs/bugs-amont/005."

	| ecran bouton champ cadre |
	ecran := SpPresenter new.
	bouton := ecran newButton label: 'OK'; yourself.
	champ := ecran newTextInput.
	ecran layout: (SpBoxLayout newTopToBottom
			 add: (SpBoxLayout newLeftToRight add: bouton width: 100; yourself) height: 28;
			 add: (SpBoxLayout newLeftToRight add: champ; yourself) height: 28;
			 yourself).
	ecran open.
	[
	World doOneCycle.
	cadre := bouton adapter widget bounds.
	self assert: cadre width equals: 100.
	self assert: (cadre containsRect: bouton adapter widget labelMorph bounds).
	self assert: champ adapter widget width equals: ecran adapter widget width ] ensure: [ ecran window close ]
]

{ #category : 'tests' }
EbiosRMRenduTest >> testTexteChangePendantLaPerteDeFocus [
	"See docs/bugs-amont/006."

	| zone selection |
	zone := RubEditingArea new.
	zone updateTextWith: 'bonjour'.
	zone announcer when: MorphLostFocus do: [ :annonce | selection delete ] for: self.
	selection := zone newPrimarySelection.
	zone addMorph: selection.
	zone announcer announce: MorphLostFocus new.
	self assert: selection textArea isNil.
	"Whatever the order in which the observers are told, deleted, it does nothing."
	selection whenTextAreaGotFocus: MorphGotFocus new.
	selection whenTextAreaLostFocus: MorphLostFocus new
]

{ #category : 'tests' }
EbiosRMRenduTest >> testFacteurDeLaTailleMinimale [
	"W2: at 125 % under Windows, the world has 1 536 points across a window of 1 920; the minimum of 1 024 points asks 1 280 points of the window."

	self assert: (EbiosRMRendu facteurFenetre: 1920 @ 1014 monde: 1536 @ 811) equals: 1.25.
	self assert: ((1024 @ 640) * (EbiosRMRendu facteurFenetre: 1920 @ 1014 monde: 1536 @ 811)) ceiling equals: 1280 @ 800.
	self assert: (EbiosRMRendu facteurFenetre: 1280 @ 800 monde: 1280 @ 800) equals: 1.
	self assert: (EbiosRMRendu facteurFenetre: 1280 @ 800 monde: 0 @ 0) equals: 1
]

{ #category : 'tests' }
EbiosRMRenduTest >> testTailleFixeDansUnSeulSens [
	"See docs/bugs-amont/005: a fixed width says nothing of the height, nor the contrary."

	| largeur hauteur colonne rang |
	rang := SpMorphicBoxAdapter new.
	rang instVarNamed: #layout put: SpBoxLayout newLeftToRight.
	colonne := SpMorphicBoxAdapter new.
	colonne instVarNamed: #layout put: SpBoxLayout newTopToBottom.
	largeur := Morph new.
	rang setFixedWidth: 100 toMorph: largeur.
	self assert: largeur minCellSize equals: 100 @ 0.
	self assert: largeur maxCellSize equals: 100 @ SmallInteger maxVal.
	self assert: (rang hasFixedSize: largeur).
	self deny: (colonne hasFixedSize: largeur).
	hauteur := Morph new.
	colonne setFixedHeight: 28 toMorph: hauteur.
	self assert: (colonne hasFixedSize: hauteur).
	self deny: (rang hasFixedSize: hauteur)
]

{ #category : 'tests' }
EbiosRMRenduTest >> testPlaceDansLEcran [
	"W4: a window of 1 681 x 934 opened at 463, 169 on a screen of 1 920 x 1 080 went past its edges."

	| placer ecran |
	ecran := 0 @ 0 corner: 1920 @ 1040.
	placer := [ :r | EbiosRMRendu placer: r bords: #( 8 31 8 8 ) dans: ecran ].
	self assert: (placer value: (463 @ 169 extent: 1681 @ 934)) equals: (231 @ 98 extent: 1681 @ 934).
	"Already in the screen: unchanged."
	self assert: (placer value: (100 @ 60 extent: 1100 @ 690)) equals: (100 @ 60 extent: 1100 @ 690).
	"Larger than the screen, then on a screen that is no longer there."
	self assert: (placer value: (0 @ 0 extent: 2500 @ 1400)) equals: (8 @ 31 corner: 1912 @ 1032).
	self assert: (placer value: (-1800 @ -50 extent: 1100 @ 690)) equals: (8 @ 31 extent: 1100 @ 690)
]
