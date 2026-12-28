"
I ask what to do with the uses of a level that the user removes from a scale (EbiosRMRetraitNiveau, J22): move them to another level, the nearest one by default, or leave them without value (a forced value goes back to the computation). « Annuler » is the default button, as for every deletion (J15).

	EbiosRMDemandeRetraitNiveau ouvrirPour: (etude retraitDe: niveau)
"
Class {
	#name : 'EbiosRMDemandeRetraitNiveau',
	#superclass : 'SpPresenter',
	#instVars : [
		'retrait',
		'texte',
		'report'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMDemandeRetraitNiveau class >> ouvrirPour: unRetrait [
	"Open the question, and answer its window."

	^ (self on: unRetrait) ouvrir
]

{ #category : 'layout' }
EbiosRMDemandeRetraitNiveau >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  add: texte;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   vAlignCenter;
				   add: 'Reporter ces valeurs sur' expand: false;
				   add: report;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'initialization' }
EbiosRMDemandeRetraitNiveau >> initializeDialogWindow: aDialogWindowPresenter [
	"No « Cancel » and « Ok » of Spec, in English: my buttons are added by #ouvrir."
]

{ #category : 'initialization' }
EbiosRMDemandeRetraitNiveau >> initializePresenters [

	texte := self newText
		         beNotEditable;
		         text: self message;
		         yourself.
	EbiosRMMenuChamp installerSur: texte.
	report := self instantiate: EbiosRMSelecteur.
	report
		libelle: [ :niveau | niveau titre ];
		valeurs: retrait reportsPossibles;
		choix: retrait reportsPossibles first
]

{ #category : 'initialization' }
EbiosRMDemandeRetraitNiveau >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: retrait libelle;
		initialExtent: 620 @ 340
]

{ #category : 'accessing' }
EbiosRMDemandeRetraitNiveau >> message [
	"The uses of the level, as the user names them."

	^ String streamContents: [ :flux |
		  flux nextPutAll: 'Le niveau ' , retrait niveau titre , ' est utilisé par :'.
		  (retrait utilisations collect: [ :lien |
			   lien key designation , ((lien value endsWith: 'Forcee')
				    ifTrue: [ ' (valeur forcée : elle reviendrait au calcul)' ]
				    ifFalse: [ '' ]) ]) asSet asArray sorted do: [ :ligne |
			  flux cr; nextPutAll: '- '; nextPutAll: ligne ].
		  flux
			  cr; cr;
			  nextPutAll: 'Reportez ces valeurs sur un autre niveau, ou retirez le niveau sans reporter : ces éléments n''auront plus de valeur sur cette échelle.';
			  cr;
			  nextPutAll: 'Vous pourrez annuler (Ctrl+Z).' ]
]

{ #category : 'actions' }
EbiosRMDemandeRetraitNiveau >> ouvrir [

	| fenetre |
	fenetre := self asDialogWindow.
	fenetre
		addButton: 'Reporter et retirer' do: [ :dialogue |
			dialogue close.
			report choix ifNotNil: [ :autre | retrait executerEnReportantSur: autre ] ];
		addButton: 'Retirer sans reporter' do: [ :dialogue |
			dialogue close.
			retrait executer ];
		addDefaultButton: 'Annuler' do: [ :dialogue | dialogue close ].
	fenetre open.
	fenetre defaultButton ifNotNil: [ :bouton | bouton takeKeyboardFocus ].
	^ fenetre
]

{ #category : 'accessing' }
EbiosRMDemandeRetraitNiveau >> report [

	^ report
]

{ #category : 'accessing - model' }
EbiosRMDemandeRetraitNiveau >> setModelBeforeInitialization: unRetrait [

	retrait := unRetrait
]
