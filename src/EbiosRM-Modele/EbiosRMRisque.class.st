"
I am a risk scenario (workshop 5, EXI_M5_01 to EXI_M5_04, J49): what the risk map places and what the treatment deals with. I have a reference (R1…), a sentence (#libelle) and a #description.

I come from a strategic scenario (#scenario, EbiosRMScenarioStrategique), as the guide says (v1.5, p. 71; T62), or from only one of its attack paths (#chemin, EbiosRMCheminAttaque), as in the example of the guide (p. 72): one of the two is given, never both. My severity is that of the strategic scenario; my likelihood is the highest one of the operational scenarios of what I cover (#chemins), else that of the strategic scenario (EXI_M3_16, T55). Both change in their own workshops, never here.

The guide also lets a non-intentional or non-targeted risk in (p. 71, note 35; EXI_M1_15): I then have neither scenario nor path. I may come from a feared event (#evenement), whose severity is mine; else the user gives my severity (#graviteDirecte); my likelihood is given directly (#vraisemblanceDirecte).

My treatment strategy (EXI_M5_04) is that of my cell of the map (EbiosRMEtude>>#strategieGravite:vraisemblance:), unless the user decides another one, with a justification (EbiosRMElement>>#evaluation:).

My residual levels (activity 5c, EXI_M5_08, EXI_M5_09, J51), once the measures of the treatment plan are applied, are my initial ones until the user gives others (#graviteReevaluee, #vraisemblanceReevaluee). They are « forced » (#residuelForce) when the plan does not explain them: no measure treats me, or a level is higher than the initial one; #justificationResiduelle then says why.

The sheet of my residual risk (EXI_M5_12, J52; guide, p. 78), « RR1 »: its own sentence (#libelleResiduel, mine by default), #descriptionResiduelle with the impacts to fear, #vulnerabilitesResiduelles, #facteursAggravants (negligence, error…) and #suiviResiduel, the particular measures of follow-up and control. The rest of the sheet comes from the study.

I am deleted with my scenario, my path or my feared event.
"
Class {
	#name : 'EbiosRMRisque',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#description => EbiosRMAttribut',
		'#scenario => EbiosRMAttribut',
		'#chemin => EbiosRMAttribut',
		'#evenement => EbiosRMAttribut',
		'#graviteDirecte => EbiosRMAttribut',
		'#vraisemblanceDirecte => EbiosRMAttribut',
		'#strategieForcee => EbiosRMAttribut',
		'#strategieJustification => EbiosRMAttribut',
		'#graviteReevaluee => EbiosRMAttribut',
		'#vraisemblanceReevaluee => EbiosRMAttribut',
		'#justificationResiduelle => EbiosRMAttribut',
		'#libelleResiduel => EbiosRMAttribut',
		'#descriptionResiduelle => EbiosRMAttribut',
		'#vulnerabilitesResiduelles => EbiosRMAttribut',
		'#facteursAggravants => EbiosRMAttribut',
		'#suiviResiduel => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMRisque class >> activite [

	^ '5a'
]

{ #category : 'versions' }
EbiosRMRisque class >> activiteDe: nomAttribut [

	(#( #strategieForcee #strategieJustification ) includes: nomAttribut) ifTrue: [ ^ '5b' ].
	(self attributsResiduels includes: nomAttribut) ifTrue: [ ^ '5c' ].
	^ super activiteDe: nomAttribut
]

{ #category : 'instance creation' }
EbiosRMRisque class >> chemin: unChemin [
	"The risk of only one attack path, under its name: the user then writes the sentence."

	^ (self libelle: unChemin libelle)
		  setChemin: unChemin;
		  yourself
]

{ #category : 'instance creation' }
EbiosRMRisque class >> evenement: unEvenement [
	"The non-intentional risk of a feared event."

	^ (self libelle: unEvenement libelle)
		  evenement: unEvenement;
		  yourself
]

{ #category : 'evaluations' }
EbiosRMRisque class >> libelleEvaluation: unNom [

	^ 'la stratégie de traitement'
]

{ #category : 'model' }
EbiosRMRisque class >> nomType [

	^ 'risque'
]

{ #category : 'model' }
EbiosRMRisque class >> prefixe [

	^ 'R'
]

{ #category : 'model' }
EbiosRMRisque class >> suppressionAvecCible [

	^ #( #scenario #chemin #evenement )
]

{ #category : 'accessing' }
EbiosRMRisque >> chemin [
	"Answer the only attack path that I cover (EbiosRMCheminAttaque), or nil: a whole scenario, or a risk outside workshops 3 and 4."

	^ chemin
]

{ #category : 'accessing' }
EbiosRMRisque >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMRisque >> description: unTexte [

	description := unTexte
]

{ #category : 'testing' }
EbiosRMRisque >> estIntentionnel [
	"Whether I come from the scenarios of workshops 3 and 4."

	^ scenario notNil or: [ chemin notNil ]
]

{ #category : 'accessing' }
EbiosRMRisque >> evenement [
	"Answer the feared event I come from when I have neither scenario nor path, or nil."

	^ evenement
]

{ #category : 'accessing' }
EbiosRMRisque >> evenement: unEvenement [

	evenement := unEvenement
]

{ #category : 'accessing' }
EbiosRMRisque >> evenementsRetenus [
	"The feared events covered that the study keeps (J74): those that count."

	^ self evenementsRedoutes select: [ :e | e retenu ]
]

{ #category : 'accessing' }
EbiosRMRisque >> evenementsRedoutes [
	"The feared events that I cover (EXI_M5_03)."

	chemin ifNotNil: [ ^ chemin evenementsRedoutes ].
	scenario ifNotNil: [ ^ scenario evenementsRedoutes ].
	^ evenement ifNil: [ #(  ) ] ifNotNil: [ { evenement } ]
]

{ #category : 'levels' }
EbiosRMRisque >> gravite [
	"Answer my initial severity (EbiosRMNiveau), or nil."

	self estIntentionnel ifTrue: [ ^ self scenarioStrategique ifNotNil: [ :s | s gravite ] ].
	^ self graviteDeLEvenement ifNil: [ graviteDirecte ]
]

{ #category : 'private' }
EbiosRMRisque >> graviteDeLEvenement [
	"The severity given by my own feared event, or nil: an event left out gives none (J74)."

	^ (evenement notNil and: [ evenement retenu ]) ifTrue: [ evenement gravite ] ifFalse: [ nil ]
]

{ #category : 'levels' }
EbiosRMRisque >> graviteDirecte: unNiveau [

	graviteDirecte := unNiveau
]

{ #category : 'testing' }
EbiosRMRisque >> graviteSaisie [
	"Whether the user gives my severity here."

	^ self estIntentionnel not and: [ self graviteDeLEvenement isNil ]
]

{ #category : 'levels' }
EbiosRMRisque >> niveauDeRisque [
	"« Faible », « Moyen », « Élevé » (guide, p. 74), or an empty text."

	^ EbiosRMStrategie niveauDeRisque: self strategie
]

{ #category : 'levels' }
EbiosRMRisque >> origineVraisemblance [
	"Answer the scenario that gives my likelihood: an operational or a strategic one, or nil."

	self estIntentionnel ifFalse: [ ^ nil ].
	^ self scenarioOperationnelRetenu ifNil: [ self scenarioStrategique ifNotNil: [ :s | s vraisemblance ifNotNil: [ s ] ] ]
]

{ #category : 'accessing' }
EbiosRMRisque >> scenarioOperationnelRetenu [
	"The most likely operational scenario of what I cover, or nil when none has a likelihood."

	| cotes |
	cotes := self scenariosOperationnels select: [ :s | s vraisemblance notNil ].
	^ cotes ifEmpty: [ nil ] ifNotEmpty: [ cotes detectMax: [ :s | s vraisemblance valeur ] ]
]

{ #category : 'accessing' }
EbiosRMRisque >> scenarioStrategique [
	"My scenario, or that of my path, or nil."

	chemin ifNil: [ ^ scenario ].
	^ self racine ifNotNil: [ :etude | etude scenarioDe: chemin ]
]

{ #category : 'accessing' }
EbiosRMRisque >> scenariosOperationnels [

	self estIntentionnel ifFalse: [ ^ #(  ) ].
	^ self racine ifNil: [ #(  ) ] ifNotNil: [ :etude |
		  chemin
			  ifNil: [ etude scenariosOperationnelsDe: scenario ]
			  ifNotNil: [ etude scenariosOperationnels select: [ :s | s chemin == chemin ] ] ]
]

{ #category : 'initialization' }
EbiosRMRisque >> setChemin: unChemin [

	chemin := unChemin
]

{ #category : 'accessing' }
EbiosRMRisque >> source [
	"Answer the risk origin (EbiosRMSourceRisque) of my scenario, or nil."

	^ (self scenarioStrategique ifNotNil: [ :s | s couple ]) ifNotNil: [ :c | c source ]
]

{ #category : 'levels' }
EbiosRMRisque >> strategie [
	"Answer my treatment strategy (a text of EbiosRMStrategie), or nil while I have no place on the map."

	^ (self evaluation: #strategie) valeur
]

{ #category : 'levels' }
EbiosRMRisque >> strategieCalculee [
	"That of my cell of the map."

	| g v |
	g := self gravite ifNil: [ ^ nil ].
	v := self vraisemblance ifNil: [ ^ nil ].
	^ self racine ifNotNil: [ :etude | etude strategieGravite: g vraisemblance: v ]
]

{ #category : 'levels' }
EbiosRMRisque >> vraisemblance [
	"Answer my initial likelihood (EbiosRMNiveau), or nil."

	self estIntentionnel ifFalse: [ ^ vraisemblanceDirecte ].
	^ self origineVraisemblance ifNotNil: [ :s | s vraisemblance ]
]

{ #category : 'levels' }
EbiosRMRisque >> vraisemblanceDirecte: unNiveau [

	vraisemblanceDirecte := unNiveau
]

{ #category : 'versions' }
EbiosRMRisque class >> attributsResiduels [
	"What is entered in activity 5c."

	^ #( #graviteReevaluee #vraisemblanceReevaluee #justificationResiduelle #libelleResiduel #descriptionResiduelle #vulnerabilitesResiduelles #facteursAggravants #suiviResiduel )
]

{ #category : 'residual risk' }
EbiosRMRisque >> estReevalue [
	"Whether my residual levels differ from the initial ones."

	^ self graviteResiduelle ~~ self gravite or: [ self vraisemblanceResiduelle ~~ self vraisemblance ]
]

{ #category : 'residual risk' }
EbiosRMRisque >> graviteResiduelle [

	^ graviteReevaluee ifNil: [ self gravite ]
]

{ #category : 'residual risk' }
EbiosRMRisque >> justificationResiduelle [

	^ justificationResiduelle ifNil: [ '' ]
]

{ #category : 'residual risk' }
EbiosRMRisque >> justificationResiduelle: unTexte [

	justificationResiduelle := unTexte
]

{ #category : 'residual risk' }
EbiosRMRisque >> mesures [
	"The measures of the treatment plan that treat me."

	^ self racine ifNil: [ #(  ) ] ifNotNil: [ :etude | etude mesuresDuRisque: self ]
]

{ #category : 'residual risk' }
EbiosRMRisque >> niveauResiduel [
	"« Faible », « Moyen », « Élevé », or an empty text."

	^ EbiosRMStrategie niveauDeRisque: self strategieResiduelle
]

{ #category : 'residual risk' }
EbiosRMRisque >> reevaluerGravite: unNiveau vraisemblance: unAutre [
	"Give my residual levels, as one action; nil or the initial level follows the initial one."

	self executer: 'Réévaluer le risque ' , self reference pendant: [
		graviteReevaluee := unNiveau == self gravite ifTrue: [ nil ] ifFalse: [ unNiveau ].
		vraisemblanceReevaluee := unAutre == self vraisemblance ifTrue: [ nil ] ifFalse: [ unAutre ] ]
]

{ #category : 'residual risk' }
EbiosRMRisque >> residuelForce [
	"EXI_M5_09: a residual level that the treatment plan does not explain."

	| plusHaut |
	self estReevalue ifFalse: [ ^ false ].
	plusHaut := [ :residuel :initial | residuel notNil and: [ initial notNil and: [ residuel valeur > initial valeur ] ] ].
	^ self mesures isEmpty or: [ (plusHaut value: self graviteResiduelle value: self gravite) or: [ plusHaut value: self vraisemblanceResiduelle value: self vraisemblance ] ]
]

{ #category : 'residual risk' }
EbiosRMRisque >> strategieResiduelle [
	"That of my residual cell of the map; while I am not reevaluated, my own strategy."

	| g v |
	self estReevalue ifFalse: [ ^ self strategie ].
	g := self graviteResiduelle ifNil: [ ^ nil ].
	v := self vraisemblanceResiduelle ifNil: [ ^ nil ].
	^ self racine ifNotNil: [ :etude | etude strategieGravite: g vraisemblance: v ]
]

{ #category : 'residual risk' }
EbiosRMRisque >> vraisemblanceResiduelle [

	^ vraisemblanceReevaluee ifNil: [ self vraisemblance ]
]

{ #category : 'accessing' }
EbiosRMRisque >> impacts [
	"The impacts of my feared events (activity 1c), each once."

	^ self memoriser: #impacts par: [ (self evenementsRetenus flatCollect: [ :e | e impacts ]) asOrderedCollection removeDuplicates asArray ]
]

{ #category : 'residual risk' }
EbiosRMRisque >> descriptionResiduelle [

	^ descriptionResiduelle ifNil: [ '' ]
]

{ #category : 'residual risk' }
EbiosRMRisque >> descriptionResiduelle: unTexte [

	descriptionResiduelle := unTexte
]

{ #category : 'residual risk' }
EbiosRMRisque >> vulnerabilitesResiduelles [

	^ vulnerabilitesResiduelles ifNil: [ '' ]
]

{ #category : 'residual risk' }
EbiosRMRisque >> vulnerabilitesResiduelles: unTexte [

	vulnerabilitesResiduelles := unTexte
]

{ #category : 'residual risk' }
EbiosRMRisque >> facteursAggravants [

	^ facteursAggravants ifNil: [ '' ]
]

{ #category : 'residual risk' }
EbiosRMRisque >> facteursAggravants: unTexte [

	facteursAggravants := unTexte
]

{ #category : 'residual risk' }
EbiosRMRisque >> suiviResiduel [

	^ suiviResiduel ifNil: [ '' ]
]

{ #category : 'residual risk' }
EbiosRMRisque >> suiviResiduel: unTexte [

	suiviResiduel := unTexte
]

{ #category : 'residual risk' }
EbiosRMRisque >> libelleResiduel [

	^ libelleResiduel ifNil: [ self libelle ifNil: [ '' ] ]
]

{ #category : 'residual risk' }
EbiosRMRisque >> libelleResiduel: unTexte [
	"An empty text, or my own sentence, follows my own sentence again."

	libelleResiduel := (unTexte isNil or: [ unTexte trimBoth isEmpty or: [ unTexte = self libelle ] ])
		                   ifTrue: [ nil ]
		                   ifFalse: [ unTexte ]
]

{ #category : 'residual risk' }
EbiosRMRisque >> referenceResiduelle [
	"RR1 for R1."

	^ 'R' , (self reference ifNil: [ '' ])
]

{ #category : 'instance creation' }
EbiosRMRisque class >> scenario: unScenario [
	"The risk of a whole strategic scenario, under its name: the user then writes the sentence."

	^ (self libelle: unScenario libelle)
		  setScenario: unScenario;
		  yourself
]

{ #category : 'accessing' }
EbiosRMRisque >> chemins [
	"The attack paths that I cover: all those of my scenario, or only mine."

	chemin ifNotNil: [ ^ { chemin } ].
	^ scenario ifNil: [ #(  ) ] ifNotNil: [ scenario chemins ]
]

{ #category : 'accessing' }
EbiosRMRisque >> cheminsSansVraisemblance [
	"The attack paths that I cover and to which workshop 4 gives no likelihood, while it gives one to others: mine could be higher."

	| cotes |
	self scenarioOperationnelRetenu ifNil: [ ^ #(  ) ].
	cotes := (self scenariosOperationnels select: [ :s | s vraisemblance notNil ]) collect: [ :s | s chemin ].
	^ self chemins reject: [ :c | cotes identityIncludes: c ]
]

{ #category : 'accessing' }
EbiosRMRisque >> origine [
	"What I come from: a strategic scenario, an attack path, a feared event, or nil."

	^ scenario ifNil: [ chemin ifNil: [ evenement ] ]
]

{ #category : 'accessing' }
EbiosRMRisque >> scenario [
	"Answer the strategic scenario that I cover as a whole, or nil. See #scenarioStrategique."

	^ scenario
]

{ #category : 'initialization' }
EbiosRMRisque >> setScenario: unScenario [

	scenario := unScenario
]
