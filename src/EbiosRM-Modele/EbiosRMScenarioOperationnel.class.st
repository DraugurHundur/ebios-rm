"
I am an operational scenario (activity 4a, EXI_M4_01, EXI_M4_05, J42): how a risk origin may carry out an attack path of a strategic scenario, step by step. I have a reference (SO1…), a name (#libelle), a #description, the strategic scenario I detail (#scenarioStrategique, EbiosRMScenarioStrategique) and, among its paths, the attack path (#chemin, EbiosRMCheminAttaque) I correspond to (the guide, v1.5, p. 62: « un scénario opérationnel correspondant à un chemin d'attaque stratégique »).

My #actions (EbiosRMActionScenario) are numbered in their order; each one names the actions that lead to it (its predecessors), and I refuse a cycle. My operating modes (#modes, EbiosRMModeOperatoire) each go through some of my actions.

My targeted objective is that of the couple of my strategic scenario; the actions that reach it are #versObjectif, and the graph names it #texteObjectif, short when #libelleObjectif is set (« Vol et exploitation de données de R&D », fiche méthode 8). An action with several predecessors combines them with OU or ET (EbiosRMActionScenario>>#operateur, J43).
"
Class {
	#name : 'EbiosRMScenarioOperationnel',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#scenarioStrategique => EbiosRMAttribut',
		'#chemin => EbiosRMAttribut',
		'#description => EbiosRMAttribut',
		'#actions => EbiosRMAttribut',
		'#modes => EbiosRMAttribut',
		'#versObjectif => EbiosRMAttribut',
		'#libelleObjectif => EbiosRMAttribut',
		'#vraisemblanceDirecte => EbiosRMAttribut',
		'#vraisemblanceForcee => EbiosRMAttribut',
		'#vraisemblanceJustification => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMScenarioOperationnel class >> activite [

	^ '4a'
]

{ #category : 'model' }
EbiosRMScenarioOperationnel class >> composants [

	^ #( #actions #modes )
]

{ #category : 'model' }
EbiosRMScenarioOperationnel class >> nomType [

	^ 'scénario opérationnel'
]

{ #category : 'model' }
EbiosRMScenarioOperationnel class >> prefixe [

	^ 'SO'
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> actionNumero: unEntier [
	"Answer my action numbered unEntier, or nil."

	^ (unEntier isInteger and: [ unEntier between: 1 and: self actions size ])
		  ifTrue: [ self actions at: unEntier ]
		  ifFalse: [ nil ]
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> actions [

	^ actions ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> actions: desActions [
	"Set the order of my actions (the same actions)."

	actions := desActions asArray
]

{ #category : 'parsing' }
EbiosRMScenarioOperationnel >> actionsDuTexte: unTexte [
	"Answer my actions numbered in unTexte (« 3, 4 5 »), in my order; signal EbiosRMSaisieInvalide for a number I do not have."

	| numeros |
	numeros := (unTexte ifNil: [ '' ]) substrings: ' ,;'.
	numeros := numeros collect: [ :mot |
		           | n |
		           n := mot isAllDigits ifTrue: [ mot asNumber ] ifFalse: [ nil ].
		           (self actionNumero: n) ifNil: [
			           EbiosRMSaisieInvalide signal: 'Refusé : « ' , mot , ' » n''est pas un numéro d''action du scénario (1 à ' , self actions size printString , ').' ].
		           n ].
	^ (numeros asSet asSortedCollection collect: [ :n | self actionNumero: n ]) asArray
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> actionsSansBienSupport [
	"EXI_M4_05: each action applies to a supporting asset."

	^ self actions select: [ :a | a bienSupport isNil ]
]

{ #category : 'actions' }
EbiosRMScenarioOperationnel >> ajouterAction: uneAction apres: uneAutre [
	"Add uneAction just after uneAutre (at the end when nil), as one action; answer uneAction."

	self executer: 'Ajouter une action au scénario ' , self reference pendant: [
		self ajouter: uneAction dans: #actions.
		(uneAutre notNil and: [ self actions identityIncludes: uneAutre ]) ifTrue: [
			| liste |
			liste := (self actions copyWithout: uneAction) asOrderedCollection.
			liste add: uneAction afterIndex: (liste identityIndexOf: uneAutre).
			self actions: liste ] ].
	^ uneAction
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> chemin [
	"Answer my attack path (EbiosRMCheminAttaque), or nil."

	^ chemin
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> chemin: unChemin scenario: unScenario [
	"Correspond to unChemin, a path of unScenario."

	scenarioStrategique := unScenario.
	chemin := unChemin
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> description: aString [

	description := aString
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> mene: uneAction a: uneAutre [
	"Answer whether uneAutre follows uneAction, directly or not."

	| vues aVoir |
	vues := IdentitySet new.
	aVoir := OrderedCollection withAll: (self successeursDe: uneAction).
	[ aVoir isEmpty ] whileFalse: [
		| courante |
		courante := aVoir removeFirst.
		courante == uneAutre ifTrue: [ ^ true ].
		(vues includes: courante) ifFalse: [
			vues add: courante.
			aVoir addAll: (self successeursDe: courante) ] ].
	^ false
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> modes [

	^ modes ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> modesDe: uneAction [
	"Answer the operating modes that go through uneAction."

	^ self modes select: [ :m | m actions identityIncludes: uneAction ]
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> numeroDe: uneActionOuUnMode [
	"Answer the number of one of my actions or of my operating modes, or 0."

	^ (self actions identityIndexOf: uneActionOuUnMode) max: (self modes identityIndexOf: uneActionOuUnMode)
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> objectif [
	"Answer the targeted objective: the couple of my strategic scenario (EbiosRMCouple), or nil."

	^ scenarioStrategique ifNotNil: [ :s | s couple ]
]

{ #category : 'actions' }
EbiosRMScenarioOperationnel >> predecesseursDe: uneAction sont: desActions [
	"Set the predecessors of uneAction, one of mine; signal EbiosRMSaisieInvalide, changing nothing, for an action of another scenario, for uneAction itself, and for a cycle."

	self verifierPredecesseursDe: uneAction parmi: desActions.
	uneAction predecesseurs: (self actions select: [ :a | desActions identityIncludes: a ]).
	uneAction predecesseurs size < 2 ifTrue: [ uneAction operateur: nil ]
]

{ #category : 'actions' }
EbiosRMScenarioOperationnel >> verifierPredecesseursDe: uneAction parmi: desActions [
	"Signal EbiosRMSaisieInvalide when desActions cannot precede uneAction (see #predecesseursDe:sont:)."

	desActions do: [ :p |
		(self actions identityIncludes: p) ifFalse: [ EbiosRMSaisieInvalide signal: 'Refusé : cette action n''est pas dans le scénario ' , self reference , '.' ].
		p == uneAction ifTrue: [
			EbiosRMSaisieInvalide signal: 'Refusé : l''action ' , (self numeroDe: uneAction) printString , ' ne peut pas se précéder elle-même.' ].
		(self mene: uneAction a: p) ifTrue: [
			EbiosRMSaisieInvalide signal: 'Refusé : l''action ' , (self numeroDe: uneAction) printString , ' mène déjà à l''action '
				, (self numeroDe: p) printString , ' ; ce lien fermerait une boucle.' ] ]
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> scenarioStrategique [

	^ scenarioStrategique
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> scenarioStrategique: unScenario [
	"Detail unScenario; my path is forgotten when it is not one of its paths."

	scenarioStrategique := unScenario.
	(chemin notNil and: [ unScenario isNil or: [ (unScenario chemins identityIncludes: chemin) not ] ]) ifTrue: [ chemin := nil ]
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> successeursDe: uneAction [

	^ self actions select: [ :a | a predecesseurs identityIncludes: uneAction ]
]

{ #category : 'parsing' }
EbiosRMScenarioOperationnel >> texteNumeros: desActions [
	"« 3, 4, 5 »."

	^ ', ' join: (desActions collect: [ :a | (self numeroDe: a) printString ])
]

{ #category : 'actions' }
EbiosRMScenarioOperationnel >> deplacer: uneAction de: unDecalage [
	"Move uneAction by unDecalage places (-1: earlier), as one action; answer whether it moved. Its links do not change, only the numbers."

	| liste index cible |
	liste := self actions asOrderedCollection.
	index := liste identityIndexOf: uneAction.
	cible := index + unDecalage.
	(index > 0 and: [ cible between: 1 and: liste size ]) ifFalse: [ ^ false ].
	self executer: 'Déplacer l''action' pendant: [
		liste swap: index with: cible.
		actions := liste asArray ].
	^ true
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> actionsSansIssue [
	"Answer the actions that do not lead to the targeted objective yet: neither linked to it nor followed by an action that leads to it."

	^ self memoriser: #actionsSansIssue par: [ self actions reject: [ :a | (self versObjectif identityIncludes: a) or: [ self versObjectif anySatisfy: [ :f | self mene: a a: f ] ] ] ]
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> libelleObjectif [

	^ libelleObjectif
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> libelleObjectif: aString [
	"The name of the targeted objective in my graph; empty: that of the couple."

	libelleObjectif := (aString isNil or: [ aString trimBoth isEmpty ])
		                   ifTrue: [ nil ]
		                   ifFalse: [ aString ]
]

{ #category : 'actions' }
EbiosRMScenarioOperationnel >> mener: uneAction aLObjectif: aBoolean [
	"Link uneAction, one of mine, to the targeted objective, or remove that link."

	| liste |
	liste := self versObjectif copyWithout: uneAction.
	aBoolean ifTrue: [ liste := liste copyWith: uneAction ].
	versObjectif := self actions select: [ :a | liste identityIncludes: a ]
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> texteObjectif [
	"The node of the targeted objective: my #libelleObjectif, else « OV2 » and the name of the couple, else « Objectif visé »."

	libelleObjectif ifNotNil: [ ^ libelleObjectif ].
	^ self objectif
		  ifNil: [ 'Objectif visé' ]
		  ifNotNil: [ :c | c reference , ' ' , (c libelle ifNil: [ '' ]) ]
]

{ #category : 'accessing' }
EbiosRMScenarioOperationnel >> versObjectif [
	"Answer my actions that reach the targeted objective, in my order."

	^ versObjectif ifNil: [ #(  ) ]
]

{ #category : 'versions' }
EbiosRMScenarioOperationnel class >> activiteDe: nomAttribut [
	"The ratings are entered in activity 4b."

	(#( #vraisemblanceDirecte #vraisemblanceForcee #vraisemblanceJustification ) includes: nomAttribut) ifTrue: [ ^ '4b' ].
	^ super activiteDe: nomAttribut
]

{ #category : 'rating' }
EbiosRMScenarioOperationnel >> vraisemblanceDirecte [
	"Answer the likelihood given directly by the user (a level of the scale of the study), or nil: the express method (EXI_M4_09, J44). It is kept when the study uses another method."

	^ vraisemblanceDirecte
]

{ #category : 'rating' }
EbiosRMScenarioOperationnel >> vraisemblanceDirecte: unNiveau [

	vraisemblanceDirecte := unNiveau
]

{ #category : 'rating' }
EbiosRMScenarioOperationnel >> actionsSansCote: uneMethode [
	"Answer my actions that miss a rating of uneMethode: the probability of success ('standard'), the technical difficulty as well ('avancee'); none for 'expresse'."

	uneMethode = 'expresse' ifTrue: [ ^ #(  ) ].
	^ self actions select: [ :a | a probabilite isNil or: [ uneMethode = 'avancee' and: [ a difficulte isNil ] ] ]
]

{ #category : 'evaluations' }
EbiosRMScenarioOperationnel class >> libelleEvaluation: unNom [

	^ 'la vraisemblance'
]

{ #category : 'evaluations' }
EbiosRMScenarioOperationnel >> calcul [
	"Answer the computation of my likelihood with the method of my study (EbiosRMCalculVraisemblance), or nil outside a study."

	^ self memoriser: #calcul par: [ (self journal ifNotNil: [ :j | j racine ]) ifNotNil: [ :etude | EbiosRMCalculVraisemblance scenario: self etude: etude ] ]
]

{ #category : 'evaluations' }
EbiosRMScenarioOperationnel >> appliquerNiveauPropose [
	"Force the level proposed for a long chain, with its reason, as one action (T46). Answer whether there was one."

	| calcul niveau |
	calcul := self calcul ifNil: [ ^ false ].
	niveau := calcul niveauPropose ifNil: [ ^ false ].
	self
		forcer: #vraisemblance
		a: niveau
		justification: 'Un niveau de moins que le calcul : chaîne de ' , (calcul voiesRetenues collect: [ :v | v longueur ]) max printString , ' actions (fiche méthode n° 8).'.
	^ true
]

{ #category : 'evaluations' }
EbiosRMScenarioOperationnel >> vraisemblance [
	"Answer my likelihood (EbiosRMNiveau): forced (EXI_M4_16), else computed, else nil."

	^ (self evaluation: #vraisemblance) valeur
]

{ #category : 'evaluations' }
EbiosRMScenarioOperationnel >> vraisemblanceCalculee [

	^ self calcul ifNotNil: [ :c | c vraisemblance ]
]

{ #category : 'evaluations' }
EbiosRMScenarioOperationnel >> vraisemblanceForcee [
	"Answer the likelihood forced by the user, or nil to follow the computation."

	^ vraisemblanceForcee
]

{ #category : 'checking' }
EbiosRMScenarioOperationnel >> coherenceDe: unMode [
	"Answer the check of one of my operating modes (EbiosRMCoherenceMode)."

	^ EbiosRMCoherenceMode scenario: self actions: unMode actions
]

{ #category : 'checking' }
EbiosRMScenarioOperationnel >> modesIncoherents [
	"Answer my operating modes that are no way to the objective; those without action are still to be entered."

	^ self memoriser: #modesIncoherents par: [ self modes select: [ :m | m actions notEmpty and: [ (self coherenceDe: m) estCoherent not ] ] ]
]

{ #category : 'actions' }
EbiosRMScenarioOperationnel >> basculer: uneAction dansLeMode: unMode [
	"Put uneAction into unMode, or take it out, as one action."

	self executer: 'Changer les actions du mode opératoire' pendant: [
		unMode actions: (self actions select: [ :a | (unMode actions identityIncludes: a) ~= (a == uneAction) ]) ]
]
