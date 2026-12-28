"
I test the two radial scales of the radars.
"
Class {
	#name : 'EbiosRMEchelleTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Cartographies-Tests',
	#package : 'EbiosRM-Cartographies-Tests'
}

{ #category : 'tests' }
EbiosRMEchelleTest >> testBornes [

	| echelle |
	echelle := EbiosRMEchelleSeuils danger: 2.5 controle: 0.9 veille: 0.2.
	self assert: echelle maximum equals: 10.
	self assert: echelle minimum equals: 0.05.
	self assert: (echelle fractionDe: 10) equals: 0.
	self assert: (echelle fractionDe: 16) equals: 0.
	self assert: (echelle fractionDe: 0.05) equals: 1.
	self assert: (echelle fractionDe: 0) equals: 1.
	self assert: (echelle fractionDe: nil) isNil.
	echelle maximum: 16.
	self assert: ((echelle fractionDe: 10) between: 0.01 and: 0.24).
	self should: [ echelle maximum: 2 ] raise: EbiosRMRadarInvalide.
	self should: [ echelle minimum: 0 ] raise: EbiosRMRadarInvalide
]

{ #category : 'tests' }
EbiosRMEchelleTest >> testLesSeuilsTombentSurLesCercles [
	"EXI_M3_12: a value at a threshold is drawn on its circle, and belongs to the zone inside it."

	| echelle |
	echelle := EbiosRMEchelleSeuils danger: 2.5 controle: 0.9 veille: 0.2.
	self assert: (echelle fractionDe: 2.5) closeTo: 0.25.
	self assert: (echelle fractionDe: 0.9) closeTo: 0.5.
	self assert: (echelle fractionDe: 0.2) closeTo: 0.75.
	self assert: (echelle zoneDe: 2.5) equals: #danger.
	self assert: (echelle zoneDe: 2.49) equals: #controle.
	self assert: (echelle zoneDe: 0.9) equals: #controle.
	self assert: (echelle zoneDe: 0.2) equals: #veille.
	self assert: (echelle zoneDe: 0.19) equals: #horsPerimetre.
	self assert: (echelle cercles collect: [ :each | each libelle ]) equals: {
			'Seuil de danger : 2,5'.
			'Seuil de contrôle : 0,9'.
			'Seuil de veille : 0,2'.
			nil }
]

{ #category : 'tests' }
EbiosRMEchelleTest >> testNiveaux [

	| echelle |
	echelle := EbiosRMEchelleNiveaux libelles: #( '1' '2' '3' '4' ).
	self assert: (echelle fractionDe: 4) equals: 1 / 10 + (9 / 80).
	self assert: (echelle fractionDe: 1) equals: 1 / 10 + (63 / 80).
	self assert: (echelle fractionDe: 9) equals: (echelle fractionDe: 4).
	self assert: (echelle fractionDe: 0) equals: (echelle fractionDe: 1).
	self assert: (echelle cercles collect: [ :each | each fin ]) asArray equals: { 1 / 10 + (9 / 40). 1 / 10 + (9 / 20). 1 / 10 + (27 / 40). 1 }.
	self assert: (echelle graduations collect: [ :each | each value ]) asArray equals: #( '1' '2' '3' '4' ).
	self should: [ EbiosRMEchelleNiveaux libelles: #(  ) ] raise: EbiosRMRadarInvalide
]

{ #category : 'tests' }
EbiosRMEchelleTest >> testPlusDangereuxPlusPresDuCentre [

	| echelle valeurs fractions |
	echelle := EbiosRMEchelleSeuils danger: 2.5 controle: 0.9 veille: 0.2.
	valeurs := (0 to: 300) collect: [ :i | 10 raisedTo: i / 100 - 1.5 ].
	fractions := valeurs collect: [ :each | echelle fractionDe: each ].
	fractions overlappingPairsDo: [ :a :b | self assert: b <= a ].
	self assert: (fractions allSatisfy: [ :each | each between: 0 and: 1 ]).
	self assert: ((valeurs select: [ :v | v > 0.05 and: [ v < 10 ] ]) collect: [ :v | echelle fractionDe: v ]) asSet size
		equals: (valeurs count: [ :v | v > 0.05 and: [ v < 10 ] ])
]

{ #category : 'tests' }
EbiosRMEchelleTest >> testSeuilsDansLeDesordre [

	#( #( 1 2 0.5 ) #( 2 1 0 ) #( 2 2 1 ) #( 3 1 1 ) ) do: [ :seuils |
		self
			should: [ EbiosRMEchelleSeuils danger: seuils first controle: seuils second veille: seuils third ]
			raise: EbiosRMRadarInvalide ]
]

{ #category : 'tests' }
EbiosRMEchelleTest >> testTexteDesNombres [

	self assert: (EbiosRMEchelleRadiale texte: 2.5) equals: '2,5'.
	self assert: (EbiosRMEchelleRadiale texte: 0.25) equals: '0,25'.
	self assert: (EbiosRMEchelleRadiale texte: 3) equals: '3'.
	self assert: (EbiosRMEchelleRadiale texte: 2.0) equals: '2'.
	self assert: (EbiosRMEchelleRadiale texte: 1 / 3) equals: '0,33'.
	self assert: (EbiosRMEchelleRadiale texte: 9 / 4) equals: '2,25'
]
