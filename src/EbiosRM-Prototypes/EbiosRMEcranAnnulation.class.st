"
I am the J04 prototype: the screen of EbiosRMEcranType bound to a real model, to judge undo and redo from the point of view of the user.
"
Class {
	#name : 'EbiosRMEcranAnnulation',
	#superclass : 'SpPresenter',
	#instVars : [
		'etude',
		'journal',
		'annulation',
		'ajouter',
		'supprimer',
		'tableau',
		'intitule',
		'valeur',
		'gravite',
		'affichage'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'actions' }
EbiosRMEcranAnnulation >> ajouterEvenement [

	| evenement |
	evenement := EbiosRMEssaiEvenement new
		             intitule: 'Nouvel événement';
		             gravite: 1;
		             yourself.
	journal executer: 'Ajouter un événement' pendant: [ etude evenements: etude evenements , { evenement } ]
]

{ #category : 'actions' }
EbiosRMEcranAnnulation >> afficher: unEvenement [
	"Fill the form without creating actions."

	self pendantAffichage: [
		intitule valeur: (unEvenement ifNotNil: [ unEvenement intitule ]).
		valeur choix: (unEvenement ifNotNil: [ unEvenement valeur ]).
		unEvenement ifNil: [ gravite resetSelection ] ifNotNil: [ gravite selectItem: unEvenement gravite ] ]
]

{ #category : 'layout' }
EbiosRMEcranAnnulation >> champ: aString avec: aPresenter [

	^ SpBoxLayout newLeftToRight
		  spacing: 10;
		  vAlignCenter;
		  add: aString width: 150;
		  add: aPresenter;
		  yourself
]

{ #category : 'initialization' }
EbiosRMEcranAnnulation >> connectPresenters [

	tableau whenSelectedItemChangedDo: [ :each | self afficher: each ].
	intitule whenValideDo: [ :texte | self modifier: 'Renommer l''événement' pendant: [ :each | each intitule: texte ] ].
	valeur whenChoixDo: [ :each | self modifier: 'Changer la valeur métier' pendant: [ :evenement | evenement valeur: each ] ].
	gravite whenSelectedItemChangedDo: [ :each |
		each ifNotNil: [ self modifier: 'Changer la gravité' pendant: [ :evenement | evenement gravite: each ] ] ].
	journal whenModifieeDo: [ :annonce | self rafraichir: annonce action ] for: self.
	annulation journal: journal
]

{ #category : 'accessing' }
EbiosRMEcranAnnulation >> annulation [
	"The fields find the undo here (EbiosRMAnnulation class>>#de:), also inside the tabs of the demonstrator."

	^ annulation
]

{ #category : 'layout' }
EbiosRMEcranAnnulation >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 10;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 5;
				   add: ajouter width: 100;
				   add: supprimer width: 100;
				   add: annulation;
				   yourself)
		  height: 28;
		  add: tableau;
		  add: (self champ: 'Événement redouté' avec: intitule) height: 28;
		  add: (self champ: 'Valeur métier' avec: valeur) height: 28;
		  add: (self champ: 'Gravité' avec: gravite) height: 28;
		  yourself
]

{ #category : 'initialization' }
EbiosRMEcranAnnulation >> initialize [

	affichage := false.
	etude := EbiosRMEssaiEtude avecValeurs: 8 evenements: 40.
	journal := EbiosRMJournal sur: etude.
	super initialize
]

{ #category : 'initialization' }
EbiosRMEcranAnnulation >> initializePresenters [

	annulation := self instantiate: EbiosRMAnnulation.
	ajouter := self newButton.
	ajouter
		label: 'Ajouter';
		action: [ self ajouterEvenement ].
	supprimer := self newButton.
	supprimer
		label: 'Supprimer';
		action: [ self supprimerEvenement ].
	tableau := self instantiate: EbiosRMTableau.
	tableau
		addColumn: (EbiosRMColonne title: 'Événement redouté' evaluated: #intitule);
		addColumn: (EbiosRMColonne title: 'Valeur métier' evaluated: [ :e | e valeur ifNotNil: [ :v | v nom ] ]);
		addColumn: ((EbiosRMColonne title: 'Gravité' evaluated: #gravite)
				 formatted: [ :g | 'G' , g asString ];
				 width: 90;
				 yourself);
		items: etude evenements.
	intitule := self instantiate: EbiosRMChampTexte.
	valeur := self instantiate: EbiosRMSelecteur.
	valeur
		libelle: [ :each | each nom ];
		valeurs: etude valeurs.
	gravite := self newDropList.
	gravite
		items: (1 to: 4);
		startWithoutSelection;
		display: [ :n | 'G' , n asString ]
]

{ #category : 'initialization' }
EbiosRMEcranAnnulation >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: EbiosRMProduit titre;
		initialExtent: 900 @ 600.
	annulation installerRaccourcisSur: aWindowPresenter
]

{ #category : 'actions' }
EbiosRMEcranAnnulation >> modifier: aString pendant: aBlock [

	affichage ifTrue: [ ^ self ].
	tableau selectedItem ifNotNil: [ :evenement | journal executer: aString pendant: [ aBlock value: evenement ] ]
]

{ #category : 'private' }
EbiosRMEcranAnnulation >> pendantAffichage: aBlock [
	"The widgets notify their changes even when the program makes them: they must not become actions."

	| avant |
	avant := affichage.
	affichage := true.
	aBlock ensure: [ affichage := avant ]
]

{ #category : 'actions' }
EbiosRMEcranAnnulation >> rafraichir: uneAction [
	"Show the result of the action: select what it added, else what it changed, else keep the selection."

	| avant position cible |
	avant := tableau items asIdentitySet.
	position := tableau selection selectedIndex.
	cible := etude evenements
		         detect: [ :each | (avant includes: each) not ]
		         ifNone: [
			         (etude evenements includes: tableau selectedItem)
				         ifTrue: [ etude evenements detect: [ :each | uneAction elements includes: each ] ifNone: [ tableau selectedItem ] ]
				         ifFalse: [ etude evenements at: position ifAbsent: [ etude evenements ifEmpty: [ nil ] ifNotEmpty: [ :all | all last ] ] ] ].
	self pendantAffichage: [
		tableau items: etude evenements.
		cible ifNil: [ tableau unselectAll ] ifNotNil: [ tableau selectItem: cible scrollToSelection: true ] ].
	self afficher: cible
]

{ #category : 'actions' }
EbiosRMEcranAnnulation >> supprimerEvenement [

	tableau selectedItem ifNotNil: [ :evenement |
		journal executer: 'Supprimer l''événement' pendant: [ etude supprimer: evenement ] ]
]
