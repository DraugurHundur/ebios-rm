"
I write a table as a CSV file that a French Excel opens with a double click, without the import wizard:
- UTF-8 with a byte order mark, without which Excel reads the accents as Windows-1252;
- semicolons between the fields, the list separator of a French Windows;
- CR LF at the end of each line; a field with a semicolon, a quote or a line break is quoted, its quotes doubled;
- decimal numbers with a comma.

A text that starts with `=`, `+`, `-`, `@`, a tab or a carriage return would be taken by Excel as a formula: a formula can run commands or send data out (CSV injection). I put an apostrophe before it; Excel then shows the apostrophe, which is the price of safety.

`EbiosRMExportCsv ecrire: #( #( 'Nom' 'Valeur' ) #( 'é;x' 1.5 ) ) dans: aFileReference`
"
Class {
	#name : 'EbiosRMExportCsv',
	#superclass : 'Object',
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'converting' }
EbiosRMExportCsv class >> champ: anObject [
	"Answer the CSV field of a cell value."

	| texte |
	anObject ifNil: [ ^ '' ].
	anObject isNumber ifTrue: [ ^ self nombre: anObject ].
	anObject == true ifTrue: [ ^ 'oui' ].
	anObject == false ifTrue: [ ^ 'non' ].
	texte := anObject asString withUnixLineEndings.
	(texte notEmpty and: [ '=+-@' , (String with: Character tab with: Character cr) includes: texte first ]) ifTrue: [
		texte := '''' , texte ].
	(texte anySatisfy: [ :c | ';"' , (String with: Character lf with: Character cr) includes: c ]) ifTrue: [
		^ '"' , (texte copyReplaceAll: '"' with: '""') , '"' ].
	^ texte
]

{ #category : 'converting' }
EbiosRMExportCsv class >> contenu: desLignes [
	"Answer the text of the file, without the byte order mark."

	^ String streamContents: [ :s |
		  desLignes do: [ :ligne |
			  ligne do: [ :valeur | s nextPutAll: (self champ: valeur) ] separatedBy: [ s nextPut: $; ].
			  s
				  nextPut: Character cr;
				  nextPut: Character lf ] ]
]

{ #category : 'writing' }
EbiosRMExportCsv class >> ecrire: desLignes dans: aFileReference [
	"Write desLignes, a collection of rows, each a collection of values (strings, numbers, booleans or nil). The file is written beside the target, then put in its place."

	| temporaire |
	temporaire := aFileReference parent / (aFileReference basename , '.partiel').
	temporaire ensureDelete.
	temporaire binaryWriteStreamDo: [ :s |
		s nextPutAll: #[ 16rEF 16rBB 16rBF ].
		s nextPutAll: (self contenu: desLignes) utf8Encoded ].
	aFileReference ensureDelete.
	temporaire renameTo: aFileReference basename
]

{ #category : 'converting' }
EbiosRMExportCsv class >> nombre: aNumber [

	"At most four decimals, a comma, no trailing zero."

	| texte |
	aNumber isInteger ifTrue: [ ^ aNumber printString ].
	texte := aNumber asFloat printShowingDecimalPlaces: 4.
	[ texte last = $0 ] whileTrue: [ texte := texte allButLast ].
	texte last = $. ifTrue: [ texte := texte allButLast ].
	^ texte copyReplaceAll: '.' with: ','
]
