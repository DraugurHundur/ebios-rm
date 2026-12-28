"
I am the proposal list of the field of a table cell whose rule has proposals (EbiosRMRegleSaisie>>#propositions, decision 3 of the review of phase 3): as the user types, I show the proposals that contain what was typed, without regard to case nor accents; the arrow key shows them all.

With the separators of the rule (« VM1, VM3 »), I filter on the last value only, and a choice replaces it, the values typed before staying. A choice puts the text to insert in the field (« VM1 » for « VM1 Recherche & développement »); Enter then validates the cell, as usual. In a narrow column, my list is wider than the cell, so that the proposals can be read (J50).
"
Class {
	#name : 'EbiosRMCompletionCellule',
	#superclass : 'EbiosRMCompletion',
	#instVars : [
		'propositions',
		'separateurs',
		'champ',
		'texteTape',
		'texteAvantChoix'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMCompletionCellule class >> regle: uneRegle champ: unPresenter [
	"Answer my instance for the field unPresenter, or nil when uneRegle has no proposals."

	^ uneRegle propositions ifNotNil: [ :desPropositions |
		  self new
			  setPropositions: desPropositions separateurs: uneRegle separateurs champ: unPresenter;
			  yourself ]
]

{ #category : 'private' }
EbiosRMCompletionCellule >> choisir: unLibelle [
	"Replace the last value typed with the text that unLibelle inserts. The field already shows unLibelle, and has been filtered again with it (RubTextFieldMorph>>#entryCompletion: wraps my block): the values typed before come from #choose:."

	| insere texte |
	insere := (propositions detect: [ :each | each key = unLibelle ] ifNone: [ ^ self ]) value.
	texte := (self debutDe: (texteAvantChoix ifNil: [ '' ])) , insere.
	champ text: texte.
	champ takeKeyboardFocus.
	champ cursorPositionIndex: texte size + 1
]

{ #category : 'private' }
EbiosRMCompletionCellule >> debutDe: unTexte [
	"Answer what is before the last value: the values already typed and their separator, followed by a space."

	| position |
	separateurs ifNil: [ ^ '' ].
	position := unTexte findLast: [ :c | separateurs includes: c ].
	position = 0 ifTrue: [ ^ '' ].
	^ (unTexte first: position) , ' '
]

{ #category : 'private' }
EbiosRMCompletionCellule >> fragmentDuTexte: unTexte [
	"Answer the last value typed, the one to complete."

	| position |
	separateurs ifNil: [ ^ unTexte trimBoth ].
	position := unTexte findLast: [ :c | separateurs includes: c ].
	^ (unTexte allButFirst: position) trimBoth
]

{ #category : 'accessing' }
EbiosRMCompletionCellule >> libelles [

	^ propositions collect: [ :each | each key ]
]

{ #category : 'initialization' }
EbiosRMCompletionCellule >> setPropositions: desPropositions separateurs: uneChaine champ: unPresenter [

	propositions := desPropositions.
	separateurs := uneChaine.
	champ := unPresenter.
	self
		dataSourceBlock: [ :texte |
			texteTape := texte ifNotNil: [ texte asString ].
			self libelles ];
		filterBlock: [ :libelle :texte |
			| fragment |
			fragment := self fragmentDuTexte: texte asString.
			fragment isEmpty or: [ (EbiosRMCleTexte de: libelle) includesSubstring: (EbiosRMCleTexte de: fragment) ] ];
		chooseBlock: [ :libelle | self choisir: libelle ]
]

{ #category : 'accessing' }
EbiosRMCompletionCellule >> champ [
	"Answer the field (SpTextInputFieldPresenter) that I complete."

	^ champ
]

{ #category : 'actions' }
EbiosRMCompletionCellule >> choose: aToken [
	"Keep the text typed before the choice changes the field."

	texteAvantChoix := texteTape.
	^ super choose: aToken
]

{ #category : 'opening' }
EbiosRMCompletionCellule >> ebiosRMLargeurSous: aFieldMorph [
	"Wide enough for the longest proposal shown, up to a limit."

	| police |
	police := aFieldMorph theme listFont.
	^ (((chooser labels ifNil: [ #(  ) ]) inject: 0 into: [ :large :each | large max: (police widthOfString: each asString) ]) + self class margeListe min: self class largeurMaximale)
		  max: (super ebiosRMLargeurSous: aFieldMorph)
]

{ #category : 'accessing' }
EbiosRMCompletionCellule class >> largeurMaximale [

	^ 520
]

{ #category : 'accessing' }
EbiosRMCompletionCellule class >> margeListe [
	"The borders of the list and its scroll bar."

	^ 30
]
