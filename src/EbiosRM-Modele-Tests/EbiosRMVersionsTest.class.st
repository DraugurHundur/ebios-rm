"
I test the versions of a study (J18, cahier des charges §3.4).
"
Class {
	#name : 'EbiosRMVersionsTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMVersionsTest >> modifier: unBloc [

	etude journal executer: 'Modifier' pendant: unBloc
]

{ #category : 'running' }
EbiosRMVersionsTest >> setUp [

	super setUp.
	etude := EbiosRMEssaiModeleEtude nouvelle
]

{ #category : 'tests' }
EbiosRMVersionsTest >> testAnnulerUneNouvelleVersion [

	etude ajouter: (EbiosRMEssaiValeurMetier libelle: 'Recherche') dans: #valeurs.
	etude commencerMiseAJour: 'strategique' modifications: '' ateliers: #(  ).
	self assert: etude version equals: '2.0'.
	self assert: etude journal libelleAnnuler equals: 'Commencer une nouvelle version'.
	etude journal annuler.
	self assert: etude version equals: '1.0'.
	self assert: etude misesAJour size equals: 1.
	self assert: etude misesAJour first activites isNil.
	self assert: etude activitesModifiees equals: #( '1b:1:0:0' )
]

{ #category : 'tests' }
EbiosRMVersionsTest >> testCycleInconnu [

	self should: [ etude commencerMiseAJour: 'autre' modifications: '' ateliers: #(  ) ] raise: Error
]

{ #category : 'tests' }
EbiosRMVersionsTest >> testDeuxMisesAJourRetracees [
	"The criterion of J18: two successive updates are traced by workshop and activity."

	| vm1 er1 co1 synthese |
	vm1 := etude ajouter: (EbiosRMEssaiValeurMetier libelle: 'Recherche') dans: #valeurs.
	er1 := etude ajouter: (EbiosRMEssaiEvenementRedoute libelle: 'Fuite') dans: #evenements.
	co1 := etude ajouter: (EbiosRMEssaiCouple libelle: 'Voler') dans: #couplesEssai.
	self modifier: [ etude mention: 'Diffusion restreinte' ].
	etude commencerMiseAJour: 'operationnel' modifications: 'Nouvelle source de risque' ateliers: #( 2 1 ).
	self assert: etude version equals: '1.1'.
	self assert: etude activitesModifiees isEmpty.
	"Version 1.1."
	self modifier: [ vm1 libelle: 'Recherche et développement' ].
	etude ajouter: (EbiosRMEssaiSourceRisque libelle: 'Concurrent') dans: #sources.
	(etude suppressionDe: { er1 }) executer.
	self modifier: [ co1 libelle: 'Voler les travaux' ].
	etude commencerMiseAJour: 'strategique' modifications: 'Revue annuelle' ateliers: #( 1 2 3 4 5 ).
	self assert: etude version equals: '2.0'.
	synthese := etude synthese.
	self assert: (synthese collect: [ :each | each key version ]) asArray equals: #( '1.0' '1.1' '2.0' ).
	self assert: (synthese collect: [ :each | each key cycle ]) asArray equals: #( 'initial' 'operationnel' 'strategique' ).
	"A new element counts once, in the activity where it is created: the pair in 2a, although its title is entered in 2b."
	self assert: synthese first value equals: #( '1a:0:1:0' '1b:1:0:0' '1c:1:0:0' '2a:1:0:0' ).
	self assert: synthese second value equals: #( '1b:0:1:0' '1c:0:0:1' '2a:1:0:0' '2b:0:1:0' ).
	self assert: synthese second key ateliers equals: #( 1 2 ).
	self assert: synthese second key modifications equals: 'Nouvelle source de risque'.
	self assert: synthese third value isEmpty
]

{ #category : 'tests' }
EbiosRMVersionsTest >> testFichier [

	| format relue |
	etude ajouter: (EbiosRMEssaiValeurMetier libelle: 'Recherche') dans: #valeurs.
	etude commencerMiseAJour: 'operationnel' modifications: 'Essai' ateliers: #( 1 ).
	self modifier: [ etude valeurs first libelle: 'R&D' ].
	format := EbiosRMEssaiModeleFormat new.
	relue := format etudeDepuis: (format texteDe: etude).
	self assert: relue version equals: '1.1'.
	self assert: relue misesAJour first date equals: Date today.
	self assert: relue activitesModifiees equals: #( '1b:0:1:0' ).
	self assert: (relue synthese collect: [ :each | each value ]) asArray equals: (etude synthese collect: [ :each | each value ]) asArray
]

{ #category : 'tests' }
EbiosRMVersionsTest >> testVersionInitiale [

	self assert: etude version equals: '1.0'.
	self assert: etude misesAJour size equals: 1.
	self assert: etude miseAJourCourante libelleCycle equals: 'Version initiale'.
	self assert: etude activitesModifiees isEmpty.
	etude ajouter: (EbiosRMEssaiValeurMetier libelle: 'Recherche') dans: #valeurs.
	self assert: etude activitesModifiees equals: #( '1b:1:0:0' ).
	self assert: (EbiosRMProcessus libelleActivite: '1b') equals: 'Atelier 1, activité b : Définir le périmètre métier et technique'
]
