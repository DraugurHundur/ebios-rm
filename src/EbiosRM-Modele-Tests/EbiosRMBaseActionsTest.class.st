"
I test the knowledge base of elementary actions (J41, EXI_M4_03, EXI_M4_04): that of the fiche méthode « Élaborer des graphes d'attaque » in a new study, its modification and the merge of the base into a study.
"
Class {
	#name : 'EbiosRMBaseActionsTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMBaseActionsTest >> action: unNom [

	^ etude actionsElementaires detect: [ :a | a libelle = unNom ]
]

{ #category : 'private' }
EbiosRMBaseActionsTest >> categorie: unNom [

	^ etude categoriesActions detect: [ :c | c libelle = unNom ]
]

{ #category : 'private' }
EbiosRMBaseActionsTest >> phase: unNom [

	^ etude phasesAttaque detect: [ :p | p libelle = unNom ]
]

{ #category : 'running' }
EbiosRMBaseActionsTest >> setUp [

	super setUp.
	etude := EbiosRMEtude nouvelle
]

{ #category : 'tests' }
EbiosRMBaseActionsTest >> testBaseFournie [

	| mail exfiltration |
	self assert: (etude phasesAttaque collect: [ :p | p libelle ]) asArray equals: #( 'Connaître' 'Rentrer' 'Trouver' 'Exploiter' ).
	self assert: etude categoriesActions size equals: 7.
	self assert: etude actionsElementaires size equals: 26.
	self assert: etude actionsElementaires first reference equals: 'AE1'.
	self assert: etude actionsElementaires first phase libelle equals: 'Connaître'.
	mail := self action: 'Message piégé (hameçonnage)'.
	self assert: mail categorie libelle equals: 'Intrusion à distance'.
	self assert: mail phase identicalTo: (self phase: 'Rentrer').
	self assert: mail phasePropre isNil.
	exfiltration := self action: 'Collecte et exfiltration de données'.
	self assert: exfiltration phase libelle equals: 'Exploiter'.
	self assert: ((etude categoriesDe: (self phase: 'Trouver')) collect: [ :c | c libelle ]) asArray equals: #( 'Exploration du système' 'Progression dans le système' ).
	self assert: (etude actionsDe: (self phase: 'Trouver')) size equals: 6.
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMBaseActionsTest >> testFichier [

	| relue scan |
	etude journal executer: 'Phase' pendant: [ (self action: 'Localisation des données visées') phase: (self phase: 'Exploiter') ].
	relue := EbiosRMFormatEtude new etudeDepuis: (EbiosRMFormatEtude new texteDe: etude).
	self assert: relue actionsElementaires size equals: 26.
	scan := relue actionsElementaires detect: [ :a | a libelle = 'Localisation des données visées' ].
	self assert: scan phase identicalTo: relue phasesAttaque last.
	self assert: scan categorie identicalTo: (relue categoriesActions detect: [ :c | c libelle = 'Exploration du système' ]).
	self assert: (relue actionsElementaires first phasePropre) isNil.
	self assert: (relue categoriesActions first phase) identicalTo: relue phasesAttaque first
]

{ #category : 'tests' }
EbiosRMBaseActionsTest >> testFusionSansDoublon [
	"The base merged into a study that already has it, partly renamed and deleted: only what is missing comes back, numbered after the last action."

	| ajoutes |
	self assert: (etude aLesActionsDe: EbiosRMBaseConnaissances fournie).
	etude journal executer: 'Fusion' pendant: [ ajoutes := etude ajouterActionsDe: EbiosRMBaseConnaissances fournie ].
	self assert: ajoutes equals: 0.
	etude journal executer: 'Modifier' pendant: [
		(self action: 'Localisation des données visées') libelle: 'LOCALISATION des donnees visées'.
		(self categorie: 'Exploration du système') libelle: 'Découverte interne' ].
	(etude suppressionDe: { (self action: 'Recherche de mots de passe et de clés') }) executer.
	self deny: (etude aLesActionsDe: EbiosRMBaseConnaissances fournie).
	etude journal executer: 'Fusion' pendant: [ ajoutes := etude ajouterActionsDe: EbiosRMBaseConnaissances fournie ].
	self assert: ajoutes equals: 2.
	self assert: etude actionsElementaires size equals: 26.
	self assert: etude categoriesActions size equals: 8.
	self assert: (self action: 'Recherche de mots de passe et de clés') reference equals: 'AE27'.
	self assert: (self action: 'Recherche de mots de passe et de clés') categorie identicalTo: etude categoriesActions last.
	self assert: etude journal libelleAnnuler equals: 'Fusion'.
	etude journal annuler.
	self assert: etude actionsElementaires size equals: 25
]

{ #category : 'tests' }
EbiosRMBaseActionsTest >> testNouvellePhase [
	"EXI_M4_03: add a phase and put existing actions in it; an action follows its category unless its phase is set."

	| persister dissimulation |
	etude journal executer: 'Phase' pendant: [ persister := etude ajouter: (EbiosRMPhaseAttaque libelle: 'Persister' description: '') dans: #phasesAttaque ].
	dissimulation := self action: 'Localisation des données visées'.
	etude journal executer: 'Associer' pendant: [ dissimulation phase: persister ].
	self assert: dissimulation phase identicalTo: persister.
	self assert: (etude actionsDe: persister) asArray equals: { dissimulation }.
	etude journal executer: 'Catégorie' pendant: [ (self categorie: 'Exploration du système') phase: persister ].
	self assert: (self action: 'Recherche de mots de passe et de clés') phase identicalTo: persister.
	etude journal executer: 'Revenir' pendant: [ dissimulation phase: persister ].
	self assert: dissimulation phasePropre isNil.
	etude journal annuler; annuler; annuler.
	self assert: dissimulation phase identicalTo: (self phase: 'Trouver')
]

{ #category : 'tests' }
EbiosRMBaseActionsTest >> testSuppressions [
	"A deleted phase leaves its categories and actions without it; a deleted category leaves its actions."

	| trouver scan |
	trouver := self phase: 'Trouver'.
	scan := self action: 'Repérage des réseaux et des serveurs'.
	(etude suppressionDe: { trouver }) executer.
	self assert: (self categorie: 'Exploration du système') phase isNil.
	self assert: scan phase isNil.
	self assert: etude actionsElementaires size equals: 26.
	etude journal annuler.
	self assert: scan phase identicalTo: trouver.
	(etude suppressionDe: { (self categorie: 'Exploration du système') }) executer.
	self assert: scan categorie isNil.
	self assert: etude actionsElementaires size equals: 26.
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMBaseActionsTest >> testBaseSurDesPhasesRenommees [
	"Review after J56: phases that differ from those of the base by their case only keep their categories, and categories their actions."

	| etude |
	etude := EbiosRMExempleBiotech atelier3c.
	etude journal executer: 'Essai' pendant: [
		etude phasesAttaque do: [ :p | p libelle: p libelle asLowercase ].
		etude categoriesActions asArray do: [ :c | etude retirer: c de: #categoriesActions ].
		etude actionsElementaires asArray do: [ :a | etude retirer: a de: #actionsElementaires ] ].
	etude ajouterActionsDe: EbiosRMBaseConnaissances fournie.
	self assert: etude phasesAttaque size equals: 4.
	self assert: (etude categoriesActions allSatisfy: [ :c | c phase notNil ]).
	self assert: (etude actionsElementaires allSatisfy: [ :a | a categorie notNil ])
]
