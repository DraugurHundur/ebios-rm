"
I test the example of the guide (EbiosRMExempleBiotech), on which the acceptance of each workshop relies.
"
Class {
	#name : 'EbiosRMExempleBiotechTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'tests' }
EbiosRMExempleBiotechTest >> testAtelier1 [
	"The sizes of the tables of the guide (pp. 22-23, 27, 30), and the baselines as the guide shows them."

	| etude hygiene |
	etude := EbiosRMExempleBiotech atelier1.
	self assert: etude participants size equals: 6.
	self assert: etude planning size equals: 4.
	self assert: etude missions size equals: 1.
	self assert: etude valeursMetier size equals: 3.
	self assert: etude biensSupports size equals: 5.
	self assert: etude evenementsRedoutes size equals: 7.
	self assert: etude referentiels size equals: 3.
	hygiene := etude referentiels first.
	self assert: hygiene etat equals: 'Appliqué avec restrictions'.
	self assert: (hygiene nonRespectees collect: [ :each | each libelle first: 8 ]) asArray equals: #( 'Règle 8 ' 'Règle 37' ).
	self assert: etude referentiels last etat equals: 'Non appliqué'.
	self assert: etude journal libelleAnnuler equals: 'Exemple biotech, atelier 1'
]

{ #category : 'tests' }
EbiosRMExempleBiotechTest >> testEcarts [
	"The example compared with itself after the file: no difference; a change is found, both ways."

	| format relue |
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: EbiosRMExempleBiotech atelier1).
	self assert: (EbiosRMExempleBiotech ecartsAtelier1Avec: relue) isEmpty.
	relue missions first libelle: 'Fabriquer'.
	self assert: (EbiosRMExempleBiotech ecartsAtelier1Avec: relue) asArray equals: {
			'attendu : M1 | Identifier et fabriquer des vaccins | Mission principale de la société'.
			'trouvé : M1 | Fabriquer | Mission principale de la société' }
]

{ #category : 'tests' }
EbiosRMExempleBiotechTest >> testAtelier2a [
	"The table of p. 37 of the guide v1.5, written and read back."

	| etude format relue |
	etude := EbiosRMExempleBiotech atelier2a.
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: etude).
	self assert: (relue couples collect: [ :each | each source libelle ]) asArray equals: #( 'Activiste' 'Concurrent' 'Activiste' 'Cybercriminel' ).
	self assert: (relue couples collect: [ :each | each designationCourte ]) asArray equals: #( 'SR1 / OV1' 'SR2 / OV2' 'SR1 / OV3' 'SR3 / OV4' ).
	self assert: relue sourcesRisque third categorie libelle equals: 'Groupe criminel'.
	self assert: (EbiosRMControleLiens de: relue) estCorrect
]

{ #category : 'tests' }
EbiosRMExempleBiotechTest >> testEcartsAtelier2 [
	"Workshop 2 compared with itself after the file: no difference; a change of priority is found, both ways (J33)."

	| format relue ecarts |
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: EbiosRMExempleBiotech atelier2).
	self assert: (EbiosRMExempleBiotech ecartsAtelier2Avec: relue) isEmpty.
	relue couples first priorite: 'P3'.
	ecarts := EbiosRMExempleBiotech ecartsAtelier2Avec: relue.
	self assert: ecarts size equals: 2.
	self assert: (ecarts first beginsWith: 'attendu : OV1 | SR1 | Saboter').
	self assert: (ecarts first includesSubstring: ' | P2 | ').
	self assert: (ecarts second includesSubstring: ' | P3 | ').
	"Workshop 1 is compared too."
	relue missions first libelle: 'Fabriquer'.
	self assert: (EbiosRMExempleBiotech ecartsAtelier2Avec: relue) size equals: 4
]

{ #category : 'tests' }
EbiosRMExempleBiotechTest >> testEcartsAtelier4 [
	"Workshop 4 compared with itself after the file: no difference; a rating, a link and a method changed are found (J48)."

	| format relue ecarts scenario |
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: EbiosRMExempleBiotech atelier4).
	self assert: (EbiosRMExempleBiotech ecartsAtelier4Avec: relue) isEmpty.
	scenario := relue scenariosOperationnels first.
	(scenario actionNumero: 4) probabilite: ((relue grilleCotation: 'probabilite') niveau: 1).
	(scenario actionNumero: 9) operateur: #et.
	ecarts := EbiosRMExempleBiotech ecartsAtelier4Avec: relue.
	self assert: ecarts size equals: 4.
	self assert: (ecarts first beginsWith: 'attendu : SO1 action 4 | Intrusion via mail').
	self assert: (ecarts last includesSubstring: ' | 3, 4, 5 | et | ').
	"The other workshops are compared too."
	relue partiesPrenantes first libelle: 'Autre'.
	self assert: (EbiosRMExempleBiotech ecartsAtelier4Avec: relue) size equals: 6
]

{ #category : 'tests' }
EbiosRMExempleBiotechTest >> testEcartsAtelier5 [
	"J53: the comparison of the acceptance of workshop 5 sees a change, and nothing else."

	| format relue ecarts |
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: EbiosRMExempleBiotech atelier5).
	EbiosRMJournal sur: relue.
	self assert: (EbiosRMExempleBiotech ecartsAtelier5Avec: relue) isEmpty.
	relue journal executer: 'Essai' pendant: [
		relue mesures second priorite: 'P2'.
		relue risques first reevaluerGravite: nil vraisemblance: nil ].
	ecarts := EbiosRMExempleBiotech ecartsAtelier5Avec: relue.
	self assert: ecarts size equals: 4.
	self assert: (ecarts anySatisfy: [ :e | e beginsWith: 'trouvé : RR1 | ' ]).
	self assert: (ecarts anySatisfy: [ :e | (e beginsWith: 'trouvé : MS2 | ') and: [ e includesSubstring: ' | P2 | ' ] ])
]
