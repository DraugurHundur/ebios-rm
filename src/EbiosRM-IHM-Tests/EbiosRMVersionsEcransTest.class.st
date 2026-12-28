"
I test, in open windows, the question asked at the opening of a study and the synthesis of its versions (J18).
"
Class {
	#name : 'EbiosRMVersionsEcransTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'etude',
		'fenetre'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'running' }
EbiosRMVersionsEcransTest >> setUp [

	super setUp.
	etude := EbiosRMEssaiModeleEtude nouvelle.
	etude ajouter: (EbiosRMEssaiValeurMetier libelle: 'Recherche') dans: #valeurs
]

{ #category : 'running' }
EbiosRMVersionsEcransTest >> tearDown [

	fenetre ifNotNil: [ fenetre isOpen ifTrue: [ fenetre close ] ].
	super tearDown
]

{ #category : 'tests' }
EbiosRMVersionsEcransTest >> testPoursuivreNeChangeRien [

	| demande fini |
	fini := false.
	demande := EbiosRMDemandeVersion on: etude.
	demande whenTermineDo: [ fini := true ].
	fenetre := demande open.
	self deny: demande modifications isEnabled.
	demande valider.
	self assert: fini.
	self deny: fenetre isOpen.
	self assert: etude version equals: '1.0'
]

{ #category : 'tests' }
EbiosRMVersionsEcransTest >> testMiseAJourOperationnelle [

	| demande |
	demande := EbiosRMDemandeVersion on: etude.
	fenetre := demande open.
	self assert: (demande operationnel label includesSubstring: 'version 1.1').
	self assert: (demande strategique label includesSubstring: 'version 2.0').
	demande operationnel click.
	self assert: demande modifications isEnabled.
	demande modifications text: 'Nouvelle source de risque'.
	(demande ateliers at: 2) state: true.
	demande valider.
	self assert: etude version equals: '1.1'.
	self assert: etude miseAJourCourante modifications equals: 'Nouvelle source de risque'.
	self assert: etude miseAJourCourante ateliers equals: #( 2 )
]

{ #category : 'tests' }
EbiosRMVersionsEcransTest >> testSynthese [

	| synthese |
	synthese := EbiosRMSyntheseVersions on: etude.
	fenetre := synthese open.
	self assert: synthese tableau items size equals: 1.
	self assert: (synthese tableau items first value) equals: #( '1b:1:0:0' ).
	etude commencerMiseAJour: 'strategique' modifications: 'Revue' ateliers: #( 1 ).
	self assert: synthese tableau items size equals: 2.
	self assert: synthese tableau items first key version equals: '2.0'.
	self assert: (EbiosRMProcessus resume: '1b:2:1:0') equals: '1.b : 2 ajouts, 1 modification'
]
