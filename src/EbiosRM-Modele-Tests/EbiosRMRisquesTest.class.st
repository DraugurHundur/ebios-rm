"
I test the risks of workshop 5 (J49, EXI_M5_01 to EXI_M5_04): those of the example of the guide (v1.5, p. 72 and 75), their levels from workshops 3 and 4, the non-intentional ones, the strategy of the cells and of a risk, the coverage of the feared events, deletion and file.
"
Class {
	#name : 'EbiosRMRisquesTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMRisquesTest >> g: unRang [

	^ (etude echelleDe: 'gravite') niveau: unRang
]

{ #category : 'private' }
EbiosRMRisquesTest >> niveauxDe: desRisques [

	^ (desRisques collect: [ :r | r reference , ' ' , r gravite texte , ' ' , r vraisemblance texte ]) asArray
]

{ #category : 'running' }
EbiosRMRisquesTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier5a
]

{ #category : 'private' }
EbiosRMRisquesTest >> v: unRang [

	^ (etude echelleDe: 'vraisemblance') niveau: unRang
]

{ #category : 'tests' }
EbiosRMRisquesTest >> testAjouterLesManquants [
	"A path added to a scenario taken path by path, and a feared event without business asset, get their risk; one action; nothing twice."

	| nouveaux evenement |
	self assert: etude cheminsSansRisque isEmpty.
	self assert: etude ajouterRisquesManquants isEmpty.
	etude journal executer: 'Essai' pendant: [
		etude scenariosStrategiques first ajouter: (EbiosRMCheminAttaque libelle: 'Autre chemin') dans: #chemins.
		evenement := etude ajouter: (EbiosRMEvenementRedoute libelle: 'Incendie du site' valeurMetier: nil) dans: #evenementsRedoutes.
		evenement gravite: (self g: 4) ].
	nouveaux := etude ajouterRisquesManquants.
	self assert: (nouveaux collect: [ :r | r reference ]) asArray equals: #( 'R6' 'R7' ).
	self assert: nouveaux first libelle equals: 'Autre chemin'.
	self assert: nouveaux last evenement identicalTo: evenement.
	self assert: nouveaux last gravite texte equals: 'G4'.
	self assert: nouveaux last vraisemblance isNil.
	self assert: nouveaux last strategie isNil.
	self assert: etude ajouterRisquesManquants isEmpty.
	etude journal annuler.
	self assert: etude risques size equals: 5
]

{ #category : 'tests' }
EbiosRMRisquesTest >> testCouverture [
	"EXI_M5_03: the paths of the example reach ER3 and ER6 only."

	| evenements |
	evenements := etude evenementsNonCouverts.
	self assert: (evenements collect: [ :e | e reference ]) asSet equals: #( 'ER1' 'ER2' 'ER4' 'ER5' 'ER7' ) asSet.
	self assert: evenements first gravite valeur equals: 4.
	self assert: evenements last gravite valeur equals: 2.
	self assert: (etude valeursMetierNonCouvertes allSatisfy: [ :v | (etude evenementsDe: v) noneSatisfy: [ :e | #( 'ER3' 'ER6' ) includes: e reference ] ]).
	self assert: etude valeursMetierNonCouvertes size equals: 1
]

{ #category : 'tests' }
EbiosRMRisquesTest >> testExempleDuGuide [
	"The figures of the guide, p. 72 (places) and p. 75 (colours)."

	self assert: (self niveauxDe: etude risques) equals: #( 'R1 G3 V3' 'R2 G3 V2' 'R3 G3 V4' 'R4 G4 V2' 'R5 G4 V1' ).
	self assert: (etude risques collect: [ :r | r niveauDeRisque ]) asArray equals: #( 'Élevé' 'Moyen' 'Élevé' 'Moyen' 'Moyen' ).
	self assert: etude risques first strategie equals: 'Inacceptable'.
	self assert: etude risques first source reference equals: etude scenariosStrategiques first couple source reference
]

{ #category : 'tests' }
EbiosRMRisquesTest >> testFichier [

	| format relue r1 |
	r1 := etude risques first.
	r1 forcer: #strategie a: EbiosRMStrategie tolerable justification: 'Assurance'.
	etude donner: EbiosRMStrategie inacceptable aLaCaseGravite: (self g: 1) vraisemblance: (self v: 1).
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: etude).
	EbiosRMJournal sur: relue.
	self assert: (self niveauxDe: relue risques) equals: (self niveauxDe: etude risques).
	self assert: (relue risques first evaluation: #strategie) texte equals: 'Tolérable sous contrôle (forcée)'.
	self assert: (relue strategieGravite: ((relue echelleDe: 'gravite') niveau: 1) vraisemblance: ((relue echelleDe: 'vraisemblance') niveau: 1)) equals: 'Inacceptable'
]

{ #category : 'tests' }
EbiosRMRisquesTest >> testStrategieDUnRisque [
	"The decision for one risk leaves its cell as it is, and follows it again afterwards."

	| r1 |
	r1 := etude risques first.
	r1 forcer: #strategie a: EbiosRMStrategie tolerable justification: 'Assurance'.
	self assert: r1 niveauDeRisque equals: 'Moyen'.
	self assert: r1 strategieCalculee equals: 'Inacceptable'.
	r1 revenirAuCalcul: #strategie.
	self assert: r1 strategie equals: 'Inacceptable'
]

{ #category : 'tests' }
EbiosRMRisquesTest >> testStrategieDesCases [

	| r5 case |
	r5 := etude risques last.
	etude donner: EbiosRMStrategie inacceptable aLaCaseGravite: (self g: 4) vraisemblance: (self v: 1).
	self assert: r5 strategie equals: 'Inacceptable'.
	self assert: etude casesStrategie size equals: 1.
	"The strategy of the guide is not kept as a change."
	etude donner: EbiosRMStrategie tolerable aLaCaseGravite: (self g: 4) vraisemblance: (self v: 1).
	self assert: etude casesStrategie isEmpty.
	etude donner: EbiosRMStrategie acceptable aLaCaseGravite: (self g: 4) vraisemblance: (self v: 1).
	etude donner: EbiosRMStrategie acceptable aLaCaseGravite: (self g: 4) vraisemblance: (self v: 2).
	etude revenirAuxStrategiesDuGuide.
	self assert: etude casesStrategie isEmpty.
	etude journal annuler.
	self assert: etude casesStrategie size equals: 2.
	"Three clicks go round."
	case := EbiosRMStrategie acceptable.
	3 timesRepeat: [ case := EbiosRMStrategie suivante: case ].
	self assert: case equals: EbiosRMStrategie acceptable
]

{ #category : 'tests' }
EbiosRMRisquesTest >> testSupprimerUnChemin [
	"The risk goes with its path, after a warning that names it; one undo brings both back."

	| chemin suppression |
	chemin := etude risques second chemin.
	suppression := etude suppressionDe: { chemin }.
	self assert: (suppression avertissement includesSubstring: 'le risque R2').
	suppression executer.
	self assert: (etude risques collect: [ :r | r reference ]) asArray equals: #( 'R1' 'R3' 'R4' 'R5' ).
	etude journal annuler.
	self assert: etude risques second chemin identicalTo: chemin
]

{ #category : 'tests' }
EbiosRMRisquesTest >> testVraisemblanceSelonLesAteliers [
	"That of workshop 4 when there is one (T55), the highest of the operational scenarios of the path; else that of workshop 3."

	| r1 so1 autre |
	r1 := etude risques first.
	so1 := etude scenariosOperationnels first.
	self assert: r1 origineVraisemblance identicalTo: so1.
	etude journal executer: 'Essai' pendant: [
		autre := etude ajouter: ((EbiosRMScenarioOperationnel libelle: 'Autre')
				          chemin: r1 chemin scenario: r1 scenarioStrategique;
				          vraisemblanceDirecte: (self v: 4);
				          yourself) dans: #scenariosOperationnels ].
	self assert: r1 vraisemblance texte equals: 'V4'.
	self assert: r1 origineVraisemblance identicalTo: autre.
	(etude suppressionDe: { so1. autre }) executer.
	self assert: r1 origineVraisemblance identicalTo: r1 scenarioStrategique.
	self assert: r1 vraisemblance identicalTo: r1 scenarioStrategique vraisemblance.
	"The severity follows the strategic scenario, forced or not."
	r1 scenarioStrategique forcer: #gravite a: (self g: 4) justification: 'Essai'.
	self assert: r1 gravite texte equals: 'G4'
]

{ #category : 'tests' }
EbiosRMRisquesTest >> testRisqueNonIntentionnel [
	"EXI_M1_15 and note 35 of the guide: severity and likelihood given by the user."

	| risque evenement |
	etude journal executer: 'Essai' pendant: [
		risque := etude ajouter: (EbiosRMRisque libelle: 'Panne électrique') dans: #risques.
		risque
			graviteDirecte: (self g: 2);
			vraisemblanceDirecte: (self v: 2) ].
	self deny: risque estIntentionnel.
	self assert: risque graviteSaisie.
	self assert: risque strategie equals: 'Acceptable en l''état'.
	"Linked to a feared event, its severity counts."
	evenement := etude evenementsRedoutes detect: [ :e | e reference = 'ER7' ].
	etude journal executer: 'Essai' pendant: [ risque evenement: evenement ].
	self deny: risque graviteSaisie.
	self assert: risque gravite texte equals: 'G4'.
	self deny: (etude evenementsNonCouverts includes: evenement)
]

{ #category : 'tests' }
EbiosRMRisquesTest >> testCouleursDeGravite [

	| niveaux |
	niveaux := (etude echelleDe: 'gravite') niveaux.
	self assert: (niveaux collect: [ :n | n couleur ]) asSet size equals: 4.
	self assert: niveaux last couleur red > niveaux last couleur green.
	self assert: niveaux first couleur green > niveaux first couleur red.
	self assert: (self v: 1) couleur isNil
]

{ #category : 'tests' }
EbiosRMRisquesTest >> testUnRisqueParScenario [
	"T62: by default, one risk per strategic scenario; its levels, feared events and measures come from all its paths."

	| r1 so format relue suppression |
	etude := EbiosRMExempleBiotech atelier4.
	self assert: (etude originesSansRisque collect: [ :o | o reference ]) equals: #( 'SS1' 'SS2' ).
	self assert: etude ajouterRisquesManquants size equals: 2.
	self assert: etude originesSansRisque isEmpty.
	self assert: etude cheminsSansRisque isEmpty.
	self assert: (self niveauxDe: etude risques) equals: #( 'R1 G3 V4' 'R2 G4 V2' ).
	r1 := etude risques first.
	self assert: r1 estIntentionnel.
	self assert: r1 origine identicalTo: etude scenariosStrategiques first.
	self assert: r1 libelle equals: etude scenariosStrategiques first libelle.
	self assert: (r1 chemins collect: [ :c | c reference ]) asArray equals: #( 'CA1' 'CA2' 'CA3' ).
	self assert: r1 origineVraisemblance reference equals: 'SO3'.
	self assert: r1 cheminsSansVraisemblance isEmpty.
	self assert: (r1 evenementsRedoutes collect: [ :e | e reference ]) asArray equals: #( 'ER3' ).
	etude reprendreMesuresEcosysteme.
	self assert: r1 mesures notEmpty.
	"Without the likelihood of one path, the others count, and the missing one is told."
	so := etude scenariosOperationnels third.
	etude journal executer: 'Essai' pendant: [ so vraisemblanceDirecte: nil ].
	self assert: r1 vraisemblance texte equals: 'V3'.
	self assert: (r1 cheminsSansVraisemblance collect: [ :c | c reference ]) asArray equals: #( 'CA3' ).
	"A new path belongs to the risk of its scenario."
	etude journal executer: 'Essai' pendant: [ etude scenariosStrategiques first ajouter: (EbiosRMCheminAttaque libelle: 'Autre chemin') dans: #chemins ].
	self assert: etude originesSansRisque isEmpty.
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: etude).
	self assert: relue risques first scenario identicalTo: relue scenariosStrategiques first.
	"The risk goes with its scenario."
	suppression := etude suppressionDe: { etude scenariosStrategiques second }.
	self assert: (suppression avertissement includesSubstring: 'le risque R2').
	suppression executer.
	self assert: etude risques size equals: 1
]

{ #category : 'tests' }
EbiosRMRisquesTest >> testScenarioDetailleParChemin [
	"A scenario taken path by path misses only its other paths, whatever the choice; another one follows the choice."

	etude := EbiosRMExempleBiotech atelier4.
	etude journal executer: 'Essai' pendant: [ etude ajouter: (EbiosRMRisque chemin: etude scenariosStrategiques first chemins second) dans: #risques ].
	self assert: (etude originesSansRisque collect: [ :o | o reference ]) equals: #( 'SS2' 'CA1' 'CA3' ).
	etude ajouterRisquesManquants.
	self assert: (etude risques collect: [ :r | r origine reference ]) asArray equals: #( 'CA2' 'SS2' 'CA1' 'CA3' )
]
