"
I test where the sectors and the points of a radar go.
"
Class {
	#name : 'EbiosRMRadarDispositionTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Cartographies-Tests',
	#package : 'EbiosRM-Cartographies-Tests'
}

{ #category : 'private' }
EbiosRMRadarDispositionTest >> exemples [

	^ {
		  EbiosRMExemplesRadar dangerositeInitiale.
		  EbiosRMExemplesRadar dangerositeResiduelle.
		  EbiosRMExemplesRadar srovParSources.
		  EbiosRMExemplesRadar srovParObjectifs }
]

{ #category : 'private' }
EbiosRMRadarDispositionTest >> pointNomme: aString dans: aRadar [

	^ aRadar points detect: [ :each | each libelle = aString ]
]

{ #category : 'tests' }
EbiosRMRadarDispositionTest >> testAucunChevauchementDansLesExemples [

	self exemples do: [ :radar | self assert: (EbiosRMRadarDisposition radar: radar rayon: 200) chevauchements equals: 0 ]
]

{ #category : 'tests' }
EbiosRMRadarDispositionTest >> testDensite [
	"Up to 20 stakeholders, discs almost never overlap; with 100 they do, but all are placed. Measured in J06: 4 overlapping pairs in 10 maps of 20, about 50 per map of 100."

	| total radar |
	total := (1 to: 10) inject: 0 into: [ :somme :graine |
		         somme + (EbiosRMRadarDisposition radar: (EbiosRMExemplesRadar aleatoire: 20 graine: graine) rayon: 200) chevauchements ].
	self assert: total <= 4.
	radar := EbiosRMExemplesRadar aleatoire: 100 graine: 6.
	self assert: (EbiosRMRadarDisposition radar: radar rayon: 200) positions size equals: 100
]

{ #category : 'tests' }
EbiosRMRadarDispositionTest >> testDangerositeDeLaFiche5 [
	"EXI_M3_13: each stakeholder of the example in its zone."

	| radar disposition distance |
	radar := EbiosRMExemplesRadar dangerositeInitiale.
	disposition := EbiosRMRadarDisposition radar: radar rayon: 200.
	distance := [ :code | (disposition positionDe: (self pointNomme: code dans: radar)) r ].
	self assert: (distance value: 'F3') < 50.
	#( 'P3' 'F2' 'F1' 'P1' ) do: [ :each | self assert: ((distance value: each) between: 50 and: 100) ].
	#( 'C1' 'C3' 'P2' ) do: [ :each | self assert: ((distance value: each) between: 100 and: 150) ].
	self assert: (distance value: 'C2') > 150
]

{ #category : 'tests' }
EbiosRMRadarDispositionTest >> testFiltreParCategorie [
	"EXI_M2_09 option: only some categories shown."

	| radar disposition |
	radar := EbiosRMExemplesRadar dangerositeInitiale.
	radar masquerSecteur: 'Clients'.
	disposition := EbiosRMRadarDisposition radar: radar rayon: 200.
	self assert: (disposition tranches collect: [ :each | each libelle ]) asArray equals: #( 'Partenaires' 'Prestataires' ).
	self assert: (disposition tranches first fin - disposition tranches first debut) closeTo: Float pi.
	self assert: disposition positions size equals: 6.
	self assert: (disposition positionDe: (self pointNomme: 'C1' dans: radar)) isNil.
	radar afficherSecteur: 'Clients'.
	self assert: (EbiosRMRadarDisposition radar: radar rayon: 200) positions size equals: 9.
	self should: [ radar masquerSecteur: 'Inconnu' ] raise: EbiosRMRadarInvalide
]

{ #category : 'tests' }
EbiosRMRadarDispositionTest >> testLaDistanceSuitLEchelle [

	self exemples do: [ :radar |
		| disposition |
		disposition := EbiosRMRadarDisposition radar: radar rayon: 200.
		disposition positions keysAndValuesDo: [ :point :position |
			| exacte |
			exacte := (radar echelle fractionDe: point valeur) * 200.
			self assert: (position r - exacte) abs <= (disposition ecartMaximal + 1.0e-9).
			self assert: (radar echelle zones , radar echelle cercles
					 detect: [ :each | exacte / 200 <= each fin ]
					 ifFound: [ :zone | position r / 200 between: zone debut and: zone fin ]
					 ifNone: [ true ]) ] ]
]

{ #category : 'tests' }
EbiosRMRadarDispositionTest >> testPointsDansLeurSecteur [

	self exemples do: [ :radar |
		| disposition |
		disposition := EbiosRMRadarDisposition radar: radar rayon: 200.
		disposition positions keysAndValuesDo: [ :point :position |
			| tranche |
			tranche := disposition tranches detect: [ :each | each libelle = point secteur ].
			point sousSecteur ifNotNil: [ :nom | tranche := tranche tranches detect: [ :each | each libelle = nom ] ].
			self assert: (tranche contientAngle: (position y arcTan: position x)) ] ]
]

{ #category : 'tests' }
EbiosRMRadarDispositionTest >> testSecteurInconnu [

	| radar |
	radar := EbiosRMExemplesRadar dangerositeInitiale.
	self should: [ radar ajouterPoint: (EbiosRMRadarPoint libelle: 'X' secteur: 'Inconnu' valeur: 1) ] raise: EbiosRMRadarInvalide.
	self
		should: [ radar ajouterPoint: ((EbiosRMRadarPoint libelle: 'X' secteur: 'Clients' valeur: 1) sousSecteur: 'SR9') ]
		raise: EbiosRMRadarInvalide.
	self should: [ radar ajouterSecteur: 'Clients' ] raise: EbiosRMRadarInvalide
]

{ #category : 'tests' }
EbiosRMRadarDispositionTest >> testSecteursEtSousSecteurs [

	| tranches |
	tranches := (EbiosRMRadarDisposition radar: EbiosRMExemplesRadar srovParSources rayon: 200) tranches.
	self assert: tranches size equals: 6.
	self assert: tranches first debut closeTo: Float halfPi negated.
	self assert: tranches last fin closeTo: Float pi * 3 / 2.
	self assert: (tranches detect: [ :each | each libelle = 'Organisation criminelle' ]) tranches size equals: 2.
	tranches overlappingPairsDo: [ :a :b | self assert: a fin closeTo: b debut ]
]

{ #category : 'tests' }
EbiosRMRadarDispositionTest >> testSansValeurPasDePoint [

	| radar |
	radar := EbiosRMExemplesRadar dangerositeInitiale.
	(self pointNomme: 'C1' dans: radar) valeur: nil.
	self assert: (EbiosRMRadarDisposition radar: radar rayon: 200) positions size equals: 8
]
