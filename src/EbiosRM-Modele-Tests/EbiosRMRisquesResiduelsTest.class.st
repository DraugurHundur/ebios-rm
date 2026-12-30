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

{ #category : 'tests' }
EbiosRMRisquesResiduelsTest >> testEtapesDuPlan [
	"J77 (guide, p. 79): the steps lead from the initial risk to the residual one; what a step does not say follows the step before."

	| r1 trois neuf niveaux |
	niveaux := [ :r | (etude etapesDuPlan collect: [ :e | (e graviteDe: r) texte , ' ' , (e vraisemblanceDe: r) texte ]) asArray ].
	r1 := etude risques first.
	self assert: etude etapesPlan isEmpty.
	neuf := etude ajouter: (EbiosRMEtapePlan mois: 9) dans: #etapesPlan.
	trois := etude ajouter: (EbiosRMEtapePlan mois: 3) dans: #etapesPlan.
	self assert: (etude etapesDuPlan collect: [ :e | e nom ]) asArray equals: #( 'T0+3 mois' 'T0+9 mois' ).
	self assert: (niveaux value: r1) equals: #( 'G3 V3' 'G3 V3' ).
	neuf placer: r1 gravite: r1 graviteResiduelle vraisemblance: r1 vraisemblanceResiduelle.
	self assert: (niveaux value: r1) equals: #( 'G3 V3' 'G3 V2' ).
	self assert: (trois niveauDe: r1) equals: r1 niveauDeRisque.
	self assert: (neuf niveauDe: r1) equals: r1 niveauResiduel.
	self assert: (neuf estDeplace: r1).
	self assert: neuf positions size equals: 1.
	"The first step now goes as low: the second one has nothing left to say, and follows."
	trois placer: r1 gravite: nil vraisemblance: r1 vraisemblanceResiduelle.
	neuf placer: r1 gravite: r1 gravite vraisemblance: r1 vraisemblanceResiduelle.
	self assert: neuf positions isEmpty.
	self assert: (niveaux value: r1) equals: #( 'G3 V2' 'G3 V2' ).
	self assert: r1 vraisemblanceResiduelle texte equals: 'V2'.
	etude journal annuler.
	self assert: neuf positions size equals: 1.
	"A risk goes with its places, a step with its own."
	(etude suppressionDe: { r1 }) executer.
	self assert: trois positions isEmpty.
	(etude suppressionDe: { trois }) executer.
	self assert: etude etapesPlan asArray equals: { neuf }
]

{ #category : 'tests' }
EbiosRMRisquesResiduelsTest >> testMesuresEchues [
	"J77: the measures due at each step; a date counts once the start of the plan is given."

	| etape datee |
	self assert: (etude ajouterEtapesDesEcheances collect: [ :e | e mois ]) asArray equals: #( 3 6 9 12 18 ).
	self assert: etude ajouterEtapesDesEcheances isEmpty.
	etape := etude etapesDuPlan first.
	self assert: (etape mesuresEchues allSatisfy: [ :m | m statut = 'Terminé' or: [ m echeance = 3 ] ]).
	self assert: etude etapesDuPlan last mesuresEchues size + etude mesuresHorsEtapes size equals: etude mesures size.
	datee := etude mesures detect: [ :m | m echeance = 6 ].
	etude journal executer: 'Essai' pendant: [ datee echeance: (Date year: 2027 month: 4 day: 1) ].
	self assert: (etude mesuresHorsEtapes includes: datee).
	self assert: etape date isNil.
	etude journal executer: 'Essai' pendant: [ etude debutPlan: (Date year: 2027 month: 1 day: 1) ].
	self deny: (etude mesuresHorsEtapes includes: datee).
	self assert: etape titre equals: 'T0+3 mois (01/04/2027)'.
	self assert: (etape mesuresEchues includes: datee).
	self assert: (etude moisDe: datee echeance) equals: 3.
	self assert: (etude moisDe: (Date year: 2027 month: 4 day: 2)) equals: 4.
	self assert: (etape mesuresEchuesPour: etude risques first) notEmpty
]

{ #category : 'tests' }
EbiosRMRisquesResiduelsTest >> testCoherenceDesEtapes [

	| lignes r1 r5 trois |
	lignes := [ (EbiosRMCoherenceEtude de: etude) etapesDuPlan ].
	r1 := etude risques first.
	r5 := etude risques last.
	self assertEmpty: lignes value.
	etude ajouterEtapesDesEcheances.
	trois := etude etapesDuPlan first.
	self assert: (lignes value anySatisfy: [ :l | l beginsWith: 'Mesures sans échéance' ]).
	etude journal executer: 'Essai' pendant: [ etude mesuresHorsEtapes do: [ :m | m echeance: 12 ] ].
	self assert: lignes value equals: #( 'T0+18 mois, toutes les mesures échues, mais pas encore au niveau résiduel : R1, R2, R3, R4.' ).
	trois placer: r5 gravite: nil vraisemblance: (self niveau: 'vraisemblance' rang: 2).
	self assert: (lignes value includes: 'T0+3 mois, plus haut qu''à l''étape précédente : R5.').
	trois placer: r5 gravite: (self niveau: 'gravite' rang: 3) vraisemblance: nil.
	self assert: (lignes value includes: 'T0+3 mois, baisse sans mesure échue : R5.').
	self assert: (lignes value anySatisfy: [ :l | l beginsWith: 'T0+18 mois, déjà plus bas que le risque résiduel : R5' ]).
	trois placer: r5 gravite: nil vraisemblance: nil.
	etude etapesDuPlan last placer: r1 gravite: nil vraisemblance: r1 vraisemblanceResiduelle.
	self assert: (lignes value noneSatisfy: [ :l | l includesSubstring: 'R1' ]).
	etude ajouter: (EbiosRMEtapePlan mois: 3) dans: #etapesPlan.
	self assert: lignes value first equals: 'Deux étapes à T0+3 mois.'
]

{ #category : 'tests' }
EbiosRMRisquesResiduelsTest >> testFichierDesEtapes [
	"J77: the steps in the file of the study, and in a file of several tables."

	| r1 etape format relue vide import |
	r1 := etude risques first.
	etape := etude ajouter: (EbiosRMEtapePlan mois: 6) dans: #etapesPlan.
	etude journal executer: 'Essai' pendant: [
		etape intitule: 'Homologation'.
		etude debutPlan: (Date year: 2027 month: 1 day: 1) ].
	etape placer: r1 gravite: nil vraisemblance: r1 vraisemblanceResiduelle.
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: etude).
	EbiosRMJournal sur: relue.
	self assert: relue etapesPlan first titre equals: 'T0+6 mois (01/07/2027) – Homologation'.
	self assert: (relue etapesPlan first vraisemblanceDe: relue risques first) texte equals: 'V2'.
	vide := EbiosRMEtude nouvelle.
	import := EbiosRMImportLie texte: (EbiosRMExportLie de: etude) texte etude: vide.
	import analyser.

	self assert: import erreurs asArray equals: #(  ).
	import importer.
	self assert: vide etapesPlan first titre equals: etape titre.
	self assert: (vide etapesPlan first vraisemblanceDe: vide risques first) texte equals: 'V2'
]
