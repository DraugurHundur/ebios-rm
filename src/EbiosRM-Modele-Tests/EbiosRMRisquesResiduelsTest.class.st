"
I test the residual risks (J51, EXI_M5_08, EXI_M5_09): the figure of the guide (v1.5, p. 80), the levels that follow the initial ones, those that the plan does not explain, file and undo.
"
Class {
	#name : 'EbiosRMRisquesResiduelsTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMRisquesResiduelsTest >> niveau: unCode rang: unRang [

	^ (etude echelleDe: unCode) niveau: unRang
]

{ #category : 'private' }
EbiosRMRisquesResiduelsTest >> residuels: uneEtude [

	^ (uneEtude risques collect: [ :r | r reference , ' ' , r graviteResiduelle texte , ' ' , r vraisemblanceResiduelle texte , ' ' , r niveauResiduel ]) asArray
]

{ #category : 'running' }
EbiosRMRisquesResiduelsTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier5c
]

{ #category : 'tests' }
EbiosRMRisquesResiduelsTest >> testExempleDuGuide [
	"The second figure of p. 80, with its colours."

	self assert: (self residuels: etude) equals: #( 'R1 G3 V2 Moyen' 'R2 G3 V1 Faible' 'R3 G3 V3 Élevé' 'R4 G4 V1 Moyen' 'R5 G4 V1 Moyen' ).
	self assert: (etude risques select: [ :r | r estReevalue ]) size equals: 4.
	self assert: (etude risques noneSatisfy: [ :r | r residuelForce ])
]

{ #category : 'tests' }
EbiosRMRisquesResiduelsTest >> testFichier [

	| format relue |
	etude risques last reevaluerGravite: (self niveau: 'gravite' rang: 3) vraisemblance: nil.
	etude journal executer: 'Essai' pendant: [ etude risques last justificationResiduelle: 'Étiquettes contrôlées' ].
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: etude).
	EbiosRMJournal sur: relue.
	self assert: (self residuels: relue) equals: (self residuels: etude).
	self assert: relue risques last justificationResiduelle equals: 'Étiquettes contrôlées'
]

{ #category : 'tests' }
EbiosRMRisquesResiduelsTest >> testForcage [
	"EXI_M5_09: without measure, or higher than the initial level."

	| r2 |
	r2 := etude risques second.
	r2 reevaluerGravite: (self niveau: 'gravite' rang: 4) vraisemblance: r2 vraisemblanceResiduelle.
	self assert: r2 residuelForce.
	r2 reevaluerGravite: (self niveau: 'gravite' rang: 2) vraisemblance: r2 vraisemblanceResiduelle.
	self deny: r2 residuelForce.
	(etude suppressionDe: r2 mesures) executer.
	self assert: r2 residuelForce.
	r2 reevaluerGravite: nil vraisemblance: nil.
	self deny: r2 residuelForce
]

{ #category : 'tests' }
EbiosRMRisquesResiduelsTest >> testNiveauxNonReevalues [
	"They follow the initial ones, with the strategy decided for the risk; giving the initial level back too."

	| r5 r1 |
	r5 := etude risques last.
	self deny: r5 estReevalue.
	r5 forcer: #strategie a: EbiosRMStrategie acceptable justification: 'Essai'.
	self assert: r5 niveauResiduel equals: 'Faible'.
	r1 := etude risques first.
	r1 reevaluerGravite: r1 gravite vraisemblance: r1 vraisemblance.
	self deny: r1 estReevalue.
	etude journal annuler.
	self assert: r1 vraisemblanceResiduelle texte equals: 'V2'
]

{ #category : 'tests' }
EbiosRMRisquesResiduelsTest >> testFicheDuRisque [
	"EXI_M5_12: the texts of the sheet, their default, their activity in the versions."

	| r1 r3 format relue |
	r1 := etude risques first.
	r3 := etude risques third.
	self assert: r3 referenceResiduelle equals: 'RR3'.
	self assert: (r3 libelleResiduel beginsWith: 'Un concurrent vole encore').
	self assert: r1 libelleResiduel equals: r1 libelle.
	etude journal executer: 'Essai' pendant: [ r3 libelleResiduel: '' ].
	self assert: r3 libelleResiduel equals: r3 libelle.
	etude journal annuler.
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: etude).
	self assert: relue risques third suiviResiduel equals: r3 suiviResiduel.
	self assert: (EbiosRMRisque activiteDe: #suiviResiduel) equals: '5c'.
	self assert: (EbiosRMRisque activiteDe: #description) equals: '5a'
]
