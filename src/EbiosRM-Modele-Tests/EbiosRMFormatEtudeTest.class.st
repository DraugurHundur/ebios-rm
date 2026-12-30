"
I check that the format of the real study changes only on purpose.
"
Class {
	#name : 'EbiosRMFormatEtudeTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'tests' }
EbiosRMFormatEtudeTest >> testEtudeVide [

	| format etude relue |
	format := EbiosRMFormatEtude new.
	etude := EbiosRMEtude nouvelle.
	etude journal executer: 'Mention' pendant: [ etude mention: 'Diffusion restreinte' ].
	relue := format etudeDepuis: (format texteDe: etude).
	self assert: relue nom equals: 'Nouvelle étude'.
	self assert: relue mention equals: 'Diffusion restreinte'
]

{ #category : 'tests' }
EbiosRMFormatEtudeTest >> testSignatureDuFormat [
	"Fails when the model changes: see the comment of EbiosRMFormatEtude."

	self assert: EbiosRMFormatEtude new signature equals: {
			 ('ActionElementaire' -> #( #reference #libelle #categorie #phase #description #techniques )).
			 ('ActionScenario' -> #( #libelle #actionElementaire #phase #bienSupport #predecesseurs #operateur #description #probabilite #difficulte )).
			 ('BienSupport' -> #( #reference #libelle #description #proprietaire #valeursMetier )).
			 ('CaseStrategie' -> #( #gravite #vraisemblance #strategie )).
			 ('CategorieAction' -> #( #libelle #description #phase )).
			 ('CategorieObjectif' -> #( #libelle #description )).
			 ('CategoriePartiePrenante' -> #( #libelle #description #nature #code )).
			 ('CategorieSource' -> #( #libelle #description )).
			 ('CheminAttaque' -> #( #reference #libelle #description #evenements )).
			 ('Couple' -> #( #reference #libelle #source #categorie #motivation #ressources #activite #pertinenceForcee #justification #priorite #motifChoix #evenements )).
			 ('Critere' -> #( #code #nom #prefixe #niveaux #poids )).
			 ('Croisement' -> #( #probabilite #difficulte #vraisemblance )).
			 ('Echelle' -> #( #code #nom #prefixe #niveaux )).
			 ('ElementCotation' -> #( #libelle #description #theme #categories )).
			 ('EtapePlan' -> #( #mois #intitule #positions )).
			 ('EtapePlanning' -> #( #intitule #date #atelier #commentaire )).
			 ('Etude' -> #( #nom #mention #versionMajeure #versionMineure #misesAJour #releve #echelles #objectifs #cycleStrategique #cycleOperationnel
			    #contraintes #participants #planning #missions #valeursMetier #biensSupports #evenementsRedoutes #referentiels
			    #categoriesSources #categoriesObjectifs #sourcesRisque #couples #categoriesPartiesPrenantes #partiesPrenantes #criteresDangerosite #seuilsDangerosite #scenariosStrategiques #mesuresEcosysteme #phasesAttaque #categoriesActions #actionsElementaires #scenariosOperationnels #methodeVraisemblance #grillesCotation #elementsCotation #algorithmeVraisemblance #croisements #risques #casesStrategie #mesures #cadreSuivi #decoupageRisques #propositions #debutPlan #etapesPlan )).
			 ('EvenementRedoute' -> #( #reference #libelle #valeurMetier #impacts #gravite #justification #nonRetenu #motifNonRetenu )).
			 ('EvenementStrategique' -> #( #reference #libelle #partiePrenante #evenementRedoute )).
			 ('Exigence' -> #( #referentiel #libelle #respectee #justification #detail #sansObjet )).
			 ('GrilleCotation' -> #( #code #nom #prefixe #niveaux )).
			 ('Mesure' -> #( #reference #libelle #categorie #risques #elements #responsable #freins #cout #charge #echeance #priorite #statut #avancement #commentaires #mesureEcosysteme )).
			 ('MesureEcosysteme' -> #( #reference #libelle #partiePrenante #chemins #description )).
			 ('MiseAJour' -> #( #version #cycle #date #modifications #ateliers #activites )).
			 ('Mission' -> #( #reference #libelle #description )).
			 ('ModeOperatoire' -> #( #libelle #description #actions #vraisemblanceDirecte )).
			 ('Niveau' -> #( #echelle #libelle #description #seuil )).
			 ('Participant' -> #( #nom #fonction #roles )).
			 ('PartiePrenante' -> #( #reference #libelle #categorie #description #dependance #penetration #maturite #confiance #justification #dangerositeForcee #critique #dependanceCible
			    #penetrationCible #maturiteCible #confianceCible )).
			 ('PhaseAttaque' -> #( #libelle #description )).
			 ('PositionRisque' -> #( #risque #gravite #vraisemblance )).
			 ('Proposition' -> #( #element #activite )).
			 ('Referentiel' -> #( #reference #libelle #type #exigences #etatForce #justification #detail )).
			 ('Risque' -> #( #reference #libelle #description #scenario #chemin #evenement #graviteDirecte #vraisemblanceDirecte #strategieForcee #strategieJustification #graviteReevaluee #vraisemblanceReevaluee #justificationResiduelle #libelleResiduel #descriptionResiduelle #vulnerabilitesResiduelles #facteursAggravants
			    #suiviResiduel )).
			 ('ScenarioOperationnel' -> #( #reference #libelle #scenarioStrategique #chemin #description #actions #modes #versObjectif #libelleObjectif #vraisemblanceDirecte #vraisemblanceForcee #vraisemblanceJustification )).
			 ('ScenarioStrategique' -> #( #reference #libelle #couple #description #chemins #graviteForcee #graviteJustification #vraisemblanceForcee
			    #vraisemblanceJustification )).
			 ('SourceRisque' -> #( #reference #libelle #categorie #description )).
			 ('ValeurMetier' -> #( #reference #libelle #nature #description #proprietaire #missions )) }
]

{ #category : 'tests' }
EbiosRMFormatEtudeTest >> testActionsEnBoucle [
	"Review after J56: an action that comes after itself, in a file changed by hand, made the likelihood run for ever."

	| format etude scenario texte |
	format := EbiosRMFormatEtude new.
	#( #( 11 12 ) #( 5 5 ) ) do: [ :cas |
		etude := EbiosRMExempleBiotech atelier4b.
		scenario := etude scenariosOperationnels first.
		etude journal executer: 'Boucle' pendant: [ (scenario actionNumero: cas first) predecesseurs: { (scenario actionNumero: cas second) } ].
		texte := format texteDe: etude.
		self should: [ format etudeDepuis: texte ] raise: EbiosRMFichierIllisible ].
	"An action of another scenario."
	etude := EbiosRMExempleBiotech atelier4.
	etude journal executer: 'Ailleurs' pendant: [
		etude scenariosOperationnels second
			ajouter: ((EbiosRMModeOperatoire libelle: 'Ailleurs') actions: { etude scenariosOperationnels first actions first }; yourself)
			dans: #modes ].
	texte := format texteDe: etude.
	self should: [ format etudeDepuis: texte ] raise: EbiosRMFichierIllisible
]

{ #category : 'tests' }
EbiosRMFormatEtudeTest >> testRetirerUnNiveauDUneCase [
	"Review after J56: the study saved after that could not be opened again. Without or with another level to take the uses."

	| format etude gravite niveau relue |
	format := EbiosRMFormatEtude new.
	#( false true ) do: [ :report |
		etude := EbiosRMExempleBiotech atelier5.
		gravite := etude echelleDe: 'gravite'.
		niveau := gravite niveau: 4.
		etude donner: EbiosRMStrategie acceptable aLaCaseGravite: niveau vraisemblance: ((etude echelleDe: 'vraisemblance') niveau: 4).
		self assert: (etude retraitDe: niveau) estUtilise.
		report
			ifTrue: [ (etude retraitDe: niveau) executerEnReportantSur: (gravite niveau: 3) ]
			ifFalse: [ (etude retraitDe: niveau) executer ].
		self assert: etude casesStrategie isEmpty.
		self assert: gravite niveaux size equals: 3.
		relue := format etudeDepuis: (format texteDe: etude).
		self assert: (relue echelleDe: 'gravite') niveaux size equals: 3.
		etude journal annuler.
		self assert: etude casesStrategie size equals: 1.
		self assert: (gravite niveau: 4) identicalTo: niveau ]
]
