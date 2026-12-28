"
I write the unexpected errors of the delivered application in a log file, for the user to send to support: date, version, system, error and the top of the stack.

The file is `journal.log` in the user data folder (`~/.local/share/EbiosRM` under Linux, the AppData folder under Windows), never in the installation folder, which may be read-only. Past 1 MB, it becomes `journal.1.log` and a new one starts.
"
Class {
	#name : 'EbiosRMJournalErreurs',
	#superclass : 'Object',
	#classVars : [
		'Dossier'
	],
	#category : 'EbiosRM-Deploiement',
	#package : 'EbiosRM-Deploiement'
}

{ #category : 'accessing' }
EbiosRMJournalErreurs class >> dossier [
	"Answer the folder of the log."

	^ Dossier ifNil: [ EbiosRMSysteme dossierDonnees ]
]

{ #category : 'accessing' }
EbiosRMJournalErreurs class >> dossier: aFileReference [
	"Use another folder, for the tests; nil restores the default."

	Dossier := aFileReference
]

{ #category : 'writing' }
EbiosRMJournalErreurs class >> ecrire: anException [
	"Append an entry for anException; answer the file, or nil if it could not be written."

	^ self ecrireTexte: (self entreePour: anException)
]

{ #category : 'writing' }
EbiosRMJournalErreurs class >> ecrireTexte: aString [

	| fichier |
	^ [
	  self dossier ensureCreateDirectory.
	  fichier := self fichier.
	  (fichier exists and: [ fichier size > 1000000 ]) ifTrue: [
		  (self dossier / 'journal.1.log') ensureDelete.
		  fichier renameTo: 'journal.1.log'.
		  fichier := self fichier ].
	  fichier binaryWriteStreamDo: [ :s |
		  s setToEnd.
		  s nextPutAll: aString utf8Encoded ].
	  fichier ]
		  on: Error
		  do: [ :e | nil ]
]

{ #category : 'writing' }
EbiosRMJournalErreurs class >> entreePour: anException [

	^ String streamContents: [ :s |
		  s
			  nextPutAll: '=== ';
			  nextPutAll: DateAndTime now asString;
			  nextPutAll: ' – ';
			  nextPutAll: EbiosRMProduit titre;
			  nextPutAll: ' – ';
			  nextPutAll: OSPlatform current name;
			  nextPutAll: ' ';
			  nextPutAll: OSPlatform current version asString;
			  lf.
		  s
			  nextPutAll: anException class name;
			  nextPutAll: ' : ';
			  nextPutAll: (anException messageText ifNil: [ '' ]) asString;
			  lf.
		  (anException signalContext ifNotNil: [ anException signalerContext ]) ifNotNil: [ :contexte |
			  (contexte stack first: (40 min: contexte stack size)) do: [ :c |
				  s
					  nextPutAll: '  ';
					  nextPutAll: c printString;
					  lf ] ].
		  s lf ]
]

{ #category : 'accessing' }
EbiosRMJournalErreurs class >> fichier [

	^ self dossier / 'journal.log'
]
