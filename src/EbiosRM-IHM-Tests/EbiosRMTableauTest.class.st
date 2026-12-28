"
I test the table with rows of different heights, on its real widget but without opening a window.
"
Class {
	#name : 'EbiosRMTableauTest',
	#superclass : 'TestCase',
	#instVars : [
		'tableau',
		'widget'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'helpers' }
EbiosRMTableauTest >> lignesEntieres [
	"Indexes of the rows entirely drawn, from the geometry of the widget."

	| conteneur |
	conteneur := widget container.
	conteneur drawRowsOn: nil.
	^ conteneur exposedRows keys select: [ :i | (conteneur exposedRows at: i) height >= (widget dataSource rowHeight: i) ]
]

{ #category : 'running' }
EbiosRMTableauTest >> setUp [

	super setUp.
	tableau := EbiosRMTableau new.
	tableau
		addColumn: ((EbiosRMColonne title: 'N°' evaluated: #first)
				 formatted: #asString;
				 width: 50;
				 yourself);
		addColumn: (EbiosRMColonne title: 'Texte' evaluated: #second);
		items: ((1 to: 100) collect: [ :i |
				 {
					 i.
					 (i \\ 3 = 0
						  ifTrue: [ 'Interruption pendant plus d''une semaine, avec rupture d''approvisionnement des clients et des partenaires' ]
						  ifFalse: [ 'Court' ]) } ]).
	widget := tableau build.
	widget bounds: (0 @ 0 extent: 350 @ 300)
]

{ #category : 'tests' }
EbiosRMTableauTest >> testDerniereLigneEntierementVisible [

	widget verticalScrollBarValue: 1.0.
	self assert: (self lignesEntieres includes: 100)
]

{ #category : 'tests' }
EbiosRMTableauTest >> testHauteurSelonLeTexte [

	self assert: (widget dataSource rowHeight: 3) > (widget dataSource rowHeight: 1)
]

{ #category : 'tests' }
EbiosRMTableauTest >> testListeRaccourcieResteVisible [
	"The table was scrolled to the end, then filtered."

	widget verticalScrollBarValue: 1.0.
	tableau items: (tableau items first: 2).
	self assert: (self lignesEntieres includesAll: #( 1 2 ))
]

{ #category : 'tests' }
EbiosRMTableauTest >> testSelectionToujoursVisible [

	#( 50 3 99 100 1 ) do: [ :i |
		widget selectIndex: i.
		widget ensureVisibleFirstSelection.
		self assert: (self lignesEntieres includes: i) ]
]

{ #category : 'tests' }
EbiosRMTableauTest >> testTriDesNombresEtDesTextes [

	| colonne |
	colonne := EbiosRMColonne title: 'X' evaluated: [ :each | each ].
	self assert: (#( 10 9 nil 100 ) sorted: colonne sortFunction) asArray equals: #( nil 9 10 100 ).
	self assert: (#( 'zone' 'Étude' 'eau' ) sorted: colonne sortFunction) asArray equals: #( 'eau' 'Étude' 'zone' )
]

{ #category : 'tests' }
EbiosRMTableauTest >> testColonnesDansUnTableauEtroit [
	"W3: the last columns had no width at all when the others filled the table."

	| larges largeurs disponible |
	tableau columns: (#( 35 200 130 75 120 80 nil ) collect: [ :largeur |
			 | colonne |
			 colonne := EbiosRMColonne title: 'X' evaluated: #second.
			 largeur ifNotNil: [ colonne width: largeur ].
			 colonne ]).
	widget bounds: (0 @ 0 extent: 1200 @ 300).
	larges := widget container calculateColumnWidths.
	self assert: (larges first: 6) asArray equals: #( 35 200 130 75 120 80 ).
	#( 600 300 ) do: [ :largeur |
		widget bounds: (0 @ 0 extent: largeur @ 300).
		largeurs := widget container calculateColumnWidths.
		disponible := largeur - widget verticalScrollBarWidth.
		self assert: (largeurs allSatisfy: [ :each | each >= 10 ]).
		self assert: largeurs sum <= disponible.
		self assert: largeurs sum > (disponible - 10) ].
	widget bounds: (0 @ 0 extent: 600 @ 300).
	self assert: widget container calculateColumnWidths first equals: 35
]

{ #category : 'tests' }
EbiosRMTableauTest >> testPasDeRechercheEnTapant [
	"Found while checking W3: letters typed on a row opened the search field of Pharo under the table."

	self deny: tableau isSearchEnabled.
	self assert: ((widget instVarNamed: #function) isKindOf: FTNilFunction)
]

{ #category : 'tests' }
EbiosRMTableauTest >> testColonneInsecable [
	"W4: « 30/06/2027 » was cut in two, « 30/06/202 » and « 7 ». Its column is not reduced with the others."

	| colonnes largeurs |
	colonnes := #( 35 200 130 75 88 80 ) collect: [ :largeur | (EbiosRMColonne title: 'X' evaluated: #second) width: largeur; yourself ].
	(colonnes at: 5) beInsecable.
	tableau columns: colonnes.
	widget bounds: (0 @ 0 extent: 500 @ 300).
	largeurs := widget container calculateColumnWidths.
	self assert: (largeurs at: 5) equals: 88.
	self assert: (largeurs at: 2) < 200.
	self assert: largeurs sum <= (500 - widget verticalScrollBarWidth).
	"A late date is bold."
	self assert: ((StandardFonts listFont emphasized: 1) widthOfString: '30/06/2027') + widget dataSource marge <= 88
]
