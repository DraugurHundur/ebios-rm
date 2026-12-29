"
I am a one-line text field bound to an attribute of the study.

The input is validated with Enter or when the focus leaves, and then makes one undoable action.
A rule (EbiosRMRegleSaisie, #regle:) may refuse it (annexe A 4): the text stays in the field, framed in red, and #erreur answers the message for the user, until the input is corrected or cancelled. The field then answers the value of the rule (a Date, a number…) to #whenValideDo:.
Ctrl+Z first cancels the input in progress and Ctrl+Y gives it back; otherwise they are the general undo and redo (EbiosRMAnnulation).
"
Class {
	#name : 'EbiosRMChampTexte',
	#superclass : 'SpTextInputFieldPresenter',
	#instVars : [
		'valeur',
		'actionValider',
		'saisieAnnulee',
		'regle',
		'erreur',
		'actionErreur',
		'bordure'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'specs' }
EbiosRMChampTexte class >> adapterName [

	^ #EbiosRMChampSelecteurAdapter
]

{ #category : 'accessing' }
EbiosRMChampTexte class >> couleurErreur [
	"Dark red; light red on the dark theme that a Pharo image may have (README)."

	^ Smalltalk ui theme textColor luminance > 0.5
		  ifTrue: [ Color r: 1.0 g: 0.6 b: 0.6 ]
		  ifFalse: [ Color red darker ]
]

{ #category : 'accessing' }
EbiosRMChampTexte >> champ [
	"Answer the presenter having the keyboard focus, as EbiosRMSelecteur does."

	^ self
]

{ #category : 'testing' }
EbiosRMChampTexte >> enSaisie [
	"Answer whether the user typed something not validated yet."

	^ self text asString ~= valeur
]

{ #category : 'initialization' }
EbiosRMChampTexte >> initialize [

	valeur := ''.
	regle := EbiosRMRegleSaisie texte.
	actionValider := [ :texte |  ].
	actionErreur := [ :message |  ].
	super initialize.
	EbiosRMRaccourcis siEntreeDans: self faire: [ :texte | self valider ].
	self whenTextChangedDo: [ erreur ifNotNil: [ self verifierPendantLaSaisie ] ].
	self whenBuiltDo: [ erreur ifNotNil: [ self marquer ] ].
	self eventHandler whenFocusLostDo: [ self valider ].
	EbiosRMAnnulation brancher: self sur: self.
	EbiosRMMenuChamp installerSur: self champ: self
]

{ #category : 'actions' }
EbiosRMChampTexte >> annulerSaisie [
	"Keep the input, for #retablirSaisie."

	saisieAnnulee := self text asString.
	self text: valeur.
	self signaler: nil
]

{ #category : 'actions' }
EbiosRMChampTexte >> retablirSaisie [
	"Give back the input cancelled just before, if nothing was typed since. Answer whether it was done."

	(saisieAnnulee isNil or: [ self enSaisie ]) ifTrue: [ ^ false ].
	self text: saisieAnnulee.
	saisieAnnulee := nil.
	self verifierPendantLaSaisie.
	^ true
]

{ #category : 'accessing' }
EbiosRMChampTexte >> valeur: anObject [
	"Show the value of the study, as the rule writes it. A new value replaces the input in progress; the same value keeps it, even refused (the page is refreshed after each change of the study)."

	| texte |
	texte := regle texteDe: anObject.
	texte = valeur ifTrue: [ ^ self ].
	valeur := texte.
	saisieAnnulee := nil.
	self enSaisie ifTrue: [ self text: valeur ].
	self signaler: nil
]

{ #category : 'actions' }
EbiosRMChampTexte >> valider [
	"Give the value typed to the observer, or keep the text and show why it is refused."

	| nouvelle |
	self enSaisie ifFalse: [ ^ self signaler: nil ].
	nouvelle := [ regle analyser: self text asString ]
		            on: EbiosRMSaisieInvalide
		            do: [ :e | ^ self signaler: e messageText ].
	valeur := regle texteDe: nouvelle.
	self text asString = valeur ifFalse: [ self text: valeur ].
	self signaler: nil.
	actionValider value: nouvelle
]

{ #category : 'accessing' }
EbiosRMChampTexte >> erreur [
	"Answer why the input is refused, or nil."

	^ erreur
]

{ #category : 'private' }
EbiosRMChampTexte >> marquer [
	"Frame the field in red while the input is refused; give back the frame of the theme after."

	self withAdapterDo: [ :a |
		a widgetDo: [ :w |
			erreur
				ifNil: [
					bordure ifNotNil: [
						w
							borderColor: bordure first;
							borderWidth: bordure second ] ]
				ifNotNil: [
					bordure ifNil: [ bordure := { w borderColor. w borderWidth } ].
					w
						borderColor: self class couleurErreur;
						borderWidth: 2 ] ] ]
]

{ #category : 'accessing' }
EbiosRMChampTexte >> regle [

	^ regle
]

{ #category : 'accessing' }
EbiosRMChampTexte >> regle: uneRegle [
	"Set the rule before the value. Its model (JJ/MM/AAAA) is shown in the empty field."

	regle := uneRegle.
	regle modele ifNotEmpty: [ :m | self placeholder: m ]
]

{ #category : 'private' }
EbiosRMChampTexte >> signaler: unMessage [

	erreur = unMessage ifTrue: [ ^ self ].
	erreur := unMessage.
	self help: unMessage.
	self marquer.
	actionErreur value: unMessage
]

{ #category : 'private' }
EbiosRMChampTexte >> verifierPendantLaSaisie [
	"A refused input is checked again at each key: the red frame goes as soon as it is right."

	self signaler: (self enSaisie
			 ifTrue: [ regle erreurDe: self text asString ]
			 ifFalse: [ nil ])
]

{ #category : 'events' }
EbiosRMChampTexte >> whenErreurDo: aBlock [
	"aBlock receives the message of a refused input, or nil when it is no longer refused."

	actionErreur := aBlock
]

{ #category : 'events' }
EbiosRMChampTexte >> whenValideDo: aBlock [
	"aBlock receives the new text."

	actionValider := aBlock
]

{ #category : 'actions' }
EbiosRMChampTexte >> terminerSaisie [

	self valider
]
