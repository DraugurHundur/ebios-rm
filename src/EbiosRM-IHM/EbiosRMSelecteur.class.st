"
I let the user choose one value in a list, by typing a part of it (predictive input) or by opening the whole list.

The proposals are sorted in French alphabetical order. The search ignores case and accents: typing `qualite` finds `Contrôle qualité`.
I never keep a text that is not in the list: on validation or when the focus leaves, I take the only matching value or come back to the last choice.

Cahier des charges, annexe A, items 4, 11 and 12.
"
Class {
	#name : 'EbiosRMSelecteur',
	#superclass : 'SpPresenter',
	#instVars : [
		'champ',
		'bouton',
		'completion',
		'valeurs',
		'choix',
		'libelle',
		'actionChoix',
		'accepteVide'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'actions' }
EbiosRMSelecteur >> annulerSaisie [

	self rafraichirChamp
]

{ #category : 'actions' }
EbiosRMSelecteur >> retablirSaisie [
	"A choice is validated at once: there is no cancelled input to give back."

	^ false
]

{ #category : 'accessing' }
EbiosRMSelecteur >> champ [

	^ champ
]

{ #category : 'actions' }
EbiosRMSelecteur >> choisirLibelle: aString [
	"The user chose or typed aString. Accept it only when it designates exactly one value, even partially."

	| candidats |
	(accepteVide and: [ aString asString trimBoth isEmpty ]) ifTrue: [ ^ self choisirRien ].
	candidats := self valeursDesigneesPar: aString.
	(candidats size = 1 and: [ candidats first ~= choix ]) ifFalse: [ ^ self rafraichirChamp ].
	choix := candidats first.
	self rafraichirChamp.
	actionChoix value: choix
]

{ #category : 'accessing' }
EbiosRMSelecteur >> accepteVide: aBoolean [
	"With true, emptying the field chooses nothing (nil), as « all values » in a filter."

	accepteVide := aBoolean
]

{ #category : 'actions' }
EbiosRMSelecteur >> choisirRien [

	choix ifNil: [ ^ self rafraichirChamp ].
	choix := nil.
	self rafraichirChamp.
	actionChoix value: nil
]

{ #category : 'accessing' }
EbiosRMSelecteur >> indication: aString [
	"The text shown in grey in the empty field."

	champ placeholder: aString
]

{ #category : 'accessing' }
EbiosRMSelecteur >> choix [

	^ choix
]

{ #category : 'accessing' }
EbiosRMSelecteur >> choix: anObject [
	"Select anObject without telling the observer. nil empties the field."

	choix := anObject.
	self rafraichirChamp
]

{ #category : 'layout' }
EbiosRMSelecteur >> defaultLayout [

	^ SpBoxLayout newLeftToRight
		  add: champ;
		  add: bouton width: 26;
		  yourself
]

{ #category : 'testing' }
EbiosRMSelecteur >> enSaisie [
	"Answer whether the user typed something not validated yet."

	^ champ text asString ~= self libelleCourant
]

{ #category : 'initialization' }
EbiosRMSelecteur >> initialize [

	valeurs := #(  ).
	accepteVide := false.
	libelle := [ :each | each asString ].
	actionChoix := [ :each |  ].
	super initialize
]

{ #category : 'initialization' }
EbiosRMSelecteur >> initializePresenters [

	completion := EbiosRMCompletion new.
	completion
		dataSourceBlock: [ :texte | self libelles ];
		filterBlock: [ :each :texte | self libelle: each correspondA: texte ];
		chooseBlock: [ :each | self choisirLibelle: each ];
		texteCourant: [ self libelleCourant ].
	champ := self instantiate: EbiosRMChampSelecteur.
	champ
		placeholder: 'Taper quelques lettres…';
		entryCompletion: completion.
	EbiosRMRaccourcis siEntreeDans: champ faire: [ :texte | self choisirLibelle: texte ].
	champ eventHandler
		whenFocusReceivedDo: [ self defer: [ champ selectAll ] ];
		whenFocusLostDo: [ self quitterChamp ].
	bouton := self newButton.
	bouton
		icon: (self iconNamed: #glamorousDropDown);
		help: 'Afficher toute la liste';
		action: [ self ouvrirListe ].
	EbiosRMAnnulation brancher: self sur: champ.
	EbiosRMMenuChamp installerSur: champ
]

{ #category : 'accessing' }
EbiosRMSelecteur >> libelle: aBlock [
	"aBlock answers the text shown for a value. Set it before #valeurs:."

	libelle := aBlock
]

{ #category : 'private' }
EbiosRMSelecteur >> libelle: aString correspondA: unTexte [

	^ (EbiosRMCleTexte de: aString) includesSubstring: (EbiosRMCleTexte de: unTexte asString trimBoth)
]

{ #category : 'accessing' }
EbiosRMSelecteur >> libelleCourant [

	^ choix ifNil: [ '' ] ifNotNil: [ libelle value: choix ]
]

{ #category : 'accessing' }
EbiosRMSelecteur >> libelles [

	^ valeurs collect: libelle
]

{ #category : 'actions' }
EbiosRMSelecteur >> ouvrirListe [

	champ takeKeyboardFocus.
	self defer: [
		champ withAdapterDo: [ :unAdaptateur | unAdaptateur widgetDo: [ :w | completion ouvrirToutDepuis: w ] ] ]
]

{ #category : 'actions' }
EbiosRMSelecteur >> quitterChamp [
	"The arrow key gives the focus to the proposals: the input is not finished yet."

	self defer: [ completion aLeFocus ifFalse: [ self choisirLibelle: champ text ] ]
]

{ #category : 'private' }
EbiosRMSelecteur >> rafraichirChamp [

	champ text asString = self libelleCourant ifFalse: [ champ text: self libelleCourant ]
]

{ #category : 'accessing' }
EbiosRMSelecteur >> valeursOrdonnees: aCollection [
	"As #valeurs:, kept in their order: durations, from the shortest (J58)."

	valeurs := aCollection asArray.
	(valeurs includes: choix) ifFalse: [ self choix: nil ]
]

{ #category : 'accessing' }
EbiosRMSelecteur >> valeurs: aCollection [

	valeurs := EbiosRMCleTexte trier: aCollection par: libelle.
	(valeurs includes: choix) ifFalse: [ self choix: nil ]
]

{ #category : 'private' }
EbiosRMSelecteur >> valeursDesigneesPar: aString [
	"Answer the values whose text is aString or, if there is none, those containing it."

	| cle exactes |
	cle := EbiosRMCleTexte de: aString asString trimBoth.
	cle isEmpty ifTrue: [ ^ #(  ) ].
	exactes := valeurs select: [ :each | (EbiosRMCleTexte de: (libelle value: each)) = cle ].
	^ exactes ifEmpty: [ valeurs select: [ :each | self libelle: (libelle value: each) correspondA: cle ] ]
]

{ #category : 'events' }
EbiosRMSelecteur >> whenChoixDo: aBlock [
	"aBlock receives the value chosen by the user."

	actionChoix := aBlock
]
