"
I handle the errors nobody handled in the delivered application, in place of the Pharo debugger: the error goes to the log (EbiosRMJournalErreurs), the user gets a message, and the process that failed stops. If it was the user interface process, a new one takes over: the window stays usable.

One message at a time, not modal: errors that come while it is open go to the log only. Modal messages opened one inside the other left the desktop in an uncertain state (J12).

Warnings and notifications are logged and resumed. EbiosRMDeploiement installs me at each start of a closed application; I am never chosen by Pharo itself (#isValidForCurrentSystemConfiguration).
"
Class {
	#name : 'EbiosRMGestionnaireErreurs',
	#superclass : 'ErrorHandler',
	#instVars : [
		'enCours',
		'actionMessage',
		'fenetre'
	],
	#category : 'EbiosRM-Deploiement',
	#package : 'EbiosRM-Deploiement'
}

{ #category : 'testing' }
EbiosRMGestionnaireErreurs class >> isValidForCurrentSystemConfiguration [

	^ false
]

{ #category : 'accessing' }
EbiosRMGestionnaireErreurs >> actionMessage: aBlock [
	"aBlock receives the text shown to the user. By default, a dialog."

	actionMessage := aBlock
]

{ #category : 'private' }
EbiosRMGestionnaireErreurs >> afficher: aString [
	"Open the message, unless one is open already. In the user interface process. A failure here is only logged: reporting it would call this method again, without end."

	fenetre ifNotNil: [ ^ self ].
	[
	fenetre := (EbiosRMMessageErreur new
		            title: EbiosRMProduit nom;
		            message: aString;
		            yourself) openDialog.
	"The keyboard goes to « Ok »: Enter closes the message."
	fenetre defaultButton ifNotNil: [ :bouton | bouton takeKeyboardFocus ].
	fenetre whenClosedDo: [ fenetre := nil ] ]
		on: Error
		do: [ :erreur |
			fenetre := nil.
			EbiosRMJournalErreurs ecrire: erreur ]
]

{ #category : 'handling' }
EbiosRMGestionnaireErreurs >> handleError: anError log: shouldLog [

	| fichier processus |
	processus := Processor activeProcess.
	enCours == processus ifTrue: [
		"An error while handling an error: stop there."
		^ self terminer: processus ].
	enCours := processus.
	[
	fichier := EbiosRMJournalErreurs ecrire: anError.
	self montrer: (self messagePour: anError fichier: fichier) ] ensure: [ enCours := nil ].
	self terminer: processus
]

{ #category : 'handling' }
EbiosRMGestionnaireErreurs >> handleNotification: aNotification [

	aNotification resume
]

{ #category : 'handling' }
EbiosRMGestionnaireErreurs >> handleWarning: aWarning [

	EbiosRMJournalErreurs ecrire: aWarning.
	aWarning resume
]

{ #category : 'handling' }
EbiosRMGestionnaireErreurs >> handleWarningDebugRequest: aWarningDebugRequest fromDebuggerSystem: anOupsDebuggerSystem [

	aWarningDebugRequest exception ifNotNil: [ :w | EbiosRMJournalErreurs ecrire: w ]
]

{ #category : 'initialization' }
EbiosRMGestionnaireErreurs >> initialize [

	super initialize.
	actionMessage := [ :texte | UIManager default defer: [ self afficher: texte ] ]
]

{ #category : 'private' }
EbiosRMGestionnaireErreurs >> messagePour: anError fichier: aFileReference [

	^ String streamContents: [ :s |
		  s nextPutAll: 'Une erreur inattendue a interrompu l''opération en cours.'; cr; cr.
		  s nextPutAll: 'Ce qui était déjà enregistré n''est pas touché. Vous pouvez continuer à travailler.'; cr; cr.
		  s nextPutAll: 'Erreur : '; nextPutAll: (anError messageText ifNil: [ anError class name ]) asString; cr.
		  aFileReference
			  ifNil: [ s nextPutAll: 'Le journal des erreurs n''a pas pu être écrit.' ]
			  ifNotNil: [ s nextPutAll: 'Le détail est dans le journal : '; nextPutAll: aFileReference fullName ] ]
]

{ #category : 'private' }
EbiosRMGestionnaireErreurs >> montrer: aString [

	actionMessage value: aString
]

{ #category : 'handling' }
EbiosRMGestionnaireErreurs >> onPrimitiveError: aString [

	EbiosRMJournalErreurs ecrireTexte: '=== ' , DateAndTime now asString , ' – erreur système' , String lf , aString , String lf , String lf
]

{ #category : 'private' }
EbiosRMGestionnaireErreurs >> terminer: unProcessus [
	"Stop the failed process; the user interface goes on in a new one."

	unProcessus == UIManager default uiProcess ifTrue: [ UIManager default spawnNewProcess ].
	unProcessus terminate
]
