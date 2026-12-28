"
I ask how to export what a screen shows (J23): the whole screen as an HTML document, a table as a CSV file, or a drawing as a PNG image; then the file, through EbiosRMChoixFichier. A format whose screen has no table or no drawing is not offered. Each file carries the protection marking and the version (EbiosRMExportation).

	EbiosRMDemandeExport ouvrirPour: uneExportation
"
Class {
	#name : 'EbiosRMDemandeExport',
	#superclass : 'SpPresenter',
	#instVars : [
		'exportation',
		'boutons',
		'contenu',
		'explication',
		'apresEcriture',
		'format'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMDemandeExport class >> descriptions [

	^ Dictionary new
		  at: #html put: 'Toute la page, en un seul fichier à lire dans un navigateur et à imprimer ; la mention de protection et la version figurent sur chaque page imprimée.';
		  at: #csv put: 'Un tableau, à ouvrir dans un tableur ; les lignes et les colonnes affichées, dans l''ordre affiché. La mention, l''étude et la version occupent les premières lignes.';
		  at: #png put: 'Un dessin, en image nette pour un document ou une présentation ; la mention et la version sont écrites au-dessus.';
		  yourself
]

{ #category : 'accessing' }
EbiosRMDemandeExport class >> extensions [

	^ Dictionary new
		  at: #html put: 'html';
		  at: #csv put: 'csv';
		  at: #png put: 'png';
		  yourself
]

{ #category : 'accessing' }
EbiosRMDemandeExport class >> libelles [

	^ Dictionary new
		  at: #html put: 'Document HTML';
		  at: #csv put: 'Tableau CSV';
		  at: #png put: 'Image PNG';
		  yourself
]

{ #category : 'accessing' }
EbiosRMDemandeExport class >> nomDeFichier: unTexte [
	"A file name proposed from a title: the characters a file name cannot hold become spaces."

	^ (unTexte collect: [ :c | ('/\:*?"<>|' includes: c) ifTrue: [ $  ] ifFalse: [ c ] ]) substrings joinUsing: ' '
]

{ #category : 'instance creation' }
EbiosRMDemandeExport class >> ouvrirPour: uneExportation [
	"Answer the window."

	^ (self on: uneExportation) open
]

{ #category : 'events' }
EbiosRMDemandeExport >> apresEcriture: aBlock [
	"aBlock receives the file written; by default, a message tells where it is."

	apresEcriture := aBlock
]

{ #category : 'accessing' }
EbiosRMDemandeExport >> bouton: unFormat [

	^ boutons at: unFormat
]

{ #category : 'accessing' }
EbiosRMDemandeExport >> contenu [

	^ contenu
]

{ #category : 'layout' }
EbiosRMDemandeExport >> defaultLayout [

	| formats |
	formats := SpBoxLayout newTopToBottom spacing: 4.
	exportation formats do: [ :each | formats add: (boutons at: each) expand: false ].
	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 8;
		  add: (self newLabel label: 'Exporter « ' , exportation titreDocument , ' »'; displayBold: [ :x | true ]; yourself) expand: false;
		  add: formats expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   vAlignCenter;
				   add: 'Contenu' width: 70;
				   add: contenu;
				   yourself)
		  expand: false;
		  add: explication;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   addLast: (self newButton label: 'Exporter…'; action: [ self exporter ]; yourself) expand: false;
				   addLast: (self newButton label: 'Annuler'; action: [ self fermer ]; yourself) expand: false;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'writing' }
EbiosRMDemandeExport class >> ecrire: unFichier par: unBloc puis: unAutreBloc [
	"unBloc writes unFichier; a failure is told, not raised (a full disk, a file open in a spreadsheet). Then unAutreBloc receives the file; nil: a message tells where it is. Answer the file, or nil."

	unBloc
		on: Error
		do: [ :erreur |
			EbiosRMMessage
				afficher: 'Le fichier « ' , unFichier fullName , ' » n''a pas pu être écrit.' , String cr , (erreur messageText ifNil: [ '' ])
				titre: 'Exporter'.
			^ nil ].
	unAutreBloc
		ifNil: [ EbiosRMMessage afficher: 'Exporté dans « ' , unFichier fullName , ' ».' titre: 'Exporter' ]
		ifNotNil: [ unAutreBloc value: unFichier ].
	^ unFichier
]

{ #category : 'actions' }
EbiosRMDemandeExport >> ecrire: unFormat contenu: unContenu dans: unFichier [

	^ self class
		  ecrire: unFichier
		  par: [
			  unFormat = #html ifTrue: [ exportation ecrireHtmlDans: unFichier ].
			  unFormat = #csv ifTrue: [ exportation ecrireCsv: unContenu dans: unFichier ].
			  unFormat = #png ifTrue: [ exportation ecrirePng: unContenu dans: unFichier ] ]
		  puis: apresEcriture
]

{ #category : 'actions' }
EbiosRMDemandeExport >> exporter [
	"Close, then ask for the file."

	| choisi nom formatChoisi |
	formatChoisi := format.
	choisi := contenu choix.
	(format ~= #html and: [ choisi isNil ]) ifTrue: [ ^ self ].
	nom := self class nomDeFichier: (format = #html
			        ifTrue: [ exportation titreDocument ]
			        ifFalse: [ exportation titre , ' – ' , choisi titre ]).
	self fermer.
	^ EbiosRMChoixFichier
		  exporter: nom
		  extension: (self class extensions at: format)
		  titre: 'Exporter : ' , (self class libelles at: format)
		  puis: [ :fichier | self ecrire: formatChoisi contenu: choisi dans: fichier ]
]

{ #category : 'accessing' }
EbiosRMDemandeExport >> explication [

	^ explication
]

{ #category : 'actions' }
EbiosRMDemandeExport >> fermer [

	self withWindowDo: [ :w | w close ]
]

{ #category : 'accessing' }
EbiosRMDemandeExport >> format [

	^ format
]

{ #category : 'actions' }
EbiosRMDemandeExport >> format: unFormat [

	(boutons at: unFormat) state: true
]

{ #category : 'initialization' }
EbiosRMDemandeExport >> initializePresenters [

	boutons := Dictionary new.
	exportation formats do: [ :each |
		boutons at: each put: (self newRadioButton
				 label: (self class libelles at: each);
				 yourself) ].
	exportation formats size > 1 ifTrue: [
		(boutons at: #html) associatedRadioButtons: (exportation formats allButFirst collect: [ :each | boutons at: each ]) ].
	"whenActivatedDo: is not run by a click of the user: follow the state. The button chosen becomes active before the others go off."
	boutons keysAndValuesDo: [ :unFormat :bouton |
		bouton whenChangedDo: [ :actif |
			actif ifTrue: [
				format := unFormat.
				self rafraichir ] ] ].
	contenu := self instantiate: EbiosRMSelecteur.
	contenu libelle: [ :each | each titre ].
	explication := self newText
		               beNotEditable;
		               yourself.
	format := #html.
	(boutons at: #html) state: true.
	self rafraichir
]

{ #category : 'initialization' }
EbiosRMDemandeExport >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Exporter';
		initialExtent: 620 @ 330.
	aWindowPresenter addShortcutWith: [ :raccourci |
		raccourci
			shortcutKey: Character escape asKeyCombination;
			action: [ self fermer ] ].
	"Enter validates, as the button does: the keyboard alone can export or import (J29). A field that uses Enter itself keeps it."
	aWindowPresenter addShortcutWith: [ :raccourci |
		raccourci
			shortcutKey: Character cr asKeyCombination;
			action: [ self exporter ] ].
	aWindowPresenter whenOpenedDo: [ aWindowPresenter centered ]
]

{ #category : 'private' }
EbiosRMDemandeExport >> rafraichir [

	| possibles |
	format = #html
		ifTrue: [
			contenu valeurs: #(  ); enabled: false; indication: 'Toute la page' ]
		ifFalse: [
			possibles := exportation contenusAuFormat: format.
			contenu valeurs: possibles; enabled: possibles size > 1.
			(possibles includes: contenu choix) ifFalse: [ contenu choix: (exportation proposeAuFormat: format) ] ].
	explication text: (self class descriptions at: format)
]

{ #category : 'accessing - model' }
EbiosRMDemandeExport >> setModelBeforeInitialization: uneExportation [

	exportation := uneExportation
]
