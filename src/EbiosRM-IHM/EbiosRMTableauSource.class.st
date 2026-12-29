"
I compute the lines and the height of each row of an EbiosRMTableau.

The split lines are kept by text and width, because the table asks for them at each redraw.
"
Class {
	#name : 'EbiosRMTableauSource',
	#superclass : 'SpMorphicTableDataSource',
	#instVars : [
		'lignesParTexte'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMTableauSource >> cellColumn: column row: rowIndex [

	| cellule |
	cellule := FTCellMorph new.
	(EbiosRMTableauCellule on: self)
		cell: cellule;
		rowIndex: rowIndex;
		lignes: (self lignesDe: column ligne: rowIndex);
		visit: column model.
	self setHeaderColumnLazyProperties: column.
	^ cellule
]

{ #category : 'accessing' }
EbiosRMTableauSource >> hauteurDeLigne [

	^ self police height
]

{ #category : 'accessing' }
EbiosRMTableauSource >> initialize [

	super initialize.
	lignesParTexte := Dictionary new
]

{ #category : 'accessing' }
EbiosRMTableauSource >> largeurDe: column [

	^ self table container calculateColumnWidths at: (self table columns indexOf: column)
]

{ #category : 'accessing' }
EbiosRMTableauSource >> lignesDe: column ligne: rowIndex [

	| colonne texte largeur |
	colonne := column model.
	(colonne isKindOf: EbiosRMColonne) ifFalse: [ ^ #( '' ) ].
	texte := (colonne texteDe: (self elementAt: rowIndex)) , (self marqueDe: rowIndex colonne: column).
	largeur := (self largeurDe: column) - self marge max: 20.
	lignesParTexte size > 5000 ifTrue: [ lignesParTexte removeAll ].
	^ self limiter: (lignesParTexte at: { texte. largeur } ifAbsentPut: [ EbiosRMDecoupeTexte lignesDe: texte largeur: largeur police: self police ]) a: colonne lignesMaximum
]

{ #category : 'accessing' }
EbiosRMTableauSource >> marge [

	^ 12
]

{ #category : 'accessing' }
EbiosRMTableauSource >> police [

	^ StandardFonts defaultFont
]

{ #category : 'accessing' }
EbiosRMTableauSource >> rowHeight: rowIndex [

	| nombre |
	nombre := self table columns inject: 1 into: [ :max :each | max max: (self lignesDe: each ligne: rowIndex) size ].
	^ self table rowHeight rounded + (nombre - 1 * self hauteurDeLigne)
]

{ #category : 'sorting' }
EbiosRMTableauSource >> sortByColumn: aColumn [
	"After a sort, the user expects to see the first rows."

	super sortByColumn: aColumn.
	self table moveShowIndexTo: 1
]

{ #category : 'private' }
EbiosRMTableauSource >> limiter: desLignes a: unMaximum [
	"The first lines, the last one ending with « … », when the column shows unMaximum lines at most."

	(unMaximum isNil or: [ desLignes size <= unMaximum ]) ifTrue: [ ^ desLignes ].
	^ (desLignes first: unMaximum - 1) , { ((desLignes at: unMaximum) , '…') }
]

{ #category : 'private' }
EbiosRMTableauSource >> marqueDe: rowIndex colonne: column [
	"« * » after the reference of an element that a robot proposed and the user has not validated yet (J71), or in the first column of a table without references. Only on the screen: not in the text of the column, which sorts, filters and exports."

	| element etude titres |
	element := self elementAt: rowIndex.
	((element isKindOf: EbiosRMElement) and: [ element journal notNil ]) ifFalse: [ ^ '' ].
	etude := element journal racine.
	((etude isKindOf: EbiosRMEtude) and: [ etude propositions notEmpty and: [ etude estAValider: element ] ]) ifFalse: [ ^ '' ].
	titres := self table columns collect: [ :c | c model title ].
	^ (column model title = 'Réf.' or: [ (titres includes: 'Réf.') not and: [ self table columns first == column ] ]) ifTrue: [ '*' ] ifFalse: [ '' ]
]
