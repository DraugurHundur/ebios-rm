"
I am the J08 prototype: the example attack graphs in one window, with the detail of the clicked action and the change of its operator (OU, ET), to judge the attack graph component from the point of view of the user.
"
Class {
	#name : 'EbiosRMEcranGraphe',
	#superclass : 'SpPresenter',
	#instVars : [
		'choix',
		'detail',
		'operateur',
		'ensemble',
		'lisible',
		'vue',
		'graphe',
		'selection'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'examples' }
EbiosRMEcranGraphe class >> exemples [

	^ {
		  ('Fiche méthode 8 (biotechnologie)' -> [ EbiosRMExemplesGraphe fiche8 ]).
		  ('Club EBIOS : vol via la mairie' -> [ EbiosRMExemplesGraphe mairie ]).
		  ('Action exigeant deux accès (ET)' -> [ EbiosRMExemplesGraphe avecEt ]).
		  ('Graphe aléatoire de 24 actions' -> [ EbiosRMExemplesGraphe aleatoire: 24 graine: 2 ]) }
]

{ #category : 'actions' }
EbiosRMEcranGraphe >> afficher: unExemple [

	graphe := unExemple value value.
	graphe cumuler.
	self montrer: nil.
	vue graphe: graphe
]

{ #category : 'actions' }
EbiosRMEcranGraphe >> basculerOperateur [
	"OU becomes ET and back, for the selected action; the cumulated indices follow."

	(selection notNil and: [ (graphe predecesseursDe: selection) size > 1 ]) ifFalse: [ ^ self ].
	selection operateur: (selection estEt
			 ifTrue: [ #ou ]
			 ifFalse: [ #et ]).
	graphe cumuler.
	vue graphe: graphe.
	self montrer: selection
]

{ #category : 'layout' }
EbiosRMEcranGraphe >> defaultLayout [

	^ SpBoxLayout newLeftToRight
		  borderWidth: 10;
		  spacing: 10;
		  add: (SpBoxLayout newTopToBottom
				   spacing: 8;
				   add: 'Graphe d''attaque' expand: false;
				   add: choix expand: false;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 6;
						    add: ensemble;
						    add: lisible;
						    yourself)
				   expand: false;
				   add: 'Action choisie' expand: false;
				   add: detail;
				   add: operateur expand: false;
				   yourself)
		  width: 270;
		  add: vue;
		  yourself
]

{ #category : 'accessing' }
EbiosRMEcranGraphe >> graphe [

	^ graphe
]

{ #category : 'initialization' }
EbiosRMEcranGraphe >> initializePresenters [

	choix := self newDropList.
	detail := self newText.
	detail beNotEditable.
	operateur := self newButton.
	operateur action: [ self basculerOperateur ].
	ensemble := self newButton
		            label: 'Vue d''ensemble';
		            action: [ vue voirTout ];
		            yourself.
	lisible := self newButton
		           label: 'Taille lisible';
		           action: [ vue voirLisible ];
		           yourself.
	vue := self instantiate: EbiosRMGraphePresenter.
	vue whenClicDo: [ :noeud | self montrer: noeud ].
	choix
		items: self class exemples;
		display: [ :each | each key ];
		whenSelectedItemChangedDo: [ :each | each ifNotNil: [ self afficher: each ] ].
	self afficher: self class exemples first
]

{ #category : 'initialization' }
EbiosRMEcranGraphe >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: EbiosRMProduit titre;
		initialExtent: 1200 @ 720
]

{ #category : 'actions' }
EbiosRMEcranGraphe >> montrer: unNoeud [

	| plusieurs |
	selection := unNoeud.
	vue selectionner: unNoeud.
	unNoeud ifNil: [
		detail text: 'Cliquez sur une action pour voir son détail ; survolez-la pour une info-bulle. La molette agrandit, un glisser déplace la vue.'.
		operateur
			label: 'Exiger toutes les actions (ET)';
			disable.
		^ self ].
	detail text: (vue dessin infobulleDe: unNoeud).
	plusieurs := (graphe predecesseursDe: unNoeud) size > 1.
	operateur
		label: (unNoeud estEt
				 ifTrue: [ 'Une seule action suffit (OU)' ]
				 ifFalse: [ 'Exiger toutes les actions (ET)' ]);
		enabled: plusieurs
]

{ #category : 'accessing' }
EbiosRMEcranGraphe >> selection [

	^ selection
]

{ #category : 'accessing' }
EbiosRMEcranGraphe >> vue [

	^ vue
]
