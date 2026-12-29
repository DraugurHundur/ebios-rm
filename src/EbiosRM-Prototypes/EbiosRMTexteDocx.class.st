"
I write the paragraphs of a Word document for a text typed in a formatted field (EbiosRMTexteEnrichi): bold, italic, lists, links, line breaks. The prototype of J64; EbiosRMTexteHtml does the same for HTML.

My export (EbiosRMExportDocx) gives the numbers of the lists and the targets of the links, which Word keeps in other files.
"
Class {
	#name : 'EbiosRMTexteDocx',
	#superclass : 'MicrodownVisitor',
	#instVars : [
		'flux',
		'export',
		'styles',
		'listes',
		'ouvert',
		'style'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'converting' }
EbiosRMTexteDocx class >> de: aString export: unExport style: unStyle [
	"The paragraphs of aString; unStyle: the style of those outside lists, or nil."

	^ self new de: (EbiosRMTexteEnrichi documentDe: aString) export: unExport style: unStyle
]

{ #category : 'converting' }
EbiosRMTexteDocx >> de: aMicRootBlock export: unExport style: unStyle [

	flux := String new writeStream.
	export := unExport.
	style := unStyle.
	styles := OrderedCollection new.
	listes := OrderedCollection new.
	ouvert := false.
	aMicRootBlock children do: [ :bloc | bloc accept: self ].
	self fermer.
	^ flux contents
]

{ #category : 'private' }
EbiosRMTexteDocx >> avec: unStyle visiter: anElement [

	styles addLast: unStyle.
	anElement children do: [ :c | c accept: self ].
	styles removeLast
]

{ #category : 'private' }
EbiosRMTexteDocx >> fermer [

	ouvert ifFalse: [ ^ self ].
	flux nextPutAll: '</w:p>'; lf.
	ouvert := false
]

{ #category : 'private' }
EbiosRMTexteDocx >> liste: aList numerotee: aBoolean [

	| numero |
	self fermer.
	numero := export numeroDeListe: aBoolean.
	listes addLast: numero.
	aList children do: [ :c | c accept: self ].
	self fermer.
	listes removeLast
]

{ #category : 'private' }
EbiosRMTexteDocx >> ouvrir: unePuce [
	"Open a paragraph: the first of a list item when unePuce, or its continuation, indented."

	self fermer.
	flux nextPutAll: '<w:p>'.
	listes
		ifEmpty: [ style ifNotNil: [ flux nextPutAll: '<w:pPr><w:pStyle w:val="' , style , '"/></w:pPr>' ] ]
		ifNotEmpty: [
			flux nextPutAll: '<w:pPr><w:pStyle w:val="Paragraphedeliste"/>'.
			unePuce
				ifTrue: [ flux nextPutAll: '<w:numPr><w:ilvl w:val="' , (listes size - 1 min: 3) printString , '"/><w:numId w:val="' , listes last printString , '"/></w:numPr>' ]
				ifFalse: [ flux nextPutAll: '<w:ind w:left="' , ((listes size min: 4) * 360) printString , '"/>' ].
			flux nextPutAll: '</w:pPr>' ].
	ouvert := true
]

{ #category : 'visiting' }
EbiosRMTexteDocx >> visitBold: aBold [

	self avec: '<w:b/>' visiter: aBold
]

{ #category : 'visiting' }
EbiosRMTexteDocx >> visitItalic: anItalic [

	self avec: '<w:i/>' visiter: anItalic
]

{ #category : 'visiting' }
EbiosRMTexteDocx >> visitLink: aLink [

	ouvert ifFalse: [ self ouvrir: false ].
	flux nextPutAll: '<w:hyperlink r:id="' , (export relationVers: aLink url) , '" w:history="1">'.
	styles addFirst: '<w:rStyle w:val="Lienhypertexte"/>'.
	aLink children do: [ :c | c accept: self ].
	styles removeFirst.
	flux nextPutAll: '</w:hyperlink>'
]

{ #category : 'visiting' }
EbiosRMTexteDocx >> visitListItem: anItem [

	self ouvrir: true.
	anItem children do: [ :c | c accept: self ].
	self fermer
]

{ #category : 'visiting' }
EbiosRMTexteDocx >> visitOrderedList: aList [

	self liste: aList numerotee: true
]

{ #category : 'visiting' }
EbiosRMTexteDocx >> visitParagraph: aParagraph [

	(listes notEmpty and: [ ouvert ]) ifFalse: [ self ouvrir: false ].
	aParagraph children do: [ :c | c accept: self ].
	listes ifEmpty: [ self fermer ]
]

{ #category : 'visiting' }
EbiosRMTexteDocx >> visitText: aText [

	| rang |
	ouvert ifFalse: [ self ouvrir: false ].
	rang := #( '<w:rStyle w:val="Lienhypertexte"/>' '<w:b/>' '<w:i/>' ).
	flux nextPutAll: (EbiosRMExportDocx texte: aText bodyString proprietes: (String empty join: (rang select: [ :s | styles includes: s ])))
]

{ #category : 'visiting' }
EbiosRMTexteDocx >> visitUnorderedList: aList [

	self liste: aList numerotee: false
]
