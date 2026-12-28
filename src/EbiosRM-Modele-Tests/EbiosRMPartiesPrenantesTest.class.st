"
I test the ecosystem of activity 3a (J34, EXI_M3_01 to EXI_M3_04): the categories of the fiche méthode n° 5, the stakeholders and their references by category, as in the guide v1.5 (p. 47).
"
Class {
	#name : 'EbiosRMPartiesPrenantesTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'running' }
EbiosRMPartiesPrenantesTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier3a
]

{ #category : 'tests' }
EbiosRMPartiesPrenantesTest >> testCategoriesParDefaut [
	"EXI_M3_01: generic categories, external and internal."

	| categories |
	categories := EbiosRMEtude nouvelle categoriesPartiesPrenantes.
	self assert: (categories collect: [ :c | c libelle ]) asArray equals: #( 'Clients' 'Partenaires' 'Prestataires' 'Services informatiques' 'Autres directions métier' 'Entités du groupe' ).
	self assert: (categories collect: [ :c | c nature ]) asArray equals: #( 'Externe' 'Externe' 'Externe' 'Interne' 'Interne' 'Interne' ).
	self assert: (categories collect: [ :c | c code ]) asArray equals: #( 'C' 'P' 'F' 'SI' 'DM' 'EG' ).
	self assert: (EbiosRMEtude nouvelle journal) peutAnnuler not
]

{ #category : 'tests' }
EbiosRMPartiesPrenantesTest >> testChangerDeCategorie [
	"A stakeholder takes the next reference of its new category; without a code, PP."

	| f3 clients sansCode |
	f3 := etude partiesPrenantes last.
	clients := etude categoriesPartiesPrenantes first.
	etude journal executer: 'Changer' pendant: [ f3 categorie: clients dans: etude ].
	self assert: f3 reference equals: 'C4'.
	etude journal executer: 'Même catégorie' pendant: [ f3 categorie: clients dans: etude ].
	self assert: f3 reference equals: 'C4'.
	sansCode := etude journal executer: 'Ajouter' pendant: [ etude ajouter: (EbiosRMPartiePrenante libelle: 'Inconnue' categorie: nil) dans: #partiesPrenantes ].
	self assert: sansCode reference equals: 'PP1'.
	etude journal annuler.
	etude journal annuler.
	self assert: f3 reference equals: 'F3'
]

{ #category : 'tests' }
EbiosRMPartiesPrenantesTest >> testCode [

	| regle |
	regle := EbiosRMRegleSaisie codeReference.
	self assert: (regle analyser: ' st ') equals: 'ST'.
	self assert: (regle analyser: '') equals: ''.
	self should: [ regle analyser: 'C1' ] raise: EbiosRMSaisieInvalide.
	self should: [ regle analyser: 'ABCD' ] raise: EbiosRMSaisieInvalide.
	self should: [ regle analyser: 'É' ] raise: EbiosRMSaisieInvalide
]

{ #category : 'tests' }
EbiosRMPartiesPrenantesTest >> testExempleDuGuide [
	"The table of the guide v1.5, p. 47: three categories, nine stakeholders, C1 to F3."

	self assert: (etude partiesPrenantes collect: [ :p | p reference ]) asArray equals: #( 'C1' 'C2' 'C3' 'P1' 'P2' 'P3' 'F1' 'F2' 'F3' ).
	self assert: etude partiesPrenantes last libelle equals: 'Prestataire informatique'.
	self assert: etude partiesPrenantes last nature equals: 'Externe'.
	self assert: (etude partiesPrenantesDe: etude categoriesPartiesPrenantes second) size equals: 3.
	self assert: etude journal libelleAnnuler equals: 'Exemple biotech, activité 3a'
]

{ #category : 'tests' }
EbiosRMPartiesPrenantesTest >> testFichier [

	| format relue |
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: etude).
	self assert: (relue partiesPrenantes collect: [ :p | p reference , ' ' , p libelle , ' ' , p categorie libelle ]) asArray
		equals: (etude partiesPrenantes collect: [ :p | p reference , ' ' , p libelle , ' ' , p categorie libelle ]) asArray.
	self assert: (relue categoriesPartiesPrenantes collect: [ :c | c code , c nature ]) asArray
		equals: (etude categoriesPartiesPrenantes collect: [ :c | c code , c nature ]) asArray.
	self assert: (relue partiesPrenantes first categorie == relue categoriesPartiesPrenantes first)
]

{ #category : 'tests' }
EbiosRMPartiesPrenantesTest >> testRenumeroter [
	"After a change of the code of a category, its stakeholders take the references of the new code."

	| clients |
	clients := etude categoriesPartiesPrenantes first.
	etude journal executer: 'Code' pendant: [
		clients code: 'CL'.
		etude renumeroterPartiesPrenantesDe: clients ].
	self assert: ((etude partiesPrenantesDe: clients) collect: [ :p | p reference ]) asArray equals: #( 'CL1' 'CL2' 'CL3' ).
	etude journal annuler.
	self assert: ((etude partiesPrenantesDe: clients) collect: [ :p | p reference ]) asArray equals: #( 'C1' 'C2' 'C3' )
]

{ #category : 'tests' }
EbiosRMPartiesPrenantesTest >> testSupprimerUneCategorie [
	"EXI_M3_02: deleting a category keeps its stakeholders, without category, and their references."

	| clients |
	clients := etude categoriesPartiesPrenantes first.
	(etude suppressionDe: { clients }) executer.
	self assert: etude partiesPrenantes size equals: 9.
	self assert: etude partiesPrenantes first categorie isNil.
	self assert: etude partiesPrenantes first reference equals: 'C1'.
	self assert: (EbiosRMPartiePrenante activiteDe: #categorie) equals: '3a'
]
