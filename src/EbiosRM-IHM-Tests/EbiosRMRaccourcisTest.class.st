"
I test the undo shortcuts in an open window with tabs (J16): Ctrl+Z, Ctrl+Y and Ctrl+Shift+Z work in a list, in a text field and in the Microdown field, the keys being sent to the morph that has the focus.
"
Class {
	#name : 'EbiosRMRaccourcisTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'valeur',
		'journal',
		'fenetre',
		'liste',
		'champ',
		'texte'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'private' }
EbiosRMRaccourcisTest >> appuyer: aKeyCombinationText sur: unMorph [
	"aKeyCombinationText: 'z', 'y' or 'Z' (Ctrl+Shift+Z)."

	| caractere evenement |
	caractere := aKeyCombinationText first asLowercase.
	evenement := KeyboardEvent new
		             setType: #keyDown
		             buttons: (aKeyCombinationText first isUppercase ifTrue: [ 16 + 8 ] ifFalse: [ 16 ])
		             position: 0 @ 0
		             keyValue: caractere asInteger
		             charCode: caractere asInteger
		             hand: self currentHand
		             stamp: Time millisecondClockValue.
	evenement key: (KeyboardKey fromCharacter: caractere).
	KMBuffer uniqueInstance clearBuffer.
	unMorph handleKeyDown: evenement
]

{ #category : 'private' }
EbiosRMRaccourcisTest >> renommer: aString [

	journal executer: 'Renommer' pendant: [ valeur nom: aString ]
]

{ #category : 'running' }
EbiosRMRaccourcisTest >> setUp [

	| racine onglets page annulation |
	super setUp.
	valeur := EbiosRMEssaiValeur nom: 'Recette'.
	journal := EbiosRMJournal sur: valeur.
	racine := SpPresenter new.
	annulation := racine instantiate: EbiosRMAnnulation.
	annulation journal: journal.
	onglets := racine newNotebook.
	page := SpPresenter new.
	liste := page newList items: #( 1 2 3 ); yourself.
	champ := page instantiate: EbiosRMChampTexte.
	champ valeur: valeur nom.
	champ whenValideDo: [ :t | self renommer: t ].
	texte := page instantiate: EbiosRMChampMicrodown.
	texte valeur: valeur nom.
	texte whenValideDo: [ :t | self renommer: t ].
	journal whenModifieeDo: [ :annonce |
		champ valeur: valeur nom.
		texte valeur: valeur nom ] for: self.
	page layout: (SpBoxLayout newTopToBottom add: liste; add: champ expand: false; add: texte; yourself).
	onglets addPageTitle: 'Page' provider: [ page ].
	racine layout: (SpBoxLayout newTopToBottom add: annulation expand: false; add: onglets; yourself).
	fenetre := racine asWindow.
	annulation installerRaccourcisSur: fenetre.
	fenetre open.
	onglets selectPageIndex: 1
]

{ #category : 'running' }
EbiosRMRaccourcisTest >> tearDown [

	fenetre ifNotNil: [ fenetre close ].
	super tearDown
]

{ #category : 'tests' }
EbiosRMRaccourcisTest >> testChampMicrodown [

	| zone |
	zone := texte saisie adapter widget textArea.
	texte saisie text: 'Recette **secrète**'.
	self appuyer: 'z' sur: zone.
	self assert: texte texte equals: 'Recette'.
	self appuyer: 'y' sur: zone.
	self assert: texte texte equals: 'Recette **secrète**'.
	texte valider.
	self assert: valeur nom equals: 'Recette **secrète**'.
	self appuyer: 'z' sur: zone.
	self assert: valeur nom equals: 'Recette'.
	self assert: texte texte equals: 'Recette'.
	self appuyer: 'Z' sur: zone.
	self assert: valeur nom equals: 'Recette **secrète**'
]

{ #category : 'tests' }
EbiosRMRaccourcisTest >> testChampTexte [
	"Essai W1, 3.1: Ctrl+Y gives back an input cancelled by Ctrl+Z."

	| zone |
	zone := champ adapter widget textArea.
	champ text: 'Formule'.
	self appuyer: 'z' sur: zone.
	self assert: champ text equals: 'Recette'.
	self appuyer: 'y' sur: zone.
	self assert: champ text equals: 'Formule'.
	champ valider.
	self assert: valeur nom equals: 'Formule'.
	champ text: 'Formule secr'.
	self appuyer: 'z' sur: zone.
	self assert: champ text equals: 'Formule'.
	self assert: valeur nom equals: 'Formule'.
	self appuyer: 'z' sur: zone.
	self assert: valeur nom equals: 'Recette'.
	self appuyer: 'y' sur: zone.
	self assert: valeur nom equals: 'Formule'
]

{ #category : 'tests' }
EbiosRMRaccourcisTest >> testDansUneListeDUnOnglet [

	self renommer: 'Formule'.
	self appuyer: 'z' sur: liste adapter widget.
	self assert: valeur nom equals: 'Recette'.
	self appuyer: 'y' sur: liste adapter widget.
	self assert: valeur nom equals: 'Formule'.
	self appuyer: 'z' sur: liste adapter widget.
	self appuyer: 'Z' sur: liste adapter widget.
	self assert: valeur nom equals: 'Formule'
]

{ #category : 'tests' }
EbiosRMRaccourcisTest >> testSansFenetreLaSaisieSeuleSAnnule [

	| seul zone autre |
	seul := EbiosRMChampTexte new.
	seul valeur: 'A'.
	autre := seul open.
	[
	zone := seul adapter widget textArea.
	seul text: 'AB'.
	self appuyer: 'z' sur: zone.
	self assert: seul text equals: 'A'.
	self appuyer: 'y' sur: zone.
	self assert: seul text equals: 'AB' ] ensure: [ autre close ]
]

{ #category : 'tests' }
EbiosRMRaccourcisTest >> testUnSeulRaccourciParTouche [
	"J20: Spec bound Ctrl+S with Enter to validate a one-line field (#whenSubmitDo:). Two shortcuts for one key: the order of a Set chose, and Ctrl+S saved or not. Every key of a field has one shortcut at most."

	| zones |
	zones := { champ adapter widget textArea }.
	zones do: [ :zone |
		| keymaps combinaisons |
		keymaps := zone kmDispatcher directKeymaps keymaps.
		combinaisons := keymaps flatCollect: [ :k |
			                (k shortcut isKindOf: KMKeyCombinationChoice)
				                ifTrue: [ (k shortcut instVarNamed: 'shortcuts') reject: [ :c | (c isKindOf: KMPlatformSpecificKeyCombination) and: [ c platform ~= OSPlatform current platformFamily ] ] ]
				                ifFalse: [ { k shortcut } ] ].
		combinaisons := combinaisons collect: [ :c | (c isKindOf: KMPlatformSpecificKeyCombination) ifTrue: [ c shortcut ] ifFalse: [ c ] ].
		self assert: (combinaisons collect: [ :c | c printString ]) asSet size equals: combinaisons size ]
]
