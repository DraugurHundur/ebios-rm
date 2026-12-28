"
I test the operational scenarios (J42, EXI_M4_01, EXI_M4_05; J43, EXI_M4_06): the example of the guide (v1.5, p. 63-64), the predecessors of an action and the refused cycles, the operators ET and OU, the link to the targeted objective, deletions, and the file.
"
Class {
	#name : 'EbiosRMScenariosOperationnelsTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude',
		'scenario'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMScenariosOperationnelsTest >> action: unNumero [

	^ scenario actionNumero: unNumero
]

{ #category : 'running' }
EbiosRMScenariosOperationnelsTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier4a.
	scenario := etude scenariosOperationnels first
]

{ #category : 'tests' }
EbiosRMScenariosOperationnelsTest >> testActionsDuTexte [

	self assert: (scenario actionsDuTexte: '5, 3 ;4 3') equals: { (self action: 3). (self action: 4). (self action: 5) }.
	self assert: (scenario actionsDuTexte: '') isEmpty.
	self should: [ scenario actionsDuTexte: '14' ] raise: EbiosRMSaisieInvalide.
	self should: [ scenario actionsDuTexte: 'trois' ] raise: EbiosRMSaisieInvalide.
	self assert: (scenario texteNumeros: (self action: 9) predecesseurs) equals: '3, 4, 5'
]

{ #category : 'tests' }
EbiosRMScenariosOperationnelsTest >> testBoucleRefusee [
	"Action 9 leads to 12: 12 cannot precede 9; an action cannot precede itself; nothing changes."

	| avant |
	avant := (self action: 9) predecesseurs.
	etude journal executer: 'Boucle' pendant: [
		self
			should: [ scenario predecesseursDe: (self action: 9) sont: { (self action: 12) } ]
			raise: EbiosRMSaisieInvalide
			whoseDescriptionIncludes: 'l''action 9 mène déjà à l''action 12'
			description: 'cycle'.
		self should: [ scenario predecesseursDe: (self action: 9) sont: { (self action: 9) } ] raise: EbiosRMSaisieInvalide ].
	self assert: (self action: 9) predecesseurs equals: avant.
	etude journal executer: 'Lier' pendant: [ scenario predecesseursDe: (self action: 9) sont: { (self action: 6). (self action: 3) } ].
	self assert: (self action: 9) predecesseurs equals: { (self action: 3). (self action: 6) }.
	self assert: (scenario mene: (self action: 6) a: (self action: 11))
]

{ #category : 'tests' }
EbiosRMScenariosOperationnelsTest >> testChangerDeScenarioStrategique [
	"The path is forgotten when it is not one of the new scenario's paths."

	| ss1 ss2 |
	ss1 := etude scenariosStrategiques first.
	ss2 := etude scenariosStrategiques second.
	etude journal executer: 'SS' pendant: [ scenario scenarioStrategique: ss1 ].
	self assert: scenario chemin identicalTo: ss1 chemins first.
	etude journal executer: 'SS' pendant: [ scenario scenarioStrategique: ss2 ].
	self assert: scenario chemin isNil.
	self assert: scenario objectif reference equals: 'OV1'.
	etude journal annuler.
	self assert: scenario chemin identicalTo: ss1 chemins first.
	self assert: (etude scenariosOperationnelsDe: ss1) equals: { scenario }
]

{ #category : 'tests' }
EbiosRMScenariosOperationnelsTest >> testExempleDuGuide [
	"The graph of p. 63: 12 actions in the four phases, their links, the targeted objective reached by 6, 8 and 12, the three operating modes of p. 64."

	| phases |
	self assert: scenario reference equals: 'SO1'.
	self assert: scenario chemin reference equals: 'CA1'.
	self assert: scenario scenarioStrategique reference equals: 'SS1'.
	self assert: scenario objectif reference equals: 'OV2'.
	self assert: scenario actions size equals: 12.
	phases := etude phasesAttaque collect: [ :p | (scenario actions select: [ :a | a phase == p ]) size ].
	self assert: phases asArray equals: #( 2 6 2 2 ).
	self assert: ((self action: 5) actionElementaire libelle beginsWith: 'Site piégé').
	self assert: (scenario successeursDe: (self action: 1)) equals: { (self action: 3). (self action: 4). (self action: 5). (self action: 6) }.
	self assert: (scenario texteNumeros: (self action: 9) predecesseurs) equals: '3, 4, 5'.
	self assert: (scenario successeursDe: (self action: 12)) isEmpty.
	self assert: (scenario texteNumeros: scenario versObjectif) equals: '6, 8, 12'.
	self assert: scenario texteObjectif equals: 'Vol et exploitation de données de R&D'.
	self assert: scenario actionsSansIssue isEmpty.
	self assert: (scenario actions noneSatisfy: [ :a | a estEt ]).
	self assert: (scenario modes collect: [ :m | scenario texteNumeros: m actions ]) asArray equals: #( '1, 3, 4, 5, 9, 10, 11, 12' '1, 6' '2, 7, 8' ).
	self assert: (scenario modesDe: (self action: 1)) size equals: 2.
	self assert: scenario actionsSansBienSupport equals: { (self action: 1). (self action: 2) }.
	self assert: (self action: 4) bienSupport libelle equals: 'Messagerie'.
	self assert: etude biensSupports size equals: 9.
	self assert: (scenario actions collect: [ :a | a bienSupport ifNil: [ '' ] ifNotNil: [ :b | b reference ] ]) asArray equals: #( '' '' 'BS8' 'BS7' 'BS6' 'BS9' 'BS9' 'BS6' 'BS8' 'BS8' 'BS1' 'BS6' ).
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMScenariosOperationnelsTest >> testFichier [

	| relue s |
	etude journal executer: 'Phase propre, ET' pendant: [
		(self action: 1) phase: etude phasesAttaque second.
		(self action: 9) operateur: #et ].
	relue := EbiosRMFormatEtude new etudeDepuis: (EbiosRMFormatEtude new texteDe: etude).
	s := relue scenariosOperationnels first.
	self assert: s actions size equals: 12.
	self assert: s chemin identicalTo: relue cheminsAttaque first.
	self assert: s scenarioStrategique identicalTo: relue scenariosStrategiques first.
	self assert: (s texteNumeros: (s actionNumero: 9) predecesseurs) equals: '3, 4, 5'.
	self assert: (s texteNumeros: s versObjectif) equals: '6, 8, 12'.
	self assert: s libelleObjectif equals: 'Vol et exploitation de données de R&D'.
	self assert: (s actionNumero: 9) estEt.
	self assert: (s modes collect: [ :m | s texteNumeros: m actions ]) asArray equals: #( '1, 3, 4, 5, 9, 10, 11, 12' '1, 6' '2, 7, 8' ).
	self assert: (s actionNumero: 1) phase identicalTo: relue phasesAttaque second.
	self assert: (s actionNumero: 2) phasePropre isNil.
	self assert: (s actionNumero: 4) actionElementaire identicalTo: (relue actionsElementaires detect: [ :a | a reference = 'AE5' ]).
	self assert: (s actionNumero: 4) bienSupport identicalTo: (relue biensSupports detect: [ :b | b libelle = 'Messagerie' ])
]

{ #category : 'tests' }
EbiosRMScenariosOperationnelsTest >> testPhasePropre [
	"An action follows the phase of its elementary action unless another is set; setting that same phase forgets it."

	| rentrer |
	rentrer := etude phasesAttaque second.
	etude journal executer: 'Phase' pendant: [ (self action: 1) phase: rentrer ].
	self assert: (self action: 1) phasePropre identicalTo: rentrer.
	etude journal executer: 'Phase' pendant: [ (self action: 1) phase: etude phasesAttaque first ].
	self assert: (self action: 1) phasePropre isNil.
	self assert: (self action: 1) phase identicalTo: etude phasesAttaque first
]

{ #category : 'tests' }
EbiosRMScenariosOperationnelsTest >> testSuppressions [
	"A deleted action leaves the predecessors, the operating modes and the link to the objective; a deleted path, elementary action or supporting asset leaves the scenario and its actions."

	| douze |
	douze := self action: 12.
	(etude suppressionDe: { douze }) executer.
	self assert: scenario actions size equals: 11.
	self assert: (scenario texteNumeros: scenario versObjectif) equals: '6, 8'.
	self assert: (scenario texteNumeros: scenario modes first actions) equals: '1, 3, 4, 5, 9, 10, 11'.
	self assert: (scenario texteNumeros: scenario actionsSansIssue) equals: '3, 4, 5, 9, 10, 11'.
	etude journal annuler.
	self assert: (scenario texteNumeros: scenario versObjectif) equals: '6, 8, 12'.
	(etude suppressionDe: { scenario chemin }) executer.
	self assert: scenario chemin isNil.
	self assert: scenario scenarioStrategique reference equals: 'SS1'.
	(etude suppressionDe: { (self action: 4) bienSupport }) executer.
	self assert: (self action: 4) bienSupport isNil.
	(etude suppressionDe: { (self action: 4) actionElementaire }) executer.
	self assert: (self action: 4) actionElementaire isNil.
	self assert: scenario actions size equals: 12.
	(etude suppressionDe: { scenario }) executer.
	self assert: etude scenariosOperationnels isEmpty.
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMScenariosOperationnelsTest >> testOperateurs [
	"EXI_M4_06: ET or OU between the predecessors of an action; OU by default, forgotten with fewer than two predecessors."

	| neuf |
	neuf := self action: 9.
	self assert: neuf operateur equals: #ou.
	etude journal executer: 'ET' pendant: [ neuf operateur: #et ].
	self assert: neuf estEt.
	etude journal executer: 'Un seul' pendant: [ scenario predecesseursDe: neuf sont: { (self action: 3) } ].
	self deny: neuf estEt.
	etude journal annuler.
	self assert: neuf estEt.
	etude journal executer: 'OU' pendant: [ neuf operateur: #ou ].
	self assert: neuf operateur equals: #ou
]

{ #category : 'tests' }
EbiosRMScenariosOperationnelsTest >> testVersObjectif [
	"The actions that reach the targeted objective; those that lead nowhere yet; the name of the objective."

	| nouvelle |
	etude journal executer: 'Action' pendant: [
		nouvelle := scenario ajouter: (EbiosRMActionScenario libelle: 'Impasse') dans: #actions.
		scenario predecesseursDe: nouvelle sont: { (self action: 2) } ].
	self assert: scenario actionsSansIssue equals: { nouvelle }.
	etude journal executer: 'Objectif' pendant: [ scenario mener: nouvelle aLObjectif: true ].
	self assert: (scenario texteNumeros: scenario versObjectif) equals: '6, 8, 12, 13'.
	self assert: scenario actionsSansIssue isEmpty.
	etude journal executer: 'Objectif' pendant: [ scenario mener: (self action: 6) aLObjectif: false ].
	self assert: scenario actionsSansIssue equals: { (self action: 6) }.
	etude journal executer: 'Nom' pendant: [ scenario libelleObjectif: '  ' ].
	self assert: scenario libelleObjectif isNil.
	self assert: (scenario texteObjectif beginsWith: 'OV2 Voler des informations')
]

