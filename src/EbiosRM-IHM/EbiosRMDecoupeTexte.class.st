"
I split a text into the lines that fit in a given width, to show it entirely in a table cell or in a diagram node.

I cut between words, and inside a word only when it is wider than the available width. The line breaks of the text are kept.
"
Class {
	#name : 'EbiosRMDecoupeTexte',
	#superclass : 'Object',
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'splitting' }
EbiosRMDecoupeTexte class >> couperMot: aString largeur: largeur police: police dans: lignes [
	"Add to lignes the full lines made of a word that is too wide, and answer the rest."

	| reste n |
	reste := aString.
	[ reste size > 1 and: [ (police widthOfString: reste) > largeur ] ] whileTrue: [
		n := reste size - 1.
		[ n > 1 and: [ (police widthOfString: (reste first: n)) > largeur ] ] whileTrue: [ n := n - 1 ].
		lignes add: (reste first: n).
		reste := reste allButFirst: n ].
	^ reste
]

{ #category : 'splitting' }
EbiosRMDecoupeTexte class >> lignesDe: aString largeur: largeur police: police [

	| lignes |
	lignes := OrderedCollection new.
	aString asString lines do: [ :paragraphe |
		| courante |
		courante := ''.
		(paragraphe substrings: ' ') do: [ :mot |
			| essai |
			essai := courante isEmpty ifTrue: [ mot ] ifFalse: [ courante , ' ' , mot ].
			(police widthOfString: essai) <= largeur
				ifTrue: [ courante := essai ]
				ifFalse: [
					courante isEmpty ifFalse: [ lignes add: courante ].
					courante := self couperMot: mot largeur: largeur police: police dans: lignes ] ].
		lignes add: courante ].
	lignes isEmpty ifTrue: [ lignes add: '' ].
	^ lignes asArray
]
