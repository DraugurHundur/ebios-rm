"
I ask the user to confirm a deletion that changes more than the elements chosen (see EbiosRMSuppression>>#avertissement). A deletion that changes nothing else is done at once: it can be undone.

	EbiosRMDemandeSuppression confirmer: (etude suppressionDe: { valeur })

The window is not modal (lesson of J12). « Annuler » is the default button: Enter does not delete.
"
Class {
	#name : 'EbiosRMDemandeSuppression',
	#superclass : 'SpPresenter',
	#instVars : [
		'suppression',
		'texte'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMDemandeSuppression class >> confirmer: uneSuppression [
	"Delete at once if nothing else changes and answer nil; else open the question and answer its window."

	uneSuppression avertissement ifNil: [
		uneSuppression executer.
		^ nil ].
	^ (self on: uneSuppression) ouvrir
]

{ #category : 'layout' }
EbiosRMDemandeSuppression >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: texte;
		  yourself
]

{ #category : 'initialization' }
EbiosRMDemandeSuppression >> initializePresenters [

	texte := self newText
		         beNotEditable;
		         text: suppression avertissement , String cr , String cr , 'Vous pourrez annuler la suppression (Ctrl+Z).';
		         yourself.
	EbiosRMMenuChamp installerSur: texte
]

{ #category : 'initialization' }
EbiosRMDemandeSuppression >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: suppression libelle;
		initialExtent: 560 @ 300
]

{ #category : 'actions' }
EbiosRMDemandeSuppression >> ouvrir [
	"Open the question, and answer its window."

	| fenetre |
	fenetre := self asDialogWindow.
	fenetre
		addButton: 'Supprimer' do: [ :dialogue |
			dialogue close.
			suppression executer ];
		addDefaultButton: 'Annuler' do: [ :dialogue | dialogue close ].
	fenetre open.
	fenetre defaultButton ifNotNil: [ :bouton | bouton takeKeyboardFocus ].
	^ fenetre
]

{ #category : 'accessing - model' }
EbiosRMDemandeSuppression >> setModelBeforeInitialization: uneSuppression [

	suppression := uneSuppression
]

{ #category : 'accessing' }
EbiosRMDemandeSuppression >> texte [

	^ texte
]

{ #category : 'initialization' }
EbiosRMDemandeSuppression >> initializeDialogWindow: aDialogWindowPresenter [
	"No « Cancel » and « Ok » of Spec, in English: my buttons are added by #ouvrir (found in J19)."
]
