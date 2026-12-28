"
I turn the formatted text typed by a user into Microdown, and from there into HTML or plain text.

The user types a small subset, the one the editor's buttons insert:
- `**bold**` and `_italic_`;
- bulleted lists (`- `, or `* ` and `• ` pasted from elsewhere) and numbered lists that start with `1. `;
- links `[text](https://…)`, also `http:` and `mailto:`.

Everything else is text and stays text. Microdown gives a meaning to many characters a user types in plain prose: a line that starts with `%` is a comment and vanishes, `@word` is an anchor, `$5 and $6` is a formula, `{` swallows the end of the text, `2026. ` starts a numbered list. So I escape, with a backslash, every special character that is not part of the subset (#microdownDe:). Emphasis stays inside one line. Nested list items get the indentation Microdown expects, whatever the user typed.

`EbiosRMTexteEnrichi htmlDe: 'Un **mot**'` answers `'<p>Un <strong>mot</strong></p>'`.

The editing commands of the editor's buttons are here too, on strings, so that they are tested without a window: #entourer:de:par:, #lister:de:numerotee:, #lier:de:. Each answers the new text and the new selection.
"
Class {
	#name : 'EbiosRMTexteEnrichi',
	#superclass : 'Object',
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'private' }
EbiosRMTexteEnrichi class >> appariements: aString [
	"Answer the set of the indexes of the emphasis marks of aString that open or close a pair: single underscores (italic) and double asterisks (bold). A mark opens if text follows it and it does not end a word; it closes if text precedes it and no word follows."

	| marques ouvertes gardes |
	marques := OrderedCollection new.
	self marquesDe: aString do: [ :debut :longueur | marques add: debut -> longueur ].
	ouvertes := OrderedCollection new.
	gardes := Set new.
	marques do: [ :marque |
		| avant apres ouvre ferme type ouvreur |
		avant := marque key > 1 ifTrue: [ aString at: marque key - 1 ] ifFalse: [ nil ].
		apres := marque key + marque value <= aString size
			         ifTrue: [ aString at: marque key + marque value ]
			         ifFalse: [ nil ].
		type := aString at: marque key.
		ouvre := apres notNil and: [ apres isSeparator not and: [ avant isNil or: [ avant isAlphaNumeric not ] ] ].
		ferme := avant notNil and: [ avant isSeparator not and: [ apres isNil or: [ apres isAlphaNumeric not ] ] ].
		ouvreur := ferme
			           ifTrue: [ ouvertes reverse detect: [ :o | (aString at: o key) = type ] ifNone: [ nil ] ]
			           ifFalse: [ nil ].
		(ouvreur notNil and: [ ouvreur key + ouvreur value < marque key ])
			ifTrue: [
				"Marks opened after the opener and not closed would cross the pair: they stay text."
				ouvertes := ouvertes copyFrom: 1 to: (ouvertes indexOf: ouvreur) - 1.
				ouvreur key to: ouvreur key + ouvreur value - 1 do: [ :i | gardes add: i ].
				marque key to: marque key + marque value - 1 do: [ :i | gardes add: i ] ]
			ifFalse: [ ouvre ifTrue: [ ouvertes add: marque ] ] ].
	^ gardes
]

{ #category : 'converting' }
EbiosRMTexteEnrichi class >> documentDe: aString [
	"Answer the Microdown document of the text typed by the user."

	^ Microdown parse: (self microdownDe: aString)
]

{ #category : 'private' }
EbiosRMTexteEnrichi class >> echapper: aString debut: estDebut sur: flux [
	"Write aString on flux, links and emphasis kept, any other special character escaped. estDebut tells that aString starts a line or a list item: there, a dash, or a number followed by a dot or a parenthesis, would start a list."

	| position lien |
	position := 1.
	[ position <= aString size ] whileTrue: [
		lien := self lienDans: aString a: position.
		lien
			ifNil: [
				| fin |
				fin := self finDeTexteDans: aString a: position.
				self
					echapperTexte: (aString copyFrom: position to: fin)
					debut: (estDebut and: [ position = 1 ])
					sur: flux.
				position := fin + 1 ]
			ifNotNil: [
				flux nextPut: $[.
				self echapperTexte: lien first debut: false sur: flux.
				flux
					nextPutAll: '](';
					nextPutAll: lien second;
					nextPut: $).
				position := position + lien third ] ]
]

{ #category : 'private' }
EbiosRMTexteEnrichi class >> echapperTexte: aString debut: estDebut sur: flux [

	| gardes speciaux |
	gardes := self appariements: aString.
	speciaux := '\`*_[]!#$%<>@{}|~+'.
	aString doWithIndex: [ :c :i |
		((speciaux includes: c) and: [ (gardes includes: i) not ]) ifTrue: [ flux nextPut: $\ ].
		(estDebut and: [ i = 1 and: [ c = $- ] ]) ifTrue: [ flux nextPut: $\ ].
		(estDebut and: [ ('.)' includes: c) and: [ i > 1 and: [ (aString first: i - 1) allSatisfy: #isDigit ] ] ])
			ifTrue: [ flux nextPut: $\ ].
		flux nextPut: c ]
]

{ #category : 'private' }
EbiosRMTexteEnrichi class >> finDeTexteDans: aString a: position [
	"Answer the index of the last character before the next link, or the last index of aString."

	| i |
	i := position + 1.
	[ i <= aString size ] whileTrue: [
		((aString at: i) = $[ and: [ (self lienDans: aString a: i) notNil ]) ifTrue: [ ^ i - 1 ].
		i := i + 1 ].
	^ aString size
]

{ #category : 'converting' }
EbiosRMTexteEnrichi class >> htmlDe: aString [
	"Answer the HTML fragment of the text typed by the user."

	^ EbiosRMTexteHtml de: (self documentDe: aString)
]

{ #category : 'private' }
EbiosRMTexteEnrichi class >> lienDans: aString a: position [
	"Answer { text. url. size } if a link [text](url) starts at position, nil otherwise."

	| finTexte finUrl url |
	(aString at: position) = $[ ifFalse: [ ^ nil ].
	finTexte := aString indexOf: $] startingAt: position + 1.
	finTexte <= (position + 1) ifTrue: [ ^ nil ].
	((aString copyFrom: position + 1 to: finTexte - 1) includesAny: '[') ifTrue: [ ^ nil ].
	(finTexte < aString size and: [ (aString at: finTexte + 1) = $( ]) ifFalse: [ ^ nil ].
	finUrl := aString indexOf: $) startingAt: finTexte + 2.
	finUrl = 0 ifTrue: [ ^ nil ].
	url := aString copyFrom: finTexte + 2 to: finUrl - 1.
	(self urlAcceptee: url) ifFalse: [ ^ nil ].
	^ {
		  (aString copyFrom: position + 1 to: finTexte - 1).
		  url.
		  (finUrl - position + 1) }
]

{ #category : 'private' }
EbiosRMTexteEnrichi class >> marqueDeListe: aString [
	"Answer { ordered. number. content } if aString (a line without its indentation) starts a list item, nil otherwise."

	| chiffres |
	(#( '- ' '* ' '• ' ) anySatisfy: [ :m | aString beginsWith: m ]) ifTrue: [
		^ {
			  false.
			  nil.
			  (aString allButFirst: 2) } ].
	chiffres := aString copyFrom: 1 to: ((aString findFirst: [ :c | c isDigit not ]) - 1 max: 0).
	(chiffres notEmpty and: [ chiffres size < 4 and: [ (aString allButFirst: chiffres size) beginsWith: '. ' ] ])
		ifTrue: [
			^ {
				  true.
				  chiffres asNumber.
				  (aString allButFirst: chiffres size + 2) } ].
	^ nil
]

{ #category : 'private' }
EbiosRMTexteEnrichi class >> marquesDe: aString do: aBlock [
	"Evaluate aBlock with the start and length of each single underscore and each double asterisk of aString."

	| i |
	i := 1.
	[ i <= aString size ] whileTrue: [
		| c fin |
		c := aString at: i.
		fin := i.
		[ fin < aString size and: [ (aString at: fin + 1) = c ] ] whileTrue: [ fin := fin + 1 ].
		((c = $_ and: [ fin = i ]) or: [ c = $* and: [ fin = (i + 1) ] ]) ifTrue: [ aBlock value: i value: fin - i + 1 ].
		i := fin + 1 ]
]

{ #category : 'converting' }
EbiosRMTexteEnrichi class >> microdownDe: aString [
	"Answer the Microdown source of the text typed by the user: see the class comment."

	| listes |
	listes := OrderedCollection new. "one entry per open list level: { indentation typed. width of its marker. ordered }"
	^ String streamContents: [ :flux |
		  aString lines
			  do: [ :ligne |
				  | retrait reste marque |
				  retrait := self retraitDe: ligne.
				  reste := ligne trimBoth.
				  reste isEmpty
					  ifTrue: [ listes removeAll ]
					  ifFalse: [
						  marque := self marqueDeListe: reste.
						  marque := self placer: marque retrait: retrait dans: listes.
						  marque
							  ifNil: [
								  flux nextPutAll: (String new: (listes inject: 0 into: [ :s :l | s + l second ]) withAll: Character space).
								  self echapper: reste debut: true sur: flux ]
							  ifNotNil: [
								  flux nextPutAll: (String new: ((listes allButLast) inject: 0 into: [ :s :l | s + l second ]) withAll: Character space).
								  flux nextPutAll: (marque first ifTrue: [ marque second printString , '. ' ] ifFalse: [ '- ' ]).
								  self echapper: marque third debut: true sur: flux ] ] ]
			  separatedBy: [ flux nextPut: Character lf ] ]
]

{ #category : 'private' }
EbiosRMTexteEnrichi class >> placer: marque retrait: retrait dans: listes [
	"Update listes, the open list levels, for a line indented by retrait whose list mark is marque (nil for none). Answer marque, or nil when the mark must stay text: a numbered list starts with 1."

	| niveau |
	marque ifNil: [ ^ nil ].
	niveau := listes size.
	[ niveau > 0 and: [ retrait < (listes at: niveau) first ] ] whileTrue: [ niveau := niveau - 1 ].
	(niveau > 0 and: [ retrait <= ((listes at: niveau) first + 1) ])
		ifTrue: [
			"A sibling of the item of this level."
			(marque first and: [ (marque second = 1 or: [ (listes at: niveau) third ]) not ]) ifTrue: [ ^ nil ].
			niveau := niveau - 1 ]
		ifFalse: [ (marque first and: [ marque second ~= 1 ]) ifTrue: [ ^ nil ] ].
	[ listes size > niveau ] whileTrue: [ listes removeLast ].
	listes add: {
			retrait.
			(marque first ifTrue: [ marque second printString size + 2 ] ifFalse: [ 2 ]).
			marque first }.
	^ marque
]

{ #category : 'private' }
EbiosRMTexteEnrichi class >> retraitDe: aLine [
	"Answer the indentation of aLine in spaces, a tab counting for four."

	| retrait |
	retrait := 0.
	aLine do: [ :c |
		c = Character space
			ifTrue: [ retrait := retrait + 1 ]
			ifFalse: [
				c = Character tab
					ifTrue: [ retrait := retrait + 4 ]
					ifFalse: [ ^ retrait ] ] ].
	^ retrait
]

{ #category : 'converting' }
EbiosRMTexteEnrichi class >> texteBrutDe: aString [
	"Answer the text without its formatting, for a CSV cell or a search: list marks and link addresses stay."

	^ EbiosRMTexteBrut de: (self documentDe: aString)
]

{ #category : 'private' }
EbiosRMTexteEnrichi class >> urlAcceptee: aString [

	^ (#( 'https://' 'http://' 'mailto:' ) anySatisfy: [ :debut |
		   (aString asLowercase beginsWith: debut) and: [ aString size > debut size ] ]) and: [
		  (aString anySatisfy: [ :c | c isSeparator or: [ '()<>"' includes: c ] ]) not ]
]

{ #category : 'editing' }
EbiosRMTexteEnrichi class >> entourer: aString de: anInterval par: uneMarque [
	"Answer { new text. new selection } once the selected text is put between uneMarque ('**' or '_'), line by line, spaces left outside. If the selection is already between such marks, they are removed. With no selection, the marks are inserted around the word 'texte', selected."

	| debut fin avant apres milieu |
	debut := anInterval first.
	fin := anInterval last.
	fin < debut ifTrue: [
		^ {
			  (aString copyReplaceFrom: debut to: debut - 1 with: uneMarque , 'texte' , uneMarque).
			  (debut + uneMarque size to: debut + uneMarque size + 4) } ].
	"Already marked: remove the marks, inside or around the selection."
	((aString copyFrom: debut to: fin) size >= (2 * uneMarque size) and: [
		 ((aString copyFrom: debut to: fin) beginsWith: uneMarque) and: [ (aString copyFrom: debut to: fin) endsWith: uneMarque ] ])
		ifTrue: [
			milieu := (aString copyFrom: debut + uneMarque size to: fin - uneMarque size).
			^ {
				  (aString copyReplaceFrom: debut to: fin with: milieu).
				  (debut to: debut + milieu size - 1) } ].
	(debut > uneMarque size and: [
		 fin + uneMarque size <= aString size and: [
			 (aString copyFrom: debut - uneMarque size to: debut - 1) = uneMarque and: [
				 (aString copyFrom: fin + 1 to: fin + uneMarque size) = uneMarque ] ] ])
		ifTrue: [
			milieu := aString copyFrom: debut to: fin.
			^ {
				  (aString copyReplaceFrom: debut - uneMarque size to: fin + uneMarque size with: milieu).
				  (debut - uneMarque size to: fin - uneMarque size) } ].
	avant := aString copyFrom: 1 to: debut - 1.
	apres := aString copyFrom: fin + 1 to: aString size.
	milieu := String streamContents: [ :s |
		          (aString copyFrom: debut to: fin) lines
			          do: [ :ligne |
				          | texte gauche droite |
				          texte := ligne trimBoth.
				          texte isEmpty
					          ifTrue: [ s nextPutAll: ligne ]
					          ifFalse: [
						          gauche := ligne indexOf: texte first.
						          droite := ligne size - (ligne lastIndexOf: texte last).
						          s
							          nextPutAll: (ligne first: gauche - 1);
							          nextPutAll: uneMarque;
							          nextPutAll: texte;
							          nextPutAll: uneMarque;
							          nextPutAll: (ligne last: droite) ] ]
			          separatedBy: [ s nextPut: Character lf ] ].
	^ {
		  (avant , milieu , apres).
		  (debut to: debut + milieu size - 1) }
]

{ #category : 'editing' }
EbiosRMTexteEnrichi class >> lier: aString de: anInterval [
	"Answer { new text. new selection } once the selected text is made a link: the address to type, 'https://', is selected."

	| debut fin texte lien |
	debut := anInterval first.
	fin := anInterval last.
	texte := fin < debut ifTrue: [ 'texte du lien' ] ifFalse: [ (aString copyFrom: debut to: fin) trimBoth ].
	lien := '[' , texte , '](https://)'.
	^ {
		  (aString copyReplaceFrom: debut to: (fin max: debut - 1) with: lien).
		  (debut + texte size + 3 to: debut + lien size - 2) }
]

{ #category : 'editing' }
EbiosRMTexteEnrichi class >> lister: aString de: anInterval numerotee: estNumerotee [
	"Answer { new text. new selection } once each line touched by the selection is made an item of a bulleted or numbered list. If all of them already are items of that kind, they become plain lines again."

	| lignes premiere derniere position toutes marque numero |
	lignes := OrderedCollection new.
	position := 1.
	aString lines do: [ :l |
		lignes add: (position to: position + l size - 1).
		position := position + l size + 1 ].
	lignes ifEmpty: [ lignes add: (1 to: 0) ].
	(aString notEmpty and: [ aString last = Character lf or: [ aString last = Character cr ] ]) ifTrue: [
		lignes add: (aString size + 1 to: aString size) ].
	premiere := lignes findFirst: [ :l | anInterval first <= (l last + 1) ].
	derniere := lignes findLast: [ :l | (anInterval last max: anInterval first) >= l first ].
	premiere = 0 ifTrue: [ premiere := lignes size ].
	derniere < premiere ifTrue: [ derniere := premiere ].
	marque := [ :l | self marqueDeListe: ((aString copyFrom: l first to: l last) trimLeft) ].
	toutes := (premiere to: derniere) allSatisfy: [ :i |
		          (marque value: (lignes at: i)) ifNil: [ false ] ifNotNil: [ :m | m first = estNumerotee ] ].
	numero := 0.
	^ self
		  remplacerLignes: (premiere to: derniere)
		  parmi: lignes
		  dans: aString
		  par: [ :ligne |
			  | retrait reste m |
			  retrait := ligne copyFrom: 1 to: ligne size - ligne trimLeft size.
			  reste := ligne trimLeft.
			  m := self marqueDeListe: reste.
			  m ifNotNil: [ reste := m third ].
			  toutes
				  ifTrue: [ retrait , reste ]
				  ifFalse: [
					  numero := numero + 1.
					  retrait , (estNumerotee ifTrue: [ numero printString , '. ' ] ifFalse: [ '- ' ]) , reste ] ]
]

{ #category : 'private' }
EbiosRMTexteEnrichi class >> remplacerLignes: unIntervalle parmi: lignes dans: aString par: aBlock [

	| debut fin nouveau |
	debut := (lignes at: unIntervalle first) first.
	fin := (lignes at: unIntervalle last) last.
	nouveau := String streamContents: [ :s |
		           unIntervalle
			           do: [ :i |
				           | l |
				           l := lignes at: i.
				           s nextPutAll: (aBlock value: (aString copyFrom: l first to: l last)) ]
			           separatedBy: [ s nextPut: Character lf ] ].
	^ {
		  (aString copyReplaceFrom: debut to: fin with: nouveau).
		  (debut to: debut + nouveau size - 1) }
]

