"
I send to a Roassal shape the events that the mouse would send, to test drags and clicks without a screen. The canvas is supposed to be at scale 1, as a new RSCanvas.
"
Class {
	#name : 'EbiosRMSourisSimulee',
	#superclass : 'Object',
	#category : 'EbiosRM-Cartographies-Tests',
	#package : 'EbiosRM-Cartographies-Tests'
}

{ #category : 'events' }
EbiosRMSourisSimulee class >> cliquer: uneForme [

	uneForme announce: (self evenement: RSMouseClick sur: uneForme)
]

{ #category : 'private' }
EbiosRMSourisSimulee class >> evenement: uneClasse sur: uneForme [

	^ uneClasse new
		  canvas: uneForme canvas;
		  shape: uneForme;
		  position: uneForme position;
		  yourself
]

{ #category : 'events' }
EbiosRMSourisSimulee class >> glisser: uneForme vers: aPoint [
	"Drag uneForme so that its centre comes to aPoint, in four steps."

	| pas |
	uneForme announce: (self evenement: RSMouseDragStart sur: uneForme).
	pas := aPoint - uneForme position / 4.
	4 timesRepeat: [
		uneForme announce: ((self evenement: RSMouseDragging sur: uneForme)
				 step: pas;
				 yourself) ].
	uneForme announce: (self evenement: RSMouseDragEnd sur: uneForme)
]
