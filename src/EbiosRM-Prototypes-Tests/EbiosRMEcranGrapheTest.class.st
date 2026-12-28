"
I test the J08 prototype without opening it: choice of the example, click on an action, change of its operator.
"
Class {
	#name : 'EbiosRMEcranGrapheTest',
	#superclass : 'TestCase',
	#instVars : [
		'ecran'
	],
	#category : 'EbiosRM-Prototypes-Tests',
	#package : 'EbiosRM-Prototypes-Tests'
}

{ #category : 'private' }
EbiosRMEcranGrapheTest >> noeud: aString [

	^ ecran graphe noeuds detect: [ :each | each libelle beginsWith: aString ]
]

{ #category : 'running' }
EbiosRMEcranGrapheTest >> setUp [

	super setUp.
	ecran := EbiosRMEcranGraphe new
]

{ #category : 'tests' }
EbiosRMEcranGrapheTest >> testBasculerOperateur [
	"From OU to ET on Reconnaissance interne: the attacker needs the three intrusions, the cumulated probability falls to 2, the difficulty stays 2, the global probability becomes 2."

	| reconnaissance |
	reconnaissance := self noeud: 'Reconnaissance interne'.
	ecran montrer: reconnaissance.
	ecran basculerOperateur.
	self assert: reconnaissance estEt.
	self assert: reconnaissance probabiliteCumulee equals: 2.
	self assert: reconnaissance difficulteCumulee equals: 2.
	self assert: (self noeud: 'Vol et exploitation') probabiliteCumulee equals: 2.
	ecran basculerOperateur.
	self deny: reconnaissance estEt.
	self assert: (self noeud: 'Vol et exploitation') probabiliteCumulee equals: 3
]

{ #category : 'tests' }
EbiosRMEcranGrapheTest >> testOperateurSansEffetSurUneSeuleEntree [

	| lateralisation |
	lateralisation := self noeud: 'Latéralisation'.
	ecran montrer: lateralisation.
	ecran basculerOperateur.
	self deny: lateralisation estEt
]

{ #category : 'tests' }
EbiosRMEcranGrapheTest >> testTousLesExemples [

	EbiosRMEcranGraphe exemples do: [ :each |
		ecran afficher: each.
		self assert: ecran selection isNil.
		ecran vue dessin dessinerDans: RSCanvas new.
		self assert: ecran vue dessin disposition croisements <= 2 ]
]
