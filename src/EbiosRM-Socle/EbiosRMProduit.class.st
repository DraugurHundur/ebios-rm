"
I know the identity of the product: its name and its version.

I am the single place to read them from: window titles, exports and the packaging scripts all ask me.
"
Class {
	#name : 'EbiosRMProduit',
	#superclass : 'Object',
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'accessing' }
EbiosRMProduit class >> nom [

	^ 'EBIOS RM'
]

{ #category : 'accessing' }
EbiosRMProduit class >> titre [

	^ self nom , ' ' , self version
]

{ #category : 'accessing' }
EbiosRMProduit class >> version [

	^ '1.0.3'
]

{ #category : 'accessing' }
EbiosRMProduit class >> fichierExemple [
	"The study of the example of the guide, delivered beside the application (outils/paquet.sh, J55). Its name has no accent: an archive may damage them under Windows."

	^ Smalltalk imageDirectory asFileReference / 'exemples' / 'exemple-biotechnologie.ebiosrm'
]

{ #category : 'accessing' }
EbiosRMProduit class >> fichierGuide [
	"The user guide, delivered beside the application (docs/guide, outils/paquet.sh, J57)."

	^ Smalltalk imageDirectory asFileReference / 'guide' / 'guide.html'
]

{ #category : 'accessing' }
EbiosRMProduit class >> adresseDe: aFileReference [
	"The address of a file for the browser. Under Linux, Pharo writes it between quotes in a command: a quote in the name of a folder would end it."

	^ aFileReference asZnUrl printString copyReplaceAll: '''' with: '%27'
]

{ #category : 'opening' }
EbiosRMProduit class >> ouvrirDansNavigateur: aFileReference [
	"Open a file of this computer with the program of the system for its kind. Answer false when the system says it could not, true otherwise: under Linux it says nothing.
	Under Windows the path is given as it is: in the address of #adresseDe:, Windows does not decode an accent (« %C3%A9 ») and finds no file (W4)."

	Smalltalk os isWindows ifFalse: [
		WebBrowser openOn: (self adresseDe: aFileReference).
		^ true ].
	^ [ (self shellExecute: 'open' asWin32WideString file: aFileReference fullName asWin32WideString show: 5) asInteger > 32 ]
		  on: Error
		  do: [ :e | false ]
]

{ #category : 'private' }
EbiosRMProduit class >> shellExecute: uneOperation file: unChemin show: unMode [
	"ShellExecuteW takes any character, whatever the language of Windows. Its answer is a number: above 32, done."

	^ self ffiCall: #( size_t ShellExecuteW ( void* 0 , Win32WideString uneOperation , Win32WideString unChemin , void* 0 , void* 0 , int unMode ) ) module: 'shell32.dll'
]
