"
I write the report of a study (EbiosRMRapport) piece by piece, and show how far I am (J56): each graph takes some tenths of a second, and a large study has a hundred of them. Between two pieces the interface lives: the window can be moved, and « Arrêter », Escape or its close button gives up; no file is left then.

The pieces were taken from the study before: a change made meanwhile is not in the document.

	EbiosRMEcritureRapport ecrire: unRapport dans: aFileReference puis: [ :fichier | ]
"
Class {
	#name : 'EbiosRMEcritureRapport',
	#superclass : 'SpPresenter',
	#instVars : [
		'rapport',
		'fichier',
		'apres',
		'export',
		'etapes',
		'faites',
		'arrete',
		'barre',
		'texte',
		'arreter'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMEcritureRapport class >> ecrire: unRapport dans: aFileReference puis: aBlock [
	"Answer the window, already at work. aBlock receives the file once written; nil: a message tells where it is."

	| presenter fenetre |
	presenter := self on: { unRapport. aFileReference. aBlock }.
	fenetre := presenter open.
	presenter continuer.
	^ fenetre
]

{ #category : 'actions' }
EbiosRMEcritureRapport >> arreter [

	arrete := true.
	self fermer
]

{ #category : 'actions' }
EbiosRMEcritureRapport >> continuer [
	"Do the next piece, then the others in the next cycles of the interface."

	arrete ifTrue: [ ^ self ].
	faites >= etapes size ifTrue: [ ^ self terminer ].
	[ (etapes at: faites + 1) value value ]
		on: Error
		do: [ :erreur |
			self arreter.
			EbiosRMMessage afficher: 'Le rapport n''a pas pu être écrit, à « ' , (etapes at: faites + 1) key , ' ».' , String cr , (erreur messageText ifNil: [ '' ]) titre: 'Exporter'.
			^ self ].
	faites := faites + 1.
	self montrerAvancee.
	UIManager default defer: [ self continuer ]
]

{ #category : 'layout' }
EbiosRMEcritureRapport >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 10;
		  add: texte expand: false;
		  add: barre expand: false;
		  add: (SpBoxLayout newLeftToRight
				   addLast: arreter expand: false;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'actions' }
EbiosRMEcritureRapport >> fermer [

	self withWindowDo: [ :w | w close ]
]

{ #category : 'initialization' }
EbiosRMEcritureRapport >> initializePresenters [

	arrete := false.
	faites := 0.
	export := rapport nouvelExport.
	etapes := rapport etapesDans: export.
	texte := self newLabel.
	barre := self newProgressBar.
	arreter := self newButton
		           label: 'Arrêter';
		           action: [ self arreter ];
		           yourself.
	self montrerAvancee
]

{ #category : 'initialization' }
EbiosRMEcritureRapport >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Rapport de l''étude';
		initialExtent: 560 @ 170;
		whenOpenedDo: [ aWindowPresenter centered ];
		whenClosedDo: [ arrete := true ].
	aWindowPresenter addShortcutWith: [ :raccourci |
		raccourci
			shortcutKey: Character escape asKeyCombination;
			action: [ self arreter ] ]
]

{ #category : 'private' }
EbiosRMEcritureRapport >> montrerAvancee [

	texte label: (faites < etapes size
			 ifTrue: [ (faites + 1) printString , ' sur ' , etapes size printString , ' : ' , ((etapes at: faites + 1) key contractTo: 60) ]
			 ifFalse: [ 'Écriture du fichier…' ]).
	barre fixedAt: faites / (etapes size max: 1)
]

{ #category : 'accessing - model' }
EbiosRMEcritureRapport >> setModelBeforeInitialization: unTableau [

	rapport := unTableau first.
	fichier := unTableau second.
	apres := unTableau third
]

{ #category : 'actions' }
EbiosRMEcritureRapport >> terminer [

	"The window says « Écriture du fichier… » meanwhile."
	EbiosRMDemandeExport ecrire: fichier par: [ [ export ecrireDans: fichier ] ensure: [ self fermer ] ] puis: apres
]

{ #category : 'accessing' }
EbiosRMEcritureRapport >> texte [

	^ texte
]
