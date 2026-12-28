"
I show a radar in a Spec window. The drawing follows the size of the window. A click on a point gives it to the block set with whenClicDo:.
"
Class {
	#name : 'EbiosRMRadarPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'vue',
		'dessin',
		'blocClic'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'layout' }
EbiosRMRadarPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: vue;
		  yourself
]

{ #category : 'accessing' }
EbiosRMRadarPresenter >> dessin [

	^ dessin
]

{ #category : 'exporting' }
EbiosRMRadarPresenter >> exporterPng: aFileReference largeur: aNumber [

	^ dessin exporterPng: aFileReference largeur: aNumber
]

{ #category : 'initialization' }
EbiosRMRadarPresenter >> initializePresenters [

	vue := self instantiate: SpRoassalPresenter
]

{ #category : 'accessing' }
EbiosRMRadarPresenter >> radar: aRadar [
	"Show aRadar, or draw again after a change of it."

	dessin := EbiosRMRadarDessin radar: aRadar.
	dessin whenClicDo: [ :point | blocClic ifNotNil: [ blocClic value: point ] ].
	vue script: [ :canvas |
		dessin dessinerDans: canvas.
		canvas when: RSExtentChangedEvent do: [ canvas zoomToFit ] for: self.
		canvas zoomToFit ]
]

{ #category : 'accessing' }
EbiosRMRadarPresenter >> vue [

	^ vue
]

{ #category : 'events' }
EbiosRMRadarPresenter >> whenClicDo: aBlock [

	blocClic := aBlock
]

{ #category : 'accessing' }
EbiosRMRadarPresenter >> effacer [
	"Show nothing: there is no radar to draw."

	dessin := nil.
	vue script: [ :canvas |  ]
]
