"
I am the format of the files of EBIOS RM studies (see docs/format-fichier.md).

The schema 1 is that of the version 1.0, the schema 2 that of the version 1.1 (#propositions, J71), the schema 3 that of the version 1.2 (feared events left out, J74): it may still change until this version is delivered. A schema delivered does not change any more (J58): every change of #signature needs a new schema and its migration, see EbiosRMFormat. outils/essai-format.sh opens a study of each schema, kept for ever.
"
Class {
	#name : 'EbiosRMFormatEtude',
	#superclass : 'EbiosRMFormat',
	#instVars : [
		'natures',
		'naturesParClasse'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'accessing' }
EbiosRMFormatEtude >> schemaCourant [

	^ 3
]

{ #category : 'accessing' }
EbiosRMFormatEtude >> types [

	^ {
		  ('Etude' -> EbiosRMEtude).
		  ('MiseAJour' -> EbiosRMMiseAJour).
		  ('Echelle' -> EbiosRMEchelle).
		  ('Niveau' -> EbiosRMNiveau).
		  ('Participant' -> EbiosRMParticipant).
		  ('EtapePlanning' -> EbiosRMEtapePlanning).
		  ('Mission' -> EbiosRMMission).
		  ('ValeurMetier' -> EbiosRMValeurMetier).
		  ('BienSupport' -> EbiosRMBienSupport).
		  ('EvenementRedoute' -> EbiosRMEvenementRedoute).
		  ('Referentiel' -> EbiosRMReferentiel).
		  ('Exigence' -> EbiosRMExigence).
		  ('CategorieSource' -> EbiosRMCategorieSource).
		  ('CategorieObjectif' -> EbiosRMCategorieObjectif).
		  ('SourceRisque' -> EbiosRMSourceRisque).
		  ('Couple' -> EbiosRMCouple).
		  ('CategoriePartiePrenante' -> EbiosRMCategoriePartiePrenante).
		  ('PartiePrenante' -> EbiosRMPartiePrenante).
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
		  ('Risque' -> EbiosRMRisque).
		  ('CaseStrategie' -> EbiosRMCaseStrategie).
		  ('Mesure' -> EbiosRMMesure).
		  ('Proposition' -> EbiosRMProposition).
		  ('EtapePlan' -> EbiosRMEtapePlan).
		  ('PositionRisque' -> EbiosRMPositionRisque) } asDictionary
]

{ #category : 'reading' }
EbiosRMFormatEtude >> accepte: uneValeur pour: unNom dans: unElement [
	"The nature of the attribute (#natures), a text by default. A value may be missing, except where the rest cannot do without it (#obligatoires)."

	| nature obligatoire paire |
	paire := (self naturesDe: unElement class) at: unNom.
	nature := paire key.
	obligatoire := paire value.
	uneValeur ifNil: [ ^ obligatoire not ].
	(unNom = #code and: [ unElement isKindOf: EbiosRMCritere ]) ifTrue: [ "It names the attribute of the stakeholders."
		^ EbiosRMCritere codes includes: uneValeur ].
	(#( #strategie #strategieForcee ) includes: unNom) ifTrue: [ ^ EbiosRMStrategie toutes includes: uneValeur ].
	nature isArray ifTrue: [ "A list: the nature of its items, and their number if it is fixed."
		^ uneValeur isArray and: [
			  (nature size = 1 or: [ uneValeur size = nature second ]) and: [
				  uneValeur allSatisfy: [ :x | (x isNil and: [ nature first = #texte ]) or: [ self valeur: x estDeNature: nature first ] ] ] ] ].
	^ self valeur: uneValeur estDeNature: nature
]

{ #category : 'reading' }
EbiosRMFormatEtude >> valeur: uneValeur estDeNature: uneNature [

	uneNature isClass ifTrue: [ ^ uneValeur isKindOf: uneNature ].
	uneNature = #texte ifTrue: [ ^ uneValeur isString ].
	uneNature = #nombre ifTrue: [ ^ uneValeur isNumber ].
	uneNature = #entier ifTrue: [ ^ uneValeur isInteger ].
	uneNature = #booleen ifTrue: [ ^ uneValeur isKindOf: Boolean ].
	uneNature = #date ifTrue: [ ^ uneValeur isKindOf: Date ].
	"#echeance: a number of months, or a date."
	^ uneValeur isInteger or: [ uneValeur isKindOf: Date ]
]

{ #category : 'reading' }
EbiosRMFormatEtude >> obligatoires [
	"The attributes that the application always fills, and that the pages rely on. Never a link that the removal of its target empties: the study would not open again (a level of a cell of the maps, until the review after J56)."

	^ #( 'reference' 'versionMajeure' 'versionMineure' 'niveaux' 'prefixe' 'Critere code' 'Echelle code' 'GrilleCotation code' 'Critere nom' 'Echelle nom' 'GrilleCotation nom' 'roles' 'cycle' 'version' 'Niveau echelle' 'Exigence referentiel' 'CaseStrategie strategie' 'Proposition element' 'Proposition activite' 'EtapePlan mois' )
]

{ #category : 'reading' }
EbiosRMFormatEtude >> natures [
	"Attribute, or type and attribute, -> its nature: a class of elements (a link), a symbol, or an Array for a list. What is not here is a text. EbiosRMFormatEtudeTest>>#testFichiersAbimes fails when a new attribute is forgotten and matters."

	^ natures ifNil: [
		  natures := {
			             ('missions' -> { EbiosRMMission }).
			             ('valeursMetier' -> { EbiosRMValeurMetier }).
			             ('biensSupports' -> { EbiosRMBienSupport }).
			             ('evenementsRedoutes' -> { EbiosRMEvenementRedoute }).
			             ('referentiels' -> { EbiosRMReferentiel }).
			             ('exigences' -> { EbiosRMExigence }).
			             ('participants' -> { EbiosRMParticipant }).
			             ('planning' -> { EbiosRMEtapePlanning }).
			             ('echelles' -> { EbiosRMEchelle }).
			             ('misesAJour' -> { EbiosRMMiseAJour }).
			             ('categoriesSources' -> { EbiosRMCategorieSource }).
			             ('categoriesObjectifs' -> { EbiosRMCategorieObjectif }).
			             ('sourcesRisque' -> { EbiosRMSourceRisque }).
			             ('couples' -> { EbiosRMCouple }).
			             ('categoriesPartiesPrenantes' -> { EbiosRMCategoriePartiePrenante }).
			             ('partiesPrenantes' -> { EbiosRMPartiePrenante }).
			             ('criteresDangerosite' -> { EbiosRMCritere }).
			             ('scenariosStrategiques' -> { EbiosRMScenarioStrategique }).
			             ('chemins' -> { EbiosRMCheminAttaque }).
			             ('mesuresEcosysteme' -> { EbiosRMMesureEcosysteme }).
			             ('phasesAttaque' -> { EbiosRMPhaseAttaque }).
			             ('categoriesActions' -> { EbiosRMCategorieAction }).
			             ('categories' -> { EbiosRMCategorieAction }).
			             ('actionsElementaires' -> { EbiosRMActionElementaire }).
			             ('scenariosOperationnels' -> { EbiosRMScenarioOperationnel }).
			             ('grillesCotation' -> { EbiosRMGrilleCotation }).
			             ('elementsCotation' -> { EbiosRMElementCotation }).
			             ('croisements' -> { EbiosRMCroisement }).
			             ('risques' -> { EbiosRMRisque }).
			             ('casesStrategie' -> { EbiosRMCaseStrategie }).
			             ('mesures' -> { EbiosRMMesure }).
			             ('niveaux' -> { EbiosRMNiveau }).
			             ('actions' -> { EbiosRMActionScenario }).
			             ('predecesseurs' -> { EbiosRMActionScenario }).
			             ('versObjectif' -> { EbiosRMActionScenario }).
			             ('modes' -> { EbiosRMModeOperatoire }).
			             ('elements' -> { EbiosRMObjet }).
			             ('propositions' -> { EbiosRMProposition }).
			             ('etapesPlan' -> { EbiosRMEtapePlan }).
			             ('positions' -> { EbiosRMPositionRisque }).
			             ('PositionRisque risque' -> EbiosRMRisque).
			             ('mois' -> #entier).
			             ('debutPlan' -> #date).
			             ('Proposition element' -> EbiosRMElement).
			             ('Couple evenements' -> { EbiosRMEvenementRedoute }).
			             ('CheminAttaque evenements' -> { EbiosRMEvenementStrategique }).
			             ('releve' -> #( #texte )).
			             ('impacts' -> #( #texte )).
			             ('techniques' -> #( #texte )).
			             ('activites' -> #( #texte )).
			             ('ateliers' -> #( #entier )).
			             ('roles' -> #( #texte 5 )).
			             ('seuilsDangerosite' -> #( #nombre 3 )).
			             ('Niveau echelle' -> EbiosRMEchelle).
			             ('Exigence referentiel' -> EbiosRMReferentiel).
			             ('valeurMetier' -> EbiosRMValeurMetier).
			             ('source' -> EbiosRMSourceRisque).
			             ('couple' -> EbiosRMCouple).
			             ('scenarioStrategique' -> EbiosRMScenarioStrategique).
			             ('scenario' -> EbiosRMScenarioStrategique).
			             ('chemin' -> EbiosRMCheminAttaque).
			             ('evenement' -> EbiosRMEvenementRedoute).
			             ('evenementRedoute' -> EbiosRMEvenementRedoute).
			             ('partiePrenante' -> EbiosRMPartiePrenante).
			             ('mesureEcosysteme' -> EbiosRMMesureEcosysteme).
			             ('actionElementaire' -> EbiosRMActionElementaire).
			             ('bienSupport' -> EbiosRMBienSupport).
			             ('phase' -> EbiosRMPhaseAttaque).
			             ('ActionElementaire categorie' -> EbiosRMCategorieAction).
			             ('Couple categorie' -> EbiosRMCategorieObjectif).
			             ('PartiePrenante categorie' -> EbiosRMCategoriePartiePrenante).
			             ('SourceRisque categorie' -> EbiosRMCategorieSource).
			             ('dangerositeForcee' -> #nombre).
			             ('poids' -> #nombre).
			             ('seuil' -> #nombre).
			             ('charge' -> #nombre).
			             ('avancement' -> #nombre).
			             ('atelier' -> #entier).
			             ('versionMajeure' -> #entier).
			             ('versionMineure' -> #entier).
			             ('cycleStrategique' -> #entier).
			             ('cycleOperationnel' -> #entier).
			             ('respectee' -> #booleen).
			             ('sansObjet' -> #booleen).
			             ('critique' -> #booleen).
			             ('nonRetenu' -> #booleen).
			             ('date' -> #date).
			             ('echeance' -> #echeance) } , (#( 'gravite' 'vraisemblance' 'probabilite' 'difficulte' 'graviteForcee' 'vraisemblanceForcee' 'vraisemblanceDirecte' 'graviteDirecte'
			              'graviteReevaluee' 'vraisemblanceReevaluee' 'dependance' 'penetration' 'maturite' 'confiance' 'dependanceCible' 'penetrationCible' 'maturiteCible' 'confianceCible' ) collect: [ :nom |
			              nom -> EbiosRMNiveau ]).
		  natures := natures asDictionary ]
]

{ #category : 'reading' }
EbiosRMFormatEtude >> naturesDe: uneClasse [
	"Name of the attribute -> (its nature -> whether it is required), worked out once for each class: a study has ten thousand values to check."

	naturesParClasse ifNil: [ naturesParClasse := IdentityDictionary new ].
	^ naturesParClasse at: uneClasse ifAbsentPut: [
		  | type |
		  type := self types keyAtIdentityValue: uneClasse.
		  (uneClasse attributs collect: [ :a |
			   | long |
			   long := type , ' ' , a name.
			   a name -> ((self natures at: long ifAbsent: [ self natures at: a name asString ifAbsent: [ #texte ] ]) -> ((self obligatoires includes: long) or: [ self obligatoires includes: a name asString ])) ])
			  asDictionary ]
]

{ #category : 'reading' }
EbiosRMFormatEtude >> etudeDepuisDonnees: donnees [
	"The values are right one by one; the actions must also follow each other without loop, inside their scenario: the likelihood would be computed for ever."

	| etude |
	etude := super etudeDepuisDonnees: donnees.
	self verifierScenarios: etude.
	^ etude
]

{ #category : 'reading' }
EbiosRMFormatEtude >> verifierScenarios: uneEtude [

	uneEtude scenariosOperationnels do: [ :s |
		| restantes libres |
		{ s versObjectif } , (s modes collect: [ :m | m actions ]) , (s actions collect: [ :a | a predecesseurs ]) do: [ :liees |
			(liees allSatisfy: [ :a | s actions identityIncludes: a ]) ifFalse: [ self illisible: 'action d''un autre scénario dans ' , s reference ] ].
		"Take away the actions that nothing left precedes: a loop never goes."
		restantes := s actions asIdentitySet.
		[
		libres := restantes reject: [ :a | a predecesseurs anySatisfy: [ :p | restantes includes: p ] ].
		libres isEmpty ] whileFalse: [ restantes removeAll: libres ].
		restantes ifNotEmpty: [ self illisible: 'actions en boucle dans ' , s reference ] ]
]

{ #category : 'migrations' }
EbiosRMFormatEtude >> migrerDepuis1: donnees [
	"Version 1.1: the marks of what a robot proposed."

	((donnees at: 'elements') detect: [ :e | (e at: 'type') = 'Etude' ]) at: 'attributs' ifPresent: [ :a | a at: 'propositions' put: #(  ) ]
]

{ #category : 'migrations' }
EbiosRMFormatEtude >> migrerDepuis2: donnees [
	"Version 1.2: the feared events left out (every one was kept), the source of a baseline, the text of a requirement and whether it applies, the techniques of an elementary action, and the steps of the treatment plan."

	(donnees at: 'elements') do: [ :e |
		(e at: 'type') = 'Etude' ifTrue: [
			e at: 'attributs' ifPresent: [ :a |
				a
					at: 'debutPlan' put: nil;
					at: 'etapesPlan' put: #(  ) ] ].
		(#( 'Referentiel' 'Exigence' ) includes: (e at: 'type')) ifTrue: [ e at: 'attributs' ifPresent: [ :a | a at: 'detail' put: nil ] ].
		(e at: 'type') = 'Exigence' ifTrue: [ e at: 'attributs' ifPresent: [ :a | a at: 'sansObjet' put: nil ] ].
		(e at: 'type') = 'ActionElementaire' ifTrue: [ e at: 'attributs' ifPresent: [ :a | a at: 'techniques' put: nil ] ].
		(e at: 'type') = 'EvenementRedoute' ifTrue: [
			e at: 'attributs' ifPresent: [ :a |
				a
					at: 'nonRetenu' put: nil;
					at: 'motifNonRetenu' put: nil ] ] ]
]
