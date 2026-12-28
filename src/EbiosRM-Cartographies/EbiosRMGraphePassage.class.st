"
I am a point where a long link of an attack graph passes through a column of the layout. The link reserves my place in the column: it never runs through an action.
"
Class {
	#name : 'EbiosRMGraphePassage',
	#superclass : 'Object',
	#instVars : [
		'arc'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'instance creation' }
EbiosRMGraphePassage class >> arc: anAssociation [

	^ self new
		  setArc: anAssociation;
		  yourself
]

{ #category : 'accessing' }
EbiosRMGraphePassage >> arc [

	^ arc
]

{ #category : 'initialization' }
EbiosRMGraphePassage >> setArc: anAssociation [

	arc := anAssociation
]
