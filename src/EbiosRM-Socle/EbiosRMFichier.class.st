"
I am the file of a study. I open it and save it without ever risking the previous content.

To save, I write a new file next to the old one, I force it to the disk, I read it again, and only then I put it in place of the old one. Then I force the folder to the disk. If anything stops me, the old file is intact.

On Linux, the replacement is one operation. If the system refuses to replace an existing file, I put the old one aside first; #terminerRemplacement repairs an interruption between the two steps.
"
Class {
	#name : 'EbiosRMFichier',
	#superclass : 'Object',
	#instVars : [
		'reference',
		'format',
		'schemaLu',
		'modeleDroits'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMFichier class >> sur: aFileReference format: unFormat [

	^ self new setReference: aFileReference asFileReference format: unFormat
]

{ #category : 'private' }
EbiosRMFichier >> avecSuffixe: aString [

	^ reference parent / (reference basename , aString)
]

{ #category : 'private' }
EbiosRMFichier >> conserverDroits: unFichier [
	"A study that only its owner can read must remain so, and so must its backup (#droitsComme:)."

	| modele |
	modele := modeleDroits ifNil: [ reference ].
	(modele exists and: [ OSPlatform current isWindows not ]) ifFalse: [ ^ self ].
	File file: unFichier fullName posixPermissions: (File posixPermissions: modele fullName)
]

{ #category : 'private' }
EbiosRMFichier >> ecrire: octets dans: unFichier [
	"Write to the disk, not only to the memory of the system. Then read again: a full disk is not always reported when writing."

	unFichier ensureDelete.
	unFichier binaryWriteStreamDo: [ :flux | ].
	self conserverDroits: unFichier.
	(File named: unFichier fullName) openForAppend in: [ :flux |
		[
		flux
			next: octets size putAll: octets startingAt: 1;
			flush;
			sync ] ensure: [ flux close ] ].
	(unFichier binaryReadStreamDo: [ :flux | flux upToEnd ]) = octets ifFalse: [ self error: 'relecture différente' ]
]

{ #category : 'writing' }
EbiosRMFichier >> enregistrer: uneEtude [
	"Save, or signal EbiosRMEcritureImpossible and leave the previous file intact."

	| octets nouveau |
	octets := (format texteDe: uneEtude) utf8Encoded.
	nouveau := self nouveau.
	[
	self terminerRemplacement.
	self garderAncienFormat.
	self ecrire: octets dans: nouveau.
	self remplacerPar: nouveau.
	self synchroniserDossier ]
		on: Error
		do: [ :e |
			[ nouveau ensureDelete ]
				on: Error
				do: [ :autre |  ].
			^ EbiosRMEcritureImpossible new
				  signal: 'L''étude n''a pas pu être enregistrée dans « ' , reference fullName , ' ». Le fichier précédent est intact. Vérifiez la place disponible et les droits d''accès.' ].
	schemaLu := format schemaCourant
]

{ #category : 'writing' }
EbiosRMFichier >> garderAncienFormat [
	"Before the first saving of a converted study, keep the original: the previous version of the application could not open the new file."

	| copie |
	(schemaLu isNil or: [ schemaLu = format schemaCourant or: [ reference exists not ] ]) ifTrue: [ ^ self ].
	copie := self avecSuffixe: '.format' , schemaLu asString.
	copie exists ifFalse: [ self ecrire: self octets dans: copie ]
]

{ #category : 'reading' }
EbiosRMFichier >> lire [
	"Answer the study, or signal EbiosRMFichierIllisible."

	| texte donnees |
	self terminerRemplacement.
	reference isFile ifFalse: [ ^ EbiosRMFichierIllisible signal: 'Le fichier « ' , reference fullName , ' » est introuvable.' ].
	texte := [ self octets utf8Decoded ]
		         on: Error
		         do: [ :e | ^ EbiosRMFichierIllisible signal: 'Le fichier « ' , reference fullName , ' » ne peut pas être lu.' ].
	donnees := format lireDonnees: texte.
	schemaLu := donnees at: 'schema'.
	^ format etudeDepuisDonnees: (format migrer: donnees)
]

{ #category : 'accessing' }
EbiosRMFichier >> nouveau [

	^ self avecSuffixe: '.nouveau'
]

{ #category : 'private' }
EbiosRMFichier >> octets [

	^ reference binaryReadStreamDo: [ :flux | flux upToEnd ]
]

{ #category : 'accessing' }
EbiosRMFichier >> precedent [

	^ self avecSuffixe: '.precedent'
]

{ #category : 'writing' }
EbiosRMFichier >> remplacerPar: unFichier [

	(self renommer: unFichier en: reference) ifTrue: [ ^ self ].
	reference exists ifFalse: [ ^ self error: 'remplacement impossible' ].
	self precedent ensureDelete.
	(self renommer: reference en: self precedent) ifFalse: [ ^ self error: 'remplacement impossible' ].
	(self renommer: unFichier en: reference) ifFalse: [
		self renommer: self precedent en: reference.
		^ self error: 'remplacement impossible' ].
	self precedent ensureDelete
]

{ #category : 'private' }
EbiosRMFichier >> renommer: source en: cible [
	"Answer whether it was done. The primitive answers nil when it fails, and replaces an existing file on Linux."

	^ (File rename: (File encodePathString: source fullName) to: (File encodePathString: cible fullName)) isNotNil
]

{ #category : 'accessing' }
EbiosRMFichier >> schemaLu [
	"Answer the schema of the file when it was opened. The study was converted if it is not the current one."

	^ schemaLu
]

{ #category : 'initialization' }
EbiosRMFichier >> setReference: aFileReference format: unFormat [

	reference := aFileReference.
	format := unFormat
]

{ #category : 'private' }
EbiosRMFichier >> synchroniserDossier [
	"On Linux the new name of a file is kept in its folder: without me, a power cut just after saving brings back the previous version. Windows cannot open a folder as a file: nothing to do there."

	[
	| dossier |
	dossier := File open: (File encodePathString: reference parent fullName) writable: false.
	dossier ifNotNil: [ [ File sync: dossier ] ensure: [ File close: dossier ] ] ]
		on: Error
		do: [ :e |  ]
]

{ #category : 'writing' }
EbiosRMFichier >> terminerRemplacement [
	"The file is absent and the previous one was put aside: the saving stopped between the two steps. The new file was already checked."

	(reference exists or: [ self precedent exists not ]) ifTrue: [ ^ self ].
	(self nouveau exists and: [ self renommer: self nouveau en: reference ]) ifTrue: [ ^ self precedent ensureDelete ].
	self renommer: self precedent en: reference
]

{ #category : 'accessing' }
EbiosRMFichier >> droitsComme: aFileReference [
	"Write with the permissions of aFileReference: for the backup of a study (J58)."

	modeleDroits := aFileReference
]

{ #category : 'testing' }
EbiosRMFichier >> existe [
	"Whether I can be read, even if a saving stopped between its two steps."

	^ reference exists or: [ self precedent exists ]
]

{ #category : 'writing' }
EbiosRMFichier >> supprimer [
	"Delete me, with what an interrupted saving left beside me. Answer whether nothing is left: another program can hold a file on Windows."

	^ [
	  { self nouveau. self precedent. reference } do: [ :each | each ensureDelete ].
	  true ]
		  on: Error
		  do: [ :e | false ]
]
