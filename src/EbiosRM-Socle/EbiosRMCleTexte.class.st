"
I build the keys used to search and to sort texts as a French reader expects: without case, accents nor ligatures.

`EbiosRMCleTexte de: 'Œuvre à protéger'` answers `'oeuvre a proteger'`.
Pharo 14 has no such service.
"
Class {
	#name : 'EbiosRMCleTexte',
	#superclass : 'Object',
	#classInstVars : [
		'correspondances'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'accessing' }
EbiosRMCleTexte class >> correspondances [

	^ correspondances ifNil: [
		  | accentues simples |
		  accentues := 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿāăąćĉċčďēĕėęěĝğġģĥĩīĭįĵķĺļľńņňōŏőŕŗřśŝşšţťũūŭůűųŵŷźżž'.
		  simples := 'aaaaaaceeeeiiiinooooouuuuyyaaaccccdeeeeegggghiiiijklllnnnooorrrssssttuuuuuuwyzzz'.
		  correspondances := Dictionary new.
		  accentues with: simples do: [ :a :b | correspondances at: a put: b asString ].
		  correspondances
			  at: $œ put: 'oe';
			  at: $æ put: 'ae';
			  at: $’ put: '''';
			  at: (Character value: 160) put: ' ';
			  at: (Character value: 16r202F) put: ' '.
		  correspondances ]
]

{ #category : 'converting' }
EbiosRMCleTexte class >> de: aString [

	^ String streamContents: [ :flux |
		  aString asString asLowercase do: [ :c |
			  (c codePoint between: 16r300 and: 16r36F) ifFalse: [
				  flux nextPutAll: (self correspondances at: c ifAbsent: [ c asString ]) ] ] ]
]

{ #category : 'converting' }
EbiosRMCleTexte class >> trier: aCollection par: aBlock [
	"Sort in French alphabetical order on the text answered by aBlock. The sort is stable."

	^ (aCollection asArray collect: [ :each | (self cleDeTri: (aBlock value: each)) -> each ])
		  sort: [ :a :b | a key <= b key ];
		  collect: [ :paire | paire value ]
]

{ #category : 'converting' }
EbiosRMCleTexte class >> cleDeTri: aString [
	"The key to sort by: the numbers in the text count as numbers, so that R2 comes before R10, and « 3 mois » before « 12 mois » (J50)."

	| cle |
	cle := self de: aString.
	(cle anySatisfy: [ :c | c isDigit ]) ifFalse: [ ^ cle ].
	^ String streamContents: [ :flux |
		  | lecture chiffres |
		  lecture := cle readStream.
		  [ lecture atEnd ] whileFalse: [
			  chiffres := String streamContents: [ :s | [ lecture atEnd not and: [ lecture peek isDigit ] ] whileTrue: [ s nextPut: lecture next ] ].
			  chiffres ifNotEmpty: [
				  chiffres size to: 7 do: [ :i | flux nextPut: $0 ].
				  flux nextPutAll: chiffres ].
			  lecture atEnd ifFalse: [ flux nextPut: lecture next ] ] ]
]
