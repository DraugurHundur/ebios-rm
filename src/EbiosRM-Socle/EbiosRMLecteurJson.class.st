"
I read JSON and nothing else.

STONJSON also accepts the STON syntax when reading: a file could then create objects of any class of the image. I refuse class names, references and symbols, and anything after the end of the document.

For an import (#lireTableau:), I also note where each object starts (#positions), where each element of the main list starts, and the keys of its objects in the order where they first appear.
"
Class {
	#name : 'EbiosRMLecteurJson',
	#superclass : 'STONReader',
	#instVars : [
		'profondeur',
		'debuts',
		'cles',
		'document',
		'positions'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'parsing' }
EbiosRMLecteurJson class >> lire: aString [
	"Answer dictionaries, arrays, strings, numbers, booleans and nil."

	^ (self on: aString readStream) lireDocument
]

{ #category : 'parsing' }
EbiosRMLecteurJson class >> lireTableau: aString [
	"Answer a reader that has read aString: #document, #debuts (position in aString where each element of the main list starts), #cles."

	^ (self on: aString readStream)
		  lireTableau;
		  yourself
]

{ #category : 'accessing' }
EbiosRMLecteurJson >> cles [
	"Answer the keys of the objects of the main list, in the order where they first appear."

	^ cles
]

{ #category : 'accessing' }
EbiosRMLecteurJson >> debuts [

	^ debuts
]

{ #category : 'initialization' }
EbiosRMLecteurJson >> initialize [

	super initialize.
	profondeur := 0.
	positions := IdentityDictionary new.
	debuts := OrderedCollection new.
	cles := OrderedCollection new
]

{ #category : 'accessing' }
EbiosRMLecteurJson >> document [
	"Answer the value read by #lireTableau."

	^ document
]

{ #category : 'parsing' }
EbiosRMLecteurJson >> lireTableau [

	document := self lireDocument
]

{ #category : 'parsing' }
EbiosRMLecteurJson >> lireDocument [

	| valeur |
	self consumeWhitespace.
	valeur := self parseValue.
	self consumeWhitespace.
	readStream atEnd ifFalse: [ self error: 'end of document expected' ].
	^ valeur
]

{ #category : 'accessing' }
EbiosRMLecteurJson >> positions [
	"Answer object read -> its position in the text."

	^ positions
]

{ #category : 'parsing' }
EbiosRMLecteurJson >> parseMap [

	| debut objet |
	debut := readStream position.
	objet := super parseMap.
	positions at: objet put: debut.
	^ objet
]

{ #category : 'parsing' }
EbiosRMLecteurJson >> parseMapDo: aBlock [
	"The keys of a JSON object are strings, each one given once."

	| lues |
	lues := Set new.
	super parseMapDo: [ :cle :valeur |
		cle isString ifFalse: [ self error: 'string expected as key' ].
		(lues includes: cle) ifTrue: [ self error: 'duplicate key' ].
		lues add: cle.
		(profondeur = 2 and: [ (self cles includes: cle) not ]) ifTrue: [ self cles add: cle ].
		aBlock value: cle value: valeur ]
]

{ #category : 'parsing' }
EbiosRMLecteurJson >> parseSimpleValue [

	| valeur |
	(readStream atEnd or: [ ('{["-tfn' includes: readStream peek) or: [ '0123456789' includes: readStream peek ] ]) ifFalse: [
		self error: 'JSON value expected' ].
	profondeur := profondeur + 1.
	profondeur = 2 ifTrue: [ debuts add: readStream position ].
	profondeur > 50 ifTrue: [ self error: 'too many nested values' ].
	valeur := super parseSimpleValue.
	profondeur := profondeur - 1.
	^ valeur
]

{ #category : 'parsing' }
EbiosRMLecteurJson >> parseValue [
	"No STON association (key : value)."

	^ self parseSimpleValue
]
