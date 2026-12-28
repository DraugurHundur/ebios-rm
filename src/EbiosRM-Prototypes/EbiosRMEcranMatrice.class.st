"
I am the J07 prototype: the summary table of the risk scenarios above the initial and residual risk maps, on the example of the guide (atelier 5).

A risk is reassessed either by dragging it on the residual map, or by typing its residual severity or likelihood in the table (EXI_M5_08). Both ways call #reevaluer:gravite:vraisemblance:, so they give the same result and the same undoable action.
"
Class {
	#name : 'EbiosRMEcranMatrice',
	#superclass : 'SpPresenter',
	#instVars : [
		'etude',
		'journal',
		'annulation',
		'tableau',
		'initiale',
		'residuelle',
		'message',
		'affichage'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'accessing' }
EbiosRMEcranMatrice >> annulation [
	"The fields find the undo here (EbiosRMAnnulation class>>#de:), also inside the tabs of the demonstrator."

	^ annulation
]

{ #category : 'instance creation' }
EbiosRMEcranMatrice class >> sur: uneEtude [

	^ self basicNew
		  setEtude: uneEtude;
		  initialize;
		  yourself
]

{ #category : 'private' }
EbiosRMEcranMatrice >> colonneResiduelle: aString lire: aSelector saisir: aBlock [

	^ (EbiosRMColonne title: aString evaluated: [ :risque | (risque perform: aSelector) ifNil: [ '' ] ifNotNil: [ :n | n printString ] ])
		  width: 110;
		  indication: '1 à 4';
		  beEditable;
		  onAcceptEdition: aBlock;
		  yourself
]

{ #category : 'initialization' }
EbiosRMEcranMatrice >> connectPresenters [

	tableau whenSelectedItemChangedDo: [ :risque |
		affichage ifFalse: [
			initiale selectionner: risque.
			residuelle selectionner: risque ] ].
	initiale whenClicDo: [ :point | self montrer: point objet ].
	residuelle whenClicDo: [ :point | self montrer: point objet ].
	residuelle whenDeplacerDo: [ :point :g :v | self reevaluer: point objet gravite: g vraisemblance: v ].
	journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	annulation journal: journal.
	self rafraichir
]

{ #category : 'layout' }
EbiosRMEcranMatrice >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 8;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 10;
				   add: annulation width: 420;
				   add: message;
				   yourself)
		  height: 28;
		  add: tableau height: 190;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 10;
				   add: initiale;
				   add: residuelle;
				   yourself);
		  yourself
]

{ #category : 'accessing' }
EbiosRMEcranMatrice >> etude [

	^ etude
]

{ #category : 'initialization' }
EbiosRMEcranMatrice >> initialize [

	affichage := false.
	etude ifNil: [ etude := EbiosRMEssaiTraitement biotech ].
	journal := EbiosRMJournal sur: etude.
	super initialize
]

{ #category : 'initialization' }
EbiosRMEcranMatrice >> initializePresenters [

	annulation := self instantiate: EbiosRMAnnulation.
	message := self newLabel.
	tableau := self instantiate: EbiosRMTableau.
	tableau
		addColumn: ((EbiosRMColonne title: 'Risque' evaluated: #reference)
				 width: 70;
				 yourself);
		addColumn: (EbiosRMColonne title: 'Scénario de risque' evaluated: #intitule);
		addColumn: ((EbiosRMColonne title: 'Gravité initiale' evaluated: #graviteInitiale)
				 width: 110;
				 yourself);
		addColumn: ((EbiosRMColonne title: 'Vraisemblance initiale' evaluated: #vraisemblanceInitiale)
				 width: 150;
				 yourself);
		addColumn: (self
				 colonneResiduelle: 'Gravité résiduelle'
				 lire: #graviteResiduelle
				 saisir: [ :risque :texte | self saisir: texte gravitePour: risque ]);
		addColumn: (self
				 colonneResiduelle: 'Vraisemblance résiduelle'
				 lire: #vraisemblanceResiduelle
				 saisir: [ :risque :texte | self saisir: texte vraisemblancePour: risque ]).
	initiale := self instantiate: EbiosRMMatricePresenter.
	residuelle := self instantiate: EbiosRMMatricePresenter
]

{ #category : 'initialization' }
EbiosRMEcranMatrice >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: EbiosRMProduit titre;
		initialExtent: 1200 @ 760.
	annulation installerRaccourcisSur: aWindowPresenter
]

{ #category : 'accessing' }
EbiosRMEcranMatrice >> journal [

	^ journal
]

{ #category : 'maps' }
EbiosRMEcranMatrice >> matriceInitiale [

	| matrice |
	matrice := self nouvelleMatrice: 'Risque initial'.
	etude risques do: [ :risque |
		matrice ajouterPoint: ((self point: risque gravite: risque graviteInitiale vraisemblance: risque vraisemblanceInitiale) objet: risque) ].
	^ matrice
]

{ #category : 'maps' }
EbiosRMEcranMatrice >> matriceResiduelle [

	| matrice |
	matrice := self nouvelleMatrice: 'Risque résiduel'.
	etude risques do: [ :risque |
		| point |
		point := self point: risque gravite: risque graviteFinale vraisemblance: risque vraisemblanceFinale.
		risque graviteResiduelle ifNotNil: [
			point depuisGravite: risque graviteInitiale vraisemblance: risque vraisemblanceInitiale ].
		matrice ajouterPoint: point ].
	^ matrice
]

{ #category : 'accessing' }
EbiosRMEcranMatrice >> message [

	^ message
]

{ #category : 'actions' }
EbiosRMEcranMatrice >> montrer: unRisque [

	tableau selectItem: unRisque scrollToSelection: true
]

{ #category : 'maps' }
EbiosRMEcranMatrice >> nouvelleMatrice: aString [
	"The two maps have the same scales (EXI_M5_10)."

	^ EbiosRMMatrice
		  titre: aString
		  gravites: #( 'Mineure' 'Significative' 'Grave' 'Critique' )
		  vraisemblances: #( 'Peu vraisemblable' 'Vraisemblable' 'Très vraisemblable' 'Quasi certain' )
]

{ #category : 'private' }
EbiosRMEcranMatrice >> niveau: aString [
	"Answer the level typed, or nil if it is not a level of the scales."

	| texte |
	texte := aString trimBoth.
	(texte notEmpty and: [ texte isAllDigits ]) ifFalse: [ ^ nil ].
	^ (texte asNumber between: 1 and: 4)
		  ifTrue: [ texte asNumber ]
		  ifFalse: [ nil ]
]

{ #category : 'maps' }
EbiosRMEcranMatrice >> point: unRisque gravite: g vraisemblance: v [

	^ (EbiosRMMatricePoint libelle: unRisque reference gravite: g vraisemblance: v)
		  objet: unRisque;
		  infobulle: unRisque reference , ' – ' , unRisque intitule;
		  yourself
]

{ #category : 'actions' }
EbiosRMEcranMatrice >> rafraichir [
	"Show the study as it is now, in the table and on both maps."

	| choisi |
	choisi := tableau selectedItem.
	affichage := true.
	[
	tableau items: etude risques.
	choisi ifNotNil: [ tableau selectItem: choisi ] ] ensure: [ affichage := false ].
	initiale selectionner: choisi.
	residuelle selectionner: choisi.
	initiale matrice: self matriceInitiale.
	residuelle matrice: self matriceResiduelle
]

{ #category : 'actions' }
EbiosRMEcranMatrice >> reevaluer: unRisque gravite: g vraisemblance: v [
	"The only way to change the residual levels, from the map as from the table."

	message label: ''.
	journal
		executer: 'Réévaluer ' , unRisque reference
		pendant: [ unRisque reevaluerGravite: g vraisemblance: v ]
]

{ #category : 'accessing' }
EbiosRMEcranMatrice >> residuelle [

	^ residuelle
]

{ #category : 'actions' }
EbiosRMEcranMatrice >> saisir: aString gravitePour: unRisque [

	(self niveau: aString)
		ifNil: [ self refuser: 'La gravité résiduelle est un nombre entier de 1 à 4.' ]
		ifNotNil: [ :g | self reevaluer: unRisque gravite: g vraisemblance: unRisque vraisemblanceFinale ]
]

{ #category : 'actions' }
EbiosRMEcranMatrice >> saisir: aString vraisemblancePour: unRisque [

	(self niveau: aString)
		ifNil: [ self refuser: 'La vraisemblance résiduelle est un nombre entier de 1 à 4.' ]
		ifNotNil: [ :v | self reevaluer: unRisque gravite: unRisque graviteFinale vraisemblance: v ]
]

{ #category : 'private' }
EbiosRMEcranMatrice >> refuser: aString [
	"Show why the input is refused, and the value that stays."

	self rafraichir.
	message label: aString
]

{ #category : 'initialization' }
EbiosRMEcranMatrice >> setEtude: uneEtude [

	etude := uneEtude
]

{ #category : 'accessing' }
EbiosRMEcranMatrice >> tableau [

	^ tableau
]
