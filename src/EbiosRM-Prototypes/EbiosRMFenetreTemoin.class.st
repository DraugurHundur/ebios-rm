"
I am the J01 prototype: a plain Spec window used to prove that the application can be opened and captured without a physical screen.

I show accented text, a table and a button, because these are the first things to break when fonts or themes are wrong.
"
Class {
	#name : 'EbiosRMFenetreTemoin',
	#superclass : 'SpPresenter',
	#instVars : [
		'titre',
		'tableau',
		'bouton'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'layout' }
EbiosRMFenetreTemoin >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 10;
		  add: titre expand: false;
		  add: tableau;
		  add: bouton expand: false;
		  yourself
]

{ #category : 'initialization' }
EbiosRMFenetreTemoin >> initializePresenters [

	titre := self newLabel.
	titre label: 'Événements redoutés – société de biotechnologie'.
	tableau := self newTable.
	tableau
		addColumn: (SpStringTableColumn title: 'Valeur métier' evaluated: #first);
		addColumn: (SpStringTableColumn title: 'Événement redouté' evaluated: #second);
		addColumn: (SpStringTableColumn title: 'Gravité' evaluated: [ :ligne | ligne third asString ]).
	tableau items: self lignes.
	bouton := self newButton.
	bouton label: 'Évaluer la gravité'
]

{ #category : 'initialization' }
EbiosRMFenetreTemoin >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: EbiosRMProduit titre;
		initialExtent: 800 @ 400
]

{ #category : 'accessing' }
EbiosRMFenetreTemoin >> lignes [

	^ #( #( 'R&D' 'Fuite des informations d''études et recherches' 3 )
	     #( 'Fabriquer des vaccins' 'Interruption de la production' 4 )
	     #( 'Traçabilité et contrôle' 'Altération des résultats des contrôles qualité' 4 ) )
]
