"
I am a Roassal view on which elements of a table can be dropped (J63).
"
Class {
	#name : 'EbiosRMGrapheVue',
	#superclass : 'SpRoassalPresenter',
	#instVars : [
		'blocDepot'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'specs' }
EbiosRMGrapheVue class >> adapterName [

	^ #EbiosRMGrapheVueAdapter
]

{ #category : 'events' }
EbiosRMGrapheVue >> deposer: desElements en: unPoint [

	blocDepot ifNotNil: [ blocDepot value: desElements value: unPoint ]
]

{ #category : 'events' }
EbiosRMGrapheVue >> whenDeposeDo: aBlock [
	"aBlock receives the elements dropped and the point of the drawing."

	blocDepot := aBlock
]
