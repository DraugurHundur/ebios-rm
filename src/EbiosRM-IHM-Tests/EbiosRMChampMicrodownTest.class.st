"
I test the formatted text field: its buttons, its validation, and that its preview says the same thing as the HTML export.

The comparison reads both as a list of visible characters, each with its formatting (bold, italic, link), and the list marks: the preview writes them in the text, the HTML lets the browser draw them from the style sheet.
"
Class {
	#name : 'EbiosRMChampMicrodownTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'champ'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'examples' }
EbiosRMChampMicrodownTest class >> exemples [

	^ {
		  ('Un **gras _mêlé_** et _italique_, é à ç Œ « » & < > "').
		  (String lf join: #( '- un' 'suite' '- deux' '  - sous-point' '    - plus bas' '  1. premier' '  2. second' '     1. encore' '- [lien **gras**](https://ex.fr/a_b) fin' )).
		  (String lf join: #( '% de réussite, @cible, $5 et $6, { x }' '2026. année, nom_de_fichier, 2*3*4' '' '1. un' '2. deux' '' 'fin' )) }
]

{ #category : 'private' }
EbiosRMChampMicrodownTest >> lectureHtml: aString [
	"Answer { visible characters with their formatting. list marks } of an HTML fragment written by EbiosRMTexteHtml, list marks as the style sheet draws them."

	| signes marques gras italique lien listes compteurs i style |
	signes := OrderedCollection new.
	marques := OrderedCollection new.
	gras := 0. italique := 0. lien := 0.
	listes := OrderedCollection new.
	compteurs := OrderedCollection new.
	style := EbiosRMTexteStyle new.
	i := 1.
	[ i <= aString size ] whileTrue: [
		| c |
		c := aString at: i.
		c = $<
			ifTrue: [
				| fin balise |
				fin := aString indexOf: $> startingAt: i.
				balise := (aString copyFrom: i + 1 to: fin - 1) substrings first.
				balise = 'strong' ifTrue: [ gras := gras + 1 ].
				balise = '/strong' ifTrue: [ gras := gras - 1 ].
				balise = 'em' ifTrue: [ italique := italique + 1 ].
				balise = '/em' ifTrue: [ italique := italique - 1 ].
				balise = 'a' ifTrue: [ lien := lien + 1 ].
				balise = '/a' ifTrue: [ lien := lien - 1 ].
				(#( 'ul' 'ol' ) includes: balise) ifTrue: [ listes add: balise. compteurs add: 0 ].
				(#( '/ul' '/ol' ) includes: balise) ifTrue: [ listes removeLast. compteurs removeLast ].
				balise = 'li' ifTrue: [
					compteurs at: compteurs size put: compteurs last + 1.
					marques add: (listes last = 'ul'
						 ifTrue: [ (style bulletForLevel: listes size) asString ]
						 ifFalse: [ (style counterFor: compteurs last atLevel: listes size) asString ]) ].
				i := fin + 1 ]
			ifFalse: [
				c = $&
					ifTrue: [
						| fin entite |
						fin := aString indexOf: $; startingAt: i.
						entite := aString copyFrom: i to: fin.
						c := (Dictionary newFrom: { '&amp;' -> $&. '&lt;' -> $<. '&gt;' -> $>. '&quot;' -> $" }) at: entite.
						i := fin ].
				c isSeparator ifFalse: [ signes add: { c. gras > 0. italique > 0. lien > 0 } ].
				i := i + 1 ] ].
	^ { signes asArray. marques asArray }
]

{ #category : 'private' }
EbiosRMChampMicrodownTest >> lectureTexte: aText [
	"Answer { visible characters with their formatting. list marks } of the preview. A list mark starts a line and ends with a tab."

	| signes marques debutLigne |
	signes := OrderedCollection new.
	marques := OrderedCollection new.
	debutLigne := 1.
	1 to: aText size do: [ :i |
		| c |
		c := aText at: i.
		(c = Character tab and: [ ((aText asString copyFrom: debutLigne to: i - 1) includes: Character tab) not ])
			ifTrue: [
				marques add: (aText asString copyFrom: debutLigne to: i - 1) trimBoth.
				signes removeLast: (signes size - (signes findLast: [ :s | s fifth < debutLigne ])) ].
		(c = Character cr or: [ c = Character lf ]) ifTrue: [ debutLigne := i + 1 ].
		c isSeparator ifFalse: [
			| attributs emphase |
			attributs := aText attributesAt: i.
			emphase := attributs inject: 0 into: [ :e :a | (a isKindOf: TextEmphasis) ifTrue: [ e bitOr: a emphasisCode ] ifFalse: [ e ] ].
			signes add: {
					c.
					(emphase bitAnd: 1) ~= 0.
					(emphase bitAnd: 2) ~= 0.
					(attributs anySatisfy: [ :a | a isKindOf: TextAction ]).
					i } ] ].
	^ {
		  (signes collect: [ :s | s first: 4 ]) asArray.
		  marques asArray }
]

{ #category : 'running' }
EbiosRMChampMicrodownTest >> setUp [

	super setUp.
	champ := EbiosRMChampMicrodown new
]

{ #category : 'tests' }
EbiosRMChampMicrodownTest >> testApercuEtExportIdentiques [

	self class exemples do: [ :exemple |
		| texte html |
		texte := self lectureTexte: (EbiosRMTexteApercu texteDe: exemple).
		html := self lectureHtml: (EbiosRMTexteEnrichi htmlDe: exemple).
		self assert: texte second equals: html second.
		self assert: texte first equals: html first ]
]

{ #category : 'tests' }
EbiosRMChampMicrodownTest >> testBoutons [

	champ valeur: 'un mot'.
	champ saisie selectionInterval: (4 to: 6).
	champ enGras.
	self assert: champ texte equals: 'un **mot**'.
	champ enItalique.
	self assert: champ texte equals: 'un _**mot**_'.
	champ enListe: true.
	self assert: champ texte equals: '1. un _**mot**_'.
	champ saisie selectionInterval: (4 to: 5).
	champ enLien.
	self assert: champ texte equals: '1. [un](https://) _**mot**_'.
	"The address to type is selected; until it is typed, the link stays text."
	self assert: (champ texte copyFrom: champ saisie selectionInterval first to: champ saisie selectionInterval last) equals: 'https://'.
	self assert: (champ apercu text asString includesSubstring: '[un](https://) mot').
	champ saisie text: '[un](https://ex.fr) _**mot**_'.
	self assert: (champ apercu text asString includesSubstring: 'un mot')
]

{ #category : 'tests' }
EbiosRMChampMicrodownTest >> testValidation [

	| valides |
	valides := OrderedCollection new.
	champ whenValideDo: [ :t | valides add: t ].
	champ valeur: 'avant'.
	champ valider.
	self assert: valides isEmpty.
	champ saisie text: 'un' , String cr , 'deux'.
	self assert: champ enSaisie.
	champ valider.
	self assert: valides asArray equals: { 'un' , String lf , 'deux' }.
	self deny: champ enSaisie
]

{ #category : 'tests' }
EbiosRMChampMicrodownTest >> testBoutonsDansUneFenetre [
	"In an opened window, the selection comes from the editor of the field. Essai W1: « Gras » failed on Point >> #to:, with or without a selection."

	| fenetre editeur |
	champ valeur: 'un mot'.
	fenetre := champ open.
	[
	editeur := champ saisie adapter widget textArea editor.
	editeur selectFrom: 4 to: 6.
	champ enGras.
	self assert: champ texte equals: 'un **mot**'.
	"Essai W1b: the preview widget must show the bold word at once, though its letters did not change."
	self assert: ((champ apercu adapter widget text attributesAt: 4) anySatisfy: [ :a | a isKindOf: TextEmphasis ]).
	editeur selectFrom: 3 to: 2.
	champ enItalique.
	self assert: (champ texte occurrencesOf: $_) equals: 2.
	self assert: (champ texte beginsWith: 'un') ] ensure: [ fenetre close ]
]

{ #category : 'private' }
EbiosRMChampMicrodownTest >> appuyer: unCaractere dans: unMorph [
	"Ctrl+unCaractere, received by unMorph as if typed."

	| evenement |
	evenement := KeyboardEvent new
		             setType: #keyDown
		             buttons: 16
		             position: 0 @ 0
		             keyValue: unCaractere asInteger
		             charCode: unCaractere asInteger
		             hand: self currentHand
		             stamp: Time millisecondClockValue.
	evenement key: (KeyboardKey fromCharacter: unCaractere).
	KMBuffer uniqueInstance clearBuffer.
	unMorph handleKeyDown: evenement
]

{ #category : 'tests' }
EbiosRMChampMicrodownTest >> testRaccourcis [
	"J20: Ctrl+G (or Ctrl+B) for bold, Ctrl+I for italic, Ctrl+K for a link, as the buttons."

	| fenetre zone |
	champ valeur: 'un mot'.
	fenetre := champ open.
	[
	zone := champ saisie adapter widget textArea.
	zone editor selectFrom: 4 to: 6.
	self appuyer: $g dans: zone.
	self assert: champ texte equals: 'un **mot**'.
	zone editor selectFrom: 1 to: 2.
	self appuyer: $i dans: zone.
	self assert: champ texte equals: '_un_ **mot**'.
	champ saisie text: 'un mot'.
	zone editor selectFrom: 4 to: 6.
	self appuyer: $b dans: zone.
	self assert: champ texte equals: 'un **mot**'.
	champ saisie text: 'un mot'.
	zone editor selectFrom: 1 to: 2.
	self appuyer: $k dans: zone.
	self assert: champ texte equals: '[un](https://) mot' ] ensure: [ fenetre close ]
]

{ #category : 'tests' }
EbiosRMChampMicrodownTest >> testApercuDessous [
	"J20: in a narrow page, the preview goes below the text; the text typed stays."

	| fenetre |
	champ valeur: 'un mot'.
	fenetre := champ open.
	[
	fenetre resize: 500 @ 400.
	champ saisie text: 'un mot de plus'.
	self assert: champ disposition label equals: 'Aperçu dessous'.
	self currentWorld doOneCycle.
	self assert: champ apercu adapter widget left > champ saisie adapter widget right.
	champ disposition click.
	self currentWorld doOneCycle.
	self assert: champ apercuDessous.
	self assert: champ disposition label equals: 'Aperçu à côté'.
	self assert: champ apercu adapter widget top > champ saisie adapter widget bottom.
	self assert: champ texte equals: 'un mot de plus'.
	self assert: champ enSaisie.
	self assert: (champ apercu text asString includesSubstring: 'un mot de plus').
	champ disposition click.
	self currentWorld doOneCycle.
	self deny: champ apercuDessous.
	self assert: champ apercu adapter widget left > champ saisie adapter widget right ] ensure: [ fenetre close ]
]
