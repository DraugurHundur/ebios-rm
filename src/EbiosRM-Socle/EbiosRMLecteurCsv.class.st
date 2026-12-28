"
I read a CSV file into records, each with the number of the line where it starts in the file.

I accept what EbiosRMExportCsv writes and what a spreadsheet saves:
- UTF-8, with or without a byte order mark; a text that is not UTF-8 is read as Windows-1252, the encoding of « CSV (séparateur : point-virgule) » in a French Excel;
- semicolons, commas or tabs between the fields: the separator that the first line uses most, the semicolon when in doubt;
- CR LF, LF or CR at the end of a line; a quoted field may hold separators, line breaks and doubled quotes.

The apostrophe that EbiosRMExportCsv puts before a text starting with `=`, `+`, `-`, `@`, a tab or a carriage return is taken away.

	(EbiosRMLecteurCsv lire: 'a;b' , String crlf , '1;""x;y""') enregistrements
	→ { 1 -> #('a' 'b'). 2 -> #('1' 'x;y') }
"
Class {
	#name : 'EbiosRMLecteurCsv',
	#superclass : 'Object',
	#instVars : [
		'texte',
		'separateur',
		'enregistrements'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'converting' }
EbiosRMLecteurCsv class >> champLu: aString [
	"Take away the apostrophe written before a text that a spreadsheet would take as a formula."

	^ (aString size >= 2 and: [ aString first = $' and: [ '=+-@' , (String with: Character tab with: Character cr) includes: aString second ] ])
		  ifTrue: [ aString allButFirst ]
		  ifFalse: [ aString ]
]

{ #category : 'converting' }
EbiosRMLecteurCsv class >> decoder: desOctets [
	"Answer the text of a file: UTF-8 without its byte order mark, else Windows-1252."

	| octets |
	octets := desOctets asByteArray.
	(octets size >= 3 and: [ (octets first: 3) = #[ 16rEF 16rBB 16rBF ] ]) ifTrue: [ octets := octets allButFirst: 3 ].
	^ [ octets utf8Decoded ]
		  on: ZnCharacterEncodingError
		  do: [ :e | e return: ((ZnCharacterEncoder newForEncoding: 'cp1252') decodeBytes: octets) ]
]

{ #category : 'reading' }
EbiosRMLecteurCsv class >> lire: aString [

	^ self new
		  setTexte: aString;
		  lire;
		  yourself
]

{ #category : 'accessing' }
EbiosRMLecteurCsv >> enregistrements [
	"Answer associations: number of the first line of the record -> array of fields."

	^ enregistrements
]

{ #category : 'private' }
EbiosRMLecteurCsv >> finDeLigne: unFlux [
	"Consume the end of line that starts at the next character, if any. Answer whether there was one."

	unFlux peek = Character cr ifTrue: [
		unFlux next.
		unFlux peek = Character lf ifTrue: [ unFlux next ].
		^ true ].
	unFlux peek = Character lf ifTrue: [
		unFlux next.
		^ true ].
	^ false
]

{ #category : 'reading' }
EbiosRMLecteurCsv >> lire [

	| flux ligne debut champs champ |
	separateur := self separateurDe: texte.
	enregistrements := OrderedCollection new.
	flux := texte readStream.
	ligne := 1.
	[ flux atEnd ] whileFalse: [
		debut := ligne.
		champs := OrderedCollection new.
		[
		champ := WriteStream on: String new.
		flux peek = $"
			ifTrue: [ ligne := self lireGuillemets: flux dans: champ ligne: ligne ].
		[ flux atEnd or: [ flux peek = separateur or: [ flux peek = Character cr or: [ flux peek = Character lf ] ] ] ] whileFalse: [
			champ nextPut: flux next ].
		champs add: (self class champLu: champ contents).
		flux atEnd not and: [ flux peek = separateur ] ] whileTrue: [ flux next ].
		(self finDeLigne: flux) ifTrue: [ ligne := ligne + 1 ].
		enregistrements add: debut -> champs asArray ]
]

{ #category : 'private' }
EbiosRMLecteurCsv >> lireGuillemets: unFlux dans: unChamp ligne: unNumero [
	"Read a quoted field into unChamp; answer the number of the line where it ends."

	| ligne |
	ligne := unNumero.
	unFlux next.
	[
	unFlux atEnd ifTrue: [
		EbiosRMFichierIllisible signal: 'Ligne ' , unNumero printString , ' : un guillemet ouvert n''est jamais fermé.' ].
	unFlux peek = $"
		ifTrue: [
			unFlux next.
			unFlux peek = $"
				ifTrue: [ unChamp nextPut: unFlux next. true ]
				ifFalse: [ false ] ]
		ifFalse: [
			(self finDeLigne: unFlux)
				ifTrue: [
					ligne := ligne + 1.
					unChamp nextPut: Character lf ]
				ifFalse: [ unChamp nextPut: unFlux next ].
			true ] ] whileTrue.
	^ ligne
]

{ #category : 'accessing' }
EbiosRMLecteurCsv >> separateur [

	^ separateur
]

{ #category : 'private' }
EbiosRMLecteurCsv >> separateurDe: unTexte [
	"The separator that the first line uses most, outside quotes; the semicolon when in doubt."

	| comptes dansGuillemets |
	comptes := Dictionary new.
	dansGuillemets := false.
	unTexte do: [ :c |
		c = $" ifTrue: [ dansGuillemets := dansGuillemets not ].
		(dansGuillemets not and: [ c = Character cr or: [ c = Character lf ] ]) ifTrue: [
			^ self separateurParmi: comptes ].
		(dansGuillemets not and: [ (String with: $; with: $, with: Character tab) includes: c ]) ifTrue: [
			comptes at: c put: (comptes at: c ifAbsent: [ 0 ]) + 1 ] ].
	^ self separateurParmi: comptes
]

{ #category : 'private' }
EbiosRMLecteurCsv >> separateurParmi: desComptes [

	| meilleur |
	meilleur := $;.
	{ $,. Character tab } do: [ :c |
		(desComptes at: c ifAbsent: [ 0 ]) > (desComptes at: meilleur ifAbsent: [ 0 ]) ifTrue: [ meilleur := c ] ].
	^ meilleur
]

{ #category : 'initialization' }
EbiosRMLecteurCsv >> setTexte: aString [

	texte := aString
]
