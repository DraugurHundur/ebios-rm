"
I check the structure of a study: every element reachable from the study belongs to exactly one other element (see EbiosRMElement class>>#composants). A link to an element that belongs to nobody is a broken link: the element was deleted, or never added.

	(EbiosRMControleLiens de: etude) problemes. "" an empty list if all is right ""
"
Class {
	#name : 'EbiosRMControleLiens',
	#superclass : 'Object',
	#instVars : [
		'problemes'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMControleLiens class >> de: uneRacine [

	^ self new verifier: uneRacine
]

{ #category : 'testing' }
EbiosRMControleLiens >> estCorrect [

	^ problemes isEmpty
]

{ #category : 'accessing' }
EbiosRMControleLiens >> problemes [
	"Answer a list of texts, in French."

	^ problemes asArray
]

{ #category : 'private' }
EbiosRMControleLiens >> verifier: uneRacine [

	| proprietaires tous |
	problemes := OrderedCollection new.
	proprietaires := IdentityDictionary new.
	tous := (EbiosRMEmpreinte de: uneRacine) elements.
	tous do: [ :element |
		element composantsDirects do: [ :each |
			(proprietaires includesKey: each)
				ifTrue: [ problemes add: each designation , ' appartient à la fois à ' , (proprietaires at: each) designation , ' et à ' , element designation ]
				ifFalse: [ proprietaires at: each put: element ] ] ].
	tous do: [ :each |
		(each ~~ uneRacine and: [ (proprietaires includesKey: each) not ]) ifTrue: [
			problemes add: each designation , ' n''appartient pas à l''étude, mais un lien y mène' ] ].
	(proprietaires includesKey: uneRacine) ifTrue: [ problemes add: 'L''étude appartient à un de ses éléments' ]
]
