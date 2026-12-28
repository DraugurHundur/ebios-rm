"
I show, on a fictitious study, the components of J22 together, for the captures of outils/tout.sh: the scales editor, a table of strategic scenarios with a column of severity computed or forced, and the field of the severity of the selected scenario.
"
Class {
	#name : 'EbiosRMEssaiEcranValeurs',
	#superclass : 'SpPresenter',
	#instVars : [
		'etude',
		'editeur',
		'scenarios',
		'champ',
		'annulation'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'data' }
EbiosRMEssaiEcranValeurs class >> etude [
	"Two feared events of the guide and three strategic scenarios, the second one forced."

	| etude gravite evenements scenarios |
	etude := EbiosRMEssaiModeleEtude nouvelle.
	gravite := etude echelleDe: 'gravite'.
	evenements := #( 'Fuite des informations d''études et recherches' 'Interruption de la production pendant un pic d''épidémie' 'Altération des résultats des contrôles qualité' )
		               collect: [ :texte | etude ajouter: (EbiosRMEssaiEvenementRedoute libelle: texte) dans: #evenements ].
	scenarios := #( 'Un concurrent vole des travaux de recherche' 'Un hacktiviste sabote la campagne de vaccination' 'Un concurrent altère les contrôles qualité' )
		             collect: [ :texte | etude ajouter: (EbiosRMEssaiScenarioStrategique libelle: texte) dans: #scenarios ].
	etude journal executer: 'Coter' pendant: [
		evenements first gravite: (gravite niveau: 3).
		evenements second gravite: (gravite niveau: 3).
		evenements third gravite: (gravite niveau: 2).
		scenarios first evenements: { evenements first }.
		scenarios second evenements: { evenements second }.
		scenarios third evenements: { evenements third } ].
	scenarios second forcer: #gravite a: (gravite niveau: 4) justification: 'Pic d''épidémie : cas le plus défavorable (guide, p. 51).'.
	^ etude
]

{ #category : 'initialization' }
EbiosRMEssaiEcranValeurs >> connectPresenters [

	scenarios whenSelectionChangedDo: [ self montrer: scenarios selectedItem ].
	etude journal whenModifieeDo: [ :annonce | scenarios refresh ] for: self.
	annulation journal: etude journal.
	scenarios selectIndex: 2
]

{ #category : 'layout' }
EbiosRMEssaiEcranValeurs >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 8;
		  add: annulation expand: false;
		  add: editeur height: 230;
		  add: (self newLabel label: 'Scénarios stratégiques'; displayBold: [ :x | true ]; yourself) expand: false;
		  add: scenarios height: 110;
		  add: (self newLabel label: 'Gravité du scénario choisi'; displayBold: [ :x | true ]; yourself) expand: false;
		  add: champ expand: false;
		  yourself
]

{ #category : 'accessing' }
EbiosRMEssaiEcranValeurs >> editeur [

	^ editeur
]

{ #category : 'initialization' }
EbiosRMEssaiEcranValeurs >> initialize [

	etude := self class etude.
	super initialize
]

{ #category : 'initialization' }
EbiosRMEssaiEcranValeurs >> initializePresenters [

	annulation := self instantiate: EbiosRMAnnulation.
	editeur := self instantiate: EbiosRMEditeurEchelles on: etude.
	scenarios := self instantiate: EbiosRMTableau.
	scenarios
		addColumn: ((EbiosRMColonne title: 'Scénario' evaluated: [ :s | s reference , ' ' , s libelle ]) width: 420; yourself);
		addColumn: (EbiosRMColonne title: 'Gravité' evaluation: #gravite);
		items: etude scenarios.
	champ := self instantiate: EbiosRMChampEvalue on: etude scenarios first
]

{ #category : 'initialization' }
EbiosRMEssaiEcranValeurs >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Échelles et valeurs forcées (essai J22)';
		initialExtent: 1000 @ 680.
	annulation installerRaccourcisSur: aWindowPresenter
]

{ #category : 'actions' }
EbiosRMEssaiEcranValeurs >> montrer: unScenario [

	| nouveau |
	unScenario ifNil: [ ^ self ].
	etude journal oublierObservateur: champ.
	nouveau := self instantiate: EbiosRMChampEvalue on: unScenario.
	nouveau nom: #gravite choix: [ (etude echelleDe: 'gravite') niveaux ].
	champ := nouveau.
	self layout: self defaultLayout
]
