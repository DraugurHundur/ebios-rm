"
I test the window that offers to resume the studies of a stopped application, in an open window.
"
Class {
	#name : 'EbiosRMDemandeRepriseTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'dossier',
		'fenetre',
		'reprises'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'private' }
EbiosRMDemandeRepriseTest >> abandonner: aString [
	"A study with a backup, whose application stopped abruptly."

	| session fichier donnees |
	session := EbiosRMSession nouvelle: EbiosRMEssaiModeleEtude format: EbiosRMEssaiModeleFormat new.
	(dossier / 'études') ensureCreateDirectory.
	session enregistrerSous: dossier / 'études' / (aString , '.ebiosrm').
	session etude journal executer: 'Renommer' pendant: [ session etude nom: aString ].
	session sauvegarderAutomatiquement.
	fichier := EbiosRMReprise descriptionDe: session identifiant.
	donnees := EbiosRMLecteurJson lire: fichier contents.
	donnees at: 'processus' put: ((2000000 to: 2100000) detect: [ :each | (EbiosRMSysteme estVivant: each) not ]).
	fichier ensureDelete.
	fichier writeStreamDo: [ :flux | flux nextPutAll: (STONJSON toString: donnees) ]
]

{ #category : 'private' }
EbiosRMDemandeRepriseTest >> ouvrir [

	fenetre := EbiosRMDemandeReprise ouvrirSiNecessaire: [ :session | reprises add: session ] format: EbiosRMEssaiModeleFormat new
]

{ #category : 'running' }
EbiosRMDemandeRepriseTest >> setUp [

	super setUp.
	dossier := (FileLocator temp / ('ebiosrm-reprise-' , UUID new asString36)) asFileReference.
	EbiosRMSysteme dossierDonnees: dossier.
	EbiosRMPreferences oublier.
	reprises := OrderedCollection new
]

{ #category : 'running' }
EbiosRMDemandeRepriseTest >> tearDown [

	fenetre ifNotNil: [ fenetre isOpen ifTrue: [ fenetre close ] ].
	reprises do: [ :each | each fermer ].
	EbiosRMSysteme dossierDonnees: nil.
	EbiosRMPreferences oublier.
	dossier ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
EbiosRMDemandeRepriseTest >> testRienAReprendre [

	self ouvrir.
	self assert: fenetre isNil
]

{ #category : 'tests' }
EbiosRMDemandeRepriseTest >> testReprendrePuisSupprimer [

	| demande |
	self abandonner: 'Biotech'.
	self abandonner: 'Mairie'.
	self ouvrir.
	self assert: fenetre isOpen.
	demande := fenetre presenter.
	self assert: demande liste items size equals: 2.
	demande reprendre.
	self assert: reprises size equals: 1.
	self assert: reprises first estModifiee.
	self assert: demande liste items size equals: 1.
	demande supprimer.
	"The first click only asks."
	self assert: demande liste items size equals: 1.
	demande supprimer.
	self deny: fenetre isOpen.
	self assert: EbiosRMReprise abandonnees isEmpty.
	self assert: (#( 'Biotech' 'Mairie' ) includes: reprises first etude nom)
]
