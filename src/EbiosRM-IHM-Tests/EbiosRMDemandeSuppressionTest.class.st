"
I test the question asked before a deletion, in an open window.
"
Class {
	#name : 'EbiosRMDemandeSuppressionTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'etude',
		'valeur',
		'evenement',
		'fenetre'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'private' }
EbiosRMDemandeSuppressionTest >> cliquer: unLibelle [

	(fenetre buttons detect: [ :each | each label = unLibelle ]) click
]

{ #category : 'running' }
EbiosRMDemandeSuppressionTest >> setUp [

	super setUp.
	etude := EbiosRMEssaiModeleEtude nouvelle.
	valeur := etude ajouter: (EbiosRMEssaiValeurMetier libelle: 'Recherche') dans: #valeurs.
	evenement := etude ajouter: (EbiosRMEssaiEvenementRedoute libelle: 'Fuite') dans: #evenements.
	etude journal executer: 'Lier' pendant: [ evenement valeur: valeur ]
]

{ #category : 'running' }
EbiosRMDemandeSuppressionTest >> tearDown [

	fenetre ifNotNil: [ fenetre isOpen ifTrue: [ fenetre close ] ].
	super tearDown
]

{ #category : 'tests' }
EbiosRMDemandeSuppressionTest >> testAnnulerNeSupprimeRien [

	fenetre := EbiosRMDemandeSuppression confirmer: (etude suppressionDe: { valeur }).
	self assert: fenetre isOpen.
	self assert: fenetre title equals: 'Supprimer la valeur métier'.
	self assert: (fenetre presenter texte text asString includesSubstring: 'l''événement redouté ER1 « Fuite »').
	self assert: fenetre defaultButton label equals: 'Annuler'.
	self cliquer: 'Annuler'.
	self deny: fenetre isOpen.
	self assert: etude valeurs size equals: 1.
	self assert: evenement valeur identicalTo: valeur
]

{ #category : 'tests' }
EbiosRMDemandeSuppressionTest >> testSansAvertissementSupprimeAussitot [

	fenetre := EbiosRMDemandeSuppression confirmer: (etude suppressionDe: { evenement }).
	self assert: fenetre isNil.
	self assert: etude evenements isEmpty
]

{ #category : 'tests' }
EbiosRMDemandeSuppressionTest >> testSupprimer [

	fenetre := EbiosRMDemandeSuppression confirmer: (etude suppressionDe: { valeur }).
	self cliquer: 'Supprimer'.
	self deny: fenetre isOpen.
	self assert: etude valeurs isEmpty.
	self assert: evenement valeur isNil.
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMDemandeSuppressionTest >> testBoutons [
	"Only the two buttons of the question, in French."

	fenetre := EbiosRMDemandeSuppression confirmer: (etude suppressionDe: { valeur }).
	self assert: (fenetre buttons collect: [ :each | each label ]) asArray equals: #( 'Supprimer' 'Annuler' )
]
