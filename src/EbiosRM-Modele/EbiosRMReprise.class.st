"
I am what remains of a study (EbiosRMSession) left open by an application that stopped abruptly: the place of its automatic backup, which can be resumed.

I keep a description of each open study in the folder of the application's data (EbiosRMSysteme dossierDonnees / 'reprise'): the number of the process, the paths of the study and of its backup, dates. Never anything of the study itself: that folder may not be encrypted. The backup is beside the study, or in the folder that the user chose for it (J58).

	EbiosRMReprise abandonnees first reprendre

A study is abandoned when its process no longer runs.

I also refuse to open twice the same file (#verifierLibre:).
"
Class {
	#name : 'EbiosRMReprise',
	#superclass : 'Object',
	#instVars : [
		'identifiant',
		'description'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'querying' }
EbiosRMReprise class >> abandonnees [
	"Answer the studies left by a stopped application that have a backup, the latest first. Forget those without backup."

	| mortes |
	mortes := self toutes reject: [ :each | each estVivante ].
	(mortes reject: [ :each | each estUtile ]) do: [ :each | each supprimer ].
	^ ((mortes select: [ :each | each estUtile ]) asSortedCollection: [ :a :b | a date >= b date ]) asArray
]

{ #category : 'accessing' }
EbiosRMReprise class >> descriptionDe: unIdentifiant [

	^ self dossier / (unIdentifiant , '.json')
]

{ #category : 'accessing' }
EbiosRMReprise class >> dossier [

	^ EbiosRMSysteme dossierDonnees / 'reprise'
]

{ #category : 'writing' }
EbiosRMReprise class >> inscrire: uneSession [
	"Write the description of uneSession: written beside, then renamed, so that it is never read half-written."

	| temporaire cible |
	self dossier ensureCreateDirectory.
	cible := self descriptionDe: uneSession identifiant.
	temporaire := self dossier / (uneSession identifiant , '.json.partiel').
	temporaire ensureDelete.
	temporaire writeStreamDo: [ :flux | flux nextPutAll: (STONJSON toString: uneSession description) ].
	cible ensureDelete.
	temporaire renameTo: cible basename
]

{ #category : 'writing' }
EbiosRMReprise class >> oublier: unIdentifiant [

	(self descriptionDe: unIdentifiant) ensureDelete
]

{ #category : 'querying' }
EbiosRMReprise class >> toutes [

	self dossier exists ifFalse: [ ^ #(  ) ].
	^ (self dossier files select: [ :each | each extension = 'json' ]) flatCollect: [ :each |
		  ([ EbiosRMLecteurJson lire: each contents ]
			   on: Error
			   do: [ :e | nil ])
			  ifNil: [ #(  ) ]
			  ifNotNil: [ :donnees | { (self new setIdentifiant: each basenameWithoutExtension description: donnees) } ] ]
]

{ #category : 'querying' }
EbiosRMReprise class >> verifierLibre: aFileReference [
	"Signal EbiosRMDejaOuverte if a living application has aFileReference open."

	self toutes do: [ :each |
		(each estVivante and: [ each fichier notNil and: [ each fichier fullName = aFileReference asFileReference fullName ] ]) ifTrue: [
			EbiosRMDejaOuverte signal: 'L''étude « ' , aFileReference basename , ' » est déjà ouverte dans l''application. Fermez-la d''abord, ou revenez à sa fenêtre.' ] ]
]

{ #category : 'testing' }
EbiosRMReprise >> aUneSauvegarde [

	^ self sauvegarde notNil and: [ (EbiosRMFichier sur: self sauvegarde format: nil) existe ]
]

{ #category : 'accessing' }
EbiosRMReprise >> date [
	"Answer the date of the backup, or of the opening."

	^ DateAndTime fromString: ((description at: 'sauvegarde') ifNil: [ description at: 'debut' ])
]

{ #category : 'testing' }
EbiosRMReprise >> estVivante [

	"A study closed whose backup could not be deleted is no longer alive, though the application is."

	(description at: 'ferme' ifAbsent: [ false ]) == true ifTrue: [ ^ false ].
	^ EbiosRMSysteme estVivant: (description at: 'processus')
]

{ #category : 'accessing' }
EbiosRMReprise >> fichier [
	"Answer the file of the study, or nil if it was never saved."

	^ (description at: 'fichier') ifNotNil: [ :chemin | chemin asFileReference ]
]

{ #category : 'accessing' }
EbiosRMReprise >> libelle [
	"« Biotech » (/home/…/biotech.ebiosrm), copie de secours du 16/12/2026 à 14:32."

	| date |
	date := self date.
	^ String streamContents: [ :flux |
		  flux nextPutAll: '« '; nextPutAll: self titre; nextPutAll: ' »'.
		  self fichier ifNotNil: [ :f | flux nextPutAll: ' ('; nextPutAll: f fullName; nextPutAll: ')' ].
		  flux nextPutAll: (self sauvegardeInaccessible
			   ifTrue: [ ', dossier de la copie inaccessible, copie du ' ]
			   ifFalse: [ ', copie de secours du ' ]).
		  date asDate printOn: flux format: #( 1 2 3 $/ 1 1 ).
		  flux nextPutAll: ' à '.
		  flux nextPutAll: (date hour printPaddedWith: $0 to: 2); nextPut: $:; nextPutAll: (date minute printPaddedWith: $0 to: 2) ]
]

{ #category : 'actions' }
EbiosRMReprise >> reprendre [

	^ self reprendreAvec: EbiosRMFormatEtude new
]

{ #category : 'actions' }
EbiosRMReprise >> reprendreAvec: unFormat [
	"Answer a new session on the backup, attached to the file of the study, and marked as not saved. It takes the backup over, until it has written its own."

	| etude session |
	self fichier ifNotNil: [ :f | EbiosRMReprise verifierLibre: f ].
	etude := EbiosRMSession lire: self sauvegarde format: unFormat.
	EbiosRMJournal sur: etude.
	etude journal marquerNonEnregistree.
	session := EbiosRMSession etude: etude format: unFormat fichier: self fichier.
	session reprendreCopie: self sauvegarde.
	self class oublier: identifiant.
	^ session
]

{ #category : 'accessing' }
EbiosRMReprise >> sauvegarde [

	"Answer the file of the backup, or nil if none was written. Before J58 it was in my folder, under my identifier."

	^ (description at: 'copie' ifAbsent: [ (self class dossier / (identifiant , '.ebiosrm')) fullName ]) ifNotNil: [ :chemin | chemin asFileReference ]
]

{ #category : 'initialization' }
EbiosRMReprise >> setIdentifiant: unIdentifiant description: unDictionnaire [

	identifiant := unIdentifiant.
	description := unDictionnaire
]

{ #category : 'actions' }
EbiosRMReprise >> supprimer [
	"Delete the backup and forget the study. Answer false, and forget nothing, if the backup cannot be deleted."

	(self sauvegarde isNil or: [ (EbiosRMFichier sur: self sauvegarde format: nil) supprimer ]) ifFalse: [ ^ false ].
	self class oublier: identifiant.
	^ true
]

{ #category : 'accessing' }
EbiosRMReprise >> titre [

	^ (description at: 'titre') ifNil: [ 'Étude jamais enregistrée' ]
]

{ #category : 'testing' }
EbiosRMReprise >> estUtile [
	"Whether to offer me: my backup is there, or was written in a folder that is absent now (a disk not plugged, a share)."

	^ self aUneSauvegarde or: [ self sauvegardeInaccessible ]
]

{ #category : 'testing' }
EbiosRMReprise >> sauvegardeInaccessible [

	^ (description at: 'sauvegarde') notNil and: [ self sauvegarde notNil and: [ self sauvegarde parent isDirectory not ] ]
]
