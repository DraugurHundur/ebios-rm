"
I test the CSV written for a French Excel: byte order mark, semicolons, CR LF, quoting, decimal comma, and the protection against formulas.
"
Class {
	#name : 'EbiosRMExportCsvTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'tests' }
EbiosRMExportCsvTest >> testChamps [

	self assert: (EbiosRMExportCsv champ: 'simple') equals: 'simple'.
	self assert: (EbiosRMExportCsv champ: 'a;b') equals: '"a;b"'.
	self assert: (EbiosRMExportCsv champ: 'dit "oui"') equals: '"dit ""oui"""'.
	self assert: (EbiosRMExportCsv champ: 'un' , String cr , 'deux') equals: '"un' , String lf , 'deux"'.
	self assert: (EbiosRMExportCsv champ: nil) equals: ''.
	self assert: (EbiosRMExportCsv champ: true) equals: 'oui'.
	self assert: (EbiosRMExportCsv champ: 12) equals: '12'.
	self assert: (EbiosRMExportCsv champ: 12.5) equals: '12,5'.
	self assert: (EbiosRMExportCsv champ: 2.0) equals: '2'.
	self assert: (EbiosRMExportCsv champ: 1/3) equals: '0,3333'.
	self assert: (EbiosRMExportCsv champ: -3) equals: '-3'
]

{ #category : 'tests' }
EbiosRMExportCsvTest >> testFichier [

	| fichier octets |
	fichier := FileSystem memory / 'é.csv'.
	EbiosRMExportCsv ecrire: #( #( 'Nom' 'Coût' ) #( 'Château' 1.5 ) ) dans: fichier.
	octets := fichier binaryReadStream upToEnd.
	self assert: (octets first: 3) equals: #[ 16rEF 16rBB 16rBF ].
	self assert: (octets allButFirst: 3) utf8Decoded equals: 'Nom;Coût' , String crlf , 'Château;1,5' , String crlf.
	self deny: (fichier parent / 'é.csv.partiel') exists
]

{ #category : 'tests' }
EbiosRMExportCsvTest >> testFormulesNeutralisees [
	"A text Excel would take for a formula gets an apostrophe."

	#( '=1+1' '+33 1 23' '-moins' '@SOMME(A1)' ) do: [ :texte |
		self assert: (EbiosRMExportCsv champ: texte) equals: '''' , texte ].
	self assert: (EbiosRMExportCsv champ: (String with: Character tab) , 'x') equals: '''' , (String with: Character tab) , 'x'.
	self assert: (EbiosRMExportCsv champ: '=a;b') equals: '"''=a;b"'.
	self assert: (EbiosRMExportCsv champ: 'a=b') equals: 'a=b'
]
