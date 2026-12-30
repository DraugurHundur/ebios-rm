"
I am an EBIOS RM study: the root of everything that the user enters. The workshops add their lists of components to me (a subclass adds its own to `super composants`).

My versions (cahier des charges §3.4): #version is x.y; #misesAJour lists them, the current one last. When a version starts (#commencerMiseAJour:modifications:ateliers:), I keep a digest of every element (#releve); comparing it with the study tells which activities changed during the version.

	etude := EbiosRMEtude nouvelle.
	etude journal executer: 'Renommer l''étude' pendant: [ etude nom: 'Biotech' ]

The protection marking (#mention, cahier des charges §3.2) is required: nil means that it was not chosen yet.

The frame of the study (activity 1a, EXI_M1_01): #objectifs and #contraintes (constraints and hypotheses) are formatted texts (EbiosRMTexteEnrichi); #cycleStrategique and #cycleOperationnel are durations in months; #participants (EbiosRMParticipant, with their RACI roles) and #planning (EbiosRMEtapePlanning) are lists.

The business and technical scope (activity 1b, EXI_M1_04 to EXI_M1_06): #missions (EbiosRMMission), #valeursMetier (EbiosRMValeurMetier) and #biensSupports (EbiosRMBienSupport), linked to each other.

The feared events (activity 1c): #evenementsRedoutes (EbiosRMEvenementRedoute), each linked to a business asset or to none, and to a level of the severity scale.

The security baseline (activity 1d): #referentiels (EbiosRMReferentiel), each with its requirements.

The ecosystem (activity 3a): #categoriesPartiesPrenantes (EbiosRMCategoriePartiePrenante), those of the knowledge base in a new study, and #partiesPrenantes (EbiosRMPartiePrenante); their dangerousness is computed with #criteresDangerosite (EbiosRMCritere) and placed in a zone by #seuilsDangerosite (danger, control, watch: three numbers). The strategic scenarios (activity 3b): #scenariosStrategiques (EbiosRMScenarioStrategique), their attack paths and events. The security measures on the ecosystem (activity 3c): #mesuresEcosysteme (EbiosRMMesureEcosysteme).

The knowledge base of elementary actions (activity 4a, J41): #phasesAttaque (EbiosRMPhaseAttaque, in the order of the attack sequence), #categoriesActions (EbiosRMCategorieAction) and #actionsElementaires (EbiosRMActionElementaire); those of the fiche méthode « Élaborer des graphes d'attaque » in a new study, and #ajouterBaseParDefaut merges them into any study. The operational scenarios (activity 4a, J42): #scenariosOperationnels (EbiosRMScenarioOperationnel), with their actions and operating modes.

Their rating (activity 4b, J44): #methodeVraisemblance is the method used for all of them ('expresse', 'standard', 'avancee'); the ratings of the other methods stay in the elements. #grillesCotation (EbiosRMGrilleCotation) are the grids of the actions, #elementsCotation (EbiosRMElementCotation) the knowledge base that helps to rate them. Their likelihood (EbiosRMCalculVraisemblance, J45) follows #algorithmeVraisemblance with the advanced method; #croisements (EbiosRMCroisement) are the cells of its grid changed by the user.

The risk scenarios (activity 5a, J49): #risques (EbiosRMRisque), with #casesStrategie (EbiosRMCaseStrategie), the cells of the risk map changed by the user. The risk treatment plan (activity 5b, J50): #mesures (EbiosRMMesure); its steps (activity 5c, J77): #etapesPlan (EbiosRMEtapePlan), counted in months from #debutPlan, a Date if it is known. How the risks are followed up (activity 5d, J53): #cadreSuivi, a formatted text.

What a conversational robot proposed and the user has not validated yet (J71): #propositions (EbiosRMProposition).

The risk origins (activity 2a): #categoriesSources and #categoriesObjectifs (EbiosRMCategorie), those of the knowledge base in a new study; #sourcesRisque (EbiosRMSourceRisque) and #couples (EbiosRMCouple), each couple a target objective of one risk origin.
"
Class {
	#name : 'EbiosRMEtude',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#nom => EbiosRMAttribut',
		'#mention => EbiosRMAttribut',
		'#versionMajeure => EbiosRMAttribut',
		'#versionMineure => EbiosRMAttribut',
		'#misesAJour => EbiosRMAttribut',
		'#releve => EbiosRMAttribut',
		'#echelles => EbiosRMAttribut',
		'#objectifs => EbiosRMAttribut',
		'#cycleStrategique => EbiosRMAttribut',
		'#cycleOperationnel => EbiosRMAttribut',
		'#contraintes => EbiosRMAttribut',
		'#participants => EbiosRMAttribut',
		'#planning => EbiosRMAttribut',
		'#missions => EbiosRMAttribut',
		'#valeursMetier => EbiosRMAttribut',
		'#biensSupports => EbiosRMAttribut',
		'#evenementsRedoutes => EbiosRMAttribut',
		'#referentiels => EbiosRMAttribut',
		'#categoriesSources => EbiosRMAttribut',
		'#categoriesObjectifs => EbiosRMAttribut',
		'#sourcesRisque => EbiosRMAttribut',
		'#couples => EbiosRMAttribut',
		'#categoriesPartiesPrenantes => EbiosRMAttribut',
		'#partiesPrenantes => EbiosRMAttribut',
		'#criteresDangerosite => EbiosRMAttribut',
		'#seuilsDangerosite => EbiosRMAttribut',
		'#scenariosStrategiques => EbiosRMAttribut',
		'#mesuresEcosysteme => EbiosRMAttribut',
		'#phasesAttaque => EbiosRMAttribut',
		'#categoriesActions => EbiosRMAttribut',
		'#actionsElementaires => EbiosRMAttribut',
		'#scenariosOperationnels => EbiosRMAttribut',
		'#methodeVraisemblance => EbiosRMAttribut',
		'#grillesCotation => EbiosRMAttribut',
		'#elementsCotation => EbiosRMAttribut',
		'#algorithmeVraisemblance => EbiosRMAttribut',
		'#croisements => EbiosRMAttribut',
		'#risques => EbiosRMAttribut',
		'#casesStrategie => EbiosRMAttribut',
		'#mesures => EbiosRMAttribut',
		'#cadreSuivi => EbiosRMAttribut',
		'#decoupageRisques => EbiosRMAttribut',
		'#propositions => EbiosRMAttribut',
		'#debutPlan => EbiosRMAttribut',
		'#etapesPlan => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'model' }
EbiosRMEtude class >> estFeminin [

	^ true
]

{ #category : 'instance creation' }
EbiosRMEtude class >> nouvelle [
	"Answer an empty study, with its journal and the lists of the application."

	^ self nouvelleAvec: EbiosRMBaseConnaissances fournie
]

{ #category : 'instance creation' }
EbiosRMEtude class >> nouvelleAvec: uneBase [
	"Answer an empty study, with its journal and the lists, criteria and grids of uneBase (EbiosRMBaseConnaissances)."

	| etude |
	etude := self new.
	etude nom: 'Nouvelle étude'.
	etude setEchelles: { EbiosRMEchelle gravite. EbiosRMEchelle vraisemblance }.
	etude setCategoriesSources: uneBase categoriesSources objectifs: uneBase categoriesObjectifs.
	etude setCategoriesPartiesPrenantes: uneBase categoriesPartiesPrenantes.
	etude setCriteresDangerosite: uneBase criteres.
	etude setBaseActions: uneBase.
	etude setGrillesCotation: uneBase grilles.
	etude setVersionInitiale.
	EbiosRMJournal sur: etude.
	^ etude
]

{ #category : 'model' }
EbiosRMEtude class >> nomType [

	^ 'étude'
]

{ #category : 'accessing' }
EbiosRMEtude >> designation [

	^ 'l''étude « ' , (nom ifNil: [ '' ]) , ' »'
]

{ #category : 'accessing' }
EbiosRMEtude >> mention [

	^ mention
]

{ #category : 'accessing' }
EbiosRMEtude >> mention: aString [

	mention := aString
]

{ #category : 'frame' }
EbiosRMEtude >> contraintes [
	"Answer the constraints and hypotheses, a formatted text."

	^ contraintes ifNil: [ '' ]
]

{ #category : 'frame' }
EbiosRMEtude >> contraintes: aString [

	contraintes := aString
]

{ #category : 'frame' }
EbiosRMEtude >> cycleOperationnel [
	"Answer the duration of the operational cycle in months, or nil."

	^ cycleOperationnel
]

{ #category : 'frame' }
EbiosRMEtude >> cycleOperationnel: anInteger [

	cycleOperationnel := anInteger
]

{ #category : 'frame' }
EbiosRMEtude >> cycleStrategique [
	"Answer the duration of the strategic cycle in months, or nil."

	^ cycleStrategique
]

{ #category : 'frame' }
EbiosRMEtude >> cycleStrategique: anInteger [

	cycleStrategique := anInteger
]

{ #category : 'frame' }
EbiosRMEtude >> objectifs [
	"Answer the objectives of the study, a formatted text."

	^ objectifs ifNil: [ '' ]
]

{ #category : 'frame' }
EbiosRMEtude >> objectifs: aString [

	objectifs := aString
]

{ #category : 'frame' }
EbiosRMEtude >> participants [

	^ participants ifNil: [ #(  ) ]
]

{ #category : 'frame' }
EbiosRMEtude >> planning [
	"Answer the steps of the planning, in the order of entry."

	^ planning ifNil: [ #(  ) ]
]

{ #category : 'frame' }
EbiosRMEtude >> planningParDate [
	"Answer the steps of the planning by date, the steps without a date last."

	^ self planning asArray sorted: [ :a :b |
		  a date isNil
			  ifTrue: [ false ]
			  ifFalse: [ b date isNil or: [ a date <= b date ] ] ]
]

{ #category : 'accessing' }
EbiosRMEtude >> nom [

	^ nom
]

{ #category : 'accessing' }
EbiosRMEtude >> nom: aString [

	nom := aString
]

{ #category : 'accessing' }
EbiosRMEtude >> objets [
	"Answer every identified element of the study."

	^ (EbiosRMEmpreinte de: self) elements select: [ :each | each isKindOf: EbiosRMObjet ]
]

{ #category : 'references' }
EbiosRMEtude >> prochaineReference: unPrefixe [
	"Answer the next free reference for unPrefixe: VM4 if the highest one is VM3. Every element counts, whatever its class: the code of a category of stakeholders may be any prefix (J34)."

	| plusGrand |
	plusGrand := 0.
	self objets do: [ :each |
		each reference ifNotNil: [ plusGrand := plusGrand max: (each numeroPour: unPrefixe) ] ].
	^ unPrefixe , (plusGrand + 1) printString
]

{ #category : 'actions' }
EbiosRMEtude >> suppressionDe: desElements [
	"Answer the deletion of desElements, to be shown (avertissement) then done (executer)."

	^ EbiosRMSuppression de: desElements dans: self
]

{ #category : 'versions' }
EbiosRMEtude class >> activiteDe: nomAttribut [

	(#( #nom #mention #objectifs #cycleStrategique #cycleOperationnel #contraintes ) includes: nomAttribut) ifTrue: [ ^ '1a' ].
	nomAttribut = #seuilsDangerosite ifTrue: [ ^ '3a' ].
	nomAttribut = #cadreSuivi ifTrue: [ ^ '5d' ].
	nomAttribut = #debutPlan ifTrue: [ ^ '5c' ].
	nomAttribut = #decoupageRisques ifTrue: [ ^ '5a' ].
	(#( #methodeVraisemblance #algorithmeVraisemblance ) includes: nomAttribut) ifTrue: [ ^ '4b' ].
	^ nil
]

{ #category : 'model' }
EbiosRMEtude class >> composants [

	^ #( #misesAJour #echelles #participants #planning #missions #valeursMetier #biensSupports #evenementsRedoutes #referentiels
	     #categoriesSources #categoriesObjectifs #sourcesRisque #couples #categoriesPartiesPrenantes #partiesPrenantes #criteresDangerosite #scenariosStrategiques #mesuresEcosysteme
	     #phasesAttaque #categoriesActions #actionsElementaires #scenariosOperationnels #grillesCotation #elementsCotation #croisements #risques #casesStrategie #mesures #propositions #etapesPlan )
]

{ #category : 'versions' }
EbiosRMEtude >> activitesModifiees [
	"Answer the activities changed since the current version started, as texts 'code:added:modified:deleted', in the order of the method."

	| comptes |
	comptes := Dictionary new.
	self comparer: (self lireReleve: (releve ifNil: [ #(  ) ])) avec: (self lireReleve: self releveActuel) dans: comptes.
	^ (comptes keys sorted collect: [ :code |
		   | c |
		   c := comptes at: code.
		   code , ':' , c first printString , ':' , c second printString , ':' , c third printString ]) asArray
]

{ #category : 'versions' }
EbiosRMEtude >> commencerMiseAJour: unCycle modifications: unTexte ateliers: desNumeros [
	"Start a new version, as one action: 'operationnel' increases y, 'strategique' increases x. The current version keeps the activities changed during it."

	(#( 'operationnel' 'strategique' ) includes: unCycle) ifFalse: [ self error: 'Cycle inconnu : ' , unCycle printString ].
	^ self executer: 'Commencer une nouvelle version' pendant: [
		  | miseAJour |
		  self miseAJourCourante ifNotNil: [ :courante | courante activites: self activitesModifiees ].
		  unCycle = 'strategique'
			  ifTrue: [
				  versionMajeure := self versionMajeure + 1.
				  versionMineure := 0 ]
			  ifFalse: [ versionMineure := self versionMineure + 1 ].
		  releve := self releveActuel.
		  miseAJour := EbiosRMMiseAJour new
			               version: self version;
			               cycle: unCycle;
			               date: Date today;
			               modifications: unTexte;
			               ateliers: desNumeros;
			               yourself.
		  misesAJour := self misesAJour , { miseAJour }.
		  miseAJour ]
]

{ #category : 'private' }
EbiosRMEtude >> comparer: avant avec: apres dans: comptes [
	"avant and apres: id -> (main activity -> (code -> digest)). Count in comptes: code -> { added. modified. deleted }."

	| compter |
	compter := [ :code :rang | (comptes at: code ifAbsentPut: [ Array new: 3 withAll: 0 ]) at: rang put: ((comptes at: code) at: rang) + 1 ].
	apres keysAndValuesDo: [ :id :nouveau |
		avant
			at: id
			ifPresent: [ :ancien |
				(ancien value keys , nouveau value keys) asSet do: [ :code |
					(ancien value at: code ifAbsent: [ nil ]) = (nouveau value at: code ifAbsent: [ nil ]) ifFalse: [ compter value: code value: 2 ] ] ]
			ifAbsent: [ nouveau key ifNotNil: [ :code | compter value: code value: 1 ] ] ].
	avant keysAndValuesDo: [ :id :ancien |
		(apres includesKey: id) ifFalse: [ ancien key ifNotNil: [ :code | compter value: code value: 3 ] ] ]
]

{ #category : 'private' }
EbiosRMEtude >> lireReleve: desTextes [
	"Each text: 'id|main activity|code=digest,code=digest'."

	| resultat |
	resultat := Dictionary new.
	desTextes do: [ :texte |
		| parties groupes |
		parties := texte substrings: '|'.
		groupes := Dictionary new.
		parties size > 2 ifTrue: [
			((parties at: 3) substrings: ',') do: [ :each |
				| paire |
				paire := each substrings: '='.
				groupes at: paire first put: paire second ] ].
		resultat at: parties first put: ((parties second = '-') ifTrue: [ nil ] ifFalse: [ parties second ]) -> groupes ].
	^ resultat
]

{ #category : 'versions' }
EbiosRMEtude >> miseAJourCourante [

	^ self misesAJour ifEmpty: [ nil ] ifNotEmpty: [ :liste | liste last ]
]

{ #category : 'versions' }
EbiosRMEtude >> misesAJour [

	^ misesAJour ifNil: [ #(  ) ]
]

{ #category : 'versions' }
EbiosRMEtude >> releve [

	^ releve
]

{ #category : 'versions' }
EbiosRMEtude >> releveActuel [
	"Answer the digests of every element followed by the versions, sorted."

	^ ((EbiosRMEmpreinte de: self) elements
		   select: [ :each | each class activite notNil or: [ each empreintesParActivite notEmpty ] ]
		   thenCollect: [ :each |
			   | groupes |
			   groupes := each empreintesParActivite.
			   String streamContents: [ :flux |
				   flux nextPutAll: each identifiant; nextPut: $|; nextPutAll: (each class activite ifNil: [ '-' ]); nextPut: $|.
				   groupes keys sorted do: [ :code | flux nextPutAll: code; nextPut: $=; nextPutAll: (groupes at: code) ] separatedBy: [ flux nextPut: $, ] ] ]) asArray sorted
]

{ #category : 'initialization' }
EbiosRMEtude >> setVersionInitiale [
	"Version 1.0: every element entered in it counts as added; the study itself is compared with its blank state."

	versionMajeure := 1.
	versionMineure := 0.
	misesAJour := { (EbiosRMMiseAJour new
		               version: '1.0';
		               cycle: 'initial';
		               date: Date today;
		               yourself) }.
	releve := self releveActuel
]

{ #category : 'versions' }
EbiosRMEtude >> version [
	"Answer 'x.y'."

	^ self versionMajeure printString , '.' , self versionMineure printString
]

{ #category : 'versions' }
EbiosRMEtude >> versionMajeure [

	^ versionMajeure ifNil: [ 1 ]
]

{ #category : 'versions' }
EbiosRMEtude >> versionMineure [

	^ versionMineure ifNil: [ 0 ]
]

{ #category : 'versions' }
EbiosRMEtude >> synthese [
	"Answer, for each version, the version -> its changed activities ('code:added:modified:deleted'); the current one is computed now."

	^ self misesAJour collect: [ :each |
		  each -> (each == self miseAJourCourante
			   ifTrue: [ self activitesModifiees ]
			   ifFalse: [ each activites ifNil: [ #(  ) ] ]) ]
]

{ #category : 'scales' }
EbiosRMEtude >> echelleDe: unCode [
	"Answer my scale unCode ('gravite', 'vraisemblance'), or nil."

	^ self echelles detect: [ :each | each code = unCode ] ifNone: [ nil ]
]

{ #category : 'scales' }
EbiosRMEtude >> echelles [

	^ echelles ifNil: [ #(  ) ]
]

{ #category : 'scales' }
EbiosRMEtude >> retraitDe: unNiveau [
	"Answer the removal of unNiveau from its scale, to be shown then done (EbiosRMRetraitNiveau)."

	^ EbiosRMRetraitNiveau de: unNiveau dans: self
]

{ #category : 'initialization' }
EbiosRMEtude >> setEchelles: desEchelles [

	echelles := desEchelles
]

{ #category : 'scope' }
EbiosRMEtude >> biensSupports [

	^ biensSupports ifNil: [ #(  ) ]
]

{ #category : 'scope' }
EbiosRMEtude >> biensSupportsDe: uneValeurMetier [
	"Answer the supporting assets on which uneValeurMetier relies."

	^ self biensSupports select: [ :each | each valeursMetier identityIncludes: uneValeurMetier ]
]

{ #category : 'scope' }
EbiosRMEtude >> missions [

	^ missions ifNil: [ #(  ) ]
]

{ #category : 'scope' }
EbiosRMEtude >> valeursMetier [

	^ valeursMetier ifNil: [ #(  ) ]
]

{ #category : 'scope' }
EbiosRMEtude >> valeursMetierDe: uneMission [
	"Answer the business assets that serve uneMission."

	^ self valeursMetier select: [ :each | each missions identityIncludes: uneMission ]
]

{ #category : 'feared events' }
EbiosRMEtude >> evenementsDe: uneValeurMetier [
	"Answer the feared events of uneValeurMetier; with nil, those linked to no business asset."

	^ self evenementsRedoutes select: [ :each | each valeurMetier == uneValeurMetier ]
]

{ #category : 'feared events' }
EbiosRMEtude >> evenementsParValeurMetier [
	"Answer the feared events in the order of the table of the guide (p. 27): by business asset, in the order of the business assets, then those linked to none."

	^ Array streamContents: [ :flux |
		  self valeursMetier do: [ :v | flux nextPutAll: (self evenementsDe: v) ].
		  flux nextPutAll: (self evenementsDe: nil) ]
]

{ #category : 'feared events' }
EbiosRMEtude >> evenementsRetenus [
	"The feared events that the study keeps (J74), in the order of the table of the guide."

	^ self evenementsParValeurMetier select: [ :e | e retenu ]
]

{ #category : 'feared events' }
EbiosRMEtude >> liesA: unEvenement [
	"What is linked to unEvenement: the couples, the attack paths and the risks of a single event."

	^ (self couples select: [ :c | c evenements identityIncludes: unEvenement ]) asArray
	  , (self cheminsAttaque select: [ :c | c evenementsRedoutes identityIncludes: unEvenement ]) asArray
	  , (self risques select: [ :r | r evenement == unEvenement ]) asArray
]

{ #category : 'feared events' }
EbiosRMEtude >> evenementsRedoutes [

	^ evenementsRedoutes ifNil: [ #(  ) ]
]

{ #category : 'security baseline' }
EbiosRMEtude >> referentiels [

	^ referentiels ifNil: [ #(  ) ]
]

{ #category : 'risk origins' }
EbiosRMEtude >> categoriesObjectifs [

	^ categoriesObjectifs ifNil: [ #(  ) ]
]

{ #category : 'risk origins' }
EbiosRMEtude >> categoriesSources [

	^ categoriesSources ifNil: [ #(  ) ]
]

{ #category : 'risk origins' }
EbiosRMEtude >> couples [

	^ couples ifNil: [ #(  ) ]
]

{ #category : 'risk origins' }
EbiosRMEtude >> couplesDe: uneSource [
	"Answer the couples of uneSource, in the order of the list."

	^ self couples select: [ :each | each source == uneSource ]
]

{ #category : 'initialization' }
EbiosRMEtude >> setCategoriesSources: desCategories objectifs: dAutresCategories [
	"The categories of a new study, outside the journal, as the scales."

	categoriesSources := desCategories asArray.
	categoriesObjectifs := dAutresCategories asArray
]

{ #category : 'risk origins' }
EbiosRMEtude >> sourcesRisque [

	^ sourcesRisque ifNil: [ #(  ) ]
]

{ #category : 'couples' }
EbiosRMEtude >> couplesRetenusSansEvenement [
	"Answer the couples kept linked to no feared event (guide v1.5, p. 40: each feared event linked to a couple, and the reverse)."

	^ self couples select: [ :c | c retenu and: [ c evenementsRetenus isEmpty ] ]
]

{ #category : 'couples' }
EbiosRMEtude >> evenementsSansCouple [
	"Answer the feared events that no couple kept may cause, in the order of the table of the guide (p. 40 for the check)."

	| lies |
	lies := IdentitySet new.
	self couples do: [ :c | c retenu ifTrue: [ lies addAll: c evenements ] ].
	^ self evenementsRetenus reject: [ :e | lies includes: e ]
]

{ #category : 'ecosystem' }
EbiosRMEtude >> categoriesPartiesPrenantes [

	^ categoriesPartiesPrenantes ifNil: [ #(  ) ]
]

{ #category : 'ecosystem' }
EbiosRMEtude >> partiesPrenantes [

	^ partiesPrenantes ifNil: [ #(  ) ]
]

{ #category : 'ecosystem' }
EbiosRMEtude >> partiesPrenantesDe: uneCategorie [
	"Answer the stakeholders of uneCategorie, in the order of the list."

	^ self partiesPrenantes select: [ :each | each categorie == uneCategorie ]
]

{ #category : 'ecosystem' }
EbiosRMEtude >> renumeroterPartiesPrenantesDe: uneCategorie [
	"Give the stakeholders of uneCategorie the references of its code, in the order of the list: after a change of the code."

	| aRenumeroter |
	aRenumeroter := self partiesPrenantesDe: uneCategorie.
	aRenumeroter do: [ :each | each reference: nil ].
	aRenumeroter do: [ :each | each reference: (self prochaineReference: each prefixeReference) ]
]

{ #category : 'initialization' }
EbiosRMEtude >> setCategoriesPartiesPrenantes: desCategories [
	"The categories of a new study, outside the journal, as the scales."

	categoriesPartiesPrenantes := desCategories asArray
]

{ #category : 'ecosystem' }
EbiosRMEtude >> critereDangerosite: unCode [

	^ self criteresDangerosite detect: [ :each | each code = unCode ] ifNone: [ nil ]
]

{ #category : 'ecosystem' }
EbiosRMEtude >> criteresDangerosite [

	^ criteresDangerosite ifNil: [ #(  ) ]
]

{ #category : 'ecosystem' }
EbiosRMEtude >> dangerositeCalculeeDe: unePartie [
	"Answer the dangerousness of unePartie computed with the criteria (fiche méthode n° 5, EXI_M3_09): (dependence × penetration) / (cyber maturity × trust), each level raised to the weight of its criterion; nil while a criterion of non-zero weight has no level."

	^ self dangerositeDe: unePartie niveaux: [ :critere | unePartie niveauPour: critere ]
]

{ #category : 'ecosystem' }
EbiosRMEtude >> dangerositeDe: unePartie niveaux: unBloc [
	"The formula, with the level of each criterion that unBloc answers."

	| exposition fiabilite |
	self criteresDangerosite ifEmpty: [ ^ nil ].
	exposition := 1.
	fiabilite := 1.
	self criteresDangerosite do: [ :critere |
		critere poids = 0 ifFalse: [
			| niveau terme |
			niveau := unBloc value: critere.
			(niveau isNil or: [ niveau valeur = 0 ]) ifTrue: [ ^ nil ].
			terme := niveau valeur raisedTo: critere poids.
			critere estExposition
				ifTrue: [ exposition := exposition * terme ]
				ifFalse: [ fiabilite := fiabilite * terme ] ] ].
	^ exposition / fiabilite
]

{ #category : 'ecosystem' }
EbiosRMEtude >> dangerositeResiduelleDe: unePartie [
	"Answer the residual dangerousness of unePartie (EXI_M3_25): the same formula with its target levels; without target, its initial dangerousness, forced or not."

	unePartie aDesCibles ifFalse: [ ^ self dangerositeDe: unePartie ].
	^ self dangerositeDe: unePartie niveaux: [ :critere | unePartie niveauResiduelPour: critere ]
]

{ #category : 'ecosystem' }
EbiosRMEtude >> mesuresDe: unePartie [

	^ self mesuresEcosysteme select: [ :m | m partiePrenante == unePartie ]
]

{ #category : 'ecosystem' }
EbiosRMEtude >> mesuresEcosysteme [

	^ mesuresEcosysteme ifNil: [ #(  ) ]
]

{ #category : 'ecosystem' }
EbiosRMEtude >> dangerositeDe: unePartie [
	"Answer the dangerousness chosen for unePartie (EXI_M3_11), else the one computed, else nil."

	^ unePartie dangerositeForcee ifNil: [ self dangerositeCalculeeDe: unePartie ]
]

{ #category : 'ecosystem' }
EbiosRMEtude >> seuilsDangerosite [
	"Answer the thresholds of the zones of danger, control and watch (EXI_M3_12): those of the example of the guide by default."

	^ seuilsDangerosite ifNil: [ #( 2.5 0.9 0.2 ) ]
]

{ #category : 'ecosystem' }
EbiosRMEtude >> seuilsDangerosite: desNombres [

	seuilsDangerosite := desNombres asArray
]

{ #category : 'initialization' }
EbiosRMEtude >> setCriteresDangerosite: desCriteres [
	"The criteria of a new study, outside the journal, as the scales."

	criteresDangerosite := desCriteres asArray
]

{ #category : 'ecosystem' }
EbiosRMEtude >> zoneDe: uneDangerosite [
	"Answer the zone of uneDangerosite: « Danger », « Contrôle », « Veille » or « Hors périmètre » (fiche méthode n° 5); nil for nil. A value equal to a threshold is in the zone of that threshold."

	| seuils |
	uneDangerosite ifNil: [ ^ nil ].
	seuils := self seuilsDangerosite.
	uneDangerosite >= seuils first ifTrue: [ ^ 'Danger' ].
	uneDangerosite >= seuils second ifTrue: [ ^ 'Contrôle' ].
	uneDangerosite >= seuils third ifTrue: [ ^ 'Veille' ].
	^ 'Hors périmètre'
]

{ #category : 'ecosystem' }
EbiosRMEtude >> partiesPrenantesCritiques [
	"Answer the stakeholders retained as critical (EXI_M3_14), in their order."

	^ self partiesPrenantes select: [ :each | each estCritique ]
]

{ #category : 'ecosystem' }
EbiosRMEtude >> retenirPartiesPrenantesDangereuses [
	"Retain as critical every stakeholder in the zone of danger or of control, as the fiche méthode n° 5 advises; the others keep their choice. Answer those newly retained."

	| nouvelles |
	nouvelles := self partiesPrenantes select: [ :p |
		             p estCritique not and: [ #( 'Danger' 'Contrôle' ) includes: (self zoneDe: (self dangerositeDe: p)) ] ].
	nouvelles do: [ :p | p critique: true ].
	^ nouvelles
]

{ #category : 'scenarios' }
EbiosRMEtude >> cheminsAttaque [
	"Answer every attack path, scenario after scenario."

	^ self scenariosStrategiques flatCollect: [ :s | s chemins ]
]

{ #category : 'scenarios' }
EbiosRMEtude >> deplacer: unChemin vers: unScenario [
	"Move unChemin to unScenario, at the end of its paths, as one action (J37); it keeps its reference and its events."

	| depart |
	depart := self scenarioDe: unChemin.
	depart == unScenario ifTrue: [ ^ self ].
	self executer: 'Déplacer le chemin d''attaque vers ' , unScenario reference pendant: [
		depart ifNotNil: [ depart retirer: unChemin de: #chemins ].
		unScenario ajouter: unChemin dans: #chemins ]
]

{ #category : 'scenarios' }
EbiosRMEtude >> ecartsRapprochement [
	"Answer the gaps between the links set a priori between the couples and the feared events (activity 2c, J32) and the scenarios (J37), as two lists of associations couple -> feared event:
	- linked a priori, but reached by no scenario of the couple;
	- reached by a scenario of the couple, but not linked a priori."

	| sansScenario nonCoches |
	sansScenario := OrderedCollection new.
	nonCoches := OrderedCollection new.
	self couples do: [ :c |
		| atteints |
		atteints := ((self scenariosStrategiques select: [ :s | s couple == c ]) flatCollect: [ :s | s evenementsRetenus ]) asIdentitySet.
		(c retenu or: [ atteints notEmpty ]) ifTrue: [
			c evenementsRetenus do: [ :e | (atteints includes: e) ifFalse: [ sansScenario add: c -> e ] ].
			(atteints asArray sort: [ :a :b | (self evenementsRedoutes identityIndexOf: a) <= (self evenementsRedoutes identityIndexOf: b) ]) do: [ :e |
				(c evenements identityIncludes: e) ifFalse: [ nonCoches add: c -> e ] ] ] ].
	^ { sansScenario asArray. nonCoches asArray }
]

{ #category : 'scenarios' }
EbiosRMEtude >> evenementsStrategiques [
	"Answer every event of every attack path."

	^ self cheminsAttaque flatCollect: [ :c | c evenements ]
]

{ #category : 'scenarios' }
EbiosRMEtude >> scenarioDe: unChemin [

	unChemin ifNil: [ ^ nil ].
	^ unChemin memoriser: #scenarioStrategique par: [ self scenariosStrategiques detect: [ :s | s chemins identityIncludes: unChemin ] ifNone: [ nil ] ]
]

{ #category : 'scenarios' }
EbiosRMEtude >> scenariosStrategiques [

	^ scenariosStrategiques ifNil: [ #(  ) ]
]

{ #category : 'scenarios' }
EbiosRMEtude >> cheminDe: unEvenement [

	^ self cheminsAttaque detect: [ :c | c evenements identityIncludes: unEvenement ] ifNone: [ nil ]
]

{ #category : 'attack base' }
EbiosRMEtude >> actionsElementaires [

	^ actionsElementaires ifNil: [ #(  ) ]
]

{ #category : 'attack base' }
EbiosRMEtude >> actionsDe: uneCategorieOuUnePhase [
	"Answer the elementary actions of a category or of a phase."

	^ self actionsElementaires select: [ :a | a categorie == uneCategorieOuUnePhase or: [ a phase == uneCategorieOuUnePhase ] ]
]

{ #category : 'attack base' }
EbiosRMEtude >> ajouterActionsDe: uneBase [
	"Merge the phases, categories and actions of uneBase into the study, by name without regard to case nor accents: a phase, a category or an action of the same name is kept as it is, the others are added at the end. An action whose techniques were never chosen takes those of the base (J76). Answer the number of elements added or completed. To be called in an action of the journal."

	| ajoutes phases categories actions |
	ajoutes := 0.
	phases := uneBase phases collect: [ :p |
		          (self de: self phasesAttaque nommeComme: p) ifNil: [
			          ajoutes := ajoutes + 1.
			          self ajouter: p dans: #phasesAttaque ] ].
	categories := (uneBase categoriesActionsDans: phases) collect: [ :c |
		              (self de: self categoriesActions nommeComme: c) ifNil: [
			              ajoutes := ajoutes + 1.
			              self ajouter: c dans: #categoriesActions ] ].
	actions := uneBase actionsDans: categories phases: phases.
	actions do: [ :a |
		(self de: self actionsElementaires nommeComme: a) ifNotNil: [ :mienne |
			(self manqueDesTechniquesDe: a sur: mienne) ifTrue: [
				mienne techniques: a techniques.
				ajoutes := ajoutes + 1 ] ] ].
	^ ajoutes + (self ajouterManquants: actions dans: #actionsElementaires)
]

{ #category : 'attack base' }
EbiosRMEtude >> ajouterBase: uneBase [
	"Merge every list of uneBase into the study, by name. Neither the criteria nor the grids: another text for a level would change the meaning of the ratings already made. Answer the number of elements added. To be called in an action of the journal."

	^ (self ajouterManquants: uneBase categoriesSources dans: #categoriesSources) + (self ajouterManquants: uneBase categoriesObjectifs dans: #categoriesObjectifs)
	  + (self ajouterManquants: uneBase categoriesPartiesPrenantes dans: #categoriesPartiesPrenantes) + (self ajouterActionsDe: uneBase) + (self ajouterElementsCotationDe: uneBase)
]

{ #category : 'private' }
EbiosRMEtude >> ajouterManquants: desElements dans: nomAttribut [
	"Add those whose name is not in the list nomAttribut; answer their number."

	| ajoutes |
	ajoutes := 0.
	desElements do: [ :e |
		(self de: (self perform: nomAttribut) nommeComme: e) ifNil: [
			ajoutes := ajoutes + 1.
			self ajouter: e dans: nomAttribut ] ].
	^ ajoutes
]

{ #category : 'private' }
EbiosRMEtude >> de: desElements nommeComme: unElement [

	| cle |
	cle := EbiosRMCleTexte de: unElement libelle.
	^ desElements detect: [ :e | (EbiosRMCleTexte de: (e libelle ifNil: [ '' ])) = cle ] ifNone: [ nil ]
]

{ #category : 'attack base' }
EbiosRMEtude >> categoriesActions [

	^ categoriesActions ifNil: [ #(  ) ]
]

{ #category : 'attack base' }
EbiosRMEtude >> categoriesDe: unePhase [

	^ self categoriesActions select: [ :c | c phase == unePhase ]
]

{ #category : 'attack base' }
EbiosRMEtude >> phasesAttaque [

	^ phasesAttaque ifNil: [ #(  ) ]
]

{ #category : 'initialization' }
EbiosRMEtude >> setBaseActions: uneBase [
	"The base of a new study, outside the journal, as the scales: phases, categories and actions, numbered AE1, AE2…, then the elements that help to rate them."

	phasesAttaque := uneBase phases asArray.
	categoriesActions := (uneBase categoriesActionsDans: phasesAttaque) asArray.
	actionsElementaires := (uneBase actionsDans: categoriesActions phases: phasesAttaque) asArray.
	actionsElementaires doWithIndex: [ :a :i | a reference: 'AE' , i printString ].
	elementsCotation := (uneBase elementsCotationDans: categoriesActions) asArray
]

{ #category : 'attack base' }
EbiosRMEtude >> aLesActionsDe: uneBase [
	"Answer whether every phase, category and action of uneBase is in the study, by name: #ajouterActionsDe: would add nothing."

	| sontLa |
	sontLa := [ :miens :siens | siens allSatisfy: [ :e | (self de: miens nommeComme: e) notNil ] ].
	^ (sontLa value: self phasesAttaque value: uneBase phases) and: [
		  (sontLa value: self categoriesActions value: (uneBase categoriesActionsDans: #(  ))) and: [
			  (uneBase actionsDans: #(  ) phases: #(  )) allSatisfy: [ :a |
				  (self de: self actionsElementaires nommeComme: a) ifNil: [ false ] ifNotNil: [ :mienne | (self manqueDesTechniquesDe: a sur: mienne) not ] ] ] ]
]

{ #category : 'private' }
EbiosRMEtude >> manqueDesTechniquesDe: uneActionDeBase sur: uneAction [

	^ uneAction techniquesJamaisChoisies and: [ uneActionDeBase techniques notEmpty ]
]

{ #category : 'attack base' }
EbiosRMEtude >> phasesAttaque: desPhases [
	"The phases in a new order, inside an action."

	phasesAttaque := desPhases asArray
]

{ #category : 'operational scenarios' }
EbiosRMEtude >> scenariosOperationnels [

	^ scenariosOperationnels ifNil: [ #(  ) ]
]

{ #category : 'operational scenarios' }
EbiosRMEtude >> scenarioOperationnelDe: uneActionOuUnMode [
	"Answer the operational scenario of an action or of an operating mode, or nil."

	^ self scenariosOperationnels detect: [ :s | (s actions identityIncludes: uneActionOuUnMode) or: [ s modes identityIncludes: uneActionOuUnMode ] ] ifNone: [ nil ]
]

{ #category : 'operational scenarios' }
EbiosRMEtude >> scenariosOperationnelsDe: unScenarioStrategique [

	unScenarioStrategique ifNil: [ ^ self scenariosOperationnels select: [ :s | s scenarioStrategique isNil ] ].
	^ unScenarioStrategique memoriser: #scenariosOperationnels par: [ self scenariosOperationnels select: [ :s | s scenarioStrategique == unScenarioStrategique ] ]
]

{ #category : 'rating' }
EbiosRMEtude class >> methodesVraisemblance [
	"The methods of the fiche méthode n° 8 (EXI_M4_07): code -> text for the user, in their order."

	^ {
		  ('expresse' -> '1 – Expresse : vraisemblance cotée directement').
		  ('standard' -> '2 – Standard : probabilité de succès des actions').
		  ('avancee' -> '3 – Avancée : probabilité de succès et difficulté technique') }
]

{ #category : 'rating' }
EbiosRMEtude >> ajouterElementsCotationDe: uneBase [
	"Merge the elements of uneBase that help to rate into the study, by name: those already there are kept as they are. Answer the number added. To be called in an action of the journal."

	^ self ajouterManquants: (uneBase elementsCotationDans: self categoriesActions) dans: #elementsCotation
]

{ #category : 'rating' }
EbiosRMEtude >> ajouterGrillesCotationDe: uneBase [
	"The grids that the study has not: one saved before J44, or whose grids were deleted. To be called in an action of the journal."

	uneBase grilles do: [ :g | (self grilleCotation: g code) ifNil: [ self ajouter: g dans: #grillesCotation ] ]
]

{ #category : 'rating' }
EbiosRMEtude >> changerMethodeVraisemblance: unCode [
	"Use another method for all the operational scenarios (EXI_M4_07, EXI_M4_08), as one action; no rating is changed."

	unCode = self methodeVraisemblance ifTrue: [ ^ self ].
	(self class methodesVraisemblance anySatisfy: [ :paire | paire key = unCode ]) ifFalse: [ self error: 'Méthode inconnue : ' , unCode asString ].
	self executer: 'Changer la méthode d''évaluation de la vraisemblance' pendant: [ methodeVraisemblance := unCode ]
]

{ #category : 'rating' }
EbiosRMEtude >> elementsCotation [

	^ elementsCotation ifNil: [ #(  ) ]
]

{ #category : 'rating' }
EbiosRMEtude >> elementsCotationDe: uneCategorie [
	"Answer the elements that help to rate the actions of uneCategorie."

	^ self elementsCotation select: [ :e | e categories identityIncludes: uneCategorie ]
]

{ #category : 'rating' }
EbiosRMEtude >> elementsCotationManquantsDe: uneBase [
	"Answer the elements of uneBase whose name is not in the study."

	^ (uneBase elementsCotationDans: self categoriesActions) select: [ :e | (self de: self elementsCotation nommeComme: e) isNil ]
]

{ #category : 'rating' }
EbiosRMEtude >> grilleCotation: unCode [
	"Answer my grid 'probabilite' or 'difficulte', or nil."

	^ self grillesCotation detect: [ :g | g code = unCode ] ifNone: [ nil ]
]

{ #category : 'rating' }
EbiosRMEtude >> grillesCotation [

	^ grillesCotation ifNil: [ #(  ) ]
]

{ #category : 'rating' }
EbiosRMEtude >> methodeVraisemblance [
	"Answer the code of the method; the standard one until the user chooses."

	^ methodeVraisemblance ifNil: [ 'standard' ]
]

{ #category : 'initialization' }
EbiosRMEtude >> setGrillesCotation: desGrilles [

	grillesCotation := desGrilles asArray
]

{ #category : 'rating' }
EbiosRMEtude class >> algorithmesVraisemblance [
	"The computations of the advanced method (EXI_M4_14): code -> text for the user. The first is the one that the fiche méthode n° 8 advises."

	^ {
		  ('modes' -> '1 – Croiser les indices de chaque mode opératoire (fiche n° 8)').
		  ('global' -> '2 – Croiser les indices globaux (peut surestimer)') }
]

{ #category : 'rating' }
EbiosRMEtude >> algorithmeVraisemblance [

	^ algorithmeVraisemblance ifNil: [ 'modes' ]
]

{ #category : 'rating' }
EbiosRMEtude >> changerAlgorithmeVraisemblance: unCode [

	unCode = self algorithmeVraisemblance ifTrue: [ ^ self ].
	(self class algorithmesVraisemblance anySatisfy: [ :paire | paire key = unCode ]) ifFalse: [ self error: 'Calcul inconnu : ' , unCode asString ].
	self executer: 'Changer le calcul de la vraisemblance' pendant: [ algorithmeVraisemblance := unCode ]
]

{ #category : 'rating' }
EbiosRMEtude >> croisementDe: uneProbabilite difficulte: uneDifficulte [
	"Answer the cell changed by the user for these two levels, or nil."

	^ self croisements detect: [ :c | c probabilite == uneProbabilite and: [ c difficulte == uneDifficulte and: [ c vraisemblance notNil ] ] ] ifNone: [ nil ]
]

{ #category : 'rating' }
EbiosRMEtude >> croisements [

	^ croisements ifNil: [ #(  ) ]
]

{ #category : 'rating' }
EbiosRMEtude >> croiser: uneProbabilite difficulte: uneDifficulte donne: unNiveau [
	"Change a cell of the likelihood grid, as one action; nil or the level of the fiche gives the cell back to the fiche."

	| cellule |
	self executer: 'Changer la grille de croisement' pendant: [
		cellule := self croisementDe: uneProbabilite difficulte: uneDifficulte.
		cellule ifNotNil: [ self retirer: cellule de: #croisements ].
		(unNiveau isNil or: [ unNiveau == (self vraisemblanceParDefautPour: uneProbabilite valeur difficulte: uneDifficulte valeur) ]) ifFalse: [
			self ajouter: (EbiosRMCroisement probabilite: uneProbabilite difficulte: uneDifficulte vraisemblance: unNiveau) dans: #croisements ] ]
]

{ #category : 'rating' }
EbiosRMEtude >> vraisemblanceParDefautPour: unRangPr difficulte: unRangDiff [
	"The grid of the fiche méthode n° 8 (p. 3), whose levels go from 0 to 4. With a likelihood scale of four levels, as in the example of the fiche, V1 stands for V0 as well; with five or more, its lowest level is V0 and the ranks are shifted by one. Each grid is shifted after its own size: they may differ while the user changes them."

	| echelle decalage rang rangDans |
	echelle := (self echelleDe: 'vraisemblance') ifNil: [ ^ nil ].
	decalage := [ :uneEchelle | (uneEchelle notNil and: [ uneEchelle niveaux size >= 5 ]) ifTrue: [ 1 ] ifFalse: [ 0 ] ].
	rangDans := [ :unRang :code | unRang - (decalage value: (self grilleCotation: code)) min: 4 ].
	rang := (#( #( 1 1 1 0 0 ) #( 2 2 2 1 0 ) #( 3 3 2 2 1 ) #( 4 3 3 2 1 ) #( 4 4 3 2 1 ) ) at: (rangDans value: unRangPr value: 'probabilite') + 1) at: (rangDans value: unRangDiff value: 'difficulte') + 1.
	^ echelle niveau: ((rang + (decalage value: echelle) max: 1) min: echelle niveaux size)
]

{ #category : 'rating' }
EbiosRMEtude >> vraisemblancePour: unRangPr difficulte: unRangDiff [
	"Answer the level of the likelihood grid for two ranks: the cell changed by the user, else that of the fiche; nil when a rank is unknown."

	(unRangPr isNil or: [ unRangDiff isNil ]) ifTrue: [ ^ nil ].
	^ (self croisementDe: ((self grilleCotation: 'probabilite') niveau: unRangPr) difficulte: ((self grilleCotation: 'difficulte') niveau: unRangDiff))
		  ifNil: [ self vraisemblanceParDefautPour: unRangPr difficulte: unRangDiff ]
		  ifNotNil: [ :c | c vraisemblance ifNil: [ self vraisemblanceParDefautPour: unRangPr difficulte: unRangDiff ] ]
]

{ #category : 'risks' }
EbiosRMEtude >> risques [

	^ risques ifNil: [ #(  ) ]
]

{ #category : 'risks' }
EbiosRMEtude >> cheminsSansRisque [
	"Answer the attack paths that no risk covers, neither alone nor with their whole scenario."

	| pris |
	pris := (self risques flatCollect: [ :r | r chemins ]) asIdentitySet.
	^ self cheminsAttaque reject: [ :c | pris includes: c ]
]

{ #category : 'risks' }
EbiosRMEtude >> scenariosSansRisque [
	"Answer the strategic scenarios that no risk covers, not even by one of their paths."

	| pris |
	pris := (self risques collect: [ :r | r scenarioStrategique ]) asIdentitySet.
	^ self scenariosStrategiques reject: [ :s | pris includes: s ]
]

{ #category : 'risks' }
EbiosRMEtude >> originesSansRisque [
	"Answer what has no risk yet: strategic scenarios, attack paths left out of a scenario taken path by path, non-intentional feared events."

	| scenarios |
	scenarios := self scenariosSansRisque.
	^ scenarios asArray , (self cheminsSansRisque reject: [ :c | scenarios identityIncludes: (self scenarioDe: c) ]) asArray , self evenementsSansValeurNiRisque asArray
]

{ #category : 'risks' }
EbiosRMEtude >> evenementsSansValeurNiRisque [
	"Answer the feared events linked to no business asset (EXI_M1_15: the non-intentional risks) that no risk covers."

	| couverts |
	couverts := self evenementsCouverts.
	^ (self evenementsDe: nil) reject: [ :e | couverts includes: e ]
]

{ #category : 'risks' }
EbiosRMEtude >> ajouterRisquesManquants [
	"One risk for each strategic scenario (T62), or for each attack path, as the option of the study says. See #ajouterRisquesManquantsParChemin:."

	^ self ajouterRisquesManquantsParChemin: self decoupageRisques = 'chemin'
]

{ #category : 'risks' }
EbiosRMEtude >> ajouterRisquesManquantsParChemin: parChemin [
	"One risk for each strategic scenario that has none, or for each of its attack paths if parChemin, as in the example of the guide (v1.5, p. 72); a scenario already taken path by path gets its missing paths; one risk for each non-intentional feared event that has none. All as one action. Answer the risks added."

	| nouveaux |
	nouveaux := OrderedCollection new.
	self originesSansRisque do: [ :origine |
		(origine isKindOf: EbiosRMEvenementRedoute)
			ifTrue: [ nouveaux add: (EbiosRMRisque evenement: origine) ]
			ifFalse: [
				(origine isKindOf: EbiosRMCheminAttaque)
					ifTrue: [ nouveaux add: (EbiosRMRisque chemin: origine) ]
					ifFalse: [
						(parChemin and: [ origine chemins notEmpty ])
							ifTrue: [ origine chemins do: [ :c | nouveaux add: (EbiosRMRisque chemin: c) ] ]
							ifFalse: [ nouveaux add: (EbiosRMRisque scenario: origine) ] ] ] ].
	nouveaux ifEmpty: [ ^ #(  ) ].
	self executer: 'Ajouter les risques des scénarios' pendant: [ nouveaux do: [ :r | self ajouter: r dans: #risques ] ].
	^ nouveaux asArray
]

{ #category : 'risks' }
EbiosRMEtude >> evenementsCouverts [

	^ self memoriser: #evenementsCouverts par: [ (self risques flatCollect: [ :r | r evenementsRedoutes ]) asIdentitySet ]
]

{ #category : 'risks' }
EbiosRMEtude >> evenementsNonCouverts [
	"Answer the feared events that no risk covers (EXI_M5_03), the most severe first."

	| couverts |
	couverts := self evenementsCouverts.
	^ (self evenementsRetenus reject: [ :e | couverts includes: e ]) sorted: [ :e | e gravite ifNil: [ 0 ] ifNotNil: [ :g | g valeur ] ] descending
]

{ #category : 'risks' }
EbiosRMEtude >> valeursMetierNonCouvertes [
	"Answer the business assets none of whose feared events is covered by a risk (EXI_M5_03), those without feared event included. Not those whose events are all left out: the study says why (J74)."

	| couverts |
	couverts := self evenementsCouverts.
	^ self valeursMetier reject: [ :v |
		  | siens |
		  siens := self evenementsDe: v.
		  (siens notEmpty and: [ siens noneSatisfy: [ :e | e retenu ] ]) or: [ siens anySatisfy: [ :e | e retenu and: [ couverts includes: e ] ] ] ]
]

{ #category : 'risks' }
EbiosRMEtude >> casesStrategie [

	^ casesStrategie ifNil: [ #(  ) ]
]

{ #category : 'risks' }
EbiosRMEtude >> caseStrategieGravite: unNiveau vraisemblance: unAutre [
	"Answer the cell changed by the user for these two levels, or nil."

	^ self casesStrategie detect: [ :c | c gravite == unNiveau and: [ c vraisemblance == unAutre ] ] ifNone: [ nil ]
]

{ #category : 'risks' }
EbiosRMEtude >> strategieGravite: unNiveau vraisemblance: unAutre [
	"Answer the treatment strategy of a cell of the map: that of the user, else that of the guide."

	^ (self caseStrategieGravite: unNiveau vraisemblance: unAutre)
		  ifNil: [ self strategieParDefautGravite: unNiveau vraisemblance: unAutre ]
		  ifNotNil: [ :c | c strategie ]
]

{ #category : 'risks' }
EbiosRMEtude >> strategieParDefautGravite: unNiveau vraisemblance: unAutre [

	^ EbiosRMStrategie
		  parDefautGravite: unNiveau valeur
		  sur: unNiveau echelle niveaux size
		  vraisemblance: unAutre valeur
		  sur: unAutre echelle niveaux size
]

{ #category : 'risks' }
EbiosRMEtude >> donner: uneStrategie aLaCaseGravite: unNiveau vraisemblance: unAutre [
	"Change the strategy of a cell of the map, as one action; that of the guide gives the cell back to the guide."

	self executer: 'Changer la stratégie de la case ' , unNiveau texte , ' × ' , unAutre texte pendant: [
		(self caseStrategieGravite: unNiveau vraisemblance: unAutre) ifNotNil: [ :c | self retirer: c de: #casesStrategie ].
		(uneStrategie isNil or: [ uneStrategie = (self strategieParDefautGravite: unNiveau vraisemblance: unAutre) ]) ifFalse: [
			self ajouter: (EbiosRMCaseStrategie gravite: unNiveau vraisemblance: unAutre strategie: uneStrategie) dans: #casesStrategie ] ]
]

{ #category : 'risks' }
EbiosRMEtude >> revenirAuxStrategiesDuGuide [
	"Forget the cells changed by the user, as one action."

	self casesStrategie ifEmpty: [ ^ self ].
	self executer: 'Revenir à la stratégie du guide' pendant: [ self casesStrategie copy do: [ :c | self retirer: c de: #casesStrategie ] ]
]

{ #category : 'treatment plan' }
EbiosRMEtude >> mesures [

	^ mesures ifNil: [ #(  ) ]
]

{ #category : 'treatment plan' }
EbiosRMEtude >> mesuresDuRisque: unRisque [
	"Answer the measures of the plan that treat unRisque."

	^ unRisque memoriser: #mesuresDuPlan par: [ self mesures select: [ :m | m risques identityIncludes: unRisque ] ]
]

{ #category : 'treatment plan' }
EbiosRMEtude >> mesuresEcosystemeNonReprises [
	"Answer the measures of activity 3c that are not in the plan."

	| reprises |
	reprises := (self mesures collect: [ :m | m mesureEcosysteme ]) asIdentitySet.
	^ self mesuresEcosysteme reject: [ :m | reprises includes: m ]
]

{ #category : 'treatment plan' }
EbiosRMEtude >> reprendreMesuresEcosysteme [
	"Put the measures of activity 3c into the plan (guide v1.5, p. 76: « chaque mesure issue des différents ateliers »), each with the risks of its attack paths, as one action. Answer the measures added."

	| nouvelles |
	nouvelles := self mesuresEcosystemeNonReprises collect: [ :m |
		             EbiosRMMesure mesureEcosysteme: m risques: (self risques select: [ :r | r chemins anySatisfy: [ :c | m chemins identityIncludes: c ] ]) ].
	nouvelles ifEmpty: [ ^ nouvelles ].
	self executer: 'Reprendre les mesures sur l''écosystème' pendant: [ nouvelles do: [ :m | self ajouter: m dans: #mesures ] ].
	^ nouvelles
]

{ #category : 'treatment plan' }
EbiosRMEtude >> risquesSansMesure [
	"Answer the risks that the strategy does not accept as they are and that no measure treats (guide v1.5, p. 74)."

	^ self risques select: [ :r | r strategie notNil and: [ r strategie ~= EbiosRMStrategie acceptable and: [ (self mesuresDuRisque: r) isEmpty ] ] ]
]

{ #category : 'treatment plan' }
EbiosRMEtude >> ajouterEtapesDesEcheances [
	"Add a step for each deadline of the plan that has none, as one action. Answer the steps added."

	| mois connus nouvelles |
	connus := (self etapesPlan collect: [ :e | e mois ]) asSet.
	mois := (self mesures collect: [ :m | self moisDe: m echeance ]) asSet select: [ :n | n notNil and: [ n > 0 and: [ (connus includes: n) not ] ] ].
	nouvelles := mois asArray sort collect: [ :n | EbiosRMEtapePlan mois: n ].
	nouvelles ifEmpty: [ ^ nouvelles ].
	self executer: 'Ajouter les étapes des échéances' pendant: [ nouvelles do: [ :e | self ajouter: e dans: #etapesPlan ] ].
	^ nouvelles
]

{ #category : 'treatment plan' }
EbiosRMEtude >> debutPlan [
	"Answer T0, the Date when the treatment plan starts, or nil."

	^ debutPlan
]

{ #category : 'treatment plan' }
EbiosRMEtude >> debutPlan: uneDate [

	debutPlan := uneDate
]

{ #category : 'treatment plan' }
EbiosRMEtude >> etapesDuPlan [
	"Answer the steps of the plan in the order of time."

	^ self etapesPlan sorted: [ :a :b | a mois <= b mois ]
]

{ #category : 'treatment plan' }
EbiosRMEtude >> etapesPlan [

	^ etapesPlan ifNil: [ #(  ) ]
]

{ #category : 'treatment plan' }
EbiosRMEtude >> mesuresHorsEtapes [
	"Answer the measures that no step can count: neither done nor with a deadline, or with a date while the start of the plan is not given."

	^ self mesures select: [ :m | m statut ~= 'Terminé' and: [ m echeance isNil or: [ m echeance isInteger not and: [ self debutPlan isNil ] ] ] ]
]

{ #category : 'treatment plan' }
EbiosRMEtude >> moisDe: uneEcheance [
	"Answer the number of whole months, from the start of the plan, in which a deadline is over; nil when it cannot be told."

	| mois |
	(uneEcheance isNil or: [ uneEcheance isInteger ]) ifTrue: [ ^ uneEcheance ].
	self debutPlan ifNil: [ ^ nil ].
	mois := (uneEcheance year - self debutPlan year) * 12 + uneEcheance monthIndex - self debutPlan monthIndex.
	^ (self debutPlan addMonths: mois) < uneEcheance ifTrue: [ mois + 1 ] ifFalse: [ mois ]
]

{ #category : 'follow-up' }
EbiosRMEtude >> cadreSuivi [
	"Answer how the risks are followed up: indicators, governance, committees; a formatted text (guide v1.5, p. 81)."

	^ cadreSuivi ifNil: [ '' ]
]

{ #category : 'follow-up' }
EbiosRMEtude >> cadreSuivi: unTexte [

	cadreSuivi := unTexte
]

{ #category : 'risks' }
EbiosRMEtude class >> decoupagesRisques [
	"How « Ajouter les risques des scénarios » cuts them (T62): code -> text for the user."

	^ {
		  ('scenario' -> 'Un risque par scénario stratégique').
		  ('chemin' -> 'Un risque par chemin d''attaque') }
]

{ #category : 'risks' }
EbiosRMEtude >> decoupageRisques [

	^ decoupageRisques ifNil: [ 'scenario' ]
]

{ #category : 'risks' }
EbiosRMEtude >> changerDecoupageRisques: unCode [
	"For the risks to come: those of the study do not change."

	unCode = self decoupageRisques ifTrue: [ ^ self ].
	(self class decoupagesRisques anySatisfy: [ :paire | paire key = unCode ]) ifFalse: [ self error: 'Découpage inconnu : ' , unCode asString ].
	self executer: 'Changer le découpage des risques' pendant: [ decoupageRisques := unCode ]
]

{ #category : 'propositions' }
EbiosRMEtude >> propositions [
	"The marks « à valider » (EbiosRMProposition)."

	^ propositions ifNil: [ #(  ) ]
]

{ #category : 'propositions' }
EbiosRMEtude >> propositionsDe: unCode [

	^ self propositions select: [ :p | p activite = unCode ]
]

{ #category : 'propositions' }
EbiosRMEtude >> estAValider: unElement [

	^ (self memoriser: #elementsAValider par: [ (self propositions collect: [ :p | p element ]) asIdentitySet ]) includes: unElement
]

{ #category : 'propositions' }
EbiosRMEtude >> proposer: desElements activite: unCode [
	"Mark desElements as proposed by a robot, in the current action of the journal."

	| marques |
	marques := ((self propositionsDe: unCode) collect: [ :p | p element ]) asIdentitySet.
	desElements do: [ :e |
		(marques includes: e) ifFalse: [
			marques add: e.
			self ajouter: (EbiosRMProposition element: e activite: unCode) dans: #propositions ] ]
]

{ #category : 'propositions' }
EbiosRMEtude >> valider: desPropositions [
	"The user takes desPropositions on: their marks go, as one action."

	desPropositions ifEmpty: [ ^ self ].
	self executer: (desPropositions size = 1 ifTrue: [ 'Valider une proposition' ] ifFalse: [ 'Valider ' , desPropositions size printString , ' propositions' ]) pendant: [
		propositions := self propositions reject: [ :p | desPropositions identityIncludes: p ] ]
]

{ #category : 'propositions' }
EbiosRMEtude >> propositionsDeBase [
	"What a robot proposed for the lists of the knowledge base, not validated yet (J72): a base has no marks, so it is not written before."

	| listes |
	listes := (categoriesSources , categoriesObjectifs , categoriesPartiesPrenantes , phasesAttaque , categoriesActions , actionsElementaires , elementsCotation) asIdentitySet.
	^ self propositions select: [ :p | listes includes: p element ]
]
