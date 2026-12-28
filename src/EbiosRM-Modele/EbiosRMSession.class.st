"
I am a study open in the application: the study, its journal, its file (none for a new study), and its automatic backup.

	session := EbiosRMSession ouvrir: 'biotech.ebiosrm' asFileReference.
	session demarrerSauvegardeAuto: 120.
	...
	session enregistrer.
	session fermer

While I am open, a description of me is kept in the folder of the application's data (EbiosRMReprise): the number of the process, the paths of the file and of the backup. The automatic backup is written beside the study, or in the folder chosen for it, only when the study changed since the last saving or backup; never elsewhere, and not before the study has a file (J58). If the application stops without closing me, EbiosRMReprise offers the backup at the next start.

Cahier des charges, annexe A, item 3.
"
Class {
	#name : 'EbiosRMSession',
	#superclass : 'Object',
	#instVars : [
		'etude',
		'format',
		'reference',
		'identifiant',
		'positionSauvegardee',
		'debut',
		'derniereSauvegardeAuto',
		'processusAuto',
		'erreurAuto',
		'apresSauvegardeAuto',
		'copie',
		'ferme'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMSession class >> etude: uneEtude format: unFormat fichier: aFileReference [
	"uneEtude has its journal already."

	^ self new setEtude: uneEtude format: unFormat fichier: aFileReference
]

{ #category : 'instance creation' }
EbiosRMSession class >> nouvelle [

	^ self nouvelle: EbiosRMEtude format: EbiosRMFormatEtude new
]

{ #category : 'instance creation' }
EbiosRMSession class >> nouvelleAvec: uneBase [
	"A new study that starts with the lists of uneBase (EbiosRMBaseConnaissances)."

	^ self etude: (EbiosRMEtude nouvelleAvec: uneBase) format: EbiosRMFormatEtude new fichier: nil
]

{ #category : 'instance creation' }
EbiosRMSession class >> nouvelle: uneClasseEtude format: unFormat [

	^ self etude: uneClasseEtude nouvelle format: unFormat fichier: nil
]

{ #category : 'instance creation' }
EbiosRMSession class >> ouvrir: aFileReference [

	^ self ouvrir: aFileReference format: EbiosRMFormatEtude new
]

{ #category : 'instance creation' }
EbiosRMSession class >> ouvrir: aFileReference format: unFormat [
	"Answer the session of the study in aFileReference, or signal EbiosRMFichierIllisible or EbiosRMDejaOuverte."

	| fichier etude |
	fichier := EbiosRMSysteme reel: aFileReference asFileReference.
	EbiosRMReprise verifierLibre: fichier.
	etude := self lire: fichier format: unFormat.
	EbiosRMJournal sur: etude.
	etude journal marquerEnregistree.
	^ self etude: etude format: unFormat fichier: fichier
]

{ #category : 'private' }
EbiosRMSession class >> lire: aFileReference format: unFormat [
	"Answer the study, checked: a file changed by hand could hold a link to an element that belongs to nobody."

	| etude controle |
	etude := (EbiosRMFichier sur: aFileReference format: unFormat) lire.
	controle := EbiosRMControleLiens de: etude.
	controle estCorrect ifFalse: [
		^ EbiosRMFichierIllisible signal: 'Le fichier « ' , aFileReference fullName , ' » est incohérent : ' , controle problemes first , '.' ].
	^ etude
]

{ #category : 'automatic backup' }
EbiosRMSession >> arreterSauvegardeAuto [

	processusAuto ifNotNil: [
		processusAuto terminate.
		processusAuto := nil ]
]

{ #category : 'automatic backup' }
EbiosRMSession >> demarrerSauvegardeAuto: secondes [
	"Back up every secondes, in the process of the user interface: the study is changed there."

	self arreterSauvegardeAuto.
	processusAuto := [
	                 [
	                 (Delay forSeconds: secondes) wait.
	                 UIManager default defer: [ self sauvegarderAutomatiquement ] ] repeat ]
		                 forkAt: Processor userBackgroundPriority
		                 named: 'Sauvegarde automatique de l''étude'
]

{ #category : 'accessing' }
EbiosRMSession >> description [
	"Answer what EbiosRMReprise keeps about me: nothing of the study itself, not even its name when it has no file (J58)."

	^ OrderedDictionary new
		  at: 'processus' put: EbiosRMSysteme numeroDuProcessus;
		  at: 'fichier' put: (reference ifNotNil: [ reference fullName ]);
		  at: 'copie' put: (copie ifNotNil: [ copie fullName ]);
		  at: 'titre' put: (reference ifNotNil: [ self titre ]);
		  at: 'ferme' put: ferme == true;
		  at: 'debut' put: debut printString;
		  at: 'sauvegarde' put: (derniereSauvegardeAuto ifNotNil: [ derniereSauvegardeAuto printString ]);
		  yourself
]

{ #category : 'actions' }
EbiosRMSession >> enregistrer [
	"Save in the file of the study, or signal EbiosRMEcritureImpossible."

	reference ifNil: [ ^ self error: 'Étude sans fichier : utiliser enregistrerSous:' ].
	(EbiosRMFichier sur: reference format: format) enregistrer: etude.
	etude journal marquerEnregistree.
	self oublierSauvegardeAuto
]

{ #category : 'actions' }
EbiosRMSession >> enregistrerSous: aFileReference [

	| fichier |
	fichier := EbiosRMSysteme reel: aFileReference asFileReference.
	fichier = reference ifFalse: [
		EbiosRMReprise verifierLibre: fichier.
		self garderDossierCopiePour: fichier ].
	reference := fichier.
	self enregistrer.
	self inscrire
]

{ #category : 'automatic backup' }
EbiosRMSession >> sauvegarderAutomatiquementSansAttendre [
	"Write the backup now, if the study differs from its file (a recovered study)."

	positionSauvegardee := Object new.
	^ self sauvegarderAutomatiquement
]

{ #category : 'accessing' }
EbiosRMSession >> derniereSauvegardeAuto [
	"Answer the time of the last automatic backup of the current changes, or nil."

	^ derniereSauvegardeAuto
]

{ #category : 'automatic backup' }
EbiosRMSession >> whenSauvegardeAutoDo: aBlock [
	"aBlock is evaluated after each automatic backup, written or failed."

	apresSauvegardeAuto := aBlock
]

{ #category : 'accessing' }
EbiosRMSession >> erreurAuto [
	"Answer the last error of the automatic backup, or nil: a full disk must not interrupt the user, but the screen can tell it."

	^ erreurAuto
]

{ #category : 'testing' }
EbiosRMSession >> estModifiee [

	^ etude journal estModifiee
]

{ #category : 'accessing' }
EbiosRMSession >> etude [

	^ etude
]

{ #category : 'actions' }
EbiosRMSession >> fermer [
	"The user closed the study: nothing to recover. A backup that cannot be deleted is not forgotten: the next start offers to delete it."

	self arreterSauvegardeAuto.
	self supprimerCopie ifTrue: [ ^ EbiosRMReprise oublier: identifiant ].
	ferme := true.
	self inscrire
]

{ #category : 'accessing' }
EbiosRMSession >> fichier [
	"Answer the file of the study, or nil for a new study never saved."

	^ reference
]

{ #category : 'accessing' }
EbiosRMSession >> identifiant [

	^ identifiant
]

{ #category : 'private' }
EbiosRMSession >> inscrire [

	"A study without a file nor a backup has nothing to protect nor to resume."

	(reference isNil and: [ copie isNil ]) ifTrue: [ ^ self ].
	EbiosRMReprise inscrire: self
]

{ #category : 'private' }
EbiosRMSession >> oublierSauvegardeAuto [

	self supprimerCopie.
	positionSauvegardee := etude journal position.
	derniereSauvegardeAuto := nil.
	erreurAuto := nil.
	self inscrire
]

{ #category : 'automatic backup' }
EbiosRMSession >> sauvegarderAutomatiquement [
	"Write the backup if the study changed since the last saving or backup. Answer whether it was written.
	It goes beside the study or in the folder chosen for it, and nowhere else: a folder that the user did not choose may not be encrypted (J58). A study never saved has no backup."

	| cible |
	cible := self copiePrevue ifNil: [ ^ false ].
	(self estModifiee and: [ etude journal position ~~ positionSauvegardee ]) ifFalse: [ ^ false ].
	[
	(EbiosRMFichier sur: cible format: format)
		droitsComme: reference;
		enregistrer: etude.
	(copie notNil and: [ copie ~= cible ]) ifTrue: [ self supprimerCopie ].
	copie := cible.
	positionSauvegardee := etude journal position.
	derniereSauvegardeAuto := DateAndTime now.
	erreurAuto := nil.
	self inscrire ]
		on: Error
		do: [ :e |
			erreurAuto := 'écriture impossible dans « ' , cible parent fullName , ' »'.
			apresSauvegardeAuto ifNotNil: [ apresSauvegardeAuto value ].
			^ false ].
	apresSauvegardeAuto ifNotNil: [ apresSauvegardeAuto value ].
	^ true
]

{ #category : 'initialization' }
EbiosRMSession >> setEtude: uneEtude format: unFormat fichier: aFileReference [

	etude := uneEtude.
	format := unFormat.
	reference := aFileReference.
	identifiant := UUID new asString36.
	debut := DateAndTime now.
	positionSauvegardee := etude journal position.
	self inscrire
]

{ #category : 'accessing' }
EbiosRMSession >> titre [
	"Answer the name of the file without its extension, or of the study."

	^ reference
		  ifNil: [ etude nom ifNil: [ 'Nouvelle étude' ] ]
		  ifNotNil: [ reference basenameWithoutExtension ]
]

{ #category : 'instance creation' }
EbiosRMSession class >> copieDe: aFileReference [
	"Answer a session on the study of aFileReference, as a study never saved: the file, an example delivered with the application, stays as it is (J55)."

	| etude format |
	format := EbiosRMFormatEtude new.
	etude := self lire: aFileReference format: format.
	EbiosRMJournal sur: etude.
	etude journal marquerEnregistree.
	^ self etude: etude format: format fichier: nil
]

{ #category : 'automatic backup' }
EbiosRMSession >> copie [
	"Answer the file of the last automatic backup, or nil."

	^ copie
]

{ #category : 'automatic backup' }
EbiosRMSession >> copiePrevue [
	"Answer the file of the next automatic backup, or nil for a study never saved: « Biotech.secours-3k9f2a.ebiosrm », that the application can also open by hand. The mark differs between two computers that share the folder."

	^ self dossierCopie ifNotNil: [ :dossier | dossier / (reference basenameWithoutExtension , '.secours-' , (identifiant last: 6) asLowercase , '.ebiosrm') ]
]

{ #category : 'automatic backup' }
EbiosRMSession >> dossierCopie [
	"Answer the folder of the automatic backup: the one chosen on this computer, else the one of the study; nil for a study never saved."

	^ reference ifNotNil: [ (EbiosRMPreferences courantes dossierCopiePour: reference) ifNil: [ reference parent ] ]
]

{ #category : 'automatic backup' }
EbiosRMSession >> dossierCopie: unDossier [
	"Put the automatic backup in unDossier from now on; nil: beside the study. Signal EbiosRMEcritureImpossible, and change nothing, if unDossier refuses a file. The present backup moves at once."

	| choisi |
	choisi := unDossier ifNil: [ reference parent ].
	self essayerEcritureDans: choisi.
	EbiosRMPreferences courantes dossierCopie: (choisi = reference parent ifFalse: [ choisi ]) pour: reference.
	self estModifiee ifFalse: [ ^ self oublierSauvegardeAuto ].
	(copie notNil or: [ erreurAuto notNil ]) ifTrue: [ self sauvegarderAutomatiquementSansAttendre ]
]

{ #category : 'private' }
EbiosRMSession >> essayerEcritureDans: unDossier [

	| essai |
	essai := unDossier / ('essai-' , identifiant , '.ebiosrm').
	[
	essai writeStreamDo: [ :flux | flux nextPutAll: 'essai' ].
	essai ensureDelete ]
		on: Error
		do: [ :e | ^ EbiosRMEcritureImpossible new signal: 'Le dossier « ' , unDossier fullName , ' » n''accepte pas de fichier. Choisissez-en un autre.' ]
]

{ #category : 'private' }
EbiosRMSession >> garderDossierCopiePour: unFichier [
	"Saved under another name, the study keeps the folder chosen for its backup, unless one was already chosen for the new name."

	| preferences |
	reference ifNil: [ ^ self ].
	preferences := EbiosRMPreferences courantes.
	(preferences dossierCopiePour: unFichier) ifNotNil: [ ^ self ].
	(preferences dossierCopiePour: reference) ifNotNil: [ :dossier | preferences dossierCopie: dossier pour: unFichier ]
]

{ #category : 'automatic backup' }
EbiosRMSession >> reprendreCopie: unFichier [
	"The study was read from the backup unFichier: it is mine until I have written mine, or for good if I cannot."

	copie := unFichier.
	self inscrire.
	self sauvegarderAutomatiquementSansAttendre
]

{ #category : 'private' }
EbiosRMSession >> supprimerCopie [
	"Answer whether no backup is left."

	copie ifNil: [ ^ true ].
	(EbiosRMFichier sur: copie format: format) supprimer ifFalse: [ ^ false ].
	copie := nil.
	^ true
]
