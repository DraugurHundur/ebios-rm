"
I am the change of one attribute of one element, with the value before and the value after.
"
Class {
	#name : 'EbiosRMModification',
	#superclass : 'Object',
	#instVars : [
		'element',
		'index',
		'ancienne',
		'nouvelle'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMModification class >> element: unElement index: anInteger ancienne: a nouvelle: b [

	^ self new setElement: unElement index: anInteger ancienne: a nouvelle: b
]

{ #category : 'accessing' }
EbiosRMModification >> element [

	^ element
]

{ #category : 'actions' }
EbiosRMModification >> annuler [

	element instVarAt: index put: ancienne
]

{ #category : 'printing' }
EbiosRMModification >> printOn: aStream [

	aStream
		print: element class;
		nextPutAll: ' ';
		nextPutAll: (element class allSlots detect: [ :each | each index = index ]) name;
		nextPutAll: ' : ';
		print: ancienne;
		nextPutAll: ' -> ';
		print: nouvelle
]

{ #category : 'actions' }
EbiosRMModification >> retablir [

	element instVarAt: index put: nouvelle
]

{ #category : 'initialization' }
EbiosRMModification >> setElement: unElement index: anInteger ancienne: a nouvelle: b [

	element := unElement.
	index := anInteger.
	ancienne := a.
	nouvelle := b
]
