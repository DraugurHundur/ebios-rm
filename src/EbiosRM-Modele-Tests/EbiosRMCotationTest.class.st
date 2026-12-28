"
I test the rating of the operational scenarios (J44, EXI_M4_07 to EXI_M4_13, EXI_M4_15): the three methods, a change of method that loses no rating, the grids and the knowledge base of the fiche méthode n° 8.
"
Class {
	#name : 'EbiosRMCotationTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude',
		'scenario'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMCotationTest >> cotes [
	"Every rating of the scenario, whatever the method."

	^ { scenario vraisemblanceDirecte } , (scenario modes collect: [ :m | m vraisemblanceDirecte ]) , (scenario actions flatCollect: [ :a | { a probabilite. a difficulte } ])
]

{ #category : 'running' }
EbiosRMCotationTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier4b.
	scenario := etude scenariosOperationnels first
]

{ #category : 'tests' }
EbiosRMCotationTest >> testActionsSansCote [

	self assert: (scenario actionsSansCote: 'avancee') isEmpty.
	etude journal executer: 'Vider' pendant: [
		(scenario actionNumero: 1) probabilite: nil.
		(scenario actionNumero: 2) difficulte: nil ].
	self assert: (scenario texteNumeros: (scenario actionsSansCote: 'avancee')) equals: '1, 2'.
	self assert: (scenario texteNumeros: (scenario actionsSansCote: 'standard')) equals: '1'.
	self assert: (scenario actionsSansCote: 'expresse') isEmpty
]

{ #category : 'tests' }
EbiosRMCotationTest >> testActivites [
	"A rating changes activity 4b, not 4a."

	| action avant apres |
	action := scenario actionNumero: 1.
	avant := action empreintesParActivite.
	etude journal executer: 'Coter' pendant: [ action probabilite: ((etude grilleCotation: 'probabilite') niveau: 1) ].
	apres := action empreintesParActivite.
	self assert: (avant at: '4a') equals: (apres at: '4a').
	self deny: (avant at: '4b') equals: (apres at: '4b')
]

{ #category : 'tests' }
EbiosRMCotationTest >> testBaseAide [
	"The base, by category; merged without duplicates; a deleted category leaves the elements."

	| internet recrutement |
	self assert: etude elementsCotation size equals: 17.
	self assert: (etude elementsCotation allSatisfy: [ :e | e categories notEmpty ]).
	self assert: (etude elementsCotation collect: [ :e | EbiosRMCleTexte de: e libelle ]) asSet size equals: etude elementsCotation size.
	self assert: (etude categoriesActions allSatisfy: [ :c | (etude elementsCotationDe: c) notEmpty ]).
	self assert: (etude elementsCotationManquantsDe: EbiosRMBaseConnaissances fournie) isEmpty.
	recrutement := etude categoriesActions detect: [ :c | c libelle beginsWith: 'Complicité' ].
	self assert: (etude elementsCotationDe: recrutement) size equals: 3.
	internet := (scenario actionNumero: 4) categorie.
	self assert: ((etude elementsCotationDe: internet) collect: [ :e | e theme ]) asSet size equals: 2.
	(etude suppressionDe: { (etude elementsCotationDe: recrutement) first }) executer.
	etude journal executer: 'Fusion' pendant: [ self assert: (etude ajouterElementsCotationDe: EbiosRMBaseConnaissances fournie) equals: 1 ].
	self assert: etude elementsCotation last libelle equals: 'Nombre de personnes qui ont accès'.
	(etude suppressionDe: { recrutement }) executer.
	self assert: etude elementsCotation last categories isEmpty.
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMCotationTest >> testChangerDeMethodeSansPerte [
	"The criterion of J44: from one method to another and back, no rating is lost, also through a file."

	| avant relue |
	self assert: etude methodeVraisemblance equals: 'standard'.
	etude journal executer: 'Coter' pendant: [
		scenario vraisemblanceDirecte: ((etude echelleDe: 'vraisemblance') niveau: 3).
		scenario modes second vraisemblanceDirecte: ((etude echelleDe: 'vraisemblance') niveau: 1) ].
	avant := self cotes.
	#( 'expresse' 'avancee' 'standard' 'avancee' 'expresse' 'standard' ) do: [ :code |
		etude changerMethodeVraisemblance: code.
		self assert: etude methodeVraisemblance equals: code.
		self assert: self cotes equals: avant ].
	etude journal annuler.
	self assert: etude methodeVraisemblance equals: 'expresse'.
	relue := EbiosRMFormatEtude new etudeDepuis: (EbiosRMFormatEtude new texteDe: etude).
	self assert: relue methodeVraisemblance equals: 'expresse'.
	scenario := relue scenariosOperationnels first.
	self assert: (self cotes collect: [ :n | n ifNotNil: [ n texte ] ]) equals: (avant collect: [ :n | n ifNotNil: [ n texte ] ]).
	self assert: (relue grilleCotation: 'probabilite') niveaux last seuil equals: 75.
	self should: [ etude changerMethodeVraisemblance: 'autre' ] raise: Error
]

{ #category : 'tests' }
EbiosRMCotationTest >> testGrilles [
	"The grids have as many levels as the likelihood scale; a level removed moves its uses."

	| grille quatre |
	grille := etude grilleCotation: 'probabilite'.
	self assert: (etude grillesCotation collect: [ :g | g niveaux size ]) asArray equals: #( 4 4 ).
	self assert: (etude echelleDe: 'vraisemblance') niveaux size equals: 4.
	self assert: (grille niveaux collect: [ :n | n seuil ]) asArray equals: #( nil 25 50 75 ).
	self assert: (scenario actionNumero: 4) probabilite texte equals: 'Pr4'.
	self assert: (scenario actionNumero: 10) difficulte texte equals: 'Diff3'.
	quatre := grille niveau: 4.
	(etude retraitDe: quatre) executerEnReportantSur: (grille niveau: 3).
	self assert: (scenario actionNumero: 4) probabilite texte equals: 'Pr3'.
	etude journal annuler.
	self assert: (scenario actionNumero: 4) probabilite identicalTo: quatre
]

{ #category : 'tests' }
EbiosRMCotationTest >> testGrillesManquantes [
	"A study saved before J44."

	| ancienne |
	ancienne := EbiosRMEtude nouvelle.
	(ancienne suppressionDe: ancienne grillesCotation) executer.
	self assert: (ancienne grilleCotation: 'difficulte') isNil.
	ancienne journal executer: 'Grilles' pendant: [ ancienne ajouterGrillesCotationDe: EbiosRMBaseConnaissances fournie ].
	self assert: (ancienne grillesCotation collect: [ :g | g code ]) asArray equals: #( 'probabilite' 'difficulte' ).
	ancienne journal executer: 'Grilles' pendant: [ ancienne ajouterGrillesCotationDe: EbiosRMBaseConnaissances fournie ].
	self assert: ancienne grillesCotation size equals: 2
]
