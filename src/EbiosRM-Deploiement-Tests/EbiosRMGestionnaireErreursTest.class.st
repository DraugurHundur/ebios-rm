"
I test the error handling of the delivered application, without closing the development image: the log, the message, and the stop of the failed process only.
"
Class {
	#name : 'EbiosRMGestionnaireErreursTest',
	#superclass : 'TestCase',
	#instVars : [
		'dossier'
	],
	#category : 'EbiosRM-Deploiement-Tests',
	#package : 'EbiosRM-Deploiement-Tests'
}

{ #category : 'running' }
EbiosRMGestionnaireErreursTest >> setUp [

	super setUp.
	dossier := FileSystem memory / 'données'.
	EbiosRMJournalErreurs dossier: dossier
]

{ #category : 'running' }
EbiosRMGestionnaireErreursTest >> tearDown [

	EbiosRMJournalErreurs dossier: nil.
	super tearDown
]

{ #category : 'tests' }
EbiosRMGestionnaireErreursTest >> testErreurDansUnProcessus [
	"The failed process stops, the error is logged, the user gets a message; the other processes go on."

	| gestionnaire messages processus apres fin |
	gestionnaire := EbiosRMGestionnaireErreurs new.
	messages := OrderedCollection new.
	gestionnaire actionMessage: [ :texte | messages add: texte ].
	apres := false.
	fin := Semaphore new.
	"The test framework watches the processes a test forks and catches their errors first: the handler is called as Pharo would call it."
	processus := [
	             [ [ 1 / 0 ] on: ZeroDivide do: [ :e | gestionnaire handleError: e log: true ] ] ensure: [ fin signal ].
	             apres := true ] newProcess.
	processus resume.
	fin wait.
	self deny: apres.
	self assert: messages size equals: 1.
	self assert: (messages first includesSubstring: 'Une erreur inattendue').
	self assert: (messages first includesSubstring: EbiosRMJournalErreurs fichier fullName).
	self assert: (EbiosRMJournalErreurs fichier contents includesSubstring: 'ZeroDivide')
]

{ #category : 'tests' }
EbiosRMGestionnaireErreursTest >> testJournal [

	| fichier texte |
	fichier := EbiosRMJournalErreurs ecrire: (Error new messageText: 'première é'; yourself).
	EbiosRMJournalErreurs ecrire: (Error new messageText: 'seconde'; yourself).
	texte := fichier contents.
	self assert: fichier equals: dossier / 'journal.log'.
	self assert: (texte includesSubstring: 'Error : première é').
	self assert: (texte includesSubstring: 'Error : seconde').
	self assert: (texte includesSubstring: EbiosRMProduit titre)
]

{ #category : 'tests' }
EbiosRMGestionnaireErreursTest >> testJournalTropGros [

	dossier ensureCreateDirectory.
	(dossier / 'journal.log') writeStreamDo: [ :s | s nextPutAll: (String new: 1000001 withAll: $x) ].
	EbiosRMJournalErreurs ecrire: (Error new messageText: 'neuve'; yourself).
	self assert: (dossier / 'journal.1.log') size equals: 1000001.
	self assert: ((dossier / 'journal.log') contents includesSubstring: 'neuve')
]

{ #category : 'tests' }
EbiosRMGestionnaireErreursTest >> testNonFerme [
	"In the development image, nothing is closed."

	self deny: EbiosRMDeploiement estFerme.
	self deny: EbiosRMGestionnaireErreurs isValidForCurrentSystemConfiguration
]

{ #category : 'tests' }
EbiosRMGestionnaireErreursTest >> testUnSeulMessage [
	"Two errors in a row give one message; closing it allows the next one."

	| gestionnaire fenetres |
	gestionnaire := EbiosRMGestionnaireErreurs new.
	fenetres := [ self currentWorld submorphs select: [ :m | m isSystemWindow and: [ (m model respondsTo: #presenter) and: [ m model presenter class == EbiosRMMessageErreur ] ] ] ].
	[
	gestionnaire afficher: 'un'.
	gestionnaire afficher: 'deux'.
	self assert: fenetres value size equals: 1.
	fenetres value first model close.
	gestionnaire afficher: 'trois'.
	self assert: fenetres value size equals: 1 ] ensure: [ fenetres value do: [ :f | f model close ] ]
]

{ #category : 'tests' }
EbiosRMGestionnaireErreursTest >> testDossierDesDonnees [
	"The folder never resolves to nil, on either system, whatever the variables of the environment (W1: FileLocator userData is nil on Windows)."

	| journal toutes maison |
	journal := EbiosRMSysteme.
	maison := FileLocator home asFileReference.
	toutes := Dictionary new
		          at: 'LOCALAPPDATA' put: '/essai/local';
		          at: 'APPDATA' put: '/essai/roaming';
		          at: 'XDG_DATA_HOME' put: '/essai/xdg';
		          yourself.
	self assert: (journal dossierDonneesSelon: toutes windows: true) equals: '/essai/local' asFileReference.
	self assert: (journal dossierDonneesSelon: (Dictionary new at: 'APPDATA' put: '/essai/roaming'; yourself) windows: true) equals: '/essai/roaming' asFileReference.
	self assert: (journal dossierDonneesSelon: Dictionary new windows: true) equals: maison / 'AppData' / 'Local'.
	self assert: (journal dossierDonneesSelon: toutes windows: false) equals: '/essai/xdg' asFileReference.
	self assert: (journal dossierDonneesSelon: (Dictionary new at: 'XDG_DATA_HOME' put: ''; yourself) windows: false) equals: maison / '.local' / 'share'.
	self assert: (journal dossierDonneesSelon: OSEnvironment current) notNil
]
