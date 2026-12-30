"
I am a strategic scenario (activity 3b, EXI_M3_18, EXI_M3_19, J37): how a risk origin could reach its target objective. My #libelle is my name, my #description describes me; my #couple is the couple risk origin / target objective (EbiosRMCouple) I come from, kept in workshop 2; my #chemins are my attack paths (EbiosRMCheminAttaque), each one a sequence of events.

The guide (v1.5, p. 50-52) gives one scenario per couple, with one to three paths. My severity (J38, EXI_M3_21, EXI_M3_22) is the highest severity of the feared events of my paths, unless the user forces it, with a justification (EbiosRMElement>>#evaluation:). The guide of the Club EBIOS on this severity advises to make a path that reaches only less severe events a scenario of its own: #cheminsMoinsGraves names them.

My likelihood (EXI_M3_16), for a study without workshop 4, is proposed from the relevance of my couple, rank for rank on the likelihood scale of the study (Faible: V1, Moyenne: V2, Élevée: V3); the user may force another one.
"
Class {
	#name : 'EbiosRMScenarioStrategique',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#couple => EbiosRMAttribut',
		'#description => EbiosRMAttribut',
		'#chemins => EbiosRMAttribut',
		'#graviteForcee => EbiosRMAttribut',
		'#graviteJustification => EbiosRMAttribut',
		'#vraisemblanceForcee => EbiosRMAttribut',
		'#vraisemblanceJustification => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMScenarioStrategique class >> activite [

	^ '3b'
]

{ #category : 'model' }
EbiosRMScenarioStrategique class >> composants [

	^ #( #chemins )
]

{ #category : 'instance creation' }
EbiosRMScenarioStrategique class >> libelle: unNom couple: unCouple [

	^ self new
		  libelle: unNom;
		  couple: unCouple;
		  yourself
]

{ #category : 'model' }
EbiosRMScenarioStrategique class >> nomType [

	^ 'scénario stratégique'
]

{ #category : 'model' }
EbiosRMScenarioStrategique class >> prefixe [

	^ 'SS'
]

{ #category : 'accessing' }
EbiosRMScenarioStrategique >> chemins [

	^ chemins ifNil: [ #(  ) ]
]

{ #category : 'initialization' }
EbiosRMScenarioStrategique >> setChemins: desChemins [

	chemins := desChemins asArray
]

{ #category : 'accessing' }
EbiosRMScenarioStrategique >> couple [
	"Answer the couple risk origin / target objective I come from, or nil."

	^ couple
]

{ #category : 'accessing' }
EbiosRMScenarioStrategique >> couple: unCouple [

	couple := unCouple
]

{ #category : 'accessing' }
EbiosRMScenarioStrategique >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMScenarioStrategique >> description: aString [

	description := aString
]

{ #category : 'accessing' }
EbiosRMScenarioStrategique >> evenementsRetenus [
	"The feared events reached that the study keeps (J74): those that count."

	^ self evenementsRedoutes select: [ :e | e retenu ]
]

{ #category : 'accessing' }
EbiosRMScenarioStrategique >> evenementsRedoutes [
	"Answer the feared events reached by my paths, without duplicates, in the order of my paths."

	^ (self chemins flatCollect: [ :c | c evenementsRedoutes ]) asOrderedCollection removeDuplicates asArray
]

{ #category : 'accessing' }
EbiosRMScenarioStrategique >> partiesPrenantes [
	"Answer the stakeholders my paths go through, without duplicates."

	^ (self chemins flatCollect: [ :c | c partiesPrenantes ]) asOrderedCollection removeDuplicates asArray
]

{ #category : 'evaluations' }
EbiosRMScenarioStrategique class >> libelleEvaluation: unNom [

	^ unNom = #gravite
		  ifTrue: [ 'la gravité' ]
		  ifFalse: [ 'la vraisemblance' ]
]

{ #category : 'evaluations' }
EbiosRMScenarioStrategique >> cheminsMoinsGraves [
	"Answer my paths whose feared events are all less severe than my computed severity (guide of the Club EBIOS on the severity of strategic scenarios): candidates for a scenario of their own."

	| gravite |
	gravite := self graviteCalculee ifNil: [ ^ #(  ) ].
	^ self chemins select: [ :c |
		  | niveau |
		  niveau := self graviteDe: c.
		  niveau notNil and: [ niveau valeur < gravite valeur ] ]
]

{ #category : 'evaluations' }
EbiosRMScenarioStrategique >> gravite [
	"Answer my severity (EbiosRMNiveau): forced, else computed, else nil."

	^ (self evaluation: #gravite) valeur
]

{ #category : 'evaluations' }
EbiosRMScenarioStrategique >> graviteCalculee [
	"The highest severity of the feared events of my paths (EXI_M3_21)."

	| niveaux |
	niveaux := (self evenementsRetenus collect: [ :e | e gravite ]) reject: [ :each | each isNil ].
	^ niveaux ifEmpty: [ nil ] ifNotEmpty: [ niveaux first echelle plusHaut: niveaux ]
]

{ #category : 'evaluations' }
EbiosRMScenarioStrategique >> graviteDe: unChemin [
	"The highest severity of the feared events of unChemin, or nil."

	| niveaux |
	niveaux := (unChemin evenementsRetenus collect: [ :e | e gravite ]) reject: [ :each | each isNil ].
	^ niveaux ifEmpty: [ nil ] ifNotEmpty: [ niveaux first echelle plusHaut: niveaux ]
]

{ #category : 'evaluations' }
EbiosRMScenarioStrategique >> vraisemblance [

	^ (self evaluation: #vraisemblance) valeur
]

{ #category : 'evaluations' }
EbiosRMScenarioStrategique >> vraisemblanceCalculee [
	"The level of the likelihood scale of the study of the same rank as the relevance of my couple (EXI_M3_16), or nil. The study is the root of my journal: a scenario outside a study proposes nothing."

	^ self vraisemblanceDans: (self journal ifNotNil: [ :j | j racine echelleDe: 'vraisemblance' ])
]

{ #category : 'evaluations' }
EbiosRMScenarioStrategique >> vraisemblanceDans: uneEchelle [
	"The likelihood proposed from the relevance of my couple, on uneEchelle (the likelihood scale of the study): the level of the same rank, or nil."

	| rang |
	uneEchelle ifNil: [ ^ nil ].
	couple ifNil: [ ^ nil ].
	rang := couple rangPertinence.
	rang = 0 ifTrue: [ ^ nil ].
	^ uneEchelle niveau: (rang min: uneEchelle niveaux size)
]

