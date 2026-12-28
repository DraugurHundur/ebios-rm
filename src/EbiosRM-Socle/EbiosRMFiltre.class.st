"
I choose the rows of a table that the user wants to see: a search and criteria, all combined (annexe A 6, J21).

- the search keeps the rows whose text contains every word typed, in any order, without case nor accents: « fuite concur » finds « Fuite des informations vers un concurrent »;
- a criterion keeps the rows whose value for it is one of the values chosen (several values of one criterion: or; several criteria: and). A row may have several values for a criterion, given as an Array: it is kept when one of them is chosen (« the supporting assets of VM1 »).

	filtre := EbiosRMFiltre new.
	filtre texteDe: [ :e | e intitule , ' ' , e valeur nom ].
	filtre recherche: 'fuite'.
	filtre critere: 'Gravité' valeurDe: [ :e | e gravite ] parmi: #( 3 4 ).
	filtre filtrer: evenements

The key of the text of a row is computed once, and computed again only when its text changes.
"
Class {
	#name : 'EbiosRMFiltre',
	#superclass : 'Object',
	#instVars : [
		'texteDe',
		'mots',
		'criteres',
		'cles'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'private' }
EbiosRMFiltre >> cleDe: unElement [
	"The searchable key of unElement, from the cache while its text is the same."

	| texte |
	texte := (texteDe value: unElement) asString.
	^ (cles at: unElement ifAbsent: [ nil ])
		  ifNotNil: [ :paire | paire key = texte ifTrue: [ paire value ] ifFalse: [ self memoriser: texte pour: unElement ] ]
		  ifNil: [ self memoriser: texte pour: unElement ]
]

{ #category : 'accessing' }
EbiosRMFiltre >> critere: unNom valeurDe: aBlock parmi: desValeurs [
	"Keep the rows whose value (aBlock) is in desValeurs. An empty or nil desValeurs removes the criterion."

	(desValeurs isNil or: [ desValeurs isEmpty ]) ifTrue: [ ^ criteres removeKey: unNom ifAbsent: [  ] ].
	criteres at: unNom put: aBlock -> desValeurs asSet
]

{ #category : 'accessing' }
EbiosRMFiltre >> criteres [
	"Answer the names of the criteria in use."

	^ criteres keys
]

{ #category : 'testing' }
EbiosRMFiltre >> estVide [
	"Answer whether I keep every row."

	^ mots isEmpty and: [ criteres isEmpty ]
]

{ #category : 'filtering' }
EbiosRMFiltre >> filtrer: aCollection [
	"Answer the elements of aCollection that I keep, in the same order."

	self estVide ifTrue: [ ^ aCollection asArray ].
	"Forget the keys of the rows gone (deleted elements)."
	cles size > (2 * aCollection size + 100) ifTrue: [ cles removeAll ].
	^ (aCollection select: [ :each | self retient: each ]) asArray
]

{ #category : 'initialization' }
EbiosRMFiltre >> initialize [

	texteDe := [ :each | each asString ].
	mots := #(  ).
	criteres := OrderedDictionary new.
	cles := IdentityDictionary new
]

{ #category : 'private' }
EbiosRMFiltre >> memoriser: unTexte pour: unElement [

	| cle |
	cle := EbiosRMCleTexte de: unTexte.
	cles at: unElement put: unTexte -> cle.
	^ cle
]

{ #category : 'accessing' }
EbiosRMFiltre >> recherche: aString [
	"The words typed by the user; an empty text keeps every row."

	mots := ((EbiosRMCleTexte de: (aString ifNil: [ '' ])) substrings: ' ') asArray
]

{ #category : 'actions' }
EbiosRMFiltre >> reinitialiser [
	"Keep every row again."

	mots := #(  ).
	criteres removeAll
]

{ #category : 'filtering' }
EbiosRMFiltre >> retient: unElement [

	criteres valuesDo: [ :paire | (self valeur: (paire key value: unElement) parmi: paire value) ifFalse: [ ^ false ] ].
	mots isEmpty ifTrue: [ ^ true ].
	^ (self cleDe: unElement) in: [ :cle | mots allSatisfy: [ :mot | cle includesSubstring: mot ] ]
]

{ #category : 'accessing' }
EbiosRMFiltre >> texteDe: aBlock [
	"aBlock answers the text of a row in which the search looks."

	texteDe := aBlock.
	cles removeAll
]

{ #category : 'private' }
EbiosRMFiltre >> valeur: uneValeur parmi: desValeurs [
	"An Array holds the several values of a row: one of them is enough."

	uneValeur isArray ifTrue: [ ^ uneValeur anySatisfy: [ :each | desValeurs includes: each ] ].
	^ desValeurs includes: uneValeur
]
