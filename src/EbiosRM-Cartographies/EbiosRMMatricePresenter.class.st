"
I show a risk matrix in a Spec window. The drawing follows the size of the window.

A click on a risk gives its point to the block set with whenClicDo:. If a block is set with whenDeplacerDo:, the risks can be dragged to another cell; the block receives the point, the severity and the likelihood. Give me the matrix again, built from the changed model, to show the change.
"
Class {
	#name : 'EbiosRMMatricePresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'vue',
		'dessin',
		'selection',
		'blocClic',
		'blocDeplacer',
		'blocCase',
		'deplacable'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'layout' }
EbiosRMMatricePresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: vue;
		  yourself
]

{ #category : 'accessing' }
EbiosRMMatricePresenter >> dessin [

	^ dessin
]

{ #category : 'exporting' }
EbiosRMMatricePresenter >> exporterPng: aFileReference largeur: aNumber [

	^ dessin exporterPng: aFileReference largeur: aNumber
]

{ #category : 'accessing' }
EbiosRMMatricePresenter >> deplacable: aBoolean [
	"Whether the risks can be dragged, from the next #matrice: on: the drawing says so only then (W6)."

	deplacable := aBoolean
]

{ #category : 'initialization' }
EbiosRMMatricePresenter >> initializePresenters [

	vue := self instantiate: SpRoassalPresenter
]

{ #category : 'accessing' }
EbiosRMMatricePresenter >> matrice: uneMatrice [
	"Show uneMatrice, or draw again after a change of the model."

	dessin := EbiosRMMatriceDessin matrice: uneMatrice.
	dessin whenClicDo: [ :point | blocClic ifNotNil: [ blocClic value: point ] ].
	(blocDeplacer notNil and: [ deplacable ~= false ]) ifTrue: [
		dessin whenDeplacerDo: [ :point :g :v | blocDeplacer value: point value: g value: v ] ].
	blocCase ifNotNil: [ dessin whenCaseDo: [ :g :v | blocCase value: g value: v ] ].
	dessin selectionner: selection.
	vue script: [ :canvas |
		dessin dessinerDans: canvas.
		canvas when: RSExtentChangedEvent do: [ canvas zoomToFit ] for: self.
		canvas zoomToFit ]
]

{ #category : 'accessing' }
EbiosRMMatricePresenter >> selectionner: unObjet [
	"Frame the risk whose object is unObjet, now and after the next drawings."

	selection := unObjet.
	dessin ifNotNil: [ dessin selectionner: unObjet ]
]

{ #category : 'accessing' }
EbiosRMMatricePresenter >> vue [

	^ vue
]

{ #category : 'events' }
EbiosRMMatricePresenter >> whenClicDo: aBlock [

	blocClic := aBlock
]

{ #category : 'events' }
EbiosRMMatricePresenter >> whenDeplacerDo: aBlock [
	"Call before #matrice:."

	blocDeplacer := aBlock
]

{ #category : 'events' }
EbiosRMMatricePresenter >> whenCaseDo: aBlock [
	"Call before #matrice:. aBlock receives the severity and the likelihood of the cell clicked."

	blocCase := aBlock
]
