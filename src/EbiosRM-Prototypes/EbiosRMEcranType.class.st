"
I am the J03 prototype: a realistic working screen, to judge whether Spec2 is comfortable enough for the whole application.

I show the five workshops and their activities on the left, a filtered table of 300 feared events, and an input form with a predictive list. All data are fictitious.
"
Class {
	#name : 'EbiosRMEcranType',
	#superclass : 'SpPresenter',
	#instVars : [
		'navigation',
		'titre',
		'filtre',
		'compteur',
		'tableau',
		'valeurMetier',
		'description',
		'gravite',
		'evenements'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'layout' }
EbiosRMEcranType >> defaultLayout [

	| fiche barre centre |
	barre := SpBoxLayout newLeftToRight
		         spacing: 10;
		         vAlignCenter;
		         add: 'Filtrer' expand: false;
		         add: filtre;
		         add: compteur width: 160;
		         yourself.
	fiche := SpBoxLayout newTopToBottom
		         spacing: 6;
		         add: (self champ: 'Valeur métier' avec: valeurMetier) height: 28;
		         add: (self champ: 'Événement redouté' avec: description) height: 28;
		         add: (self champ: 'Gravité' avec: gravite) height: 28;
		         yourself.
	centre := SpBoxLayout newTopToBottom
		          borderWidth: 10;
		          spacing: 10;
		          add: titre expand: false;
		          add: barre height: 28;
		          add: tableau;
		          add: fiche height: 110;
		          yourself.
	^ SpPanedLayout newLeftToRight
		  positionOfSlider: 0.22;
		  add: navigation;
		  add: centre;
		  yourself
]

{ #category : 'initialization' }
EbiosRMEcranType >> afficher: unEvenement [

	unEvenement ifNil: [ ^ self ].
	valeurMetier choix: unEvenement second.
	description text: unEvenement third.
	gravite selectItem: unEvenement fourth
]

{ #category : 'initialization' }
EbiosRMEcranType >> initialize [

	evenements := self class evenements.
	super initialize
]

{ #category : 'data' }
EbiosRMEcranType class >> evenements [
	"300 fictitious feared events: number, business asset, event, severity."

	| valeurs atteintes |
	valeurs := self valeursMetier.
	atteintes := #( 'Fuite des informations' 'Altération des résultats à l''insu des équipes'
	                'Interruption pendant plus d''une semaine, avec rupture d''approvisionnement des clients et des partenaires'
	                'Perte de la traçabilité' 'Divulgation à un concurrent' 'Destruction des archives' ).
	^ (1 to: 300) collect: [ :i |
		  {
			  i.
			  (valeurs atWrap: i).
			  (atteintes atWrap: i * 7 // 5).
			  (i * 5 \\ 4 + 1) } ]
]

{ #category : 'data' }
EbiosRMEcranType class >> valeursMetier [

	^ #( 'Recherche et développement' 'Fabriquer des vaccins' 'Traçabilité et contrôle' 'Contrôle qualité' 'Œuvre caritative'
	     'Approvisionnement' 'Études cliniques' 'Logistique du froid' 'Facturation' 'Ressources humaines' 'Échanges avec les autorités'
	     'Relation avec les hôpitaux' 'Maintenance des équipements' 'Pharmacovigilance' 'Propriété intellectuelle' )
]

{ #category : 'layout' }
EbiosRMEcranType >> champ: aString avec: aPresenter [

	^ SpBoxLayout newLeftToRight
		  spacing: 10;
		  vAlignCenter;
		  add: aString width: 150;
		  add: aPresenter;
		  yourself
]

{ #category : 'initialization' }
EbiosRMEcranType >> initializePresenters [

	self initializeNavigation.
	titre := self newLabel.
	titre
		label: 'Atelier 1 – Événements redoutés';
		displayBold: [ :texte | true ].
	filtre := self newTextInput.
	filtre
		placeholder: 'Valeur métier ou événement';
		whenTextChangedDo: [ self filtrer ].
	compteur := self newLabel.
	self initializeTableau.
	valeurMetier := self instantiate: EbiosRMSelecteur.
	valeurMetier valeurs: self class valeursMetier.
	description := self newTextInput.
	gravite := self newDropList.
	gravite
		items: (1 to: 4);
		startWithoutSelection;
		display: [ :n | 'G' , n asString , ' – ' , (#( 'Mineure' 'Significative' 'Grave' 'Critique' ) at: n) ].
	self filtrer
]

{ #category : 'initialization' }
EbiosRMEcranType >> initializeNavigation [

	navigation := self newTree.
	navigation
		roots: self class ateliers;
		children: [ :each | each isString ifTrue: [ #(  ) ] ifFalse: [ each allButFirst ] ];
		display: [ :each | each isString ifTrue: [ each ] ifFalse: [ each first ] ];
		expandRoots;
		selectPath: #( 1 3 ) scrollToSelection: false
]

{ #category : 'initialization' }
EbiosRMEcranType >> initializeTableau [

	tableau := self instantiate: EbiosRMTableau.
	tableau
		addColumn: ((EbiosRMColonne title: 'N°' evaluated: #first) formatted: #asString; width: 50; yourself);
		addColumn: ((EbiosRMColonne title: 'Valeur métier' evaluated: #second) width: 220; yourself);
		addColumn: (EbiosRMColonne title: 'Événement redouté' evaluated: #third);
		addColumn: ((EbiosRMColonne title: 'Gravité' evaluated: #fourth) formatted: [ :g | 'G' , g asString ]; width: 90; yourself);
		whenSelectedItemChangedDo: [ :e | self afficher: e ]
]

{ #category : 'data' }
EbiosRMEcranType class >> ateliers [

	^ #( #( '1. Cadrage et socle de sécurité' 'Cadre de l''étude' 'Valeurs métier et biens supports' 'Événements redoutés' 'Socle de sécurité' )
	     #( '2. Sources de risque' 'Couples SR/OV' 'Évaluation et sélection' )
	     #( '3. Scénarios stratégiques' 'Parties prenantes' 'Scénarios stratégiques' 'Mesures sur l''écosystème' )
	     #( '4. Scénarios opérationnels' 'Modes opératoires' 'Vraisemblance' )
	     #( '5. Traitement du risque' 'Synthèse des risques' 'Stratégie de traitement' 'Plan de traitement' 'Risques résiduels' ) )
]

{ #category : 'initialization' }
EbiosRMEcranType >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: EbiosRMProduit titre;
		initialExtent: 1200 @ 750
]

{ #category : 'actions' }
EbiosRMEcranType >> filtrer [

	| cle retenus |
	cle := EbiosRMCleTexte de: filtre text trimBoth.
	retenus := evenements select: [ :e |
		           (EbiosRMCleTexte de: e second , ' ' , e third) includesSubstring: cle ].
	tableau remplacerPar: retenus.
	compteur label: retenus size asString , ' sur ' , evenements size asString
]
