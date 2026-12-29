"
I show a Roassal canvas that also takes what is dropped on it from a Spec table or list (J63): my block receives the elements dropped and the point of the drawing, not of the screen. Pharo has no such drop: SpRoassalPresenter accepts the block of #acceptDrop: but its adapter ignores it.
"
Class {
	#name : 'EbiosRMGrapheMorph',
	#superclass : 'RSAthensMorph',
	#instVars : [
		'blocDepot'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'dropping/grabbing' }
EbiosRMGrapheMorph >> wantsDroppedMorph: aMorph event: evt [

	^ blocDepot notNil and: [ aMorph isTransferable ]
]

{ #category : 'layout' }
EbiosRMGrapheMorph >> acceptDroppingMorph: aMorph event: evt [

	blocDepot value: aMorph passenger value: (roassalCanvas camera fromPixelToSpace: evt position - self topLeft)
]

{ #category : 'events' }
EbiosRMGrapheMorph >> whenDeposeDo: aBlock [

	blocDepot := aBlock
]
