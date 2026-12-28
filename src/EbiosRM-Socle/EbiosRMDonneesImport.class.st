"
I am a table read from a file to import: column names and rows of texts, each row with the number of its line in the file.

	EbiosRMDonneesImport lireFichier: 'actions.csv' asFileReference.
	EbiosRMDonneesImport csv: 'Nom;Pr' , String crlf , 'Intrusion;2'.
	EbiosRMDonneesImport json: '[ { ""Nom"": ""Intrusion"", ""Pr"": 2 } ]'.

A CSV file written by the export of the application (EbiosRMExportation) starts with lines giving the protection marking, the study, the version, the date, the table and its filter, then an empty line: I skip them and keep them in #provenance.
A JSON file holds a list of objects: each object is a row, its keys are the columns. A value that is a list or an object makes an error on its row.

A file that cannot be read as a table signals EbiosRMFichierIllisible, with the line at fault. An error on a single row is noted in the row (EbiosRMLigneImport>>#erreurs): the other rows stay importable.
"
Class {
	#name : 'EbiosRMDonneesImport',
	#superclass : 'Object',
	#instVars : [
		'nomFichier',
		'colonnes',
		'lignes',
		'provenance'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'reading' }
EbiosRMDonneesImport class >> csv: aString [
	"aString: the decoded text of the file (see EbiosRMLecteurCsv class>>#decoder:)."

	| enregistrements provenance suite fin entetes |
	enregistrements := (EbiosRMLecteurCsv lire: aString) enregistrements.
	provenance := OrderedDictionary new.
	suite := enregistrements reject: [ :each | self estVide: each value ].
	(suite notEmpty and: [ suite first value first trimBoth = 'Mention de protection' ]) ifTrue: [
		fin := enregistrements findFirst: [ :each | self estVide: each value ].
		fin = 0 ifTrue: [
			EbiosRMFichierIllisible signal:
				'L''en-tête d''export de ce fichier n''est pas suivi d''une ligne vide : le début du tableau est introuvable.' ].
		(enregistrements first: fin - 1) do: [ :each |
			each value size >= 2 ifTrue: [ provenance at: each value first trimBoth put: each value second trimBoth ] ].
		suite := (enregistrements allButFirst: fin) reject: [ :each | self estVide: each value ] ].
	suite ifEmpty: [ EbiosRMFichierIllisible signal: 'Ce fichier ne contient aucun tableau.' ].
	entetes := self entetes: suite first value ligne: suite first key.
	^ self new
		  setColonnes: entetes
		  lignes: (suite allButFirst collect: [ :each | self ligne: each value numero: each key colonnes: entetes ])
		  provenance: provenance
]

{ #category : 'private' }
EbiosRMDonneesImport class >> entetes: desChamps ligne: unNumero [

	| noms dernier |
	dernier := desChamps findLast: [ :each | each trimBoth notEmpty ].
	noms := OrderedCollection new.
	(desChamps first: dernier) doWithIndex: [ :champ :i |
		| nom |
		nom := champ trimBoth ifEmpty: [ 'Colonne ' , i printString ].
		(noms includes: nom) ifTrue: [
			EbiosRMFichierIllisible signal: 'Ligne ' , unNumero printString , ' : la colonne « ' , nom , ' » apparaît deux fois.' ].
		noms add: nom ].
	^ noms asArray
]

{ #category : 'private' }
EbiosRMDonneesImport class >> estVide: desChamps [

	^ desChamps allSatisfy: [ :each | each trimBoth isEmpty ]
]

{ #category : 'reading' }
EbiosRMDonneesImport class >> json: aString [

	| lecteur colonnes |
	lecteur := [ EbiosRMLecteurJson lireTableau: aString ]
		           on: STONReaderError
		           do: [ :e |
			           EbiosRMFichierIllisible signal: (e streamPosition
					            ifNil: [ 'Ce fichier n''est pas du JSON valide.' ]
					            ifNotNil: [ :position |
					            'Ligne ' , (self ligneDe: position dans: aString) printString , ' : ce fichier n''est pas du JSON valide à cet endroit.' ]) ].
	(lecteur document isArray and: [ lecteur document notEmpty ]) ifFalse: [
		EbiosRMFichierIllisible signal: 'Le fichier JSON doit contenir une liste d''objets, entre crochets : [ { … }, { … } ].' ].
	colonnes := lecteur cles asArray.
	^ self new
		  setColonnes: colonnes
		  lignes: (lecteur document withIndexCollect: [ :objet :i |
				   self
					   objet: objet
					   numero: (self ligneDe: (lecteur debuts at: i) dans: aString)
					   colonnes: colonnes ])
		  provenance: OrderedDictionary new
]

{ #category : 'reading' }
EbiosRMDonneesImport class >> lireFichier: aFileReference [
	"Read a .json file as JSON, any other one as CSV."

	| octets donnees |
	aFileReference size > self tailleMaximale ifTrue: [
		EbiosRMFichierIllisible signal: 'Ce fichier est trop volumineux pour un import (plus de '
			, (self tailleMaximale // 1000000) printString , ' Mo).' ].
	octets := aFileReference binaryReadStreamDo: [ :s | s upToEnd ].
	donnees := aFileReference extension asLowercase = 'json'
		           ifTrue: [ self json: (EbiosRMLecteurCsv decoder: octets) ]
		           ifFalse: [ self csv: (EbiosRMLecteurCsv decoder: octets) ].
	donnees nomFichier: aFileReference basename.
	^ donnees
]

{ #category : 'private' }
EbiosRMDonneesImport class >> ligne: desChamps numero: unNumero colonnes: desColonnes [

	| ligne |
	ligne := EbiosRMLigneImport numero: unNumero.
	desColonnes doWithIndex: [ :nom :i | ligne valeurs at: nom put: (i <= desChamps size ifTrue: [ desChamps at: i ] ifFalse: [ '' ]) ].
	((desChamps allButFirst: (desColonnes size min: desChamps size)) anySatisfy: [ :each | each trimBoth notEmpty ]) ifTrue: [
		ligne ajouterErreurLecture: (desChamps findLast: [ :each | each trimBoth notEmpty ]) printString
			, ' valeurs pour ' , desColonnes size printString , ' colonnes : vérifiez les séparateurs et les guillemets.' ].
	^ ligne
]

{ #category : 'private' }
EbiosRMDonneesImport class >> ligneDe: unePosition dans: aString [
	"Answer the number of the line holding the character after unePosition."

	^ ((aString first: (unePosition min: aString size)) occurrencesOf: Character lf) + 1
]

{ #category : 'private' }
EbiosRMDonneesImport class >> objet: unObjet numero: unNumero colonnes: desColonnes [

	| ligne |
	ligne := EbiosRMLigneImport numero: unNumero.
	desColonnes do: [ :nom | ligne valeurs at: nom put: '' ].
	unObjet isDictionary ifFalse: [
		ligne ajouterErreurLecture: 'Un objet entre accolades est attendu ici.'.
		^ ligne ].
	unObjet keysAndValuesDo: [ :cle :valeur |
		ligne valeurs at: cle put: (self texteJson: valeur ifInvalide: [
				 ligne ajouterErreurLecture: cle , ' : un texte ou un nombre est attendu, pas une liste ni un objet.'.
				 '' ]) ].
	^ ligne
]

{ #category : 'accessing' }
EbiosRMDonneesImport class >> tailleMaximale [
	"In bytes."

	^ 20000000
]

{ #category : 'private' }
EbiosRMDonneesImport class >> texteJson: uneValeur ifInvalide: aBlock [

	uneValeur ifNil: [ ^ '' ].
	uneValeur isString ifTrue: [ ^ uneValeur ].
	uneValeur == true ifTrue: [ ^ 'oui' ].
	uneValeur == false ifTrue: [ ^ 'non' ].
	uneValeur isNumber ifTrue: [ ^ EbiosRMExportCsv nombre: uneValeur ].
	^ aBlock value
]

{ #category : 'accessing' }
EbiosRMDonneesImport >> colonnes [

	^ colonnes
]

{ #category : 'accessing' }
EbiosRMDonneesImport >> lignes [
	"Answer EbiosRMLigneImport instances, in the order of the file."

	^ lignes
]

{ #category : 'accessing' }
EbiosRMDonneesImport >> nomFichier [

	^ nomFichier ifNil: [ 'fichier' ]
]

{ #category : 'accessing' }
EbiosRMDonneesImport >> nomFichier: aString [

	nomFichier := aString
]

{ #category : 'accessing' }
EbiosRMDonneesImport >> provenance [
	"Answer the lines before the table in a file exported by the application: 'Étude' -> 'Biotech', 'Filtre' -> '…'. Empty for another file."

	^ provenance
]

{ #category : 'initialization' }
EbiosRMDonneesImport >> setColonnes: desNoms lignes: desLignes provenance: unDictionnaire [

	colonnes := desNoms.
	lignes := desLignes asArray.
	provenance := unDictionnaire
]
