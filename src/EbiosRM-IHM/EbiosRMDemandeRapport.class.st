"
I ask what the report of the study holds (EbiosRMRapport, J54), then the file: a list of the workshops, their activities and their pieces, each with a box to tick, by a click or the space bar; a box above changes all those below. All is ticked at first, except what is empty.

	EbiosRMDemandeRapport ouvrirPour: uneSession
"
Class {
	#name : 'EbiosRMDemandeRapport',
	#superclass : 'SpPresenter',
	#instVars : [
		'rapport',
		'liste',
		'compte',
		'toutCocher',
		'sansAnnexes',
		'toutDecocher',
		'exporter',
		'apresEcriture'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMDemandeRapport class >> ouvrirPour: uneSession [
	"Answer the window."

	^ (self on: (EbiosRMRapport session: uneSession)) open
]

{ #category : 'events' }
EbiosRMDemandeRapport >> apresEcriture: aBlock [
	"aBlock receives the file written; by default, a message tells where it is."

	apresEcriture := aBlock
]

{ #category : 'actions' }
EbiosRMDemandeRapport >> basculer: unePartie [

	unePartie basculer.
	self rafraichir
]

{ #category : 'accessing' }
EbiosRMDemandeRapport >> compte [

	^ compte
]

{ #category : 'layout' }
EbiosRMDemandeRapport >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 8;
		  add: (self newLabel label: 'Contenu du rapport'; displayBold: [ :x | true ]; yourself) expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   vAlignCenter;
				   add: toutCocher expand: false;
				   add: sansAnnexes expand: false;
				   add: toutDecocher expand: false;
				   add: compte;
				   yourself)
		  expand: false;
		  add: liste;
		  add: (self newLabel label: 'Un seul fichier HTML, à lire dans un navigateur ou à imprimer ; mention et version sur chaque page.'; yourself) expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   addLast: exporter expand: false;
				   addLast: (self newButton label: 'Annuler'; action: [ self fermer ]; yourself) expand: false;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'actions' }
EbiosRMDemandeRapport >> exporter [
	"Close, then ask for the file."

	rapport choisies ifEmpty: [ ^ self ].
	self fermer.
	^ EbiosRMChoixFichier
		  exporter: rapport nomDeFichier
		  extension: 'html'
		  titre: 'Exporter : Rapport de l''étude'
		  puis: [ :fichier | EbiosRMEcritureRapport ecrire: rapport dans: fichier puis: apresEcriture ]
]

{ #category : 'accessing' }
EbiosRMDemandeRapport >> exporterBouton [

	^ exporter
]

{ #category : 'actions' }
EbiosRMDemandeRapport >> fermer [

	self withWindowDo: [ :w | w close ]
]

{ #category : 'initialization' }
EbiosRMDemandeRapport >> initializePresenters [

	| bouton |
	bouton := [ :libelle :action | self newButton label: libelle; action: [ action value. self rafraichir ]; yourself ].
	toutCocher := bouton value: 'Tout cocher' value: [ rapport parties do: [ :p | p choisir: true ] ].
	sansAnnexes := bouton value: 'Sans les annexes' value: [ rapport annexes choisir: false ].
	toutDecocher := bouton value: 'Tout décocher' value: [ rapport parties do: [ :p | p choisir: false ] ].
	exporter := self newButton
		            label: 'Exporter…';
		            action: [ self exporter ];
		            yourself.
	compte := self newLabel.
	liste := self instantiate: EbiosRMTableau.
	liste
		beMultipleSelection;
		addColumn: ((EbiosRMColonne title: '' evaluated: [ :p | '' ])
				 width: 28;
				 icone: [ :p | EbiosRMPageSocle iconeCase: p etat ];
				 auClic: [ :p | self basculer: p ];
				 aussiParEspace;
				 yourself);
		addColumn: ((EbiosRMColonne title: 'Partie' evaluated: [ :p | (String new: (p niveau - 1) * 6 withAll: (Character value: 160)) , p titre ])
				 displayBold: [ :p | p niveau = 1 ];
				 yourself);
		addColumn: ((EbiosRMColonne title: 'Contenu' evaluated: [ :p | p texteContenu ])
				 width: 90;
				 yourself).
	liste columns do: [ :c | c sansTri ].
	liste whenEntreeDo: [ self exporter ].
	liste items: (rapport parties flatCollect: [ :p | p parties ]).
	self rafraichir
]

{ #category : 'initialization' }
EbiosRMDemandeRapport >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Rapport de l''étude';
		initialExtent: 820 @ 600.
	aWindowPresenter addShortcutWith: [ :raccourci |
		raccourci
			shortcutKey: Character escape asKeyCombination;
			action: [ self fermer ] ].
	EbiosRMRaccourcis entrees do: [ :touche |
		aWindowPresenter addShortcutWith: [ :raccourci |
			raccourci
				shortcutKey: touche;
				action: [ self exporter ] ] ].
	aWindowPresenter whenOpenedDo: [ aWindowPresenter centered. liste takeKeyboardFocus ]
]

{ #category : 'accessing' }
EbiosRMDemandeRapport >> liste [

	^ liste
]

{ #category : 'private' }
EbiosRMDemandeRapport >> rafraichir [

	| nombre |
	nombre := rapport choisies size.
	compte label: nombre printString , ' sur ' , (rapport parties inject: 0 into: [ :somme :p | somme + p feuilles size ]) printString.
	exporter enabled: nombre > 0.
	liste refresh
]

{ #category : 'accessing' }
EbiosRMDemandeRapport >> rapport [

	^ rapport
]

{ #category : 'accessing' }
EbiosRMDemandeRapport >> sansAnnexesBouton [

	^ sansAnnexes
]

{ #category : 'accessing - model' }
EbiosRMDemandeRapport >> setModelBeforeInitialization: unRapport [

	rapport := unRapport
]

{ #category : 'accessing' }
EbiosRMDemandeRapport >> toutDecocherBouton [

	^ toutDecocher
]
