"
I describe a file that fills several tables of a study at once, with the links between their elements (J66; docs/format-fichier.md). EbiosRMImportLie reads such a file, EbiosRMExportLie writes one: both follow me, so what one writes the other reads.

	(EbiosRMSchemaLie pour: etude) sections.	""""names of the lists, each after those it refers to""""
	(EbiosRMSchemaLie pour: etude) type: #couples.

The lists of the knowledge base (#sectionsBase: categories, phases, elementary actions, help to rate) can be read from such a file (J72), but are not exported to one: a base has its own file (EbiosRMBaseConnaissances). The scales, criteria and grids are not in it.
"
Class {
	#name : 'EbiosRMSchemaLie',
	#superclass : 'Object',
	#instVars : [
		'etude',
		'types'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMSchemaLie class >> pour: uneEtude [

	^ self new setEtude: uneEtude
]

{ #category : 'accessing' }
EbiosRMSchemaLie class >> sections [

	"The lists of the study that a file may hold. A list comes after those that its links designate."

	^ #( #participants #planning #missions #valeursMetier #biensSupports #evenementsRedoutes #referentiels #sourcesRisque #couples #partiesPrenantes
	     #scenariosStrategiques #mesuresEcosysteme #scenariosOperationnels #risques #mesures #etapesPlan )
]

{ #category : 'initialization' }
EbiosRMSchemaLie >> setEtude: uneEtude [

	etude := uneEtude.
	types := Dictionary new.
	self definirAtelier1; definirAtelier2; definirAtelier3; definirAtelier4; definirAtelier5
]

{ #category : 'accessing' }
EbiosRMSchemaLie >> type: unSymbole [

	^ types at: unSymbole
]

{ #category : 'accessing' }
EbiosRMSchemaLie >> cadre [

	"The fields of the study itself: the frame (1a), the choices of workshops 4 and 5, the start of the plan (5c), the follow-up (5d)."

	^ {
		  (self texte: 'objectifs').
		  (self texte: 'contraintes').
		  (self champ: 'cycleStrategique' regle: (EbiosRMRegleSaisie entierDe: 1 a: 240)).
		  (self champ: 'cycleOperationnel' regle: (EbiosRMRegleSaisie entierDe: 1 a: 240)).
		  (self champ: 'methodeVraisemblance' parmi: (EbiosRMEtude methodesVraisemblance collect: [ :p | p key ])).
		  (self champ: 'algorithmeVraisemblance' parmi: (EbiosRMEtude algorithmesVraisemblance collect: [ :p | p key ])).
		  (self champ: 'decoupageRisques' parmi: (EbiosRMEtude decoupagesRisques collect: [ :p | p key ])).
		  (self texte: 'cadreSuivi').
		  (self champ: 'debutPlan' regle: EbiosRMRegleSaisie date) }
]

{ #category : 'defining' }
EbiosRMSchemaLie >> definirAtelier1 [

	(self type: #participants classe: EbiosRMParticipant candidats: [ etude participants ] champs: {
			 self libelle: 'nom'.
			 self texte: 'fonction'.
			 (EbiosRMChampLie nom: 'roles' genre: #roles vers: nil) }) attributNom: #nom.
	(self type: #planning classe: EbiosRMEtapePlanning candidats: [ etude planning ] champs: {
			 self libelle: 'intitule'.
			 (self champ: 'date' regle: EbiosRMRegleSaisie date).
			 (self champ: 'atelier' regle: (EbiosRMRegleSaisie entierDe: 1 a: 5)).
			 self texte: 'commentaire' }) attributNom: #intitule.
	self type: #missions classe: EbiosRMMission candidats: [ etude missions ] champs: {
			self libelle.
			self texte: 'description' }.
	self type: #valeursMetier classe: EbiosRMValeurMetier candidats: [ etude valeursMetier ] champs: {
			self libelle.
			(self champ: 'nature' parmi: EbiosRMValeurMetier natures).
			self texte: 'description'.
			self texte: 'proprietaire'.
			(self champ: 'missions' liens: #missions) }.
	self type: #biensSupports classe: EbiosRMBienSupport candidats: [ etude biensSupports ] champs: {
			self libelle.
			self texte: 'description'.
			self texte: 'proprietaire'.
			(self champ: 'valeursMetier' liens: #valeursMetier) }.
	self type: #evenementsRedoutes classe: EbiosRMEvenementRedoute candidats: [ etude evenementsRedoutes ] champs: {
			self libelle.
			(self champ: 'valeurMetier' lien: #valeursMetier).
			(EbiosRMChampLie nom: 'impacts' textes: (EbiosRMRegleSaisie texteParmi: EbiosRMEvenementRedoute typesImpacts)).
			(self champ: 'gravite' niveau: 'gravite').
			self texte: 'justification'.
			(self champ: 'nonRetenu' regle: EbiosRMRegleSaisie ouiNon) convertir: [ :v | v ifTrue: [ true ] ifFalse: [ nil ] ]; yourself.
			self texte: 'motifNonRetenu' }.
	self type: #referentiels classe: EbiosRMReferentiel candidats: [ etude referentiels ] champs: {
			self libelle.
			(self champ: 'type' regle: (EbiosRMRegleSaisie texteParmi: EbiosRMReferentiel types)).
			(self champ: 'etat' parmi: EbiosRMReferentiel etats) attribut: #etatForce; yourself.
			self texte: 'justification'.
			self texte: 'detail'.
			(EbiosRMChampLie nom: 'exigences' genre: #composants vers: #exigences) }.
	self type: #exigences classe: EbiosRMExigence candidats: [ #(  ) ] champs: {
			self libelle.
			(self champ: 'respectee' regle: EbiosRMRegleSaisie ouiNon).
			(self champ: 'sansObjet' regle: EbiosRMRegleSaisie ouiNon) convertir: [ :v | v ifTrue: [ true ] ifFalse: [ nil ] ]; yourself.
			self texte: 'justification'.
			self texte: 'detail' }
]

{ #category : 'defining' }
EbiosRMSchemaLie >> definirAtelier2 [

	| niveaux |
	niveaux := EbiosRMCouple niveaux.
	self type: #categoriesSources classe: EbiosRMCategorieSource candidats: [ etude categoriesSources ] champs: self champsCategorie.
	self type: #categoriesObjectifs classe: EbiosRMCategorieObjectif candidats: [ etude categoriesObjectifs ] champs: self champsCategorie.
	self type: #sourcesRisque classe: EbiosRMSourceRisque candidats: [ etude sourcesRisque ] champs: {
			self libelle.
			(self champ: 'categorie' lien: #categoriesSources).
			self texte: 'description' }.
	self type: #couples classe: EbiosRMCouple candidats: [ etude couples ] champs: {
			(self champ: 'source' lien: #sourcesRisque).
			self libelle.
			(self champ: 'categorie' lien: #categoriesObjectifs).
			(self champ: 'motivation' parmi: niveaux).
			(self champ: 'ressources' parmi: niveaux).
			(self champ: 'activite' parmi: niveaux).
			(self champ: 'pertinence' parmi: EbiosRMCouple pertinences) attribut: #pertinenceForcee; yourself.
			self texte: 'justification'.
			(self champ: 'priorite' parmi: EbiosRMCouple priorites).
			self texte: 'motifChoix'.
			(self champ: 'evenements' liens: #evenementsRedoutes) }
]

{ #category : 'defining' }
EbiosRMSchemaLie >> definirAtelier3 [

	| niveaux |
	niveaux := OrderedCollection new.
	#( 'dependance' 'penetration' 'maturite' 'confiance' ) do: [ :code |
		niveaux add: (self champ: code critere: code).
		niveaux add: (self champ: code , 'Cible' critere: code) ].
	self type: #categoriesPartiesPrenantes classe: EbiosRMCategoriePartiePrenante candidats: [ etude categoriesPartiesPrenantes ] champs: self champsCategorie , {
			 (self champ: 'nature' parmi: EbiosRMCategoriePartiePrenante natures).
			 (self champ: 'code' regle: EbiosRMRegleSaisie codeReference) }.
	self type: #partiesPrenantes classe: EbiosRMPartiePrenante candidats: [ etude partiesPrenantes ] champs: {
			self libelle.
			(self champ: 'categorie' lien: #categoriesPartiesPrenantes).
			self texte: 'description' } , niveaux asArray , {
			(self champ: 'dangerosite' regle: (EbiosRMRegleSaisie decimalDe: 0 a: 1000)) attribut: #dangerositeForcee; yourself.
			self texte: 'justification'.
			(self champ: 'critique' regle: EbiosRMRegleSaisie ouiNon) convertir: [ :v | v ifTrue: [ true ] ifFalse: [ nil ] ]; yourself }.
	self type: #scenariosStrategiques classe: EbiosRMScenarioStrategique candidats: [ etude scenariosStrategiques ] champs: {
			self libelle.
			(self champ: 'couple' lien: #couples).
			self texte: 'description'.
			(EbiosRMChampLie nom: 'chemins' genre: #composants vers: #chemins).
			(self champ: 'gravite' niveau: 'gravite') attribut: #graviteForcee; yourself.
			self texte: 'graviteJustification'.
			(self champ: 'vraisemblance' niveau: 'vraisemblance') attribut: #vraisemblanceForcee; yourself.
			self texte: 'vraisemblanceJustification' }.
	self type: #chemins classe: EbiosRMCheminAttaque candidats: [ etude cheminsAttaque ] champs: {
			self libelle.
			self texte: 'description'.
			(EbiosRMChampLie nom: 'evenements' genre: #composants vers: #evenements) }.
	self type: #evenements classe: EbiosRMEvenementStrategique candidats: [ #(  ) ] champs: {
			self libelle.
			(self champ: 'partiePrenante' lien: #partiesPrenantes).
			(self champ: 'evenementRedoute' lien: #evenementsRedoutes) }.
	self type: #mesuresEcosysteme classe: EbiosRMMesureEcosysteme candidats: [ etude mesuresEcosysteme ] champs: {
			self libelle.
			(self champ: 'partiePrenante' lien: #partiesPrenantes).
			(self champ: 'chemins' liens: #chemins).
			self texte: 'description' }
]

{ #category : 'defining' }
EbiosRMSchemaLie >> definirAtelier4 [

	self type: #phasesAttaque classe: EbiosRMPhaseAttaque candidats: [ etude phasesAttaque ] champs: self champsCategorie.
	self type: #categoriesActions classe: EbiosRMCategorieAction candidats: [ etude categoriesActions ] champs: self champsCategorie , { (self champ: 'phase' lien: #phasesAttaque) }.
	self type: #elementsCotation classe: EbiosRMElementCotation candidats: [ etude elementsCotation ] champs: self champsCategorie , {
			 self texte: 'theme'.
			 (self champ: 'categories' liens: #categoriesActions) }.
	self type: #actionsElementaires classe: EbiosRMActionElementaire candidats: [ etude actionsElementaires ] champs: self champsCategorie , {
			 (self champ: 'categorie' lien: #categoriesActions).
			 (self champ: 'phase' lien: #phasesAttaque).
			 (EbiosRMChampLie nom: 'techniques' textes: EbiosRMAttack regleUne) }.
	self type: #scenariosOperationnels classe: EbiosRMScenarioOperationnel candidats: [ etude scenariosOperationnels ] champs: {
			self libelle.
			(self champ: 'scenarioStrategique' lien: #scenariosStrategiques).
			(self champ: 'chemin' lien: #chemins).
			self texte: 'description'.
			self texte: 'libelleObjectif'.
			(EbiosRMChampLie nom: 'actions' genre: #composants vers: #actions).
			(EbiosRMChampLie nom: 'versObjectif' genre: #freres vers: #actions).
			(EbiosRMChampLie nom: 'modes' genre: #composants vers: #modes).
			(self champ: 'vraisemblanceDirecte' niveau: 'vraisemblance').
			(self champ: 'vraisemblance' niveau: 'vraisemblance') attribut: #vraisemblanceForcee; yourself.
			self texte: 'vraisemblanceJustification' }.
	self type: #actions classe: EbiosRMActionScenario candidats: [ #(  ) ] champs: {
			self libelle.
			(self champ: 'actionElementaire' lien: #actionsElementaires).
			(self champ: 'phase' lien: #phasesAttaque).
			(self champ: 'bienSupport' lien: #biensSupports).
			(EbiosRMChampLie nom: 'predecesseurs' genre: #freres vers: #actions).
			(self champ: 'operateur' parmi: #( 'et' 'ou' )) convertir: [ :v | v = 'et' ifTrue: [ v ] ifFalse: [ nil ] ]; yourself.
			self texte: 'description'.
			(self champ: 'probabilite' niveaux: [ self niveauxDe: (etude grilleCotation: 'probabilite') ]).
			(self champ: 'difficulte' niveaux: [ self niveauxDe: (etude grilleCotation: 'difficulte') ]) }.
	self type: #modes classe: EbiosRMModeOperatoire candidats: [ #(  ) ] champs: {
			self libelle.
			self texte: 'description'.
			(EbiosRMChampLie nom: 'actions' genre: #freres vers: #actions).
			(self champ: 'vraisemblanceDirecte' niveau: 'vraisemblance') }
]

{ #category : 'defining' }
EbiosRMSchemaLie >> definirAtelier5 [

	self type: #risques classe: EbiosRMRisque candidats: [ etude risques ] champs: {
			self libelle.
			self texte: 'description'.
			(self champ: 'scenario' lien: #scenariosStrategiques).
			(self champ: 'chemin' lien: #chemins).
			(self champ: 'evenement' lien: #evenementsRedoutes).
			(self champ: 'gravite' niveau: 'gravite') attribut: #graviteDirecte; yourself.
			(self champ: 'vraisemblance' niveau: 'vraisemblance') attribut: #vraisemblanceDirecte; yourself.
			(self champ: 'strategie' parmi: EbiosRMStrategie toutes) attribut: #strategieForcee; yourself.
			self texte: 'strategieJustification'.
			(self champ: 'graviteResiduelle' niveau: 'gravite') attribut: #graviteReevaluee; yourself.
			(self champ: 'vraisemblanceResiduelle' niveau: 'vraisemblance') attribut: #vraisemblanceReevaluee; yourself.
			self texte: 'justificationResiduelle'.
			self texte: 'libelleResiduel'.
			self texte: 'descriptionResiduelle'.
			self texte: 'vulnerabilitesResiduelles'.
			self texte: 'facteursAggravants'.
			self texte: 'suiviResiduel' }.
	self type: #elements classe: EbiosRMObjet candidats: [ etude valeursMetier , etude biensSupports , etude partiesPrenantes ] champs: #(  ).
	self type: #mesures classe: EbiosRMMesure candidats: [ etude mesures ] champs: {
			self libelle.
			(self champ: 'categorie' parmi: EbiosRMMesure categories).
			(self champ: 'risques' liens: #risques).
			(self champ: 'elements' liens: #elements).
			self texte: 'responsable'.
			self texte: 'freins'.
			self texte: 'cout'.
			(self champ: 'charge' regle: EbiosRMRegleSaisie chargeEnJours).
			(self champ: 'echeance' regle: EbiosRMRegleSaisie echeance).
			(self champ: 'priorite' parmi: EbiosRMMesure priorites).
			(self champ: 'statut' parmi: EbiosRMMesure statuts).
			(self champ: 'avancement' regle: (EbiosRMRegleSaisie entierDe: 1 a: 99)).
			self texte: 'commentaires'.
			(self champ: 'mesureEcosysteme' lien: #mesuresEcosysteme) }.
	(self type: #etapesPlan classe: EbiosRMEtapePlan candidats: [ etude etapesPlan ] champs: {
			 (self champ: 'mois' regle: (EbiosRMRegleSaisie entierDe: 1 a: 240) obligatoire).
			 self texte: 'intitule'.
			 (EbiosRMChampLie nom: 'positions' genre: #composants vers: #positions) }) attributNom: #mois.
	(self type: #positions classe: EbiosRMPositionRisque candidats: [ #(  ) ] champs: {
			 (self champ: 'risque' lien: #risques).
			 (self champ: 'gravite' niveau: 'gravite').
			 (self champ: 'vraisemblance' niveau: 'vraisemblance') }) attributNom: #risque
]

{ #category : 'private' }
EbiosRMSchemaLie >> type: unSymbole classe: uneClasse candidats: unBloc champs: desChamps [

	^ types at: unSymbole put: (EbiosRMTypeLie nom: unSymbole classe: uneClasse champs: desChamps candidats: unBloc)
]

{ #category : 'private' }
EbiosRMSchemaLie >> libelle [

	^ self libelle: 'libelle'
]

{ #category : 'private' }
EbiosRMSchemaLie >> libelle: unNom [

	^ self champ: unNom regle: EbiosRMRegleSaisie texte obligatoire
]

{ #category : 'private' }
EbiosRMSchemaLie >> texte: unNom [

	^ self champ: unNom regle: EbiosRMRegleSaisie texte
]

{ #category : 'private' }
EbiosRMSchemaLie >> champ: unNom regle: uneRegle [

	^ EbiosRMChampLie nom: unNom regle: uneRegle
]

{ #category : 'private' }
EbiosRMSchemaLie >> champ: unNom parmi: desTextes [

	^ self champ: unNom regle: (EbiosRMRegleSaisie parmi: desTextes)
]

{ #category : 'private' }
EbiosRMSchemaLie >> champ: unNom lien: unType [

	^ EbiosRMChampLie nom: unNom genre: #lien vers: unType
]

{ #category : 'private' }
EbiosRMSchemaLie >> champ: unNom liens: unType [

	^ EbiosRMChampLie nom: unNom genre: #liens vers: unType
]

{ #category : 'private' }
EbiosRMSchemaLie >> champ: unNom niveau: unCode [

	^ self champ: unNom niveaux: [ self niveauxDe: (etude echelleDe: unCode) ]
]

{ #category : 'private' }
EbiosRMSchemaLie >> champ: unNom critere: unCode [

	^ self champ: unNom niveaux: [ self niveauxDe: (etude critereDangerosite: unCode) ]
]

{ #category : 'private' }
EbiosRMSchemaLie >> champ: unNom niveaux: unBloc [

	^ self champ: unNom regle: (EbiosRMRegleSaisie niveauParmi: unBloc)
]

{ #category : 'private' }
EbiosRMSchemaLie >> niveauxDe: uneEchelle [

	^ uneEchelle ifNil: [ #(  ) ] ifNotNil: [ uneEchelle niveaux ]
]

{ #category : 'accessing' }
EbiosRMSchemaLie class >> sectionsBase [

	^ #( #categoriesSources #categoriesObjectifs #categoriesPartiesPrenantes #phasesAttaque #categoriesActions #actionsElementaires #elementsCotation )
]

{ #category : 'accessing' }
EbiosRMSchemaLie class >> toutesLesSections [

	^ self sectionsBase , self sections
]

{ #category : 'private' }
EbiosRMSchemaLie >> champsCategorie [

	^ { self libelle. (self texte: 'description') }
]

{ #category : 'accessing' }
EbiosRMSchemaLie class >> titreDe: uneSection [
	"The name of a list for the user; the files keep the technical one (W5)."

	^ (Dictionary newFromPairs: {
			   #participants. 'Participants'. #planning. 'Planning'. #missions. 'Missions'. #valeursMetier. 'Valeurs métier'.
			   #biensSupports. 'Biens supports'. #evenementsRedoutes. 'Événements redoutés'. #referentiels. 'Référentiels'.
			   #sourcesRisque. 'Sources de risque'. #couples. 'Couples SR/OV'. #partiesPrenantes. 'Parties prenantes'.
			   #scenariosStrategiques. 'Scénarios stratégiques'. #mesuresEcosysteme. 'Mesures sur l''écosystème'.
			   #scenariosOperationnels. 'Scénarios opérationnels'. #risques. 'Risques'. #mesures. 'Mesures'.
			   #categoriesSources. 'Catégories de sources'. #categoriesObjectifs. 'Catégories d''objectifs'.
			   #categoriesPartiesPrenantes. 'Catégories de parties prenantes'. #phasesAttaque. 'Phases de l''attaque'.
			   #categoriesActions. 'Catégories d''actions'. #actionsElementaires. 'Actions élémentaires'. #elementsCotation. 'Aide à la cotation' }) at: uneSection asSymbol ifAbsent: [ uneSection asString ]
]
