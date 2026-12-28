"
I am the J21 prototype: 1 000 feared events in an EbiosRMListe, bound to a model with undo (EbiosRMJournal).

- search and two criteria (business asset, severity), combined;
- the event and its severity are edited in the table; the severity must be a whole number from 1 to 4: a refused input stays in its cell;
- Suppr deletes the selected rows, in one undoable action;
- Ctrl+Z and Ctrl+Y undo and redo.

All data are fictitious. `EbiosRMMesureAffichage mesurerTableau` measures how fluid I am.
"
Class {
	#name : 'EbiosRMEcranTableau',
	#superclass : 'SpPresenter',
	#instVars : [
		'etude',
		'journal',
		'annulation',
		'liste'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'data' }
EbiosRMEcranTableau class >> etudeDe: unNombre [
	"A study of unNombre feared events, with the business assets and the texts of EbiosRMEcranType."

	| etude atteintes |
	etude := EbiosRMEssaiEtude avecValeurs: EbiosRMEcranType valeursMetier size evenements: unNombre.
	etude valeurs with: EbiosRMEcranType valeursMetier do: [ :valeur :nom | valeur nom: nom ].
	atteintes := #( 'Fuite des informations' 'Altération des résultats à l''insu des équipes'
	                'Interruption pendant plus d''une semaine, avec rupture d''approvisionnement des clients et des partenaires'
	                'Perte de la traçabilité' 'Divulgation à un concurrent' 'Destruction des archives' ).
	etude evenements doWithIndex: [ :each :i | each intitule: (atteintes atWrap: i * 7 // 5) , ' (' , i printString , ')' ].
	^ etude
]

{ #category : 'accessing' }
EbiosRMEcranTableau >> annulation [
	"The fields find the undo here (EbiosRMAnnulation class>>#de:)."

	^ annulation
]

{ #category : 'initialization' }
EbiosRMEcranTableau >> connectPresenters [

	journal whenModifieeDo: [ :annonce | liste elements: etude evenements ] for: self.
	annulation journal: journal
]

{ #category : 'layout' }
EbiosRMEcranTableau >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 8;
		  add: (self newLabel
				   label: 'Atelier 1 – Événements redoutés (1 000 lignes fictives)';
				   displayBold: [ :x | true ];
				   yourself)
		  expand: false;
		  add: liste;
		  add: annulation expand: false;
		  yourself
]

{ #category : 'accessing' }
EbiosRMEcranTableau >> etude [

	^ etude
]

{ #category : 'initialization' }
EbiosRMEcranTableau >> initialize [

	etude := self class etudeDe: 1000.
	journal := EbiosRMJournal sur: etude.
	super initialize
]

{ #category : 'initialization' }
EbiosRMEcranTableau >> initializePresenters [

	annulation := self instantiate: EbiosRMAnnulation.
	liste := self instantiate: EbiosRMListe.
	liste ajouterColonne: ((EbiosRMColonne title: 'Événement redouté' evaluated: #intitule)
			 beEditable;
			 regle: EbiosRMRegleSaisie texte obligatoire;
			 onAcceptEdition: [ :evenement :texte | self modifier: evenement par: 'Renommer l''événement' pendant: [ evenement intitule: texte ] ];
			 yourself).
	liste
		ajouterColonne: ((EbiosRMColonne title: 'Valeur métier' evaluated: [ :e | e valeur ifNotNil: [ :v | v nom ] ])
				 width: 260;
				 yourself)
		filtrable: true.
	liste
		ajouterColonne: ((EbiosRMColonne title: 'Gravité (1 à 4)' evaluated: #gravite)
				 formatted: [ :g | g printString ];
				 width: 130;
				 beEditable;
				 regle: (EbiosRMRegleSaisie entierDe: 1 a: 4) obligatoire;
				 onAcceptEdition: [ :evenement :g | self modifier: evenement par: 'Changer la gravité' pendant: [ evenement gravite: g ] ];
				 yourself)
		filtrable: true.
	liste whenSupprimerDo: [ :desEvenements | self supprimer: desEvenements ].
	liste elements: etude evenements
]

{ #category : 'initialization' }
EbiosRMEcranTableau >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: EbiosRMProduit titre;
		initialExtent: 1200 @ 750.
	annulation installerRaccourcisSur: aWindowPresenter
]

{ #category : 'accessing' }
EbiosRMEcranTableau >> liste [

	^ liste
]

{ #category : 'actions' }
EbiosRMEcranTableau >> modifier: unEvenement par: unLibelle pendant: aBlock [

	journal executer: unLibelle pendant: aBlock
]

{ #category : 'actions' }
EbiosRMEcranTableau >> supprimer: desEvenements [

	journal
		executer: (desEvenements size = 1
				 ifTrue: [ 'Supprimer l''événement' ]
				 ifFalse: [ 'Supprimer ' , desEvenements size printString , ' événements' ])
		pendant: [ desEvenements do: [ :each | etude supprimer: each ] ]
]

{ #category : 'accessing' }
EbiosRMEcranTableau >> journal [

	^ journal
]
