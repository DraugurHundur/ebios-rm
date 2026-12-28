"
I test the preferences of the user, written in a temporary folder.
"
Class {
	#name : 'EbiosRMPreferencesTest',
	#superclass : 'TestCase',
	#instVars : [
		'dossier'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'running' }
EbiosRMPreferencesTest >> setUp [

	super setUp.
	dossier := (FileLocator temp / ('ebiosrm-preferences-' , UUID new asString36)) asFileReference.
	EbiosRMSysteme dossierDonnees: dossier.
	EbiosRMPreferences oublier
]

{ #category : 'running' }
EbiosRMPreferencesTest >> tearDown [

	EbiosRMSysteme dossierDonnees: nil.
	EbiosRMPreferences oublier.
	dossier ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
EbiosRMPreferencesTest >> testFichierEndommage [

	dossier ensureCreateDirectory.
	(dossier / 'preferences.json') writeStreamDo: [ :flux | flux nextPutAll: '{"affichage":' ].
	self deny: EbiosRMPreferences courantes affichageRapide.
	self assert: EbiosRMPreferences courantes sauvegardeAuto equals: 60
]

{ #category : 'tests' }
EbiosRMPreferencesTest >> testGardees [

	EbiosRMPreferences courantes affichageRapide: true.
	EbiosRMPreferences courantes dernierDossier: dossier.
	EbiosRMPreferences oublier.
	self assert: EbiosRMPreferences courantes affichageRapide.
	self assert: EbiosRMPreferences courantes dernierDossier equals: dossier
]

{ #category : 'tests' }
EbiosRMPreferencesTest >> testValeursParDefaut [

	self deny: EbiosRMPreferences courantes affichageRapide.
	self assert: EbiosRMPreferences courantes dernierDossier equals: (FileLocator documents asFileReference isDirectory
			 ifTrue: [ FileLocator documents asFileReference ]
			 ifFalse: [ FileLocator home asFileReference ])
]

{ #category : 'tests' }
EbiosRMPreferencesTest >> testDossierDisparu [
	"A folder deleted since: Documents, or the home folder when there is no Documents."

	EbiosRMPreferences courantes dernierDossier: dossier / 'disparu'.
	self assert: EbiosRMPreferences courantes dernierDossier isDirectory
]

{ #category : 'tests' }
EbiosRMPreferencesTest >> testFenetre [
	"J56: the size of the window, or nil when there is none or when it makes no sense."

	self assert: EbiosRMPreferences courantes fenetre isNil.
	EbiosRMPreferences courantes fenetre: 1300 @ 820 maximisee: false position: -900 @ 40.
	EbiosRMPreferences oublier.
	self assert: EbiosRMPreferences courantes fenetre equals: { (1300 @ 820). false. (-900 @ 40) }.
	"Written by the version 1.0.0, without position."
	EbiosRMPreferences courantes at: 'fenetre' put: #( 1300 820 true ).
	self assert: EbiosRMPreferences courantes fenetre equals: { (1300 @ 820). true. nil }.
	EbiosRMPreferences courantes at: 'fenetre' put: #( 1300 820 true 'x' 3 ).
	self assert: EbiosRMPreferences courantes fenetre third isNil.
	EbiosRMPreferences courantes fenetre: 3 @ 820 maximisee: true position: 0 @ 0.
	self assert: EbiosRMPreferences courantes fenetre isNil
]

{ #category : 'tests' }
EbiosRMPreferencesTest >> testCopieDeSecours [
	"J58: the folder of the backup of each study, the interval; damaged values are ignored."

	| f |
	f := dossier / 'étude é.ebiosrm'.
	self assert: (EbiosRMPreferences courantes dossierCopiePour: f) isNil.
	EbiosRMPreferences courantes dossierCopie: dossier / 'coffre' pour: f.
	EbiosRMPreferences courantes sauvegardeAuto: 15.
	EbiosRMPreferences oublier.
	self assert: (EbiosRMPreferences courantes dossierCopiePour: f) equals: dossier / 'coffre'.
	self assert: EbiosRMPreferences courantes sauvegardeAuto equals: 15.
	EbiosRMPreferences courantes dossierCopie: nil pour: f.
	self assert: (EbiosRMPreferences courantes dossierCopiePour: f) isNil.
	EbiosRMPreferences oublier.
	(dossier / 'preferences.json') ensureDelete.
	(dossier / 'preferences.json') writeStreamDo: [ :flux | flux nextPutAll: '{"sauvegardeAuto":"souvent","dossiersCopie":[1]}' ].
	self assert: EbiosRMPreferences courantes sauvegardeAuto equals: 60.
	self assert: (EbiosRMPreferences courantes dossierCopiePour: f) isNil
]
