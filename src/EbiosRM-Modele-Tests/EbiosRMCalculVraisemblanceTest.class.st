"
I test the likelihood of the operational scenarios (J45, EXI_M4_14, EXI_M4_16): the example of the fiche méthode n° 8 (V3 with the standard method, V2 with the advanced one), OU and ET, missing ratings, the two computations, the grid, long chains and the forced value; the critical points (J46, EXI_M4_17).
"
Class {
	#name : 'EbiosRMCalculVraisemblanceTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude',
		'scenario'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMCalculVraisemblanceTest >> action: unNumero [

	^ scenario actionNumero: unNumero
]

{ #category : 'private' }
EbiosRMCalculVraisemblanceTest >> modifier: unBloc [

	etude journal executer: 'Essai' pendant: unBloc
]

{ #category : 'private' }
EbiosRMCalculVraisemblanceTest >> pr: unRang [

	^ (etude grilleCotation: 'probabilite') niveau: unRang
]

{ #category : 'private' }
EbiosRMCalculVraisemblanceTest >> diff: unRang [

	^ (etude grilleCotation: 'difficulte') niveau: unRang
]

{ #category : 'private' }
EbiosRMCalculVraisemblanceTest >> v: unRang [

	^ (etude echelleDe: 'vraisemblance') niveau: unRang
]

{ #category : 'running' }
EbiosRMCalculVraisemblanceTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier4b.
	scenario := etude scenariosOperationnels first
]

{ #category : 'tests' }
EbiosRMCalculVraisemblanceTest >> testCotesManquantes [
	"A missing rating makes the result unknown, except on an action that leads nowhere."

	| impasse |
	self modifier: [ impasse := scenario ajouter: (EbiosRMActionScenario libelle: 'Impasse') dans: #actions ].
	self assert: scenario vraisemblance texte equals: 'V3'.
	self assert: scenario calcul actionsNonCotees isEmpty.
	self modifier: [ (self action: 2) probabilite: nil ].
	self assert: scenario vraisemblance isNil.
	self assert: scenario calcul actionsNonCotees equals: { (self action: 2) }.
	etude journal annuler.
	self modifier: [ (self action: 2) difficulte: nil ].
	self assert: scenario vraisemblance texte equals: 'V3'.
	etude changerMethodeVraisemblance: 'avancee'.
	self assert: scenario vraisemblance isNil.
	self modifier: [ scenario actions do: [ :a | scenario mener: a aLObjectif: false ] ].
	self assert: scenario vraisemblance isNil
]

{ #category : 'tests' }
EbiosRMCalculVraisemblanceTest >> testEt [
	"With ET, the lowest probability and the highest difficulty of the actions that precede (T46): action 9 needs 3, 4 and 5."

	etude changerMethodeVraisemblance: 'avancee'.
	self modifier: [
		(self action: 9) operateur: #et.
		(self action: 3) difficulte: (self diff: 4) ].
	self assert: scenario calcul voies first probabilite equals: 2.
	self assert: scenario calcul voies first difficulte equals: 4.
	self modifier: [ (self action: 9) operateur: #ou ].
	self assert: scenario calcul voies first probabilite equals: 3.
	self assert: scenario calcul voies first difficulte equals: 3
]

{ #category : 'tests' }
EbiosRMCalculVraisemblanceTest >> testExempleFiche8 [
	"The criterion of J45, and the table of the fiche (p. 7)."

	| calcul |
	self assert: scenario vraisemblance texte equals: 'V3'.
	self assert: scenario calcul probabilite equals: 3.
	etude changerMethodeVraisemblance: 'avancee'.
	calcul := scenario calcul.
	self assert: scenario vraisemblance texte equals: 'V2'.
	self assert: (calcul voies collect: [ :v | { v probabilite. v difficulte. v vraisemblance texte } ]) asArray equals: #( #( 3 3 'V2' ) #( 1 2 'V2' ) #( 2 2 'V2' ) ).
	self assert: calcul difficulte equals: 2.
	"Crossing the global indices mixes two operating modes: V3, the overestimate of which the fiche warns."
	etude changerAlgorithmeVraisemblance: 'global'.
	self assert: scenario vraisemblance texte equals: 'V3'
]

{ #category : 'tests' }
EbiosRMCalculVraisemblanceTest >> testExpresse [

	etude changerMethodeVraisemblance: 'expresse'.
	self assert: scenario vraisemblance isNil.
	self modifier: [
		scenario modes first vraisemblanceDirecte: (self v: 2).
		scenario modes last vraisemblanceDirecte: (self v: 3) ].
	self assert: scenario vraisemblance texte equals: 'V3'.
	self modifier: [ scenario vraisemblanceDirecte: (self v: 1) ].
	self assert: scenario vraisemblance texte equals: 'V1'
]

{ #category : 'tests' }
EbiosRMCalculVraisemblanceTest >> testForcer [
	"EXI_M4_16; the forced value stays through a change of method and through the file."

	| relue |
	scenario forcer: #vraisemblance a: (self v: 4) justification: 'Source très déterminée'.
	self assert: scenario vraisemblance texte equals: 'V4'.
	self assert: scenario vraisemblanceCalculee texte equals: 'V3'.
	etude changerMethodeVraisemblance: 'avancee'.
	self assert: scenario vraisemblance texte equals: 'V4'.
	self assert: (scenario evaluation: #vraisemblance) differeDuCalcul.
	relue := EbiosRMFormatEtude new etudeDepuis: (EbiosRMFormatEtude new texteDe: etude).
	self assert: (relue scenariosOperationnels first evaluation: #vraisemblance) forcee texte equals: 'V4'.
	scenario revenirAuCalcul: #vraisemblance.
	self assert: scenario vraisemblance texte equals: 'V2'
]

{ #category : 'tests' }
EbiosRMCalculVraisemblanceTest >> testGrilleDeCroisement [
	"The grid of the fiche with four levels, then with five; a cell changed, given back, and a level removed."

	| grille |
	grille := [ (4 to: 1 by: -1) collect: [ :p | (1 to: 4) collect: [ :d | (etude vraisemblancePour: p difficulte: d) valeur ] ] ].
	self assert: grille value equals: #( #( 4 3 2 1 ) #( 3 3 2 1 ) #( 3 2 2 1 ) #( 2 2 1 1 ) ).
	etude changerMethodeVraisemblance: 'avancee'.
	etude croiser: (self pr: 3) difficulte: (self diff: 3) donne: (self v: 4).
	self assert: scenario vraisemblance texte equals: 'V4'.
	self assert: etude croisements size equals: 1.
	(etude retraitDe: (self pr: 4)) executerEnReportantSur: (self pr: 3).
	self assert: (EbiosRMControleLiens de: etude) estCorrect.
	etude journal annuler.
	etude croiser: (self pr: 3) difficulte: (self diff: 3) donne: (self v: 2).
	self assert: etude croisements isEmpty.
	self assert: scenario vraisemblance texte equals: 'V2'.
	(etude echelleDe: 'vraisemblance') ajouterNiveau: 'V5'.
	(etude grilleCotation: 'probabilite') ajouterNiveau: 'Pr5'.
	(etude grilleCotation: 'difficulte') ajouterNiveau: 'Diff5'.
	self assert: ((5 to: 1 by: -1) collect: [ :p | (1 to: 5) collect: [ :d | (etude vraisemblancePour: p difficulte: d) valeur - 1 ] ])
		equals: #( #( 4 4 3 2 1 ) #( 4 3 3 2 1 ) #( 3 3 2 2 1 ) #( 2 2 2 1 0 ) #( 1 1 1 0 0 ) )
]

{ #category : 'tests' }
EbiosRMCalculVraisemblanceTest >> testLongueChaine [
	"One level less is proposed when every most likely way is a long chain; applied, it is a forced value with its reason."

	| precedente |
	self assert: scenario calcul voies first longueur equals: 6.
	self assert: scenario calcul niveauPropose isNil.
	self deny: scenario appliquerNiveauPropose.
	self modifier: [
		precedente := self action: 12.
		scenario mener: precedente aLObjectif: false.
		4 timesRepeat: [
			| suivante |
			suivante := scenario ajouter: (EbiosRMActionScenario libelle: 'Étape') dans: #actions.
			suivante probabilite: (self pr: 4).
			scenario predecesseursDe: suivante sont: { precedente }.
			scenario modes first actions: (scenario modes first actions copyWith: suivante).
			precedente := suivante ].
		scenario mener: precedente aLObjectif: true ].
	self assert: scenario calcul voies first longueur equals: 10.
	self assert: scenario vraisemblance texte equals: 'V3'.
	self assert: scenario calcul niveauPropose texte equals: 'V2'.
	self assert: scenario appliquerNiveauPropose.
	self assert: scenario vraisemblance texte equals: 'V2'.
	self assert: ((scenario evaluation: #vraisemblance) justification includesSubstring: '10 actions').
	etude journal annuler.
	"Another way as likely and short: nothing is proposed."
	self modifier: [ (self action: 6) probabilite: (self pr: 3) ].
	self assert: scenario calcul niveauPropose isNil
]

{ #category : 'tests' }
EbiosRMCalculVraisemblanceTest >> testModesEtVoies [
	"An action that reaches the objective outside the operating modes counts; an operating mode that does not reach it, or that skips an action, stops the computation until it is corrected; one without action is still to be entered."

	| calcul |
	etude changerMethodeVraisemblance: 'avancee'.
	self modifier: [
		scenario retirer: scenario modes second de: #modes.
		(self action: 1) difficulte: (self diff: 1).
		(self action: 6)
			probabilite: (self pr: 4);
			difficulte: (self diff: 1) ].
	calcul := scenario calcul.
	self assert: calcul actionsHorsModes equals: { (self action: 6) }.
	self assert: calcul voies last mode isNil.
	self assert: calcul voies last actions equals: { (self action: 1). (self action: 6) }.
	self assert: scenario vraisemblance texte equals: 'V3'.
	self assert: calcul modesIncoherents isEmpty.
	self modifier: [
		scenario modes first actions: { (self action: 9). (self action: 10) }.
		scenario modes last actions: { (self action: 8) } ].
	calcul := scenario calcul.
	self assert: calcul modesIncoherents equals: scenario modes.
	self assert: calcul probabilite isNil.
	self assert: calcul difficulte isNil.
	self assert: calcul voiesMoindreEffort isEmpty.
	self assert: scenario vraisemblance isNil.
	scenario forcer: #vraisemblance a: ((etude echelleDe: 'vraisemblance') niveau: 2) justification: 'Essai'.
	self assert: scenario vraisemblance texte equals: 'V2'.
	scenario revenirAuCalcul: #vraisemblance.
	self modifier: [ scenario modes do: [ :m | m actions: #(  ) ] ].
	self assert: scenario vraisemblance texte equals: 'V3'.
	self modifier: [ scenario modes copy do: [ :m | scenario retirer: m de: #modes ] ].
	self assert: scenario calcul voies size equals: 3
]

{ #category : 'tests' }
EbiosRMCalculVraisemblanceTest >> testPointsCritiques [
	"The criterion of J46. Standard: the operating mode 1, « le plus facile ou faisable étant le rouge » (fiche, p. 6), without action 3, less probable than 4 and 5. Advanced: the three modes are V2, 2 and 3 are the least difficult (p. 7), 3 is the more probable of the two."

	| calcul |
	calcul := scenario calcul.
	self assert: (calcul voiesMoindreEffort collect: [ :v | v mode ]) asArray equals: { scenario modes first }.
	self assert: (scenario texteNumeros: calcul cheminMoindreEffort) equals: '1, 4, 5, 9, 10, 11, 12'.
	self assert: (scenario texteNumeros: calcul actionsCritiques) equals: '4, 5, 10, 11'.
	etude changerMethodeVraisemblance: 'avancee'.
	calcul := scenario calcul.
	self assert: (calcul voiesMoindreEffort collect: [ :v | v mode ]) asArray equals: { scenario modes last }.
	self assert: (scenario texteNumeros: calcul cheminMoindreEffort) equals: '2, 7, 8'.
	self assert: (scenario texteNumeros: calcul actionsCritiques) equals: '4, 5, 11'.
	"With ET, action 3 is needed."
	etude changerMethodeVraisemblance: 'standard'.
	self modifier: [ (self action: 9) operateur: #et ].
	calcul := scenario calcul.
	self assert: calcul voiesMoindreEffort size equals: 2.
	self assert: (scenario texteNumeros: calcul cheminMoindreEffort) equals: '1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 12'.
	"Nothing while a rating is missing; the express method only tells the operating mode."
	self modifier: [ (self action: 6) probabilite: nil ].
	calcul := scenario calcul.
	self assert: calcul voiesMoindreEffort isEmpty.
	self assert: calcul cheminMoindreEffort isEmpty.
	self assert: calcul actionsCritiques isEmpty.
	etude changerMethodeVraisemblance: 'expresse'.
	self modifier: [ scenario modes second vraisemblanceDirecte: (self v: 2) ].
	calcul := scenario calcul.
	self assert: (calcul voiesMoindreEffort collect: [ :v | v mode ]) asArray equals: { scenario modes second }.
	self assert: calcul cheminMoindreEffort isEmpty
]

{ #category : 'tests' }
EbiosRMCalculVraisemblanceTest >> testTableDuGuide [
	"The table of the guide (v1.5, p. 67); the ratings of SO1 also give V3 with the standard method."

	etude := EbiosRMExempleBiotech atelier4.
	self assert: (etude scenariosOperationnels collect: [ :s | s chemin reference , ' ' , s vraisemblance texte ]) asArray equals: #( 'CA1 V3' 'CA2 V2' 'CA3 V4' 'CA4 V2' 'CA5 V1' ).
	self assert: (etude scenariosOperationnels collect: [ :s | s scenarioStrategique reference ]) asArray equals: #( 'SS1' 'SS1' 'SS1' 'SS2' 'SS2' ).
	etude changerMethodeVraisemblance: 'standard'.
	self assert: etude scenariosOperationnels first vraisemblance texte equals: 'V3'.
	self assert: etude scenariosOperationnels second vraisemblance isNil
]

{ #category : 'tests' }
EbiosRMCalculVraisemblanceTest >> testCroisementAvecDesGrillesInegales [
	"Review after J56: five levels of likelihood (V0 to V4) with grids still of four: each grid is read from its own size."

	| etude vraisemblance |
	etude := EbiosRMExempleBiotech atelier4b.
	vraisemblance := etude echelleDe: 'vraisemblance'.
	self assert: (etude vraisemblancePour: 4 difficulte: 4) valeur equals: 1.
	self assert: (etude vraisemblancePour: 1 difficulte: 1) valeur equals: 2.
	etude journal executer: 'Essai' pendant: [ vraisemblance ajouterNiveau: 'Certain' ].
	"One rank higher on the scale, whose first level is V0 now: the same level of the fiche."
	self assert: (etude vraisemblancePour: 4 difficulte: 4) valeur equals: 2.
	self assert: (etude vraisemblancePour: 1 difficulte: 1) valeur equals: 3
]
