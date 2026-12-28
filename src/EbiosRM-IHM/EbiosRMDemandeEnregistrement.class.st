"
I ask what to do with the unsaved changes of a study before closing it: save, do not save, or cancel. Not modal (lesson of J12): the action to do next is a block.

	EbiosRMDemandeEnregistrement pour: 'Biotech' enregistrer: [ :suite | ... suite value ] puis: [ ... ]

« Enregistrer » is the default button.
"
Class {
	#name : 'EbiosRMDemandeEnregistrement',
	#superclass : 'SpPresenter',
	#instVars : [
		'titre',
		'enregistrer',
		'actionEnregistrer',
		'suite'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMDemandeEnregistrement class >> pour: unTitre enregistrer: unBlocEnregistrer puis: unBlocSuite [
	"unBlocEnregistrer receives a block to evaluate once the study is saved (saving may need a file chooser first). unBlocSuite is what to do once the question is answered, unless cancelled."

	^ (self on: unTitre)
		  setEnregistrer: unBlocEnregistrer suite: unBlocSuite;
		  ouvrir
]

{ #category : 'actions' }
EbiosRMDemandeEnregistrement >> fermer [

	self withWindowDo: [ :w | w close ]
]

{ #category : 'actions' }
EbiosRMDemandeEnregistrement >> ouvrir [

	| fenetre |
	fenetre := self asDialogWindow.
	fenetre
		title: 'Modifications non enregistrées';
		initialExtent: 760 @ 170;
		addDefaultButton: 'Enregistrer' do: [ :d |
			d close.
			actionEnregistrer value: suite ];
		addButton: 'Ne pas enregistrer' do: [ :d |
			d close.
			suite value ];
		addButton: 'Annuler' do: [ :d | d close ].
	fenetre open.
	fenetre defaultButton ifNotNil: [ :b | b takeKeyboardFocus ].
	^ fenetre
]

{ #category : 'layout' }
EbiosRMDemandeEnregistrement >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: 'L''étude « ' , titre , ' » a des modifications qui ne sont pas enregistrées.';
		  yourself
]

{ #category : 'initialization' }
EbiosRMDemandeEnregistrement >> setEnregistrer: unBloc suite: unAutreBloc [

	actionEnregistrer := unBloc.
	suite := unAutreBloc
]

{ #category : 'accessing - model' }
EbiosRMDemandeEnregistrement >> setModelBeforeInitialization: unTitre [

	titre := unTitre
]

{ #category : 'initialization' }
EbiosRMDemandeEnregistrement >> initializeDialogWindow: aDialogWindowPresenter [
	"No « Cancel » and « Ok » of Spec, in English: my buttons are added by #ouvrir (found in J19)."
]
