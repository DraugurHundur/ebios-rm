"
I write the HTML of a Microdown document made by EbiosRMTexteEnrichi: paragraphs, bold, italic, lists and links, and nothing else.

A line break inside a paragraph or a list item stays a line break (`<br>`), as in the preview. Text is escaped; a link keeps only an address that EbiosRMTexteEnrichi accepted.
"
Class {
	#name : 'EbiosRMTexteHtml',
	#superclass : 'MicrodownVisitor',
	#instVars : [
		'flux'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'converting' }
EbiosRMTexteHtml class >> de: aMicRootBlock [

	^ self new de: aMicRootBlock
]

{ #category : 'converting' }
EbiosRMTexteHtml class >> echapper: aString [
	"Answer aString with the characters HTML gives a meaning to replaced by entities."

	^ String streamContents: [ :s |
		  aString do: [ :c |
			  c = $& ifTrue: [ s nextPutAll: '&amp;' ] ifFalse: [
				  c = $< ifTrue: [ s nextPutAll: '&lt;' ] ifFalse: [
					  c = $> ifTrue: [ s nextPutAll: '&gt;' ] ifFalse: [
						  c = $" ifTrue: [ s nextPutAll: '&quot;' ] ifFalse: [ s nextPut: c ] ] ] ] ] ]
]

{ #category : 'accessing' }
EbiosRMTexteHtml class >> feuilleDeStyle [
	"Answer the CSS that gives lists and links the look of the preview (EbiosRMTexteStyle, EbiosRMTexteApercu)."

	^ 'ul { list-style-type: disc; }
li ul { list-style-type: circle; }
li li ul { list-style-type: square; }
li li li ul { list-style-type: disc; }
ol { list-style-type: decimal; }
li ol { list-style-type: lower-alpha; }
li li ol { list-style-type: lower-roman; }
li li li ol { list-style-type: decimal; }
a { color: #0b57d0; text-decoration: underline; }'
]

{ #category : 'converting' }
EbiosRMTexteHtml class >> page: unTitre corps: unHtml [
	"Answer a whole HTML page, in UTF-8, around a fragment."

	^ String streamContents: [ :s |
		  s
			  nextPutAll: '<!DOCTYPE html>'; lf;
			  nextPutAll: '<html lang="fr">'; lf;
			  nextPutAll: '<head>'; lf;
			  nextPutAll: '<meta charset="utf-8">'; lf;
			  nextPutAll: '<title>' , (self echapper: unTitre) , '</title>'; lf;
			  nextPutAll: '<style>'; lf;
			  nextPutAll: 'body { font-family: "Source Sans Pro", "Source Sans 3", sans-serif; font-size: 14px; }'; lf;
			  nextPutAll: self feuilleDeStyle; lf;
			  nextPutAll: '</style>'; lf;
			  nextPutAll: '</head>'; lf;
			  nextPutAll: '<body>'; lf;
			  nextPutAll: unHtml; lf;
			  nextPutAll: '</body>'; lf;
			  nextPutAll: '</html>'; lf ]
]

{ #category : 'converting' }
EbiosRMTexteHtml >> de: aMicRootBlock [

	flux := String new writeStream.
	aMicRootBlock children
		do: [ :bloc | bloc accept: self ]
		separatedBy: [ flux nextPut: Character lf ].
	^ flux contents
]

{ #category : 'private' }
EbiosRMTexteHtml >> entourer: anElement par: aTag [

	flux nextPutAll: '<' , aTag , '>'.
	anElement children do: [ :c | c accept: self ].
	flux nextPutAll: '</' , aTag , '>'
]

{ #category : 'visiting' }
EbiosRMTexteHtml >> visitBold: aBold [

	self entourer: aBold par: 'strong'
]

{ #category : 'visiting' }
EbiosRMTexteHtml >> visitItalic: anItalic [

	self entourer: anItalic par: 'em'
]

{ #category : 'visiting' }
EbiosRMTexteHtml >> visitLink: aLink [

	flux nextPutAll: '<a href="' , (self class echapper: aLink url) , '">'.
	aLink children do: [ :c | c accept: self ].
	flux nextPutAll: '</a>'
]

{ #category : 'visiting' }
EbiosRMTexteHtml >> visitListItem: anItem [

	self entourer: anItem par: 'li'
]

{ #category : 'visiting' }
EbiosRMTexteHtml >> visitOrderedList: aList [

	self entourer: aList par: 'ol'
]

{ #category : 'visiting' }
EbiosRMTexteHtml >> visitParagraph: aParagraph [

	self entourer: aParagraph par: 'p'
]

{ #category : 'visiting' }
EbiosRMTexteHtml >> visitText: aText [

	(aText bodyString lines)
		do: [ :ligne | flux nextPutAll: (self class echapper: ligne) ]
		separatedBy: [ flux nextPutAll: '<br>' ].
	(aText bodyString notEmpty and: [ aText bodyString last = Character lf or: [ aText bodyString last = Character cr ] ])
		ifTrue: [ flux nextPutAll: '<br>' ]
]

{ #category : 'visiting' }
EbiosRMTexteHtml >> visitUnorderedList: aList [

	self entourer: aList par: 'ul'
]
