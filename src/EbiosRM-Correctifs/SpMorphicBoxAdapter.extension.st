Extension { #name : 'SpMorphicBoxAdapter' }

{ #category : '*EbiosRM-Correctifs' }
SpMorphicBoxAdapter >> hasFixedSize: aPanel [
	"Compare along my direction only, see #setFixedWidth:toMorph:."

	| props min max |
	props := aPanel layoutProperties ifNil: [ ^ false ].
	min := (props minCellSize ifNil: [ ^ false ]) asPoint.
	max := props maxCellSize asPoint.
	^ layout isVertical
		  ifTrue: [ min y = max y ]
		  ifFalse: [ min x = max x ]
]

{ #category : '*EbiosRM-Correctifs' }
SpMorphicBoxAdapter >> setFixedHeight: aNumber toMorph: aMorph [
	"A number given as cell size applies to both dimensions: the content became as wide as high."

	aMorph
		minCellSize: 0 @ aNumber;
		maxCellSize: SmallInteger maxVal @ aNumber;
		height: aNumber
]

{ #category : '*EbiosRM-Correctifs' }
SpMorphicBoxAdapter >> setFixedWidth: aNumber toMorph: aMorph [
	"A number given as cell size applies to both dimensions: the label of a button 100 pixels wide was drawn under a button 28 pixels high."

	aMorph
		minCellSize: aNumber @ 0;
		maxCellSize: aNumber @ SmallInteger maxVal;
		width: aNumber
]
