"
I ask which baseline given with the application (EbiosRMReferentielFourni) to add to the study, in activity 1d (J75). I show its source and its licence; one that is already in the study cannot be chosen again.

	(EbiosRMDemandeReferentielFourni on: etude) whenChoisiDo: [ :fourni | ... ]; ouvrir
"
Class {
	#name : 'EbiosRMDemandeReferentielFourni',
	#superclass : 'SpPresenter',
	#instVars : [
		'etude',
		'fournis',
		'choix',
		'texte',
		'actionChoisi'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMDemandeReferentielFourni >> choisi [
	"The one chosen, or nil if all are in the study."

	^ (1 to: fournis size)
		  detect: [ :i | (choix at: i) state and: [ (choix at: i) isEnabled ] ]
		  ifFound: [ :i | fournis at: i ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
EbiosRMDemandeReferentielFourni >> choix [
	"One radio button for each baseline."

	^ choix
]

{ #category : 'layout' }
EbiosRMDemandeReferentielFourni >> defaultLayout [

	| page |
	page := SpBoxLayout newTopToBottom spacing: 6.
	choix do: [ :each | page add: each expand: false ].
	^ page
		  add: texte;
		  yourself
]

{ #category : 'initialization' }
EbiosRMDemandeReferentielFourni >> initialize [

	actionChoisi := [ :fourni |  ].
	super initialize
]

{ #category : 'initialization' }
EbiosRMDemandeReferentielFourni >> initializeDialogWindow: aDialogWindowPresenter [
	"No « Cancel » and « Ok » of Spec, in English: my buttons are added by #ouvrir."
]

{ #category : 'initialization' }
EbiosRMDemandeReferentielFourni >> initializePresenters [

	fournis := EbiosRMReferentielFourni tous.
	choix := fournis collect: [ :fourni |
		         | present |
		         present := fourni estDans: etude.
		         self newRadioButton
			         label: fourni libelle , ' (' , fourni exigences size printString , ' exigences)' , (present ifTrue: [ ' – déjà dans l''étude' ] ifFalse: [ '' ]);
			         enabled: present not;
			         yourself ].
	choix first associatedRadioButtons: choix allButFirst.
	(choix detect: [ :each | each isEnabled ] ifNone: [ choix first ]) state: true.
	texte := self newText
		         beNotEditable;
		         yourself.
	EbiosRMMenuChamp installerSur: texte.
	choix do: [ :each | each whenChangedDo: [ self rafraichir ] ].
	self rafraichir
]

{ #category : 'initialization' }
EbiosRMDemandeReferentielFourni >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Ajouter un référentiel fourni';
		initialExtent: 660 @ 340
]

{ #category : 'actions' }
EbiosRMDemandeReferentielFourni >> ouvrir [
	"Open the question, and answer its window."

	| fenetre |
	fenetre := self asDialogWindow.
	fenetre
		addDefaultButton: 'Ajouter' do: [ :dialogue | self valider ];
		addButton: 'Annuler' do: [ :dialogue | dialogue close ].
	fenetre open.
	fenetre defaultButton ifNotNil: [ :bouton | bouton takeKeyboardFocus ].
	^ fenetre
]

{ #category : 'private' }
EbiosRMDemandeReferentielFourni >> rafraichir [

	self choisi ifNotNil: [ :fourni |
		texte text: fourni detail , String cr , String cr
			, 'Toutes ses exigences seront ajoutées, non cochées. Vous pourrez cocher celles qui sont respectées, mettre « Sans objet » celles qui ne concernent pas votre étude, ou annuler l''ajout (Ctrl+Z).' ]
]

{ #category : 'accessing - model' }
EbiosRMDemandeReferentielFourni >> setModelBeforeInitialization: uneEtude [

	etude := uneEtude
]

{ #category : 'accessing' }
EbiosRMDemandeReferentielFourni >> texte [

	^ texte
]

{ #category : 'actions' }
EbiosRMDemandeReferentielFourni >> valider [

	| fourni |
	fourni := self choisi ifNil: [ ^ self ].
	self withWindowDo: [ :w | w close ].
	actionChoisi value: fourni
]

{ #category : 'events' }
EbiosRMDemandeReferentielFourni >> whenChoisiDo: aBlock [

	actionChoisi := aBlock
]
