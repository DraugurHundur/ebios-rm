"
I place the two panes of an EbiosRMVolets: the first one is at most #largeurMaximale wide. Once the user has moved the bar, the share chosen is kept as it is.
"
Class {
	#name : 'EbiosRMVoletsDisposition',
	#superclass : 'SpMorphicPanedLayout',
	#instVars : [
		'deplacee'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMVoletsDisposition class >> largeurMaximale [

	^ 400
]

{ #category : 'accessing' }
EbiosRMVoletsDisposition >> resetPosition [
	"The user moves the bar."

	deplacee := true.
	super resetPosition
]

{ #category : 'layout' }
EbiosRMVoletsDisposition >> widthPositionIn: aPoint [

	| largeur |
	largeur := super widthPositionIn: aPoint.
	^ deplacee = true
		  ifTrue: [ largeur ]
		  ifFalse: [ largeur min: self class largeurMaximale ]
]
