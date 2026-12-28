"
I test the security measures on the ecosystem and the residual dangerousness (J39, EXI_M3_24, EXI_M3_25, EXI_M3_27): the example of the guide (v1.5, p. 54-55).
"
Class {
	#name : 'EbiosRMMesuresEcosystemeTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'running' }
EbiosRMMesuresEcosystemeTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier3c
]

{ #category : 'private' }
EbiosRMMesuresEcosystemeTest >> partie: uneReference [

	^ etude partiesPrenantes detect: [ :p | p reference = uneReference ]
]

{ #category : 'tests' }
EbiosRMMesuresEcosystemeTest >> testCibles [
	"A target equal to the initial level is no target; the residual follows the weights of the formula."

	| f1 penetration |
	f1 := self partie: 'F1'.
	penetration := etude critereDangerosite: 'penetration'.
	etude journal executer: 'Cible' pendant: [ f1 cible: (penetration niveau: 2) pour: penetration ].
	self assert: (f1 ciblePour: penetration) isNil.
	self deny: f1 aDesCibles.
	etude journal executer: 'Cible' pendant: [ f1 cible: (penetration niveau: 1) pour: penetration ].
	self assert: (etude dangerositeResiduelleDe: f1) equals: 2 / 3.
	etude journal executer: 'Poids' pendant: [ penetration poids: 2 ].
	self assert: (etude dangerositeResiduelleDe: f1) equals: 2 / 3.
	self assert: (etude dangerositeDe: f1) equals: 8 / 3.
	"Without target, the initial dangerousness, even forced."
	etude journal executer: 'Forcer' pendant: [ (self partie: 'C1') dangerositeForcee: 1.5 ].
	self assert: (etude dangerositeResiduelleDe: (self partie: 'C1')) equals: 1.5
]

{ #category : 'tests' }
EbiosRMMesuresEcosystemeTest >> testExempleDuGuide [
	"The initial and residual threat of the guide (p. 54): F2 2 → 1.3, F3 3 → 2, P3 2.25 → 1.5; the others unchanged; same thresholds (EXI_M3_27)."

	| attendu |
	attendu := { ('F2' -> (4 / 3)). ('F3' -> 2). ('P3' -> (3 / 2)) }.
	attendu do: [ :paire | self assert: (etude dangerositeResiduelleDe: (self partie: paire key)) equals: paire value ].
	self assert: (etude dangerositeDe: (self partie: 'F3')) equals: 3.
	self assert: (etude dangerositeResiduelleDe: (self partie: 'C1')) equals: 1 / 3.
	self assert: (etude zoneDe: (etude dangerositeResiduelleDe: (self partie: 'F3'))) equals: 'Contrôle'.
	self assert: ((etude mesuresDe: (self partie: 'F3')) collect: [ :m | m reference ]) asArray equals: #( 'ME2' 'ME3' ).
	self assert: (etude mesuresEcosysteme first chemins collect: [ :c | c reference ]) asArray equals: #( 'CA4' )
]

{ #category : 'tests' }
EbiosRMMesuresEcosystemeTest >> testFichier [

	| relue f3 |
	relue := EbiosRMFormatEtude new etudeDepuis: (EbiosRMFormatEtude new texteDe: etude).
	f3 := relue partiesPrenantes detect: [ :p | p reference = 'F3' ].
	self assert: (relue dangerositeResiduelleDe: f3) equals: 2.
	self assert: (f3 ciblePour: (relue critereDangerosite: 'maturite')) identicalTo: ((relue critereDangerosite: 'maturite') niveau: 3).
	self assert: (relue mesuresEcosysteme collect: [ :m | m reference , ' ' , m partiePrenante reference ]) asArray equals: #( 'ME1 F2' 'ME2 F3' 'ME3 F3' 'ME4 P3' ).
	self assert: relue mesuresEcosysteme last chemins first identicalTo: (relue cheminsAttaque detect: [ :c | c reference = 'CA2' ])
]

{ #category : 'tests' }
EbiosRMMesuresEcosystemeTest >> testSuppressions [
	"A deleted stakeholder or path leaves the measure without it; a level of a criterion removed moves its targets too."

	| f3 me2 maturite |
	f3 := self partie: 'F3'.
	me2 := etude mesuresEcosysteme second.
	(etude suppressionDe: { f3 }) executer.
	self assert: me2 partiePrenante isNil.
	etude journal annuler.
	(etude suppressionDe: { etude scenariosStrategiques first }) executer.
	self assert: me2 chemins isEmpty.
	etude journal annuler.
	maturite := etude critereDangerosite: 'maturite'.
	(etude retraitDe: (maturite niveau: 3)) executerEnReportantSur: (maturite niveau: 4).
	self assert: (f3 ciblePour: maturite) identicalTo: (maturite niveau: 3).
	self assert: (f3 ciblePour: maturite) libelle equals: '4'.
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMMesuresEcosystemeTest >> testEcartsAtelier3 [
	"The comparison used by the acceptance of workshop 3 (J40): none with the example read back from its file; one change found on both sides."

	| relue |
	relue := EbiosRMFormatEtude new etudeDepuis: (EbiosRMFormatEtude new texteDe: etude).
	self assert: (EbiosRMExempleBiotech ecartsAtelier3Avec: relue) isEmpty.
	(relue mesuresEcosysteme first) libelle: 'Autre'.
	self assert: ((EbiosRMExempleBiotech ecartsAtelier3Avec: relue) collect: [ :each | each first: 6 ]) asArray equals: #( 'attend' 'trouvé' )
]

