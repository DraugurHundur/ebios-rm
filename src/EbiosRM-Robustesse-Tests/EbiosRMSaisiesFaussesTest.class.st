"
I type wrong input in every editable column of every page of the example (J55): an empty text, a word for a number, a date that does not exist, a reference to nothing, a very long text, markup, an emoji… Whatever the page does with it, refuse or keep it as text:

- nothing breaks, neither the entry nor the export of the page;
- a reference to nothing never enters the study;
- the study kept is written and read back the same;
- one undo brings back the study as it was.

What is valid value by value but not as a whole is for EbiosRMCoherenceEtudeTest and EbiosRMCoherenceModeTest.
"
Class {
	#name : 'EbiosRMSaisiesFaussesTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'etude',
		'format',
		'page',
		'colonnesEssayees'
	],
	#category : 'EbiosRM-Robustesse-Tests',
	#package : 'EbiosRM-Robustesse-Tests'
}

{ #category : 'private' }
EbiosRMSaisiesFaussesTest >> essayer: uneColonne dans: unTableau [

	| avant cible ou |
	cible := unTableau items detect: [ :e | uneColonne estModifiablePour: e ] ifNone: [ ^ self ].
	colonnesEssayees := colonnesEssayees + 1.
	avant := format texteDe: etude.
	self saisies do: [ :texte |
		| apres position |
		ou := page code , ', ' , uneColonne title , ', ' , (texte truncateTo: 20).
		position := etude journal position.
		uneColonne accepter: texte pour: cible dans: unTableau.
		etude journal position == position ifFalse: [
			apres := format texteDe: etude.
			uneColonne texteDe: cible.
			page contenusExport do: [ :c | (c formats includes: #csv) ifTrue: [ c lignesCsv ] ].
			self assert: (format texteDe: (format etudeDepuis: apres)) = apres description: ou.
			etude journal annuler.
			self assert: (format texteDe: etude) = avant description: ou ].
		cible := (unTableau items identityIncludes: cible) ifTrue: [ cible ] ifFalse: [ unTableau items detect: [ :e | uneColonne estModifiablePour: e ] ] ]
]

{ #category : 'private' }
EbiosRMSaisiesFaussesTest >> essayerPage: unCode [

	page := EbiosRMPage pour: unCode session: (EbiosRMSession etude: etude format: format fichier: nil).
	[ self tableaux do: [ :t | (t columns select: [ :c | (c isKindOf: EbiosRMColonne) and: [ c isEditable ] ]) do: [ :c | self essayer: c dans: t ] ] ] ensure: [ page liberer ]
]

{ #category : 'private' }
EbiosRMSaisiesFaussesTest >> essayerAtelier: unNumero auMoins: unNombre [

	(EbiosRMProcessus activitesDeLAtelier: unNumero) do: [ :code | self essayerPage: code ].
	"The tables are found through the variables of the pages: this says that they still are."
	self assert: colonnesEssayees >= unNombre
]

{ #category : 'private' }
EbiosRMSaisiesFaussesTest >> saisies [

	^ {
		  ''.
		  'abc'.
		  '-1'.
		  '999'.
		  '31/02/2027'.
		  'R99'.
		  '1, 99'.
		  'É <b>&"'';|'.
		  (String new: 2000 withAll: $x).
		  ('a' , String cr , 'b' , String tab , 'c').
		  ('x' , (Character value: 16r1F600) asString) }
]

{ #category : 'running' }
EbiosRMSaisiesFaussesTest >> setUp [

	super setUp.
	EbiosRMPreferences oublier.
	colonnesEssayees := 0.
	etude := EbiosRMExempleBiotech atelier5.
	format := EbiosRMFormatEtude new
]

{ #category : 'private' }
EbiosRMSaisiesFaussesTest >> tableaux [
	"Every table of the page, those of the tabs not yet shown too: through the variables of the presenters."

	| vus aVoir tables |
	vus := IdentitySet new.
	tables := OrderedCollection new.
	aVoir := OrderedCollection with: page.
	[ aVoir isEmpty ] whileFalse: [
		| presenter |
		presenter := aVoir removeFirst.
		(vus includes: presenter) ifFalse: [
			vus add: presenter.
			(presenter isKindOf: EbiosRMTableau) ifTrue: [ tables add: presenter ].
			presenter class allInstVarNames do: [ :nom |
				| valeur |
				valeur := presenter instVarNamed: nom.
				((valeur isKindOf: SpAbstractPresenter) and: [ valeur ~~ presenter owner ]) ifTrue: [ aVoir add: valeur ] ] ] ].
	^ tables
]

{ #category : 'tests' }
EbiosRMSaisiesFaussesTest >> testAtelier1 [

	self essayerAtelier: 1 auMoins: 30
]

{ #category : 'tests' }
EbiosRMSaisiesFaussesTest >> testAtelier2 [

	self essayerAtelier: 2 auMoins: 15
]

{ #category : 'tests' }
EbiosRMSaisiesFaussesTest >> testAtelier3 [

	self essayerAtelier: 3 auMoins: 25
]

{ #category : 'tests' }
EbiosRMSaisiesFaussesTest >> testAtelier4 [

	self essayerAtelier: 4 auMoins: 30
]

{ #category : 'tests' }
EbiosRMSaisiesFaussesTest >> testAtelier5 [

	self essayerAtelier: 5 auMoins: 14
]

{ #category : 'accessing' }
EbiosRMSaisiesFaussesTest >> defaultTimeLimit [
	"Hundreds of entries, each written, read back and undone."

	^ 2 minutes
]
