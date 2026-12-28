"
I give what Pharo does not offer about the operating system: the number of the running process, whether another process is still alive, the real path of a file reached through a symbolic link, and the folder of the user's data.

Linux and Mac through the C library; Windows through kernel32.
"
Class {
	#name : 'EbiosRMSysteme',
	#superclass : 'Object',
	#classVars : [
		'Donnees'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'folders' }
EbiosRMSysteme class >> dossierDonnees [
	"Answer the folder of the application's data (logs, automatic backups): %LOCALAPPDATA%\EbiosRM on Windows, ~/.local/share/EbiosRM on Linux. FileLocator userData is nil on Windows (essai W1, bugs-amont/010)."

	^ Donnees ifNil: [ (self dossierDonneesSelon: OSEnvironment current) / 'EbiosRM' ]
]

{ #category : 'folders' }
EbiosRMSysteme class >> dossierDonnees: aFileReference [
	"For the tests: nil comes back to the folder of the system."

	Donnees := aFileReference
]

{ #category : 'folders' }
EbiosRMSysteme class >> dossierDonneesSelon: env [

	^ self dossierDonneesSelon: env windows: OSPlatform current isWindows
]

{ #category : 'folders' }
EbiosRMSysteme class >> dossierDonneesSelon: env windows: estWindows [
	"Answer the folder of the user's data, according to the variables of the environment env (a dictionary)."

	| maison |
	(estWindows ifTrue: [ #( 'LOCALAPPDATA' 'APPDATA' ) ] ifFalse: [ #( 'XDG_DATA_HOME' ) ]) do: [ :nom |
		(env at: nom ifAbsent: [ nil ]) ifNotNil: [ :valeur | valeur isEmpty ifFalse: [ ^ valeur asFileReference ] ] ].
	maison := FileLocator home asFileReference.
	^ estWindows
		  ifTrue: [ maison / 'AppData' / 'Local' ]
		  ifFalse: [ maison / '.local' / 'share' ]
]

{ #category : 'processes' }
EbiosRMSysteme class >> estVivant: unNumero [
	"Answer whether the process unNumero is running. When in doubt, answer true: a living study must never be offered for recovery."

	^ [
	  OSPlatform current isWindows
		  ifTrue: [ self estVivantWindows: unNumero ]
		  ifFalse: [ (self unixKill: unNumero signal: 0) = 0 "-1 also for a process of another user: never ours" ] ]
		  on: Error
		  do: [ :e | true ]
]

{ #category : 'private' }
EbiosRMSysteme class >> estVivantWindows: unNumero [

	| poignee code |
	poignee := self windowsOpenProcess: 16r1000 "PROCESS_QUERY_LIMITED_INFORMATION" inherit: 0 id: unNumero.
	poignee isNull ifTrue: [ ^ false ].
	[
	code := ByteArray new: 4.
	(self windowsGetExitCode: poignee into: code) = 0 ifTrue: [ ^ true ].
	^ (code unsignedLongAt: 1) = 259 "STILL_ACTIVE" ] ensure: [ self windowsCloseHandle: poignee ]
]

{ #category : 'processes' }
EbiosRMSysteme class >> numeroDuProcessus [
	"Answer the number of the running process."

	^ OSPlatform current isWindows
		  ifTrue: [ self windowsGetCurrentProcessId ]
		  ifFalse: [ self unixGetpid ]
]

{ #category : 'files' }
EbiosRMSysteme class >> reel: aFileReference [
	"Answer the file itself when aFileReference is a symbolic link: saving replaces the file, and would replace the link by a copy."

	| chemin |
	(OSPlatform current isWindows or: [ aFileReference isSymlink not ]) ifTrue: [ ^ aFileReference ].
	chemin := [ self unixRealpath: aFileReference fullName ] on: Error do: [ :e | nil ].
	^ chemin ifNil: [ aFileReference ] ifNotNil: [ chemin asFileReference ]
]

{ #category : 'private' }
EbiosRMSysteme class >> unixGetpid [

	^ self ffiCall: #( int getpid ( ) ) library: LibC
]

{ #category : 'private' }
EbiosRMSysteme class >> unixKill: unNumero signal: unSignal [

	^ self ffiCall: #( int kill ( int unNumero , int unSignal ) ) library: LibC
]

{ #category : 'private' }
EbiosRMSysteme class >> unixRealpath: aString [

	| tampon fin |
	tampon := ByteArray new: 4097 "PATH_MAX + 1".
	(self unixRealpath: aString utf8Encoded , #[ 0 ] dans: tampon) isNull ifTrue: [ ^ nil ].
	fin := tampon indexOf: 0.
	^ (tampon first: fin - 1) utf8Decoded
]

{ #category : 'private' }
EbiosRMSysteme class >> unixRealpath: desOctets dans: unTampon [

	^ self ffiCall: #( void * realpath ( byte * desOctets , byte * unTampon ) ) library: LibC
]

{ #category : 'private' }
EbiosRMSysteme class >> windowsCloseHandle: unePoignee [

	^ self ffiCall: #( int CloseHandle ( void * unePoignee ) ) library: 'kernel32.dll'
]

{ #category : 'private' }
EbiosRMSysteme class >> windowsGetCurrentProcessId [

	^ self ffiCall: #( uint32 GetCurrentProcessId ( ) ) library: 'kernel32.dll'
]

{ #category : 'private' }
EbiosRMSysteme class >> windowsGetExitCode: unePoignee into: desOctets [

	^ self ffiCall: #( int GetExitCodeProcess ( void * unePoignee , byte * desOctets ) ) library: 'kernel32.dll'
]

{ #category : 'private' }
EbiosRMSysteme class >> windowsOpenProcess: acces inherit: herite id: unNumero [

	^ self ffiCall: #( void * OpenProcess ( uint32 acces , int herite , uint32 unNumero ) ) library: 'kernel32.dll'
]
