"
I translate a study into the text of its file, and back.

The file is JSON, one element per line. It names the elements by types of the format and not by classes: renaming a class does not change the files.

When the content of the files changes (type, attribute, meaning of a value):
1. increase #schemaCourant;
2. write the method #migrerDepuisN:, where N is the previous schema. It receives the data of the file (dictionaries and arrays) before any element is created;
3. keep a file of the previous schema in the tests, for ever.

I am strict: an unknown or missing attribute is an error and never a silent loss. My subclass gives the types and the schema.
"
Class {
	#name : 'EbiosRMFormat',
	#superclass : 'Object',
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'reading' }
EbiosRMFormat >> creerElement: uneDescription [

	| classe |
	classe := self types at: (uneDescription at: 'type') ifAbsent: [ self illisible: 'type inconnu : ' , (uneDescription at: 'type') asString ].
	^ classe new
		  identifiant: (uneDescription at: 'id');
		  yourself
]

{ #category : 'writing' }
EbiosRMFormat >> decrire: unElement [

	| attributs |
	attributs := OrderedDictionary new.
	unElement class attributs do: [ :attribut |
		attributs at: attribut name asString put: (self versFichier: (attribut read: unElement)) ].
	^ OrderedDictionary new
		  at: 'id' put: unElement identifiant;
		  at: 'type' put: (self typeDe: unElement);
		  at: 'attributs' put: attributs;
		  yourself
]

{ #category : 'reading' }
EbiosRMFormat >> depuisFichier: uneValeur avec: elements [

	uneValeur isArray ifTrue: [ ^ uneValeur collect: [ :each | self depuisFichier: each avec: elements ] ].
	uneValeur isDictionary ifFalse: [
		(uneValeur isNil or: [ uneValeur isString or: [ uneValeur isInteger or: [ uneValeur isFloat or: [ uneValeur isKindOf: Boolean ] ] ] ])
			ifTrue: [ ^ uneValeur ].
		^ self illisible: 'valeur inattendue' ].
	uneValeur size = 1 ifFalse: [ ^ self illisible: 'valeur inattendue' ].
	uneValeur at: 'ref' ifPresent: [ :id | ^ elements at: id ifAbsent: [ self illisible: 'lien vers un élément absent' ] ].
	uneValeur at: 'date' ifPresent: [ :texte | ^ self lireDate: texte ].
	^ self illisible: 'valeur inattendue'
]

{ #category : 'reading' }
EbiosRMFormat >> etudeDepuis: aString [
	"Answer the study described by aString, or signal EbiosRMFichierIllisible."

	^ self etudeDepuisDonnees: (self migrer: (self lireDonnees: aString))
]

{ #category : 'reading' }
EbiosRMFormat >> etudeDepuisDonnees: donnees [

	| elements |
	^ [
	  elements := Dictionary new.
	  (donnees at: 'elements') do: [ :each |
		  | id |
		  id := each at: 'id'.
		  (id isString and: [ id notEmpty and: [ (elements includesKey: id) not ] ]) ifFalse: [ self illisible: 'identifiant en double ou absent' ].
		  elements at: id put: (self creerElement: each) ].
	  (donnees at: 'elements') do: [ :each | self remplir: (elements at: (each at: 'id')) avec: (each at: 'attributs') parmi: elements ].
	  elements at: (donnees at: 'racine') ]
		  on: KeyNotFound
		  do: [ :e | self illisible: 'information absente : ' , e key asString ]
]

{ #category : 'private' }
EbiosRMFormat >> illisible: aString [

	^ EbiosRMFichierIllisible signal: 'Le fichier est endommagé (' , aString , ').'
]

{ #category : 'reading' }
EbiosRMFormat >> lireDate: aString [

	^ [
	  | parties |
	  (aString size = 10 and: [ (aString at: 5) = $- and: [ (aString at: 8) = $- ] ]) ifFalse: [ self error: 'date' ].
	  parties := (aString splitOn: $-) collect: [ :each |
		             (each allSatisfy: [ :c | c between: $0 and: $9 ]) ifFalse: [ self error: 'date' ].
		             each asInteger ].
	  Date year: parties first month: parties second day: parties third ]
		  on: Error
		  do: [ :e | self illisible: 'date incorrecte' ]
]

{ #category : 'reading' }
EbiosRMFormat >> lireDonnees: aString [
	"Answer the content of the file, checked as being a study that this application can open."

	| donnees schema |
	donnees := [ EbiosRMLecteurJson lire: aString ]
		           on: Error
		           do: [ :e | ^ self illisible: 'texte incomplet ou incorrect' ].
	(donnees isDictionary and: [ (donnees at: 'format' ifAbsent: [ nil ]) = self nom ]) ifFalse: [
		^ EbiosRMFichierIllisible signal: 'Ce fichier n''est pas une étude EBIOS RM.' ].
	schema := donnees at: 'schema' ifAbsent: [ nil ].
	(schema isInteger and: [ schema >= 1 ]) ifFalse: [ ^ self illisible: 'numéro de format absent' ].
	schema > self schemaCourant ifTrue: [
		^ EbiosRMFichierIllisible signal: 'Cette étude a été enregistrée par une version plus récente de l''application. Mettez l''application à jour pour l''ouvrir.' ].
	^ donnees
]

{ #category : 'migration' }
EbiosRMFormat >> migrer: donnees [
	"Bring the data to the current schema, one step at a time."

	[
	| schema |
	schema := donnees at: 'schema'.
	schema = self schemaCourant ifTrue: [ ^ donnees ].
	[ self perform: ('migrerDepuis' , schema asString , ':') asSymbol with: donnees ]
		on: KeyNotFound , SubscriptOutOfBounds , NotFound
		do: [ :e | ^ self illisible: 'conversion impossible depuis le format ' , schema asString ].
	donnees at: 'schema' put: schema + 1 ] repeat
]

{ #category : 'accessing' }
EbiosRMFormat >> nom [
	"Answer the name written in the files, to recognize them."

	^ 'etude-ebios-rm'
]

{ #category : 'reading' }
EbiosRMFormat >> remplir: unElement avec: valeurs parmi: elements [

	| attributs |
	attributs := unElement class attributs.
	attributs size = valeurs size ifFalse: [ self illisible: 'attribut inconnu ou absent' ].
	attributs do: [ :attribut |
		| valeur |
		valeur := self depuisFichier: (valeurs at: attribut name asString) avec: elements.
		(self accepte: valeur pour: attribut name dans: unElement) ifFalse: [ self illisible: 'valeur inattendue pour « ' , attribut name , ' », ' , unElement class nomType ].
		attribut write: valeur to: unElement ]
]

{ #category : 'accessing' }
EbiosRMFormat >> schemaCourant [

	^ self subclassResponsibility
]

{ #category : 'migration' }
EbiosRMFormat >> signature [
	"Answer the types and their attributes. A test compares me to a written copy: it fails when somebody changes the model without a new schema."

	^ (self types associations sorted: #key ascending) collect: [ :each |
		  each key -> (each value attributs collect: [ :attribut | attribut name ]) asArray ]
]

{ #category : 'writing' }
EbiosRMFormat >> texteDe: uneEtude [

	^ String streamContents: [ :flux |
		  flux
			  nextPutAll: '{"format":';
			  nextPutAll: (STONJSON toString: self nom);
			  nextPutAll: ',"schema":';
			  print: self schemaCourant;
			  nextPutAll: ',"application":';
			  nextPutAll: (STONJSON toString: EbiosRMProduit version);
			  nextPutAll: ',"racine":';
			  nextPutAll: (STONJSON toString: uneEtude identifiant);
			  nextPutAll: ',"elements":[';
			  lf.
		  (EbiosRMEmpreinte de: uneEtude) elements
			  do: [ :each | flux nextPutAll: (STONJSON toString: (self decrire: each)) ]
			  separatedBy: [
				  flux
					  nextPut: $,;
					  lf ].
		  flux
			  lf;
			  nextPutAll: ']}';
			  lf ]
]

{ #category : 'writing' }
EbiosRMFormat >> typeDe: unElement [

	^ self types keyAtIdentityValue: unElement class ifAbsent: [ self error: 'Type absent du format : ' , unElement class name ]
]

{ #category : 'accessing' }
EbiosRMFormat >> types [
	"Answer a dictionary: name of the type in the files -> class."

	^ self subclassResponsibility
]

{ #category : 'writing' }
EbiosRMFormat >> versFichier: uneValeur [
	"Refuse what could not be read back identically."

	(uneValeur isKindOf: EbiosRMElement) ifTrue: [ ^ OrderedDictionary with: 'ref' -> uneValeur identifiant ].
	uneValeur isArray ifTrue: [ ^ uneValeur collect: [ :each | self versFichier: each ] ].
	(uneValeur isKindOf: Date) ifTrue: [ ^ OrderedDictionary with: 'date' -> uneValeur yyyymmdd ].
	(uneValeur isNil or: [
		 (uneValeur isString and: [ uneValeur isSymbol not ]) or: [
			 uneValeur isInteger or: [ (uneValeur isFloat and: [ uneValeur isFinite ]) or: [ uneValeur isKindOf: Boolean ] ] ] ]) ifTrue: [ ^ uneValeur ].
	^ self error: 'Valeur non enregistrable : ' , uneValeur printString
]

{ #category : 'reading' }
EbiosRMFormat >> accepte: uneValeur pour: unNom dans: unElement [
	"Whether the attribute unNom may hold uneValeur. A subclass that knows the nature of its attributes refuses what a page could not show later (J56)."

	^ true
]
