"
I test the scales of the study and the computed or forced values (J22).
"
Class {
	#name : 'EbiosRMEchellesTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude',
		'gravite',
		'fuite',
		'arret',
		'scenario'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMEchellesTest >> g: unRang [

	^ gravite niveau: unRang
]

{ #category : 'running' }
EbiosRMEchellesTest >> setUp [

	super setUp.
	etude := EbiosRMEssaiModeleEtude nouvelle.
	gravite := etude echelleDe: 'gravite'.
	fuite := etude ajouter: (EbiosRMEssaiEvenementRedoute libelle: 'Fuite') dans: #evenements.
	arret := etude ajouter: (EbiosRMEssaiEvenementRedoute libelle: 'Arrêt') dans: #evenements.
	scenario := etude ajouter: (EbiosRMEssaiScenarioStrategique libelle: 'Concurrent') dans: #scenarios.
	etude journal executer: 'Coter' pendant: [
		fuite gravite: (self g: 3).
		arret gravite: (self g: 2).
		scenario evenements: { fuite. arret } ]
]

{ #category : 'tests' }
EbiosRMEchellesTest >> testAjouterEtDeplacerUnNiveau [
	"The elements keep the level they chose; its number follows its place."

	| maximale |
	maximale := gravite ajouterNiveau: 'Maximale'.
	self assert: maximale texte equals: 'G5'.
	self assert: etude journal libelleAnnuler equals: 'Ajouter un niveau à l''échelle « Gravité »'.
	self assert: (gravite deplacer: maximale de: -1).
	self assert: maximale texte equals: 'G4'.
	self assert: (self g: 5) libelle equals: 'Critique'.
	self deny: (gravite deplacer: (self g: 5) de: 1).
	self assert: (gravite deplacer: (self g: 3) de: -1).
	self assert: fuite gravite libelle equals: 'Grave'.
	self assert: fuite gravite texte equals: 'G2'.
	"Significative is now above Grave: the highest severity follows the order of the scale."
	self assert: scenario gravite identicalTo: arret gravite.
	self assert: scenario gravite texte equals: 'G3'.
	etude journal annuler; annuler; annuler.
	self assert: gravite niveaux size equals: 4.
	self assert: fuite gravite texte equals: 'G3'
]

{ #category : 'tests' }
EbiosRMEchellesTest >> testEchellesDuGuide [

	| vraisemblance |
	self assert: (gravite niveaux collect: [ :each | each titre ]) asArray equals: #( 'G1 – Mineure' 'G2 – Significative' 'G3 – Grave' 'G4 – Critique' ).
	self assert: ((self g: 4) description beginsWith: 'Incapacité pour la société').
	vraisemblance := etude echelleDe: 'vraisemblance'.
	self assert: (vraisemblance niveaux collect: [ :each | each titre ]) asArray
		equals: #( 'V1 – Peu vraisemblable' 'V2 – Vraisemblable' 'V3 – Très vraisemblable' 'V4 – Quasi certain' ).
	self assert: (etude echelleDe: 'autre') isNil
]

{ #category : 'tests' }
EbiosRMEchellesTest >> testEnregistrerPuisRelire [

	| relue scenarioRelu |
	etude journal executer: 'Renommer' pendant: [ (self g: 4) libelle: 'Vitale' ].
	scenario forcer: #gravite a: (self g: 4) justification: 'Pic d''épidémie'.
	relue := EbiosRMEssaiModeleFormat new etudeDepuis: (EbiosRMEssaiModeleFormat new texteDe: etude).
	scenarioRelu := relue scenarios first.
	self assert: ((relue echelleDe: 'gravite') niveau: 4) libelle equals: 'Vitale'.
	self assert: (scenarioRelu evaluation: #gravite) estForcee.
	self assert: scenarioRelu gravite identicalTo: ((relue echelleDe: 'gravite') niveau: 4).
	self assert: (scenarioRelu evaluation: #gravite) calculee identicalTo: ((relue echelleDe: 'gravite') niveau: 3).
	self assert: (scenarioRelu evaluation: #gravite) justification equals: 'Pic d''épidémie'
]

{ #category : 'tests' }
EbiosRMEchellesTest >> testForcerPuisRevenirAuCalcul [
	"The criterion of J22."

	| evaluation |
	evaluation := scenario evaluation: #gravite.
	self deny: evaluation estForcee.
	self assert: evaluation valeur identicalTo: (self g: 3).
	self assert: evaluation texte equals: 'G3'.
	scenario forcer: #gravite a: (self g: 4) justification: 'Pic d''épidémie'.
	self assert: etude journal libelleAnnuler equals: 'Forcer la gravité'.
	evaluation := scenario evaluation: #gravite.
	self assert: evaluation estForcee.
	self assert: evaluation differeDuCalcul.
	self assert: scenario gravite identicalTo: (self g: 4).
	self assert: evaluation texte equals: 'G4 (forcée)'.
	self assert: evaluation explication equals: 'Valeur forcée ; le calcul donne G3.' , String cr , 'Justification : Pic d''épidémie'.
	"The computation goes on behind the forced value."
	etude journal executer: 'Coter' pendant: [ arret gravite: (self g: 4) ].
	self assert: scenario gravite identicalTo: (self g: 4).
	self deny: (scenario evaluation: #gravite) differeDuCalcul.
	etude journal executer: 'Coter' pendant: [ arret gravite: (self g: 1) ].
	scenario revenirAuCalcul: #gravite.
	self assert: etude journal libelleAnnuler equals: 'Revenir au calcul de la gravité'.
	self deny: (scenario evaluation: #gravite) estForcee.
	self assert: scenario gravite identicalTo: (self g: 3).
	self assert: (scenario evaluation: #gravite) justification isNil.
	etude journal annuler.
	self assert: scenario gravite identicalTo: (self g: 4).
	self assert: (scenario evaluation: #gravite) justification equals: 'Pic d''épidémie'
]

{ #category : 'tests' }
EbiosRMEchellesTest >> testRetirerUnNiveauEnReportant [
	"A controlled change: the uses of the level move to another one, as one action."

	| retrait |
	scenario forcer: #gravite a: (self g: 2) justification: 'Contexte'.
	retrait := etude retraitDe: (self g: 2).
	self assert: retrait estUtilise.
	self assert: (retrait utilisations collect: [ :each | each key ]) asSet equals: (Set with: arret with: scenario).
	self assert: retrait reportsPossibles equals: { self g: 1. self g: 3. self g: 4 }.
	self assert: (retrait avertissement includesSubstring: 'retire le lien depuis').
	retrait executerEnReportantSur: (self g: 1).
	self assert: gravite niveaux size equals: 3.
	self assert: arret gravite texte equals: 'G1'.
	self assert: fuite gravite texte equals: 'G2'.
	self assert: fuite gravite libelle equals: 'Grave'.
	self assert: scenario gravite identicalTo: (self g: 1).
	self assert: etude journal libelleAnnuler equals: 'Retirer le niveau G2 « Significative », remplacé par G1'.
	self assert: (EbiosRMControleLiens de: etude) estCorrect.
	etude journal annuler.
	self assert: gravite niveaux size equals: 4.
	self assert: arret gravite texte equals: 'G2'.
	self assert: (scenario evaluation: #gravite) forcee identicalTo: (self g: 2)
]

{ #category : 'tests' }
EbiosRMEchellesTest >> testRetirerUnNiveauSansReporter [
	"Without moving, the uses lose their value: a forced value goes back to the computation."

	| retrait |
	scenario forcer: #gravite a: (self g: 4) justification: 'Contexte'.
	retrait := etude retraitDe: (self g: 4).
	retrait executer.
	self deny: (scenario evaluation: #gravite) estForcee.
	self assert: scenario gravite texte equals: 'G3'.
	retrait := etude retraitDe: (self g: 3).
	retrait executer.
	self assert: fuite gravite isNil.
	self assert: scenario gravite identicalTo: (self g: 2).
	self deny: (etude retraitDe: (self g: 1)) estUtilise.
	(etude retraitDe: (self g: 1)) executer.
	self deny: (etude retraitDe: (self g: 1)) estPossible.
	self should: [ (etude retraitDe: (self g: 1)) executer ] raise: Error.
	self assert: gravite niveaux size equals: 1
]
