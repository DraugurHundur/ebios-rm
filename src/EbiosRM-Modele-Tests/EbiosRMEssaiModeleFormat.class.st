"
I am the format of EbiosRMEssaiModeleEtude, to test the files of the common model.
"
Class {
	#name : 'EbiosRMEssaiModeleFormat',
	#superclass : 'EbiosRMFormatEtude',
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'accessing' }
EbiosRMEssaiModeleFormat >> types [

	^ {
		  ('Etude' -> EbiosRMEssaiModeleEtude).
		  ('ValeurMetier' -> EbiosRMEssaiValeurMetier).
		  ('BienSupport' -> EbiosRMEssaiBienSupport).
		  ('EvenementRedoute' -> EbiosRMEssaiEvenementRedoute).
		  ('SourceRisque' -> EbiosRMEssaiSourceRisque).
		  ('Couple' -> EbiosRMEssaiCouple).
		  ('Scenario' -> EbiosRMEssaiScenarioStrategique).
		  ('Echelle' -> EbiosRMEchelle).
		  ('Niveau' -> EbiosRMNiveau).
		  ('MiseAJour' -> EbiosRMMiseAJour).
		  ('CategorieSource' -> EbiosRMCategorieSource).
		  ('CategoriePartiePrenante' -> EbiosRMCategoriePartiePrenante).
		  ('Critere' -> EbiosRMCritere).
		  ('ScenarioStrategique' -> EbiosRMScenarioStrategique).
		  ('CheminAttaque' -> EbiosRMCheminAttaque).
		  ('EvenementStrategique' -> EbiosRMEvenementStrategique).
		  ('MesureEcosysteme' -> EbiosRMMesureEcosysteme).
		  ('PhaseAttaque' -> EbiosRMPhaseAttaque).
		  ('CategorieAction' -> EbiosRMCategorieAction).
		  ('ActionElementaire' -> EbiosRMActionElementaire).
		  ('ScenarioOperationnel' -> EbiosRMScenarioOperationnel).
		  ('ActionScenario' -> EbiosRMActionScenario).
		  ('ModeOperatoire' -> EbiosRMModeOperatoire).
		  ('GrilleCotation' -> EbiosRMGrilleCotation).
		  ('ElementCotation' -> EbiosRMElementCotation).
		  ('Croisement' -> EbiosRMCroisement).
		  ('CategorieObjectif' -> EbiosRMCategorieObjectif) } asDictionary
]

{ #category : 'reading' }
EbiosRMEssaiModeleFormat >> accepte: uneValeur pour: unNom dans: unElement [
	"My model is not that of the real studies: their natures do not apply."

	^ true
]

{ #category : 'reading' }
EbiosRMEssaiModeleFormat >> verifierScenarios: uneEtude [
	"My model has no operational scenario."
]
