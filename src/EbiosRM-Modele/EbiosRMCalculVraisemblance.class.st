"
I compute the likelihood of an operational scenario from its ratings (EXI_M4_14, J45), with the method of the study and the rules of the fiche méthode n° 8 of the ANSSI. I keep nothing in the study.

From action to action, towards the objective:
	probability = Min (own, Max (those of the actions that lead to it))
	difficulty = Max (own, Min (those of the actions that lead to it))
Max and Min are for OU. With ET, all of them are needed: the lowest probability, the highest difficulty (rule of the tool, T46; the fiche only covers OU).

- express: the likelihood given to the scenario, else the highest one given to its operating modes;
- standard: the probability index at the objective, read on the likelihood scale;
- advanced, 'modes' (the rule that the fiche advises): each way to the objective gets the likelihood of its own two indices, by the grid; the scenario gets the highest one;
- advanced, 'global': the two indices of the whole graph are crossed. The fiche warns that it may overestimate: they may come from different operating modes.

The likelihood is unknown (nil) as long as an action that counts has no rating, or an operating mode is not coherent (EbiosRMCoherenceMode; #modesIncoherents): a missing rating, or a missing action, is never replaced by a guess.

What the attacker would choose (EXI_M4_17, J46): #voiesMoindreEffort, the most likely ways, #cheminMoindreEffort, the easiest actions to take in them, and #actionsCritiques, the most probable or easiest actions. Nothing is answered while a rating is missing.

#niveauPropose: the fiche notes that long chains (about ten actions) are overestimated; I propose one level less, which the user applies or not.
"
Class {
	#name : 'EbiosRMCalculVraisemblance',
	#superclass : 'Object',
	#instVars : [
		'scenario',
		'etude',
		'voies',
		'incoherents'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMCalculVraisemblance class >> scenario: unScenario etude: uneEtude [

	^ self new
		  setScenario: unScenario etude: uneEtude;
		  yourself
]

{ #category : 'accessing' }
EbiosRMCalculVraisemblance class >> longueChaine [
	"About ten actions, as an indication (fiche méthode n° 8, p. 5)."

	^ 10
]

{ #category : 'private' }
EbiosRMCalculVraisemblance >> actionsMenantA: uneAction [
	"uneAction and all those from which it is reached."

	| vues aVoir |
	vues := IdentitySet new.
	aVoir := OrderedCollection with: uneAction.
	[ aVoir isEmpty ] whileFalse: [
		| courante |
		courante := aVoir removeFirst.
		(vues includes: courante) ifFalse: [
			vues add: courante.
			aVoir addAll: courante predecesseurs ] ].
	^ scenario actions select: [ :a | vues includes: a ]
]

{ #category : 'checking' }
EbiosRMCalculVraisemblance >> actionsHorsModes [
	"The actions that reach the objective outside every operating mode, when some are entered: they count as ways of their own."

	scenario modes ifEmpty: [ ^ #(  ) ].
	^ scenario versObjectif reject: [ :a | scenario modes anySatisfy: [ :m | m actions identityIncludes: a ] ]
]

{ #category : 'checking' }
EbiosRMCalculVraisemblance >> actionsNonCotees [
	"The actions that lead to the objective and miss a rating of the method."

	| sansIssue |
	sansIssue := scenario actionsSansIssue.
	^ (scenario actionsSansCote: etude methodeVraisemblance) reject: [ :a | sansIssue identityIncludes: a ]
]

{ #category : 'testing' }
EbiosRMCalculVraisemblance >> avecDifficulte [

	^ etude methodeVraisemblance = 'avancee'
]

{ #category : 'computing' }
EbiosRMCalculVraisemblance >> combiner: desRangs plusGrand: aBoolean [

	(desRangs includes: nil) ifTrue: [ ^ nil ].
	^ aBoolean
		  ifTrue: [ desRangs max ]
		  ifFalse: [ desRangs min ]
]

{ #category : 'computing' }
EbiosRMCalculVraisemblance >> difficulte [
	"The rank of the difficulty of the scenario, or nil."

	^ (self avecDifficulte and: [ self modesIncoherents isEmpty ])
		  ifTrue: [ self indice: #difficulte dans: scenario actions ]
		  ifFalse: [ nil ]
]

{ #category : 'testing' }
EbiosRMCalculVraisemblance >> estExpresse [

	^ etude methodeVraisemblance = 'expresse'
]

{ #category : 'computing' }
EbiosRMCalculVraisemblance >> indice: unCritere dans: desActions [
	"The index at the objective, passing only through desActions: that of the easiest action that reaches it (OU). nil when none reaches it."

	| finales cumuls |
	finales := self finalesDe: desActions.
	finales ifEmpty: [ ^ nil ].
	cumuls := IdentityDictionary new.
	^ self
		  combiner: (finales collect: [ :a | self indice: unCritere de: a dans: desActions cumuls: cumuls ])
		  plusGrand: unCritere = #probabilite
]

{ #category : 'computing' }
EbiosRMCalculVraisemblance >> indice: unCritere de: uneAction dans: desActions cumuls: unDictionnaire [
	"The cumulated index of uneAction, a rank or nil. The scenario holds no cycle."

	^ unDictionnaire at: uneAction ifAbsent: [
		  | propre precedentes cumul resultat probabilite |
		  probabilite := unCritere = #probabilite.
		  propre := (uneAction perform: unCritere) ifNotNil: [ :n | n valeur ].
		  precedentes := uneAction predecesseurs select: [ :a | desActions identityIncludes: a ].
		  resultat := precedentes
			              ifEmpty: [ propre ]
			              ifNotEmpty: [
				              cumul := self
					                       combiner: (precedentes collect: [ :a | self indice: unCritere de: a dans: desActions cumuls: unDictionnaire ])
					                       plusGrand: (uneAction estEt ifTrue: [ probabilite not ] ifFalse: [ probabilite ]).
				              self combiner: { propre. cumul } plusGrand: probabilite not ].
		  unDictionnaire at: uneAction put: resultat ]
]

{ #category : 'computing' }
EbiosRMCalculVraisemblance >> longueurDe: desActions [
	"The number of actions of the longest chain among desActions."

	| longueurs mesurer |
	longueurs := IdentityDictionary new.
	mesurer := nil.
	mesurer := [ :a |
	           longueurs at: a ifAbsent: [
		           longueurs at: a put: 1 + ((a predecesseurs select: [ :p | desActions identityIncludes: p ]) inject: 0 into: [ :max :p | max max: (mesurer value: p) ]) ] ].
	^ desActions inject: 0 into: [ :max :a | max max: (mesurer value: a) ]
]

{ #category : 'private' }
EbiosRMCalculVraisemblance >> niveau: unRang [
	"The level of the likelihood scale of rank unRang, at most the highest."

	| echelle |
	unRang ifNil: [ ^ nil ].
	echelle := (etude echelleDe: 'vraisemblance') ifNil: [ ^ nil ].
	^ echelle niveau: (unRang min: echelle niveaux size)
]

{ #category : 'computing' }
EbiosRMCalculVraisemblance >> niveauPropose [
	"One level less than the likelihood when it only comes from long chains, or nil. It is never applied by itself (T46)."

	| niveau retenues |
	self estExpresse ifTrue: [ ^ nil ].
	niveau := self vraisemblance ifNil: [ ^ nil ].
	niveau valeur > 1 ifFalse: [ ^ nil ].
	retenues := self voiesRetenues.
	(retenues notEmpty and: [ retenues allSatisfy: [ :v | v longueur >= self class longueChaine ] ]) ifFalse: [ ^ nil ].
	^ self niveau: niveau valeur - 1
]

{ #category : 'computing' }
EbiosRMCalculVraisemblance >> probabilite [
	"The rank of the probability of success of the scenario, or nil."

	^ (self estExpresse or: [ self modesIncoherents notEmpty ])
		  ifTrue: [ nil ]
		  ifFalse: [ self indice: #probabilite dans: scenario actions ]
]

{ #category : 'accessing' }
EbiosRMCalculVraisemblance >> scenario [

	^ scenario
]

{ #category : 'initialization' }
EbiosRMCalculVraisemblance >> setScenario: unScenario etude: uneEtude [

	scenario := unScenario.
	etude := uneEtude
]

{ #category : 'computing' }
EbiosRMCalculVraisemblance >> voieDe: desActions mode: unMode [

	| voie |
	voie := EbiosRMVoieAttaque new
		        mode: unMode;
		        actions: desActions;
		        longueur: (self longueurDe: desActions);
		        yourself.
	(unMode notNil and: [ self modesIncoherents includes: unMode ]) ifTrue: [ ^ voie ].
	voie probabilite: (self indice: #probabilite dans: desActions).
	self avecDifficulte
		ifTrue: [
			voie difficulte: (self indice: #difficulte dans: desActions).
			voie vraisemblance: (etude vraisemblancePour: voie probabilite difficulte: voie difficulte) ]
		ifFalse: [ voie vraisemblance: (self niveau: voie probabilite) ].
	^ voie
]

{ #category : 'computing' }
EbiosRMCalculVraisemblance >> voies [
	"Answer the ways to the objective: the operating modes, without indices when they are not coherent, then one for each action that reaches it outside them. Without any operating mode entered, the ways are found from the graph."

	voies ifNotNil: [ ^ voies ].
	self estExpresse ifTrue: [
		^ voies := scenario modes collect: [ :m |
			           EbiosRMVoieAttaque new
				           mode: m;
				           actions: m actions;
				           vraisemblance: m vraisemblanceDirecte;
				           longueur: (self longueurDe: m actions);
				           yourself ] ].
	^ voies := ((scenario modes reject: [ :m | m actions isEmpty ]) collect: [ :m | self voieDe: m actions mode: m ]) , ((scenario modes
			            ifEmpty: [ scenario versObjectif ]
			            ifNotEmpty: [ self actionsHorsModes ]) collect: [ :a | self voieDe: (self actionsMenantA: a) mode: nil ])
]

{ #category : 'computing' }
EbiosRMCalculVraisemblance >> voiesRetenues [
	"The most likely ways: those that give the likelihood of the scenario."

	| cotees plusHaute |
	cotees := self voies select: [ :v | v vraisemblance notNil ].
	cotees ifEmpty: [ ^ #(  ) ].
	plusHaute := (cotees collect: [ :v | v vraisemblance valeur ]) max.
	^ cotees select: [ :v | v vraisemblance valeur = plusHaute ]
]

{ #category : 'computing' }
EbiosRMCalculVraisemblance >> vraisemblance [
	"Answer the likelihood of the scenario (EbiosRMNiveau), or nil."

	self estExpresse ifTrue: [ ^ scenario vraisemblanceDirecte ifNil: [ self voiesRetenues ifEmpty: [ nil ] ifNotEmpty: [ :v | v first vraisemblance ] ] ].
	self modesIncoherents ifNotEmpty: [ ^ nil ].
	self avecDifficulte ifFalse: [ ^ self niveau: self probabilite ].
	etude algorithmeVraisemblance = 'global' ifTrue: [ ^ etude vraisemblancePour: self probabilite difficulte: self difficulte ].
	(self voies isEmpty or: [ self voies anySatisfy: [ :v | v vraisemblance isNil ] ]) ifTrue: [ ^ nil ].
	^ self voiesRetenues first vraisemblance
]

{ #category : 'critical points' }
EbiosRMCalculVraisemblance >> actionsCritiques [
	"The actions leading to the objective that are the most probable (standard method), or that the likelihood grid ranks highest for their own probability and difficulty (advanced method). Several when they are equal."

	| candidates rang rangs |
	self estExpresse ifTrue: [ ^ #(  ) ].
	candidates := scenario actions copyWithoutAll: scenario actionsSansIssue.
	(candidates isEmpty or: [ self actionsNonCotees notEmpty ]) ifTrue: [ ^ #(  ) ].
	rang := [ :a |
	        self avecDifficulte
		        ifTrue: [ (etude vraisemblancePour: a probabilite valeur difficulte: a difficulte valeur) ifNil: [ 0 ] ifNotNil: [ :n | n valeur ] ]
		        ifFalse: [ a probabilite valeur ] ].
	rangs := candidates collect: rang.
	^ candidates select: [ :a | (rang value: a) = rangs max ]
]

{ #category : 'critical points' }
EbiosRMCalculVraisemblance >> cheminMoindreEffort [
	"The actions to take in the ways of least effort, in the order of the scenario: from the objective back, where one of several actions is enough (OU), those that another one beats are left out."

	| retenues |
	self estExpresse ifTrue: [ ^ #(  ) ].
	retenues := IdentitySet new.
	self voiesMoindreEffort do: [ :voie |
		| pr diff aVoir |
		pr := IdentityDictionary new.
		diff := IdentityDictionary new.
		voie actions do: [ :a |
			self indice: #probabilite de: a dans: voie actions cumuls: pr.
			self avecDifficulte ifTrue: [ self indice: #difficulte de: a dans: voie actions cumuls: diff ] ].
		aVoir := OrderedCollection withAll: (self plusFaciles: (self finalesDe: voie actions) probabilites: pr difficultes: diff).
		[ aVoir isEmpty ] whileFalse: [
			| action precedentes |
			action := aVoir removeFirst.
			(retenues includes: action) ifFalse: [
				retenues add: action.
				precedentes := action predecesseurs select: [ :p | voie actions identityIncludes: p ].
				aVoir addAll: (action estEt
						 ifTrue: [ precedentes ]
						 ifFalse: [ self plusFaciles: precedentes probabilites: pr difficultes: diff ]) ] ] ].
	^ scenario actions select: [ :a | retenues includes: a ]
]

{ #category : 'private' }
EbiosRMCalculVraisemblance >> finalesDe: desActions [

	^ scenario versObjectif select: [ :a | desActions identityIncludes: a ]
]

{ #category : 'critical points' }
EbiosRMCalculVraisemblance >> plusFaciles: desActions probabilites: pr difficultes: diff [
	"desActions without those that another one beats: at least as probable and as easy, and better on one of the two (cumulated indices). diff is empty with the standard method."

	| indice |
	indice := [ :a | { (pr at: a). (diff at: a ifAbsent: [ 0 ]) negated } ].
	^ desActions reject: [ :a |
		  | ia |
		  ia := indice value: a.
		  desActions anySatisfy: [ :b |
			  | ib |
			  ib := indice value: b.
			  ib ~= ia and: [ ib first >= ia first and: [ ib second >= ia second ] ] ] ]
]

{ #category : 'critical points' }
EbiosRMCalculVraisemblance >> voiesMoindreEffort [
	"The most likely ways to the objective; with the advanced method, equal ones are told apart by the lowest difficulty, then by the highest probability. Several when nothing tells them apart."

	| retenues minimum maximum |
	(self voies isEmpty or: [ self estExpresse not and: [ self voies anySatisfy: [ :v | v vraisemblance isNil ] ] ]) ifTrue: [ ^ #(  ) ].
	retenues := self voiesRetenues.
	(self estExpresse or: [ retenues isEmpty ]) ifTrue: [ ^ retenues ].
	self avecDifficulte ifTrue: [
		minimum := (retenues collect: [ :v | v difficulte ]) min.
		retenues := retenues select: [ :v | v difficulte = minimum ] ].
	maximum := (retenues collect: [ :v | v probabilite ]) max.
	^ retenues select: [ :v | v probabilite = maximum ]
]

{ #category : 'checking' }
EbiosRMCalculVraisemblance >> modesIncoherents [
	"The operating modes that are no way to the objective: nothing is computed until they are corrected."

	^ incoherents ifNil: [ incoherents := scenario modesIncoherents ]
]
