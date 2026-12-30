"
I am a table column whose text is wrapped to the width of the column, and sorted as a French reader expects.

Numbers are sorted as numbers, texts without case nor accents, and missing values come first. Give me the raw value with #evaluated: and its text with #formatted:, or a key with #triPar: (the rank of a status, a deadline in months or as a date, J50).
An editable column (#beEditable) shows its #indication: in grey in an empty cell, to tell what to type there. With #modifiableSi:, only the rows for which the block answers true can be edited; the others show their text alone.
A column may show an icon in each cell (#icone:, a check box for instance), and do an action when a cell is clicked (#auClic:) instead of editing it; in an EbiosRMTableau, the space bar does the action of the column marked #aussiParEspace on the selected rows (J28).
In an EbiosRMListe, a filterable column offers the texts of its cells as criteria; with #valeursFiltre:, a row gives several values instead, one criterion each (the business assets of a supporting asset).
With a rule (#regle:, EbiosRMRegleSaisie), the action given to #onAcceptEdition: receives the value of the rule. A refused input stays in its cell, framed in red with the message as help, until it is corrected or cancelled with Escape (EbiosRMTableau>>#refusDe:colonne:, J21). #verifier: adds a check that depends on the row, after the rule: the predecessors of an action refuse a cycle (J42).
With #teinterSaisie, the cells that can be edited have a pale yellow background: a page that mixes what is typed there and what comes from the rest of the study tells them apart (W6). #aide: explains the column, in the balloon of its header.
"
Class {
	#name : 'EbiosRMColonne',
	#superclass : 'SpStringTableColumn',
	#instVars : [
		'indication',
		'modifiable',
		'clesDeTri',
		'regle',
		'valeursFiltre',
		'icone',
		'actionClic',
		'parEspace',
		'sansTri',
		'verification',
		'triPar',
		'lignesMaximum',
		'indicationPar',
		'largeurLibre',
		'insecable',
		'aide'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'sorting' }
EbiosRMColonne >> comparer: a avec: b [
	"Answer -1, 0 or 1."

	| x y |
	x := self cleDeTri: a.
	y := self cleDeTri: b.
	x first = y first ifFalse: [ ^ (x first - y first) sign ].
	x second = y second ifTrue: [ ^ 0 ].
	^ x second < y second ifTrue: [ -1 ] ifFalse: [ 1 ]
]

{ #category : 'sorting' }
EbiosRMColonne >> cleDeTri: anObject [
	"The key of a text is kept while the value is the same: a sort compares each row many times (1 000 rows: 318 ms without, J21)."

	| valeur |
	valeur := triPar ifNil: [ self evaluateObject: anObject ] ifNotNil: [ triPar value: anObject ].
	valeur ifNil: [ ^ #( 0 0 ) ].
	valeur isNumber ifTrue: [ ^ { 1. valeur } ].
	clesDeTri ifNil: [ clesDeTri := IdentityDictionary new ].
	clesDeTri size > 20000 ifTrue: [ clesDeTri removeAll ].
	^ (clesDeTri at: anObject ifAbsent: [ nil ])
		  ifNotNil: [ :paire | paire key = valeur ifTrue: [ paire value ] ifFalse: [ self memoriserCle: valeur pour: anObject ] ]
		  ifNil: [ self memoriserCle: valeur pour: anObject ]
]

{ #category : 'sorting' }
EbiosRMColonne >> memoriserCle: uneValeur pour: anObject [

	| cle |
	cle := { 2. (EbiosRMCleTexte cleDeTri: uneValeur asString) }.
	clesDeTri at: anObject put: uneValeur copy -> cle.
	^ cle
]

{ #category : 'sorting' }
EbiosRMColonne >> sortFunction [

	sansTri = true ifTrue: [ ^ nil ].
	^ sortFunction ifNil: [ [ :a :b | self comparer: a avec: b ] asSortFunction ]
]

{ #category : 'sorting' }
EbiosRMColonne >> sansTri [
	"A click on my title does not sort the rows: in a table whose order means something (a baseline followed by its requirements, J28)."

	sansTri := true
]

{ #category : 'accessing' }
EbiosRMColonne >> texteDe: anObject [

	^ (self readObject: anObject) ifNil: [ '' ] ifNotNil: [ :valeur | valeur asString ]
]

{ #category : 'accessing' }
EbiosRMColonne >> indication [

	^ indication
]

{ #category : 'accessing' }
EbiosRMColonne >> indication: aString [
	"Text shown in grey in an empty editable cell."

	indication := aString
]

{ #category : 'testing' }
EbiosRMColonne >> estModifiablePour: anObject [

	^ self isEditable and: [ modifiable isNil or: [ modifiable value: anObject ] ]
]

{ #category : 'accessing' }
EbiosRMColonne >> aide [
	"The balloon of my header: my whole title, that a narrow column cuts (W6), and what I am when it is told."

	^ aide ifNil: [ self title ] ifNotNil: [ self title , ' : ' , aide ]
]

{ #category : 'accessing' }
EbiosRMColonne >> aide: unTexte [

	aide := unTexte
]

{ #category : 'accessing' }
EbiosRMColonne class >> couleurDeSaisie [

	^ Color r: 1.0 g: 0.97 b: 0.80
]

{ #category : 'accessing' }
EbiosRMColonne >> teinterSaisie [

	self displayBackgroundColor: [ :x | (self estModifiablePour: x) ifTrue: [ self class couleurDeSaisie ] ifFalse: [ nil ] ]
]

{ #category : 'accessing' }
EbiosRMColonne >> modifiableSi: aBlock [
	"aBlock receives a row and answers whether its cell can be edited."

	modifiable := aBlock
]

{ #category : 'editing' }
EbiosRMColonne >> accepter: unTexte pour: unElement dans: unTableau [
	"Enter was typed in a cell. Check the text with the rule; if it is accepted, end the edition and give the value to the action of the column. Answer whether it was accepted."

	| valeur |
	valeur := [
	          | v |
	          v := regle ifNil: [ unTexte ] ifNotNil: [ regle analyser: unTexte ].
	          verification ifNotNil: [ :bloc | bloc value: unElement value: v ].
	          v ]
		          on: EbiosRMSaisieInvalide
		          do: [ :e |
			          unTableau refuser: unTexte message: e messageText pour: unElement colonne: self.
			          ^ false ].
	unTableau oublierRefusDe: unElement colonne: self.
	unTableau finirEdition.
	acceptAction ifNotNil: [ :action | action cull: unElement cull: valeur ].
	^ true
]

{ #category : 'accessing' }
EbiosRMColonne >> regle [

	^ regle
]

{ #category : 'accessing' }
EbiosRMColonne >> regle: uneRegle [
	"The rule of the inputs in the cells; its model is the indication of an empty cell."

	regle := uneRegle.
	(indication isNil and: [ uneRegle modele notEmpty ]) ifTrue: [ indication := uneRegle modele ]
]

{ #category : 'instance creation' }
EbiosRMColonne class >> title: unTitre evaluation: unNom [
	"A column of a value computed or forced (EbiosRMEvaluation, J22): « G4 (forcée) » in orange and bold, the explanation in the help of the row."

	^ (self title: unTitre evaluated: [ :element | (element evaluation: unNom) texte ])
		  displayColor: [ :element |
			  (element evaluation: unNom) estForcee
				  ifTrue: [ EbiosRMChampEvalue couleurForcee ]
				  ifFalse: [ nil ] ];
		  displayBold: [ :element | (element evaluation: unNom) estForcee ];
		  yourself
]

{ #category : 'filtering' }
EbiosRMColonne >> valeurFiltreDe: anObject [
	"Answer the value of anObject for a criterion of an EbiosRMListe: its text, or an Array of several texts (EbiosRMFiltre)."

	^ valeursFiltre
		  ifNil: [ self texteDe: anObject ]
		  ifNotNil: [ (valeursFiltre value: anObject) asArray ]
]

{ #category : 'filtering' }
EbiosRMColonne >> valeursFiltre: aBlock [
	"aBlock receives a row and answers the texts of its values for the criterion of the column."

	valeursFiltre := aBlock
]

{ #category : 'filtering' }
EbiosRMColonne >> valeursFiltreDe: anObject [
	"Answer the texts that anObject offers to the criterion of the column."

	| valeur |
	valeur := self valeurFiltreDe: anObject.
	^ valeur isArray
		  ifTrue: [ valeur ]
		  ifFalse: [ { valeur } ]
]

{ #category : 'clicking' }
EbiosRMColonne >> actionClic [

	^ actionClic
]

{ #category : 'clicking' }
EbiosRMColonne >> auClic: aBlock [
	"aBlock receives the row whose cell is clicked."

	actionClic := aBlock
]

{ #category : 'clicking' }
EbiosRMColonne >> cliquer: anObject [
	"Answer whether the column did something."

	actionClic ifNil: [ ^ false ].
	actionClic value: anObject.
	^ true
]

{ #category : 'accessing' }
EbiosRMColonne >> icone: aBlock [
	"aBlock receives a row and answers a Form shown before the text of the cell, or nil."

	icone := aBlock
]

{ #category : 'accessing' }
EbiosRMColonne >> iconeDe: anObject [

	^ icone ifNotNil: [ icone value: anObject ]
]

{ #category : 'clicking' }
EbiosRMColonne >> aussiParEspace [
	"The space bar does my click action on the selected rows of the table (a check box)."

	parEspace := true
]

{ #category : 'clicking' }
EbiosRMColonne >> estParEspace [

	^ parEspace = true and: [ actionClic notNil ]
]

{ #category : 'editing' }
EbiosRMColonne >> verifier: aBlock [
	"aBlock receives the row and the value of the rule, and signals EbiosRMSaisieInvalide to refuse it."

	verification := aBlock
]

{ #category : 'sorting' }
EbiosRMColonne >> triPar: aBlock [
	"aBlock receives a row and answers what to sort it by, a number, a text or nil, when my text is not enough."

	triPar := aBlock
]

{ #category : 'accessing' }
EbiosRMColonne >> lignesMaximum [

	^ lignesMaximum
]

{ #category : 'accessing' }
EbiosRMColonne >> lignesMaximum: unEntier [
	"Show unEntier lines of the text at most, the whole text being the help of the cell: a long description hid the rows below it."

	lignesMaximum := unEntier
]

{ #category : 'accessing' }
EbiosRMColonne >> indicationPar: aBlock [
	"aBlock receives a row and answers its indication, when the rows do not expect the same thing (the sheet of a residual risk, J52)."

	indicationPar := aBlock
]

{ #category : 'accessing' }
EbiosRMColonne >> indicationPour: anObject [

	^ indicationPar ifNil: [ indication ] ifNotNil: [ indicationPar value: anObject ]
]

{ #category : 'accessing' }
EbiosRMColonne >> largeurLibre [
	"What a column without width asks for when the table is too narrow for all of them (EbiosRMTableauConteneur)."

	^ largeurLibre ifNil: [ EbiosRMTableauConteneur largeurMinimaleLibre ]
]

{ #category : 'accessing' }
EbiosRMColonne >> largeurLibre: unEntier [
	"For a column without width that holds the main text of the table."

	largeurLibre := unEntier
]

{ #category : 'accessing' }
EbiosRMColonne >> beInsecable [
	"My text, such as a date, must stay on one line: in a table too narrow, the other columns are reduced before me (W4)."

	insecable := true
]

{ #category : 'testing' }
EbiosRMColonne >> estInsecable [

	^ insecable == true
]
