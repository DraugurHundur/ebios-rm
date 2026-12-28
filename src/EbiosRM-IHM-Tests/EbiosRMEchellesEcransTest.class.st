"
I test the screens of J22: the editor of the scales, the question asked when a level in use is removed, the field and the column of a value computed or forced.
"
Class {
	#name : 'EbiosRMEchellesEcransTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'etude',
		'gravite',
		'fuite',
		'scenario',
		'fenetres'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'private' }
EbiosRMEchellesEcransTest >> cliquer: unLibelle dans: uneFenetre [

	(uneFenetre buttons detect: [ :each | each label = unLibelle ]) click
]

{ #category : 'private' }
EbiosRMEchellesEcransTest >> g: unRang [

	^ gravite niveau: unRang
]

{ #category : 'private' }
EbiosRMEchellesEcransTest >> ouvrir: unPresenter [

	| fenetre |
	fenetre := unPresenter open.
	fenetres add: fenetre.
	^ fenetre
]

{ #category : 'running' }
EbiosRMEchellesEcransTest >> setUp [

	super setUp.
	fenetres := OrderedCollection new.
	etude := EbiosRMEssaiModeleEtude nouvelle.
	gravite := etude echelleDe: 'gravite'.
	fuite := etude ajouter: (EbiosRMEssaiEvenementRedoute libelle: 'Fuite') dans: #evenements.
	scenario := etude ajouter: (EbiosRMEssaiScenarioStrategique libelle: 'Concurrent') dans: #scenarios.
	etude journal executer: 'Coter' pendant: [
		fuite gravite: (self g: 3).
		scenario evenements: { fuite } ]
]

{ #category : 'running' }
EbiosRMEchellesEcransTest >> tearDown [

	fenetres do: [ :each | each isOpen ifTrue: [ each close ] ].
	(self currentWorld systemWindows select: [ :each | each label asString beginsWith: 'Retirer le niveau' ]) do: [ :each | each delete ].
	super tearDown
]

{ #category : 'tests' }
EbiosRMEchellesEcransTest >> testChampEvalue [
	"The criterion of J22 on screen: force by choosing a level, the value is marked, back to the computation."

	| champ |
	champ := EbiosRMChampEvalue on: scenario.
	champ nom: #gravite choix: [ gravite niveaux ].
	self ouvrir: champ.
	self assert: champ valeur choix identicalTo: (self g: 3).
	self assert: champ etat label equals: 'Calculée'.
	self deny: champ retour isEnabled.
	self deny: champ justification isEnabled.
	champ valeur choisirLibelle: 'G4'.
	self assert: scenario gravite identicalTo: (self g: 4).
	self assert: champ etat label equals: 'Forcée – le calcul donne G3'.
	self assert: champ retour isEnabled.
	self assert: champ justification isEnabled.
	champ justification text: 'Pic d''épidémie'.
	champ justification valider.
	self assert: (scenario evaluation: #gravite) justification equals: 'Pic d''épidémie'.
	self assert: (champ etat help asString includesSubstring: 'Justification : Pic d''épidémie').
	champ retour click.
	self deny: (scenario evaluation: #gravite) estForcee.
	self assert: champ valeur choix identicalTo: (self g: 3).
	self assert: champ etat label equals: 'Calculée'.
	self assert: champ justification text isEmpty.
	"Choosing the computed value forces nothing."
	champ valeur choisirLibelle: 'G3'.
	self deny: (scenario evaluation: #gravite) estForcee.
	etude journal annuler.
	self assert: champ etat label equals: 'Forcée – le calcul donne G3'
]

{ #category : 'tests' }
EbiosRMEchellesEcransTest >> testColonneEvaluation [

	| colonne |
	colonne := EbiosRMColonne title: 'Gravité' evaluation: #gravite.
	self assert: (colonne texteDe: scenario) equals: 'G3'.
	self assert: (colonne displayColor value: scenario) isNil "the colour of the theme".
	scenario forcer: #gravite a: (self g: 4) justification: ''.
	self assert: (colonne texteDe: scenario) equals: 'G4 (forcée)'.
	self assert: (colonne displayColor value: scenario) equals: EbiosRMChampEvalue couleurForcee.
	self assert: (colonne displayBold value: scenario)
]

{ #category : 'tests' }
EbiosRMEchellesEcransTest >> testEditeur [

	| editeur tableau |
	editeur := EbiosRMEditeurEchelles on: etude.
	self ouvrir: editeur.
	tableau := editeur tableau.
	self assert: editeur choixEchelle choix identicalTo: gravite.
	self assert: (tableau items collect: [ :n | n texte ]) asArray equals: #( 'G1' 'G2' 'G3' 'G4' ).
	editeur ajouterNiveau.
	self assert: gravite niveaux size equals: 5.
	self assert: tableau selectedItem identicalTo: (self g: 5).
	self assert: (tableau estEnEdition: (self g: 5) colonne: tableau columns second).
	tableau columns second accepter: 'Maximale' pour: (self g: 5) dans: tableau.
	self assert: (self g: 5) libelle equals: 'Maximale'.
	tableau columns second accepter: '' pour: (self g: 5) dans: tableau.
	self assert: (self g: 5) libelle equals: 'Maximale'.
	self assert: (tableau refusDe: (self g: 5) colonne: tableau columns second) notNil.
	tableau selectItem: (self g: 1).
	editeur deplacer: 1.
	self assert: (self g: 2) libelle equals: 'Mineure'.
	self assert: tableau selectedItem identicalTo: (self g: 2).
	"A level not in use goes at once: Ctrl+Z gives it back."
	editeur retirer: (self g: 5).
	self assert: gravite niveaux size equals: 4.
	editeur choixEchelle choisirLibelle: 'Vraisemblance'.
	self assert: (tableau items collect: [ :n | n texte ]) asArray equals: #( 'V1' 'V2' 'V3' 'V4' )
]

{ #category : 'tests' }
EbiosRMEchellesEcransTest >> testRetraitDUnNiveauUtilise [
	"A controlled change: the question names the uses, offers the nearest level, Annuler changes nothing."

	| editeur fenetre demande |
	scenario forcer: #gravite a: (self g: 4) justification: 'Contexte'.
	editeur := EbiosRMEditeurEchelles on: etude.
	fenetre := editeur retirer: (self g: 4).
	fenetres add: fenetre.
	demande := fenetre presenter.
	self assert: fenetre title equals: 'Retirer le niveau G4 « Critique »'.
	self assert: (demande message includesSubstring: 'le scénario stratégique SS1 « Concurrent » (valeur forcée : elle reviendrait au calcul)').
	self assert: demande report choix identicalTo: (self g: 3).
	self cliquer: 'Annuler' dans: fenetre.
	self assert: gravite niveaux size equals: 4.
	fenetre := editeur retirer: (self g: 3).
	fenetres add: fenetre.
	fenetre presenter report choisirLibelle: 'G2'.
	self cliquer: 'Reporter et retirer' dans: fenetre.
	self assert: gravite niveaux size equals: 3.
	self assert: fuite gravite libelle equals: 'Significative'.
	self assert: (scenario evaluation: #gravite) calculee identicalTo: fuite gravite.
	self assert: scenario gravite libelle equals: 'Critique'
]
