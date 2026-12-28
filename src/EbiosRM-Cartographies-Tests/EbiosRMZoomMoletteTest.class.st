"
Essai W1: the wheel zoom of Roassal failed when the position of the mouse had not been recorded.
"
Class {
	#name : 'EbiosRMZoomMoletteTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Cartographies-Tests',
	#package : 'EbiosRM-Cartographies-Tests'
}

{ #category : 'private' }
EbiosRMZoomMoletteTest >> molette: aCharacter sur: aCanvas [

	^ RSMouseWheelEvent new
		  canvas: aCanvas;
		  direction: aCharacter;
		  position: 20 @ 10;
		  yourself
]

{ #category : 'tests' }
EbiosRMZoomMoletteTest >> testSansPositionDeLaSouris [
	"No mouse position recorded, as in the closed application under Windows: Roassal fails, I zoom around the point under the wheel."

	| canvas pixel |
	canvas := RSCanvas new.
	canvas add: (RSBox new size: 100).
	self should: [ RSZoomableCanvasInteraction new processEvent: (self molette: Character arrowUp sur: canvas) ] raise: Error.
	canvas := RSCanvas new.
	canvas add: (RSBox new size: 100).
	pixel := canvas camera fromSpaceToPixel: 20 @ 10.
	EbiosRMZoomMolette new processEvent: (self molette: Character arrowUp sur: canvas).
	self assert: canvas camera scale equals: 1.25.
	self assert: (canvas camera fromSpaceToPixel: 20 @ 10) equals: pixel.
	EbiosRMZoomMolette new processEvent: (self molette: Character arrowDown sur: canvas).
	self assert: (canvas camera scale closeTo: 1.0)
]
