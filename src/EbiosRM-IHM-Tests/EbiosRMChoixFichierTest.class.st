"
I test the file chooser in open windows, on a temporary folder.
"
Class {
	#name : 'EbiosRMChoixFichierTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'dossier',
		'fenetre',
		'choisi'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'running' }
EbiosRMChoixFichierTest >> setUp [

	super setUp.
	dossier := (FileLocator temp / ('ebiosrm-choix-' , UUID new asString36)) asFileReference.
	(dossier / 'données' / 'Études') ensureCreateDirectory.
	(dossier / '.cache') ensureCreateDirectory.
	(dossier / 'Été.ebiosrm') writeStreamDo: [ :f | f nextPutAll: '{}' ].
	(dossier / 'biotech.ebiosrm') writeStreamDo: [ :f | f nextPutAll: '{}' ].
	(dossier / 'notes.txt') writeStreamDo: [ :f | f nextPutAll: 'x' ].
	EbiosRMSysteme dossierDonnees: dossier parent / (dossier basename , '-preferences').
	EbiosRMPreferences oublier.
	EbiosRMPreferences courantes dernierDossier: dossier
]

{ #category : 'running' }
EbiosRMChoixFichierTest >> tearDown [

	fenetre ifNotNil: [ fenetre isOpen ifTrue: [ fenetre close ] ].
	EbiosRMSysteme dossierDonnees: nil.
	EbiosRMPreferences oublier.
	dossier ensureDeleteAll.
	(dossier parent / (dossier basename , '-preferences')) ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
EbiosRMChoixFichierTest >> testEnregistrer [

	| choix |
	fenetre := EbiosRMChoixFichier enregistrer: 'Nouvelle étude' puis: [ :f | choisi := f ].
	choix := fenetre presenter.
	choix nom text: 'a/b'.
	choix valider.
	self assert: choisi isNil.
	self assert: (choix message label includesSubstring: 'caractères').
	choix nom text: 'biotech'.
	choix valider.
	self assert: choisi isNil description: 'biotech.ebiosrm exists: a second click is needed'.
	self assert: choix message label equals: 'Le fichier « biotech.ebiosrm » existe déjà.'.
	choix valider.
	self assert: choisi equals: dossier / 'biotech.ebiosrm'.
	self deny: fenetre isOpen
]

{ #category : 'tests' }
EbiosRMChoixFichierTest >> testNouveauNom [

	| choix |
	fenetre := EbiosRMChoixFichier enregistrer: 'Mairie' puis: [ :f | choisi := f ].
	choix := fenetre presenter.
	choix entrer: dossier / 'données'.
	choix valider.
	self assert: choisi equals: dossier / 'données' / 'Mairie.ebiosrm'.
	self assert: EbiosRMPreferences courantes dernierDossier equals: dossier / 'données'
]

{ #category : 'tests' }
EbiosRMChoixFichierTest >> testEchap [
	"Escape is « Annuler », from the list as from the name."

	| evenement |
	fenetre := EbiosRMChoixFichier enregistrer: 'Mairie' puis: [ :f | choisi := f ].
	evenement := KeyboardEvent new
		             setType: #keyDown
		             buttons: 0
		             position: 0 @ 0
		             keyValue: 27
		             charCode: 27
		             hand: self currentHand
		             stamp: Time millisecondClockValue.
	evenement key: KeyboardKey escape.
	KMBuffer uniqueInstance clearBuffer.
	fenetre presenter nom adapter widget textArea handleKeyDown: evenement.
	self deny: fenetre isOpen.
	self assert: choisi isNil
]

{ #category : 'tests' }
EbiosRMChoixFichierTest >> testOuvrir [

	| choix |
	fenetre := EbiosRMChoixFichier ouvrir: [ :f | choisi := f ].
	choix := fenetre presenter.
	self assert: (choix liste items collect: [ :each | each basename ]) asArray equals: #( 'données' 'biotech.ebiosrm' 'Été.ebiosrm' ).
	choix valider.
	self assert: choisi isNil.
	choix entrer: choix liste items first.
	self assert: choix dossier equals: dossier / 'données'.
	self assert: (choix liste items collect: [ :each | each basename ]) asArray equals: #( 'Études' ).
	choix aller: dossier.
	choix liste selectIndex: 3.
	choix entrer: choix liste selectedItem.
	self assert: choisi equals: dossier / 'Été.ebiosrm'.
	self deny: fenetre isOpen
]
