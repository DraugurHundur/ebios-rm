"
I test two fixes of J20: the buttons of a dialog wide enough for their label (bugs-amont/013), and the proposal list that goes past the bottom of the screen (bugs-amont/014). The list scrolls with the mouse wheel (annexe A 11).
"
Class {
	#name : 'EbiosRMBoutonsEtListesTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'fenetres'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'running' }
EbiosRMBoutonsEtListesTest >> setUp [

	super setUp.
	fenetres := OrderedCollection new
]

{ #category : 'running' }
EbiosRMBoutonsEtListesTest >> tearDown [

	fenetres do: [ :each | each isOpen ifTrue: [ each close ] ].
	super tearDown
]

{ #category : 'tests' }
EbiosRMBoutonsEtListesTest >> testBoutonsALaLargeurDuLibelle [

	| dialogue boutons |
	dialogue := (SpPresenter new
		             layout: SpBoxLayout newTopToBottom;
		             yourself) asDialogWindow.
	dialogue
		addButton: 'Ne pas enregistrer du tout' do: [ :d | d close ];
		addButton: 'Non' do: [ :d | d close ].
	fenetres add: dialogue.
	dialogue open.
	"Spec adds its own « Cancel » and « Ok » first."
	boutons := (dialogue buttons select: [ :each | #( 'Ne pas enregistrer du tout' 'Non' ) includes: each label asString ]) collect: [ :each | each adapter widget ].
	self assert: boutons first width > (StandardFonts buttonFont widthOfString: 'Ne pas enregistrer du tout').
	"A short label keeps the width of Spec."
	self assert: boutons second width equals: 100
]

{ #category : 'tests' }
EbiosRMBoutonsEtListesTest >> testListeEnBasDeLEcran [
	"Pharo reduced the list before opening it, when it had no scroll pane yet: error. The list must open, inside the usable area as far as possible, without covering the field."

	| selecteur fenetre champ choix zone |
	selecteur := self selecteurDe: 60.
	fenetre := selecteur open.
	fenetres add: fenetre.
	zone := RealEstateAgent maximumUsableAreaInWorld: self currentWorld.
	fenetre window position: fenetre window position x @ (zone bottom - fenetre window height).
	self currentWorld doOneCycle.
	selecteur ouvrirListe.
	self currentWorld doOneCycle.
	choix := (selecteur instVarNamed: 'completion') instVarNamed: 'chooser'.
	self assert: choix notNil.
	self assert: choix scrollPane notNil.
	champ := selecteur champ adapter widget boundsInWorld.
	self deny: (choix fullBounds intersects: champ).
	choix close
]

{ #category : 'tests' }
EbiosRMBoutonsEtListesTest >> testMoletteDansLaListe [
	"Annexe A 11: the wheel scrolls the proposals."

	| selecteur choix panneau evenement |
	selecteur := self selecteurDe: 60.
	fenetres add: selecteur open.
	self currentWorld doOneCycle.
	selecteur ouvrirListe.
	self currentWorld doOneCycle.
	choix := (selecteur instVarNamed: 'completion') instVarNamed: 'chooser'.
	panneau := choix scrollPane.
	self assert: panneau scroller offset y equals: 0.
	evenement := MouseWheelEvent new
		             setType: #mouseWheel
		             position: panneau center
		             direction: Character arrowDown
		             buttons: 0
		             hand: self currentHand
		             stamp: Time millisecondClockValue.
	panneau handleEvent: evenement.
	self assert: panneau scroller offset y > 0.
	choix close
]

{ #category : 'private' }
EbiosRMBoutonsEtListesTest >> selecteurDe: unNombre [

	^ EbiosRMSelecteur new
		  valeurs: ((1 to: unNombre) collect: [ :i | 'Valeur ' , (i printPaddedWith: $0 to: 2) ]);
		  yourself
]

{ #category : 'tests' }
EbiosRMBoutonsEtListesTest >> testTabDansLaListe [
	"W4: Tab did nothing in a list browsed with the arrows, and the keys typed next were lost. The keys of a cell are tried by outils/recette-atelier5.sh."

	| selecteur completion choix touche |
	selecteur := self selecteurDe: 12.
	fenetres add: selecteur open.
	self currentWorld doOneCycle.
	selecteur ouvrirListe.
	self currentWorld doOneCycle.
	completion := selecteur instVarNamed: 'completion'.
	choix := completion instVarNamed: 'chooser'.
	choix selectNextItem; selectNextItem; selectNextItem.
	touche := choix kmDispatcher directKeymaps allEntries keymaps detect: [ :each | each shortcut = Character tab asKeyCombination ].
	touche action value.
	self assert: selecteur choix equals: 'Valeur 03'.
	self assert: (completion instVarNamed: 'chooser') isNil.
	self assert: choix world isNil
]
