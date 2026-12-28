"
I connect a window to the journal of its study: the two buttons, their names (« Annuler : Renommer ») and the shortcuts Ctrl+Z, Ctrl+Y and Ctrl+Shift+Z, wherever the focus is, tabs included.

- #installerRaccourcisSur: puts the shortcuts on the window and registers me there.
- The fields of input (EbiosRMChampTexte, EbiosRMSelecteur, EbiosRMChampMicrodown) branch themselves (#brancher:sur:): they find me through their window (#de:). In a field, Ctrl+Z first cancels the input in progress, as one block, and Ctrl+Y gives it back; otherwise they undo and redo the actions of the study.

The shortcuts of a field are bound on its text area: the editor of Pharo binds Ctrl+Z there too, and would win (J16).
"
Class {
	#name : 'EbiosRMAnnulation',
	#superclass : 'SpPresenter',
	#instVars : [
		'journal',
		'annuler',
		'retablir'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMAnnulation class >> brancher: unChamp sur: unPresenter [
	"Bind the undo shortcuts in the text area of unPresenter, for unChamp: an object answering #enSaisie, #annulerSaisie and #retablirSaisie."

	unPresenter whenBuiltDo: [ :annonce |
		annonce widget textArea ifNotNil: [ :zone |
			{
				($z ctrl -> [ self annulerDepuis: unChamp presenter: unPresenter ]).
				($y ctrl -> [ self retablirDepuis: unChamp presenter: unPresenter ]).
				($z ctrl shift -> [ self retablirDepuis: unChamp presenter: unPresenter ]) } do: [ :each |
				zone bindKeyCombination: each key toAction: each value ].
			EbiosRMRaccourcis relayerDans: zone depuis: unPresenter ] ]
]

{ #category : 'instance creation' }
EbiosRMAnnulation class >> de: unPresenter [
	"Answer the undo of the window of unPresenter, or nil: first a presenter of the chain of owners that has one (#annulation), else the window."

	| courant |
	courant := unPresenter.
	[ courant isNil ] whileFalse: [
		((courant respondsTo: #annulation) and: [ courant annulation isKindOf: self ]) ifTrue: [ ^ courant annulation ].
		(courant isKindOf: SpWindowPresenter) ifTrue: [ ^ courant propertyAt: #ebiosRMAnnulation ifAbsent: [ nil ] ].
		courant := courant owner ].
	^ nil
]

{ #category : 'private' }
EbiosRMAnnulation class >> annulerDepuis: unChamp presenter: unPresenter [

	(self de: unPresenter)
		ifNil: [ unChamp enSaisie ifTrue: [ unChamp annulerSaisie ] ]
		ifNotNil: [ :annulation | annulation annulerDepuis: unChamp ]
]

{ #category : 'private' }
EbiosRMAnnulation class >> retablirDepuis: unChamp presenter: unPresenter [

	(self de: unPresenter)
		ifNil: [ unChamp retablirSaisie ]
		ifNotNil: [ :annulation | annulation retablirDepuis: unChamp ]
]

{ #category : 'layout' }
EbiosRMAnnulation >> defaultLayout [

	^ SpBoxLayout newLeftToRight
		  spacing: 5;
		  add: annuler;
		  add: retablir;
		  yourself
]

{ #category : 'actions' }
EbiosRMAnnulation >> annulerDepuis: unChamp [
	"unChamp has the keyboard focus: an input in progress is cancelled first."

	unChamp enSaisie ifTrue: [ ^ unChamp annulerSaisie ].
	journal annuler
]

{ #category : 'initialization' }
EbiosRMAnnulation >> initializePresenters [

	annuler := self newButton.
	annuler action: [ journal annuler ].
	retablir := self newButton.
	retablir action: [ journal retablir ]
]

{ #category : 'initialization' }
EbiosRMAnnulation >> installerRaccourcisSur: aWindowPresenter [
	"On the window, the shortcuts work wherever the focus is, in tabs too. A composite presenter would not receive them. The fields of the window find me there."

	aWindowPresenter propertyAt: #ebiosRMAnnulation put: self.
	self installerRaccourcisSur: aWindowPresenter annuler: [ journal annuler ]
]

{ #category : 'private' }
EbiosRMAnnulation >> installerRaccourcisSur: aPresenter annuler: aBlock [

	{
		($z ctrl -> aBlock).
		($y ctrl -> [ journal retablir ]).
		($z ctrl shift -> [ journal retablir ]) } do: [ :each |
		aPresenter addShortcutWith: [ :item |
			item
				shortcutKey: each key;
				action: each value ] ]
]

{ #category : 'accessing' }
EbiosRMAnnulation >> journal: unJournal [

	journal ifNotNil: [ journal oublierObservateur: self ].
	journal := unJournal.
	journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'actions' }
EbiosRMAnnulation >> retablirDepuis: unChamp [
	"unChamp has the keyboard focus: an input cancelled just before comes back first."

	unChamp retablirSaisie ifTrue: [ ^ self ].
	journal retablir
]

{ #category : 'private' }
EbiosRMAnnulation >> rafraichir [

	annuler
		label: (journal peutAnnuler ifTrue: [ 'Annuler : ' , journal libelleAnnuler ] ifFalse: [ 'Annuler' ]);
		enabled: journal peutAnnuler.
	retablir
		label: (journal peutRetablir ifTrue: [ 'Rétablir : ' , journal libelleRetablir ] ifFalse: [ 'Rétablir' ]);
		enabled: journal peutRetablir
]
