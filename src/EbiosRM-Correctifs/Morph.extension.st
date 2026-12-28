Extension { #name : 'Morph' }

{ #category : '*EbiosRM-Correctifs' }
Morph >> position: aPoint [
	"Change the position of this morph and all of its submorphs.
	Correction (bugs-amont/016): the area to redraw was taken from #fullBounds, which lays out again a subtree whose layout is invalid. A text field invalidates its owners while they lay it out; each owner moved by its own owner then laid out its whole subtree again, at a cost that doubled with each level of boxes (32 785 layouts of one field and 16 s to show a list in a notebook tab, J26), and #fullBounds could even answer nil (pharo-project/pharo#12502). An invalid layout will be computed, and its area redrawn, anyway: #bounds is enough here."

	| delta box |
	delta := aPoint asNonFractionalPoint - bounds topLeft.
	(delta x = 0 and: [ delta y = 0 ]) ifTrue: [ ^ self ].
	"Null change"
	box := fullBounds ifNil: [ bounds ].
	(delta dotProduct: delta) > 100
		ifTrue: [ "e.g., more than 10 pixels moved"
			self invalidRect: box.
			self invalidRect: (box translateBy: delta) ]
		ifFalse: [ self invalidRect: (box merge: (box translateBy: delta)) ].
	self privateFullMoveBy: delta.
	owner ifNotNil: [ owner layoutChanged ]
]

{ #category : '*EbiosRM-Correctifs' }
Morph >> layoutInBounds: cellBounds [
	"Layout specific. Apply the given bounds to the receiver after being layed out in its owner.
	Correction (bugs-amont/025): the last step aligned the centres, which Rectangle>>#center rounds down. When my old position had a half pixel and the width of the cell was odd, I went one pixel too far to the left, and each box in a box one more: the first letters of the page « Options » were cut (W4b). When I fill the cell, there is nothing to align."

	| box aSymbol |
	cellBounds = self bounds ifTrue: [ ^ self ]. "already up to date. Fixed here to use bounds rather than fullBounds for the check."
	cellBounds extent = self bounds extent "nice fit. Fixed here to use bounds rather than fullBounds for the check."
		ifTrue: [ ^ self position: cellBounds origin ].
	box := bounds.
	self hResizing == #shrinkWrap ifTrue: [ box := box origin extent: self minExtent x @ box height ].
	self vResizing == #shrinkWrap ifTrue: [ box := box origin extent: box width @ self minExtent y ].
	"match #spaceFill constraints"
	self hResizing == #spaceFill ifTrue: [ box := box origin extent: cellBounds width @ box height ].
	self vResizing == #spaceFill ifTrue: [ box := box origin extent: box width @ cellBounds height ].
	box extent = cellBounds extent ifTrue: [ ^ self bounds: cellBounds ].
	"align accordingly"
	aSymbol := (owner ifNil: [ self ]) cellPositioning.
	box := box align: (box perform: aSymbol) with: (cellBounds perform: aSymbol).
	"and install new bounds"
	self bounds: box
]
