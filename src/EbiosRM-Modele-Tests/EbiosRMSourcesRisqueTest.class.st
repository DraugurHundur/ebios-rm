"
I test the risk origins and their target objectives (J30, EXI_M2_01 to EXI_M2_03): the default categories, the couples SR/OV of the example of the guide (p. 37 of v1.5) and their links.
"
Class {
	#name : 'EbiosRMSourcesRisqueTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude',
		'activiste',
		'concurrent',
		'cybercriminel',
		'saboter',
		'voler',
		'divulguer',
		'alterer'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMSourcesRisqueTest >> categorie: unNom dans: desCategories [

	^ desCategories detect: [ :each | each libelle = unNom ]
]

{ #category : 'running' }
EbiosRMSourcesRisqueTest >> setUp [
	"The table of the guide (p. 37 of v1.5): one activist with two target objectives."

	| sources objectifs |
	super setUp.
	etude := EbiosRMEtude nouvelle.
	sources := etude categoriesSources.
	objectifs := etude categoriesObjectifs.
	activiste := etude ajouter: (EbiosRMSourceRisque libelle: 'Activiste' categorie: (self categorie: 'Activiste' dans: sources)) dans: #sourcesRisque.
	concurrent := etude ajouter: (EbiosRMSourceRisque libelle: 'Concurrent' categorie: (self categorie: 'Concurrent' dans: sources)) dans: #sourcesRisque.
	cybercriminel := etude
		                 ajouter: (EbiosRMSourceRisque libelle: 'Cybercriminel' categorie: (self categorie: 'Groupe criminel' dans: sources))
		                 dans: #sourcesRisque.
	saboter := etude
		           ajouter: (EbiosRMCouple
				            source: activiste
				            objectif: 'Saboter la prochaine campagne nationale de vaccination'
				            categorie: (self categorie: 'Perturbation de l''activité' dans: objectifs))
		           dans: #couples.
	voler := etude
		         ajouter: (EbiosRMCouple
				          source: concurrent
				          objectif: 'Voler des informations en espionnant les travaux de R&D'
				          categorie: (self categorie: 'Vol d''informations' dans: objectifs))
		         dans: #couples.
	divulguer := etude
		             ajouter: (EbiosRMCouple
				              source: activiste
				              objectif: 'Divulguer au grand public des informations sur la façon dont les vaccins sont conçus'
				              categorie: (self categorie: 'Atteinte à l''image' dans: objectifs))
		             dans: #couples.
	alterer := etude
		           ajouter: (EbiosRMCouple
				            source: cybercriminel
				            objectif: 'Menace d''altération de la composition de vaccins à des fins d''extorsion d''une rançon'
				            categorie: (self categorie: 'Gain financier' dans: objectifs))
		           dans: #couples
]

{ #category : 'tests' }
EbiosRMSourcesRisqueTest >> testAnnulerLeRenommage [
	"EXI_M2_02: renaming a category is one action of the journal."

	| categorie |
	categorie := activiste categorie.
	etude journal executer: 'Renommer la catégorie' pendant: [ categorie libelle: 'Hacktiviste' ].
	self assert: activiste categorie libelle equals: 'Hacktiviste'.
	etude journal annuler.
	self assert: activiste categorie libelle equals: 'Activiste'
]

{ #category : 'tests' }
EbiosRMSourcesRisqueTest >> testCategoriesParDefaut [
	"EXI_M2_01: a new study holds generic categories, each described; they are not an action of the journal."

	| nouvelle |
	nouvelle := EbiosRMEtude nouvelle.
	self assert: (nouvelle categoriesSources collect: [ :each | each libelle ]) asArray equals: #( 'Organisme étatique' 'Groupe criminel'
		   'Concurrent' 'Activiste' 'Collaborateur' 'Prestataire ou partenaire' 'Individu isolé' ).
	self assert: (nouvelle categoriesObjectifs collect: [ :each | each libelle ]) asArray equals: #( 'Vol d''informations' 'Perturbation de l''activité'
		   'Gain financier' 'Atteinte à l''image' 'Préparation d''une attaque future' 'Démonstration' ).
	self assert: ((nouvelle categoriesSources , nouvelle categoriesObjectifs) allSatisfy: [ :each | each description notEmpty ]).
	self deny: nouvelle journal peutAnnuler.
	self deny: (EbiosRMEtude nouvelle categoriesSources first == nouvelle categoriesSources first)
]

{ #category : 'tests' }
EbiosRMSourcesRisqueTest >> testCouples [
	"A risk origin may have several couples; the couples are named SR / OV."

	self assert: (etude sourcesRisque collect: [ :each | each reference ]) asArray equals: #( 'SR1' 'SR2' 'SR3' ).
	self assert: (etude couples collect: [ :each | each designationCourte ]) asArray equals: #( 'SR1 / OV1' 'SR2 / OV2' 'SR1 / OV3' 'SR3 / OV4' ).
	self assert: (etude couplesDe: activiste) asArray equals: { saboter. divulguer }.
	self assert: (etude couplesDe: cybercriminel) asArray equals: { alterer }
]

{ #category : 'tests' }
EbiosRMSourcesRisqueTest >> testFichier [
	"The categories, risk origins and couples are written, then read back, with their links."

	| format relue |
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: etude).
	self assert: relue categoriesSources size equals: 7.
	self assert: relue categoriesObjectifs size equals: 6.
	self assert: relue sourcesRisque first categorie identicalTo: (relue categoriesSources detect: [ :each | each libelle = 'Activiste' ]).
	self assert: relue couples third source identicalTo: relue sourcesRisque first.
	self assert: relue couples third categorie libelle equals: 'Atteinte à l''image'.
	self assert: relue couples last designationCourte equals: 'SR3 / OV4'.
	self assert: (EbiosRMControleLiens de: relue) estCorrect
]

{ #category : 'tests' }
EbiosRMSourcesRisqueTest >> testSupprimerUneCategorie [
	"EXI_M2_02: deleting a category asks first, then leaves its elements without category."

	| suppression |
	suppression := etude suppressionDe: { activiste categorie }.
	self assert: suppression supprimes asArray equals: { activiste categorie }.
	self assert: (suppression avertissement includesSubstring: 'SR1').
	suppression executer.
	self assert: activiste categorie isNil.
	self assert: etude sourcesRisque size equals: 3.
	self assert: etude categoriesSources size equals: 6.
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMSourcesRisqueTest >> testSupprimerUneSource [
	"The couples of a risk origin are deleted with it."

	| suppression |
	suppression := etude suppressionDe: { activiste }.
	self assert: suppression supprimes asArray equals: { activiste. saboter. divulguer }.
	suppression executer.
	self assert: etude couples asArray equals: { voler. alterer }.
	etude journal annuler.
	self assert: etude couples asArray equals: { saboter. voler. divulguer. alterer }
]

{ #category : 'tests' }
EbiosRMSourcesRisqueTest >> testCategorieParSonNom [
	"A category is typed by its name, or a part of it found in no other one, without regard to case nor accents; the cell proposes the names."

	| regle |
	regle := EbiosRMRegleSaisie nommeParmi: [ etude categoriesSources ].
	self assert: (regle analyser: 'ETAT') identicalTo: etude categoriesSources first.
	self assert: (regle analyser: 'isole') libelle equals: 'Individu isolé'.
	self assert: (regle analyser: '') isNil.
	self should: [ regle analyser: 'ou' ] raise: EbiosRMSaisieInvalide.
	self assert: (regle texteDe: concurrent categorie) equals: 'Concurrent'.
	self assert: (regle propositions first: 2) equals: { 'Organisme étatique' -> 'Organisme étatique'. 'Groupe criminel' -> 'Groupe criminel' }
]
