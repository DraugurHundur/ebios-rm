"
I list what a conversational robot proposed and the user has not validated yet (J71). « Voir » shows the activity in the main window; « Valider » removes the marks, as one action. What is wrong is corrected or deleted in its page: a deleted element takes its mark away.

	EbiosRMFenetrePropositions ouvrirPour: etude aller: [ :proposition | … ]
"
Class {
	#name : 'EbiosRMFenetrePropositions',
	#superclass : 'SpPresenter',
	#instVars : [
		'etude',
		'liste',
		'voir',
		'valider',
		'toutValider',
		'aller'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMFenetrePropositions class >> ouvrirPour: uneEtude aller: unBloc [

	| fenetre |
	fenetre := self on: uneEtude.
	fenetre aller: unBloc.
	^ fenetre open
]

{ #category : 'initialization' }
EbiosRMFenetrePropositions >> aller: unBloc [

	aller := unBloc
]

{ #category : 'initialization' }
EbiosRMFenetrePropositions >> connectPresenters [

	etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	liste whenSelectionDo: [ :choisies | self rafraichirBoutons ].
	self rafraichir
]

{ #category : 'layout' }
EbiosRMFenetrePropositions >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 8;
		  add: (self newLabel label: 'Un robot a proposé ces éléments, marqués * dans les tableaux. Relisez-les, corrigez-les, puis validez-les.'; yourself) expand: false;
		  add: liste;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   add: voir expand: false;
				   addLast: valider expand: false;
				   addLast: toutValider expand: false;
				   addLast: (self newButton label: 'Fermer'; action: [ self fermer ]; yourself) expand: false;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'actions' }
EbiosRMFenetrePropositions >> fermer [

	self withWindowDo: [ :w | w close ]
]

{ #category : 'initialization' }
EbiosRMFenetrePropositions >> initializePresenters [

	liste := self instantiate: EbiosRMListe.
	liste ajouterColonne: ((EbiosRMColonne title: 'Activité' evaluated: [ :p | EbiosRMProcessus libelleActivite: p activite ]) width: 300; yourself) filtrable: true.
	liste ajouterColonne: (EbiosRMColonne title: 'Élément' evaluated: [ :p | p element designation ]).
	voir := self newButton label: 'Voir'; action: [ self voirSelection ]; yourself.
	valider := self newButton label: 'Valider'; help: 'Valide les lignes sélectionnées'; action: [ etude valider: liste tableau selectedItems asArray ]; yourself.
	toutValider := self newButton label: 'Tout valider'; action: [ etude valider: etude propositions ]; yourself
]

{ #category : 'initialization' }
EbiosRMFenetrePropositions >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Propositions à valider';
		initialExtent: 820 @ 480.
	aWindowPresenter addShortcutWith: [ :raccourci |
		raccourci
			shortcutKey: Character escape asKeyCombination;
			action: [ self fermer ] ].
	aWindowPresenter whenOpenedDo: [ aWindowPresenter centered ].
	aWindowPresenter whenClosedDo: [ etude journal oublierObservateur: self ]
]

{ #category : 'accessing' }
EbiosRMFenetrePropositions >> liste [

	^ liste
]

{ #category : 'actions' }
EbiosRMFenetrePropositions >> rafraichir [

	liste elements: etude propositions.
	toutValider enabled: etude propositions notEmpty.
	self rafraichirBoutons
]

{ #category : 'actions' }
EbiosRMFenetrePropositions >> rafraichirBoutons [

	| choisies |
	choisies := liste tableau selectedItems notEmpty.
	voir enabled: choisies.
	valider enabled: choisies
]

{ #category : 'initialization' }
EbiosRMFenetrePropositions >> setModelBeforeInitialization: uneEtude [

	etude := uneEtude
]

{ #category : 'accessing' }
EbiosRMFenetrePropositions >> toutValider [

	^ toutValider
]

{ #category : 'accessing' }
EbiosRMFenetrePropositions >> valider [

	^ valider
]

{ #category : 'actions' }
EbiosRMFenetrePropositions >> voirSelection [

	liste tableau selectedItems ifNotEmpty: [ :choisies | aller value: choisies first ]
]
