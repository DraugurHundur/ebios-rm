"
I describe the whole content of a study as a text: every element reachable from the study, its attributes and its links. Two studies have the same content if and only if their texts are equal.

I am used to check undo, redo, saving and file migration.
"
Class {
	#name : 'EbiosRMEmpreinte',
	#superclass : 'Object',
	#instVars : [
		'numeros',
		'elements',
		'flux'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMEmpreinte class >> de: unElement [

	^ self new decrire: unElement
]

{ #category : 'private' }
EbiosRMEmpreinte >> decrire: unElement [

	| suivant |
	numeros := IdentityDictionary new.
	elements := OrderedCollection new.
	flux := WriteStream on: String new.
	self numeroDe: unElement.
	suivant := 1.
	[ suivant <= elements size ] whileTrue: [
		| courant |
		courant := elements at: suivant.
		flux
			print: suivant;
			space;
			nextPutAll: courant class name;
			lf.
		courant class attributs do: [ :attribut |
			flux
				tab;
				nextPutAll: attribut name;
				nextPutAll: ' = '.
			self ecrire: (attribut read: courant).
			flux lf ].
		suivant := suivant + 1 ]
]

{ #category : 'private' }
EbiosRMEmpreinte >> ecrire: aValue [

	(aValue isKindOf: EbiosRMElement) ifTrue: [
		^ flux
			  nextPut: $@;
			  print: (self numeroDe: aValue) ].
	aValue isArray ifTrue: [
		flux nextPut: $(.
		aValue do: [ :each | self ecrire: each ] separatedBy: [ flux space ].
		^ flux nextPut: $) ].
	flux print: aValue
]

{ #category : 'accessing' }
EbiosRMEmpreinte >> elements [
	"Answer the elements found, the study first."

	^ elements asArray
]

{ #category : 'private' }
EbiosRMEmpreinte >> numeroDe: unElement [

	^ numeros at: unElement ifAbsentPut: [
		  elements add: unElement.
		  elements size ]
]

{ #category : 'accessing' }
EbiosRMEmpreinte >> texte [

	^ flux contents
]
