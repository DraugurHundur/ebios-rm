"
I edit the scales of a study (EXI_M1_11, M4_12; J22): one scale at a time, chosen in a list; its levels in a table, the lowest first.

- the title and the description of a level are edited in the table (the title is required);
- « Ajouter un niveau » adds one above the highest; « Monter » and « Descendre » move the selected one;
- « Retirer le niveau » (or Suppr) removes it. A level in use is not removed silently: EbiosRMDemandeRetraitNiveau offers to move its uses to another level.

Every change is one action of the journal (Ctrl+Z). The elements refer to the level itself: they keep their meaning when the levels move.
"
Class {
	#name : 'EbiosRMEditeurEchelles',
	#superclass : 'SpPresenter',
	#instVars : [
		'etude',
		'choixEchelle',
		'tableau',
		'ajouter',
		'retirer',
		'monter',
		'descendre'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'actions' }
EbiosRMEditeurEchelles >> ajouterNiveau [

	| niveau |
	niveau := self echelle ajouterNiveau: 'Nouveau niveau'.
	tableau selectItem: niveau.
	tableau editerNouveau: niveau colonne: tableau columns second
]

{ #category : 'accessing' }
EbiosRMEditeurEchelles >> choixEchelle [

	^ choixEchelle
]

{ #category : 'initialization' }
EbiosRMEditeurEchelles >> connectPresenters [

	choixEchelle whenChoixDo: [ :each | self rafraichir ].
	tableau whenSelectionChangedDo: [ self rafraichirBoutons ].
	tableau whenSupprimerDo: [ :desNiveaux | self retirer: desNiveaux first ].
	etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'layout' }
EbiosRMEditeurEchelles >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 6;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   vAlignCenter;
				   add: self libelleChoix expand: false;
				   add: choixEchelle width: 220;
				   add: ajouter expand: false;
				   add: retirer expand: false;
				   add: monter expand: false;
				   add: descendre expand: false;
				   yourself)
		  expand: false;
		  add: tableau;
		  yourself
]

{ #category : 'actions' }
EbiosRMEditeurEchelles >> deplacer: unDecalage [

	tableau selectedItem ifNotNil: [ :niveau |
		(self echelle deplacer: niveau de: unDecalage) ifTrue: [ tableau selectItem: niveau ] ]
]

{ #category : 'accessing' }
EbiosRMEditeurEchelles >> echelle [

	^ choixEchelle choix ifNil: [ self echelles ifEmpty: [ nil ] ifNotEmpty: [ :toutes | toutes first ] ]
]

{ #category : 'initialization' }
EbiosRMEditeurEchelles >> initializePresenters [

	choixEchelle := self instantiate: EbiosRMSelecteur.
	choixEchelle
		libelle: [ :each | each nom ];
		valeurs: self echelles.
	self echelles ifNotEmpty: [ :toutes | choixEchelle choix: toutes first ].
	tableau := self instantiate: EbiosRMTableau.
	tableau
		addColumn: ((EbiosRMColonne title: 'Niveau' evaluated: [ :n | n texte ])
				 width: 70;
				 yourself);
		addColumn: ((EbiosRMColonne title: 'Intitulé' evaluated: [ :n | n libelle ])
				 width: 200;
				 beEditable;
				 regle: EbiosRMRegleSaisie texte obligatoire;
				 onAcceptEdition: [ :niveau :texte | self modifier: niveau par: 'Renommer le niveau' pendant: [ niveau libelle: texte ] ];
				 yourself);
		addColumn: ((EbiosRMColonne title: 'Description' evaluated: [ :n | n description ])
				 beEditable;
				 indication: 'Ce que signifie ce niveau';
				 onAcceptEdition: [ :niveau :texte | self modifier: niveau par: 'Décrire le niveau' pendant: [ niveau description: texte ] ];
				 yourself).
	tableau actions: (SpActionGroup new
			 add: (SpAction new
					  name: 'Retirer le niveau (Suppr)';
					  action: [ tableau supprimerSelection ];
					  yourself);
			 yourself).
	ajouter := self newButton
		           label: 'Ajouter un niveau';
		           action: [ self ajouterNiveau ];
		           yourself.
	retirer := self newButton
		           label: 'Retirer le niveau';
		           action: [ tableau selectedItem ifNotNil: [ :niveau | self retirer: niveau ] ];
		           yourself.
	monter := self newButton
		          label: 'Monter';
		          help: 'Placer le niveau au-dessus du suivant : sa valeur augmente de 1';
		          action: [ self deplacer: 1 ];
		          yourself.
	descendre := self newButton
		             label: 'Descendre';
		             help: 'Placer le niveau au-dessous du précédent : sa valeur diminue de 1';
		             action: [ self deplacer: -1 ];
		             yourself
]

{ #category : 'actions' }
EbiosRMEditeurEchelles >> modifier: unNiveau par: unLibelle pendant: aBlock [

	etude journal executer: unLibelle pendant: aBlock
]

{ #category : 'actions' }
EbiosRMEditeurEchelles >> rafraichir [

	| choisi |
	choisi := tableau selectedItem.
	choixEchelle valeurs: self echelles.
	(self echelles includes: choixEchelle choix) ifFalse: [ choixEchelle choix: (self echelles ifEmpty: [ nil ] ifNotEmpty: [ :toutes | toutes first ]) ].
	tableau items: (self echelle ifNil: [ #(  ) ] ifNotNil: [ :echelle | echelle niveaux ]).
	(choisi notNil and: [ tableau items identityIncludes: choisi ]) ifTrue: [ tableau selectItem: choisi ].
	self rafraichirBoutons
]

{ #category : 'actions' }
EbiosRMEditeurEchelles >> rafraichirBoutons [

	| niveau |
	niveau := tableau selectedItem.
	ajouter enabled: self echelle notNil.
	retirer enabled: (niveau notNil and: [ self echelle niveaux size > 1 ]).
	monter enabled: (niveau notNil and: [ niveau valeur < self echelle niveaux size ]).
	descendre enabled: (niveau notNil and: [ niveau valeur > 1 ])
]

{ #category : 'actions' }
EbiosRMEditeurEchelles >> retirer: unNiveau [
	"Remove at once a level not in use (Ctrl+Z gives it back); else ask what to do with its uses."

	| retrait |
	retrait := etude retraitDe: unNiveau.
	retrait estPossible ifFalse: [ ^ EbiosRMMessage afficher: 'Une échelle garde au moins un niveau.' titre: 'Retirer le niveau' ].
	retrait estUtilise ifFalse: [ ^ retrait executer ].
	^ EbiosRMDemandeRetraitNiveau ouvrirPour: retrait
]

{ #category : 'accessing - model' }
EbiosRMEditeurEchelles >> setModelBeforeInitialization: uneEtude [

	etude := uneEtude
]

{ #category : 'accessing' }
EbiosRMEditeurEchelles >> tableau [

	^ tableau
]

{ #category : 'exporting' }
EbiosRMEditeurEchelles >> contenusExport [
	"Every scale of the study, each one a table of its levels."

	^ self echelles collect: [ :echelle |
		  EbiosRMContenuTableau
			  titre: 'Échelle de ' , echelle nom asLowercase
			  entetes: #( 'Niveau' 'Intitulé' 'Description' )
			  lignes: (echelle niveaux collect: [ :niveau | { niveau texte. niveau libelle. niveau description } ]) ]
]

{ #category : 'accessing' }
EbiosRMEditeurEchelles >> echelles [
	"The scales I edit."

	^ etude echelles
]

{ #category : 'accessing' }
EbiosRMEditeurEchelles >> libelleChoix [

	^ 'Échelle'
]

