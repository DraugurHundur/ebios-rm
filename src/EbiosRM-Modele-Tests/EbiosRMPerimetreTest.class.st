"
I test the business and technical scope of a study (J26, EXI_M1_04 to EXI_M1_07): missions, business assets, supporting assets and their links.
"
Class {
	#name : 'EbiosRMPerimetreTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude',
		'mission',
		'recherche',
		'tracabilite',
		'serveurs',
		'production'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'running' }
EbiosRMPerimetreTest >> setUp [
	"Part of the example of the guide (p. 22-23): the internal office servers serve two business assets."

	super setUp.
	etude := EbiosRMEtude nouvelle.
	mission := etude ajouter: (EbiosRMMission libelle: 'Identifier et fabriquer des vaccins' description: '') dans: #missions.
	recherche := etude ajouter: (EbiosRMValeurMetier libelle: 'Recherche & développement (R&D)' nature: 'Processus') dans: #valeursMetier.
	tracabilite := etude ajouter: (EbiosRMValeurMetier libelle: 'Traçabilité et contrôle' nature: 'Information') dans: #valeursMetier.
	serveurs := etude
		            ajouter: (EbiosRMBienSupport libelle: 'Serveurs bureautiques (internes)' description: 'Stockage des données' proprietaire: 'DSI')
		            dans: #biensSupports.
	production := etude
		              ajouter: (EbiosRMBienSupport libelle: 'Systèmes de production des antigènes' description: '' proprietaire: 'Laboratoires')
		              dans: #biensSupports.
	etude journal executer: 'Relier' pendant: [
		recherche missions: { mission }.
		tracabilite missions: { mission }.
		serveurs valeursMetier: { recherche. tracabilite }.
		production valeursMetier: { recherche } ]
]

{ #category : 'tests' }
EbiosRMPerimetreTest >> testFichier [
	"The scope and its links are written, then read back."

	| format relue v b |
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: etude).
	self assert: (relue missions collect: [ :each | each reference ]) asArray equals: #( 'M1' ).
	v := relue valeursMetier first.
	self assert: v libelle equals: 'Recherche & développement (R&D)'.
	self assert: v nature equals: 'Processus'.
	self assert: v missions first identicalTo: relue missions first.
	b := relue biensSupports first.
	self assert: b proprietaire equals: 'DSI'.
	self assert: (b valeursMetier collect: [ :each | each reference ]) asArray equals: #( 'VM1' 'VM2' ).
	self assert: (relue biensSupportsDe: v) size equals: 2
]

{ #category : 'tests' }
EbiosRMPerimetreTest >> testReferences [

	self assert: mission reference equals: 'M1'.
	self assert: recherche reference equals: 'VM1'.
	self assert: tracabilite reference equals: 'VM2'.
	self assert: serveurs reference equals: 'BS1'.
	self assert: production reference equals: 'BS2'.
	self assert: (etude valeursMetierDe: mission) asArray equals: { recherche. tracabilite }.
	self assert: (etude biensSupportsDe: tracabilite) asArray equals: { serveurs }.
	self assert: recherche designation equals: 'la valeur métier VM1 « Recherche & développement (R&D) »'
]

{ #category : 'tests' }
EbiosRMPerimetreTest >> testRegleDesReferences [

	| regle |
	regle := EbiosRMRegleSaisie references: [ etude valeursMetier ] modele: 'VM1, VM2'.
	self assert: (regle analyser: 'vm2; VM1 vm2') equals: { tracabilite. recherche }.
	self assert: (regle analyser: '  ') equals: #(  ).
	self assert: (regle texteDe: { recherche. tracabilite }) equals: 'VM1, VM2'.
	self assert: (regle erreurDe: 'VM1, VM7') equals: 'Référence inconnue : VM7. Références possibles : VM1, VM2.'.
	self
		assert: ((EbiosRMRegleSaisie references: [ #(  ) ] modele: '') erreurDe: 'M1')
		equals: 'Référence inconnue : M1. Aucun élément n''est encore saisi.'
]

{ #category : 'tests' }
EbiosRMPerimetreTest >> testSuppressionDUneValeurMetier [
	"Deleting a business asset removes it from the supporting assets, which stay; one undo brings back everything."

	| suppression |
	suppression := etude suppressionDe: { recherche }.
	self assert: suppression avertissement notNil.
	suppression executer.
	self assert: etude valeursMetier asArray equals: { tracabilite }.
	self assert: serveurs valeursMetier asArray equals: { tracabilite }.
	self assert: production valeursMetier isEmpty.
	self assert: etude biensSupports size equals: 2.
	etude journal annuler.
	self assert: serveurs valeursMetier asArray equals: { recherche. tracabilite }.
	self assert: production valeursMetier asArray equals: { recherche }
]

{ #category : 'tests' }
EbiosRMPerimetreTest >> testVersions [
	"The scope is entered in activity 1b."

	| activites |
	activites := etude activitesModifiees.
	self assert: activites size equals: 1.
	self assert: (activites first beginsWith: '1b:')
]
