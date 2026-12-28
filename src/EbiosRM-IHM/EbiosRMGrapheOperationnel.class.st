"
I build the attack graph of an operational scenario (EXI_M4_06, J43), as the figures of the guide (v1.5, p. 63) and of fiche méthode 8 show it, with the graph of J08 (EbiosRMGrapheAttaque): one column per phase of the attack sequence of the study, the actions of the scenario numbered as in its table (« 3. Intrusion via… »), their links, ET or OU where several actions lead to one, and the targeted objective on the right, reached by the actions linked to it. The operating modes are those entered in the scenario, in their order.

With #methode: ('standard' or 'avancee', J45), each action shows its ratings and, once the likelihood can be computed, the cumulated indices of fiche méthode 8; the objective shows the global ones. #pointsCritiques: also brings out the most critical actions and the way of least effort (EXI_M4_17, J46). #modeMontre: brings out one operating mode, with the links that it misses; an operating mode that is not coherent (EbiosRMCoherenceMode) has no colour in the graph, and the legend says so.

An action without phase goes into the first column; the control of page 4a points it out.

	(EbiosRMGrapheOperationnel scenario: unScenario phases: etude phasesAttaque) graphe
"
Class {
	#name : 'EbiosRMGrapheOperationnel',
	#superclass : 'Object',
	#instVars : [
		'scenario',
		'phases',
		'methode',
		'calcul',
		'noeuds',
		'modeMontre'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMGrapheOperationnel class >> scenario: unScenario phases: desPhases [

	^ self new
		  setScenario: unScenario phases: desPhases;
		  yourself
]

{ #category : 'building' }
EbiosRMGrapheOperationnel >> graphe [
	"Answer the graph (EbiosRMGrapheAttaque); each node knows its action (#objet), the objective knows the scenario."

	| graphe objectif libelles |
	libelles := phases collect: [ :p | p libelle ifNil: [ '' ] ].
	libelles ifEmpty: [ libelles := EbiosRMGrapheAttaque phasesParDefaut ].
	graphe := EbiosRMGrapheAttaque titre: scenario reference , ' ' , (scenario libelle ifNil: [ '' ]) phases: libelles.
	noeuds := IdentityDictionary new.
	scenario actions doWithIndex: [ :a :i |
		| noeud |
		noeud := (EbiosRMNoeudAttaque action: i printString , '. ' , (a libelle ifNil: [ '' ]) phase: (self colonneDe: a))
			         objet: a;
			         yourself.
		a estEt ifTrue: [ noeud operateur: #et ].
		noeuds at: a put: (graphe ajouter: noeud) ].
	objectif := graphe ajouter: ((EbiosRMNoeudAttaque objectif: scenario texteObjectif)
			             objet: scenario;
			             yourself).
	scenario actions do: [ :a | a predecesseurs do: [ :p | graphe relier: (noeuds at: p) a: (noeuds at: a) ] ].
	scenario versObjectif do: [ :a | graphe relier: (noeuds at: a) a: objectif ].
	scenario modes do: [ :m |
		(scenario modesIncoherents includes: m)
			ifTrue: [ graphe mode: (m libelle ifNil: [ '' ]) , ' (incohérent, non tracé : voir l''onglet « Modes opératoires » de l''activité 4a)' noeuds: #(  ) ]
			ifFalse: [ graphe mode: (m libelle ifNil: [ '' ]) noeuds: (m actions collect: [ :a | noeuds at: a ]) ] ].
	self coter: graphe.
	calcul ifNotNil: [ self montrerPointsCritiquesDans: graphe ].
	modeMontre ifNotNil: [ self montrerModeDans: graphe ].
	^ graphe
]

{ #category : 'private' }
EbiosRMGrapheOperationnel >> colonneDe: uneAction [
	"The number of the column of its phase; 1 without phase."

	| index |
	index := phases identityIndexOf: uneAction phase.
	^ index = 0
		  ifTrue: [ 1 ]
		  ifFalse: [ index ]
]

{ #category : 'initialization' }
EbiosRMGrapheOperationnel >> setScenario: unScenario phases: desPhases [

	scenario := unScenario.
	phases := desPhases asArray
]

{ #category : 'building' }
EbiosRMGrapheOperationnel >> coter: unGraphe [
	"Give the ratings of the method to the nodes. The indices are cumulated only when no rating is missing and every operating mode is coherent: the graph would show a result that the study does not have."

	(#( 'standard' 'avancee' ) includes: methode) ifFalse: [ ^ self ].
	unGraphe noeuds do: [ :n |
		n estAction ifTrue: [
			n probabilite: (n objet probabilite ifNotNil: [ :niveau | niveau valeur ]).
			methode = 'avancee' ifTrue: [ n difficulte: (n objet difficulte ifNotNil: [ :niveau | niveau valeur ]) ] ] ].
	((scenario actionsSansCote: methode) isEmpty and: [ scenario versObjectif notEmpty and: [ scenario modesIncoherents isEmpty ] ])
		ifTrue: [ unGraphe cumuler ]
		ifFalse: [ unGraphe sansCumul ]
]

{ #category : 'accessing' }
EbiosRMGrapheOperationnel >> methode: unCode [
	"Show the ratings of the method unCode; none by default."

	methode := unCode
]

{ #category : 'building' }
EbiosRMGrapheOperationnel >> montrerPointsCritiquesDans: unGraphe [

	| chemin |
	calcul actionsCritiques do: [ :a | (noeuds at: a) critique: true ].
	chemin := calcul cheminMoindreEffort.
	chemin ifNotEmpty: [ unGraphe chemin: (chemin collect: [ :a | noeuds at: a ]) , { unGraphe noeuds last } ]
]

{ #category : 'accessing' }
EbiosRMGrapheOperationnel >> pointsCritiques: unCalcul [
	"Bring out what unCalcul (EbiosRMCalculVraisemblance) finds, with the ratings of its method."

	calcul := unCalcul
]

{ #category : 'accessing' }
EbiosRMGrapheOperationnel >> modeMontre: unMode [
	"An operating mode of the scenario to bring out, or nil."

	modeMontre := unMode
]

{ #category : 'building' }
EbiosRMGrapheOperationnel >> montrerModeDans: unGraphe [

	| coherence manquants |
	modeMontre actions ifEmpty: [ ^ self ].
	coherence := scenario coherenceDe: modeMontre.
	manquants := OrderedCollection new.
	coherence predecesseursManquants do: [ :paire | paire value do: [ :p | manquants add: (noeuds at: p) -> (noeuds at: paire key) ] ].
	coherence actionsSansSuite do: [ :a | (scenario successeursDe: a) do: [ :s | manquants add: (noeuds at: a) -> (noeuds at: s) ] ].
	unGraphe montrerMode: (modeMontre actions collect: [ :a | noeuds at: a ]) liensManquants: manquants
]
