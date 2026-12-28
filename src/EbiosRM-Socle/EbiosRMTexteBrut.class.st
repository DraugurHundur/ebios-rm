"
I write the plain text of a Microdown document made by EbiosRMTexteEnrichi, for a CSV cell or a search: the formatting goes, list marks stay (`- `, `1. `) and a link shows its address in parentheses after its text.
"
Class {
	#name : 'EbiosRMTexteBrut',
	#superclass : 'MicrodownVisitor',
	#instVars : [
		'flux',
		'retrait'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'converting' }
EbiosRMTexteBrut class >> de: aMicRootBlock [

	^ self new de: aMicRootBlock
]

{ #category : 'converting' }
EbiosRMTexteBrut >> de: aMicRootBlock [

	flux := String new writeStream.
	retrait := ''.
	aMicRootBlock children
		do: [ :bloc | bloc accept: self ]
		separatedBy: [ flux nextPut: Character lf ].
	^ flux contents trimRight
]

{ #category : 'private' }
EbiosRMTexteBrut >> liste: aList numerotee: estNumerotee [

	| ancien |
	ancien := retrait.
	aList children doWithIndex: [ :item :i |
		| marque |
		marque := estNumerotee ifTrue: [ (aList startIndex + i - 1) printString , '. ' ] ifFalse: [ '- ' ].
		flux nextPutAll: ancien , marque.
		retrait := ancien , (String new: marque size withAll: Character space).
		item children do: [ :c |
			((c isKindOf: MicListBlock) and: [ flux contents notEmpty and: [ flux contents last ~= Character lf ] ])
				ifTrue: [ flux nextPut: Character lf ].
			c accept: self ].
		retrait := ancien.
		(flux contents notEmpty and: [ flux contents last = Character lf ]) ifFalse: [ flux nextPut: Character lf ] ]
]

{ #category : 'visiting' }
EbiosRMTexteBrut >> visitLink: aLink [

	aLink children do: [ :c | c accept: self ].
	flux nextPutAll: ' (' , aLink url , ')'
]

{ #category : 'visiting' }
EbiosRMTexteBrut >> visitOrderedList: aList [

	self liste: aList numerotee: true
]

{ #category : 'visiting' }
EbiosRMTexteBrut >> visitParagraph: aParagraph [

	aParagraph children do: [ :c | c accept: self ].
	flux nextPut: Character lf
]

{ #category : 'visiting' }
EbiosRMTexteBrut >> visitText: aText [

	aText bodyString lines
		do: [ :ligne | flux nextPutAll: ligne ]
		separatedBy: [ flux nextPut: Character lf; nextPutAll: retrait ]
]

{ #category : 'visiting' }
EbiosRMTexteBrut >> visitUnorderedList: aList [

	self liste: aList numerotee: false
]
