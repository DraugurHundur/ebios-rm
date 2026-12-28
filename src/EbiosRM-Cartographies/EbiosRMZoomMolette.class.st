"
I zoom a canvas with the mouse wheel, around the point under the mouse.

RSZoomableCanvasInteraction takes that point from the last recorded position of the mouse, which Roassal records only when its window is the top window (RSAthensMorph>>#handleMouseOver:). In the closed application under Windows it was never recorded, and every turn of the wheel failed on « nil - » (essai W1, docs/bugs-amont/011). The wheel event carries its own position: I use it.
"
Class {
	#name : 'EbiosRMZoomMolette',
	#superclass : 'RSZoomableCanvasInteraction',
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'events - processing' }
EbiosRMZoomMolette >> processEvent: evt [

	| camera facteur |
	camera := evt camera.
	facteur := evt isUp
		           ifTrue: [ 1.25 ]
		           ifFalse: [ 0.8 ].
	self class
		zoomMove: evt canvas
		pixelPosition: (camera fromSpaceToPixel: evt position)
		spacePosition: evt position
		newScale: (self scaleFor: camera scale * facteur)
		useAnimation: false
]
