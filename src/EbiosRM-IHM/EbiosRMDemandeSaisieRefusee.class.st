"
I warn that an input refused by its rule would be lost: the study is closed, or the application left, while a field or a cell still holds it (decision 1 of the review of phase 2). Not modal (lesson of J12): the action to do next is a block.

	EbiosRMDemandeSaisieRefusee pour: '« 31/02/2027 » (Date) : Ce jour n''existe pas…' puis: [ ... ]

« Revenir à la saisie » is the default button: it closes me, and the input stays where it is. « Abandonner la saisie » goes on.
"
Class {
	#name : 'EbiosRMDemandeSaisieRefusee',
	#superclass : 'SpPresenter',
	#instVars : [
		'refus',
		'suite'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMDemandeSaisieRefusee class >> pour: unTexte puis: aBlock [

	^ (self on: unTexte)
		  setSuite: aBlock;
		  ouvrir
]

{ #category : 'layout' }
EbiosRMDemandeSaisieRefusee >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 6;
		  add: 'Une saisie n''est pas acceptée, et n''est donc pas dans l''étude :' expand: false;
		  add: refus expand: false;
		  add: 'Si vous continuez, elle sera perdue.' expand: false;
		  yourself
]

{ #category : 'initialization' }
EbiosRMDemandeSaisieRefusee >> initializeDialogWindow: aDialogWindowPresenter [
	"No « Cancel » and « Ok » of Spec, in English: my buttons are added by #ouvrir."
]

{ #category : 'actions' }
EbiosRMDemandeSaisieRefusee >> ouvrir [

	| fenetre |
	fenetre := self asDialogWindow.
	fenetre
		title: 'Saisie à corriger';
		initialExtent: 760 @ 190;
		addDefaultButton: 'Revenir à la saisie' do: [ :d | d close ];
		addButton: 'Abandonner la saisie' do: [ :d |
			d close.
			suite value ].
	fenetre open.
	fenetre defaultButton ifNotNil: [ :b | b takeKeyboardFocus ].
	^ fenetre
]

{ #category : 'accessing' }
EbiosRMDemandeSaisieRefusee >> refus [
	"Answer the text that tells which input is refused, and why."

	^ refus
]

{ #category : 'accessing - model' }
EbiosRMDemandeSaisieRefusee >> setModelBeforeInitialization: unTexte [

	refus := unTexte
]

{ #category : 'initialization' }
EbiosRMDemandeSaisieRefusee >> setSuite: aBlock [

	suite := aBlock
]
