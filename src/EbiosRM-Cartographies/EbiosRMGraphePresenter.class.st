"
I show an attack graph in a Spec window. The drawing follows the size of the window.

A click on an action gives its node to the block set with whenClicDo:. Give me the graph again after a change of the model, to show the change.

An attack graph is wide: fitted to the window, its texts would be too small to read. I show it at a readable scale from its left side; the mouse wheel zooms, a drag moves the view, and #voirTout fits the whole graph. When the graph is given again after a change, the view stays where the user put it; #rendreVisible: brings an action into view.
"
Class {
	#name : 'EbiosRMGraphePresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'vue',
		'dessin',
		'selection',
		'blocClic',
		'toutVoir',
		'cadrage',
		'aMontrer',
		'differe',
		'demande',
		'occupe',
		'empreinte'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'private' }
EbiosRMGraphePresenter >> cadrer: aCanvas [

	| cadre echelle |
	aCanvas extent x < 10 ifTrue: [ ^ self ].
	cadrage := nil.
	aCanvas zoomToFit.
	(toutVoir or: [ aCanvas camera scale >= self class echelleLisible ]) ifTrue: [ ^ self ].
	cadre := aCanvas encompassingRectangle expandBy: 10.
	echelle := self class echelleLisible.
	aCanvas camera scale: echelle.
	"The camera takes its position in pixels: #positionFromSpace: converts the point of the drawing to show at the centre."
	aCanvas camera translateTo: (aCanvas camera positionFromSpace: (cadre left + (aCanvas extent x / 2 / echelle))
			 @ ((cadre top + (aCanvas extent y / 2 / echelle)) min: cadre center y)).
	aCanvas signalUpdate
]

{ #category : 'layout' }
EbiosRMGraphePresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: vue;
		  yourself
]

{ #category : 'constants' }
EbiosRMGraphePresenter class >> echelleLisible [
	"Below this scale, the texts of the boxes, in 9 points, are no longer readable."

	^ 0.9
]

{ #category : 'accessing' }
EbiosRMGraphePresenter >> dessin [

	^ dessin
]

{ #category : 'exporting' }
EbiosRMGraphePresenter >> exporterPng: aFileReference largeur: aNumber [

	^ dessin exporterPng: aFileReference largeur: aNumber
]

{ #category : 'initialization' }
EbiosRMGraphePresenter >> initializePresenters [

	toutVoir := false.
	vue := self instantiate: SpRoassalPresenter
]

{ #category : 'accessing' }
EbiosRMGraphePresenter >> graphe: unGraphe [
	"Show unGraphe, or draw again after a change of the model. Nothing to draw when the graph is the same: most changes of a study do not touch it, and a drawing takes a tenth of a second or more (J56)."

	| nouvelle |
	"The view of the user is kept as its scale and the point of the drawing at its top left corner: the camera of Roassal is centred, so keeping its position moves that corner when the size of the canvas changes (essai W1b)."
	"Only a canvas on the screen has a view of the user; in a tab hidden since, the last view known stays. #currentCanvas, never #canvas: before the view is opened, #canvas makes an empty one, which the view then shows instead of drawing the graph (J48)."
	(dessin notNil and: [ self estAffiche and: [ vue currentCanvas extent x > 10 ] ]) ifTrue: [
		cadrage := vue currentCanvas camera scale -> (vue currentCanvas camera fromPixelToSpace: 0 @ 0) ].
	nouvelle := unGraphe empreinte.
	(dessin notNil and: [ empreinte = nouvelle ]) ifTrue: [ ^ self ].
	empreinte := nouvelle.
	dessin := EbiosRMGrapheDessin graphe: unGraphe.
	dessin whenClicDo: [ :noeud | blocClic ifNotNil: [ blocClic value: noeud ] ].
	dessin selectionner: selection.
	self tracer
]

{ #category : 'private' }
EbiosRMGraphePresenter >> montrerDessin [
	"Draw in the view."

	vue script: [ :canvas |
		dessin dessinerDans: canvas.
		canvas
			addInteraction: RSDraggableCanvasInteraction new;
			addInteraction: EbiosRMZoomMolette new;
			addInteraction: RSScrollBarsCanvasInteraction new.
		"A new canvas gets its size only once shown. Without a view of the user, it is framed then; with one, the top left corner stays where it was."
		canvas when: RSExtentChangedEvent do: [ :evt | self taille: canvas changeeDe: evt oldExtent ] for: self.
		cadrage
			ifNil: [ self cadrer: canvas ]
			ifNotNil: [
				canvas camera scale: cadrage key.
				self placer: canvas coin: cadrage value ].
		self completer: canvas ].
	(differe == true and: [ aMontrer notNil ]) ifTrue: [ self rendreVisible: aMontrer ]
]

{ #category : 'private' }
EbiosRMGraphePresenter >> placer: aCanvas coin: unPoint [
	"Show unPoint of the drawing at the top left corner of aCanvas, at the current scale."

	aCanvas camera translateTo: (aCanvas camera positionFromSpace: unPoint + (aCanvas extent / 2 / aCanvas camera scale)).
	aCanvas signalUpdate
]

{ #category : 'private' }
EbiosRMGraphePresenter >> taille: aCanvas changeeDe: ancienneTaille [

	| coin |
	(cadrage isNil or: [ aCanvas extent x < 10 ])
		ifTrue: [ self cadrer: aCanvas ]
		ifFalse: [
			"The point at the centre does not move: the corner is found from the former size."
			coin := (aCanvas camera fromPixelToSpace: aCanvas extent / 2) - ((ancienneTaille ifNil: [ 0 @ 0 ]) / 2 / aCanvas camera scale).
			self placer: aCanvas coin: coin ].
	aMontrer ifNotNil: [ :objet | self rendreVisible: objet ]
]

{ #category : 'accessing' }
EbiosRMGraphePresenter >> selectionner: unObjet [
	"Frame the node whose object is unObjet, now and after the next drawings."

	selection := unObjet.
	dessin ifNotNil: [ dessin selectionner: unObjet ]
]

{ #category : 'accessing' }
EbiosRMGraphePresenter >> vue [

	^ vue
]

{ #category : 'events' }
EbiosRMGraphePresenter >> whenClicDo: aBlock [

	blocClic := aBlock
]

{ #category : 'actions' }
EbiosRMGraphePresenter >> voirLisible [
	"Show the graph at a readable scale, from its left side."

	toutVoir := false.
	vue currentCanvas ifNotNil: [ :c | self cadrer: c ]
]

{ #category : 'actions' }
EbiosRMGraphePresenter >> voirTout [
	"Fit the whole graph in the view."

	toutVoir := true.
	vue currentCanvas ifNotNil: [ :c | self cadrer: c ]
]

{ #category : 'actions' }
EbiosRMGraphePresenter >> rendreVisible: unObjet [
	"Move the view as little as needed so that the action whose object is unObjet shows. A canvas just created has no size yet: it is done once the size is known (essai W1b)."

	| canvas boite vu cible coin |
	canvas := vue currentCanvas.
	(differe == true and: [ dessin notNil and: [ dessin boites isNil ] ]) ifTrue: [ ^ aMontrer := unObjet ].
	(canvas isNil or: [ dessin isNil or: [ dessin boites isNil ] ]) ifTrue: [ ^ self ].
	boite := dessin boiteDe: unObjet.
	boite ifNil: [ ^ self ].
	canvas extent x < 10 ifTrue: [ ^ aMontrer := unObjet ].
	aMontrer := nil.
	vu := canvas visibleRectangle.
	cible := boite encompassingRectangle expandBy: 20.
	(vu containsRect: cible) ifTrue: [ ^ self ].
	coin := (self decalage: vu left @ vu right vers: cible left @ cible right)
	        @ (self decalage: vu top @ vu bottom vers: cible top @ cible bottom).
	"Never past the top left corner of the drawing: no empty band on that side."
	self placer: canvas coin: (coin max: canvas encompassingRectangle origin - (10 @ 10)).
	cadrage := canvas camera scale -> (canvas camera fromPixelToSpace: 0 @ 0)
]

{ #category : 'private' }
EbiosRMGraphePresenter >> completer: aCanvas [
	"The graph has just been drawn in aCanvas: a subclass adds here what is for the screen only, not for the exports."
]

{ #category : 'private' }
EbiosRMGraphePresenter >> decalage: vu vers: cible [
	"vu and cible are intervals given as Points (start @ end) on one axis. Answer the new start of vu, moved as little as needed to contain cible, or to show its start if it is too long."

	cible x < vu x ifTrue: [ ^ cible x ].
	cible y > vu y ifTrue: [ ^ vu x + (cible y - vu y) min: cible x ].
	^ vu x
]

{ #category : 'accessing' }
EbiosRMGraphePresenter >> differer [
	"Draw a changed graph after a moment without other change, not at once: drawing takes up to half a second, and what the user types meanwhile in the next cell would be lost (J48). #dessin is up to date at once; only the view waits."

	differe := true
]

{ #category : 'private' }
EbiosRMGraphePresenter >> tracer [
	"Draw now, or, for a graph already on the screen and #differer, once the changes stop for a quarter of a second and nothing is being typed (#attendreTantQue:)."

	| celleCi |
	demande := celleCi := Object new.
	(differe == true and: [ self estAffiche ]) ifFalse: [ ^ self montrerDessin ].
	[
	[
	(Delay forMilliseconds: 250) wait.
	demande == celleCi and: [ self attendre ] ] whileTrue.
	demande == celleCi ifTrue: [
		UIManager default defer: [ "Even in a tab hidden since: it must not come back with the old graph."
			(demande == celleCi and: [ vue adapter notNil ]) ifTrue: [ self montrerDessin ] ] ] ] fork
]

{ #category : 'testing' }
EbiosRMGraphePresenter >> estAffiche [

	^ vue adapter notNil and: [ vue currentCanvas notNil and: [ vue adapter widget notNil and: [ vue adapter widget world notNil ] ] ]
]

{ #category : 'private' }
EbiosRMGraphePresenter >> attendre [
	"Whether the user is typing; a closed view waits for nothing."

	^ occupe notNil and: [ self estAffiche and: [ occupe value ] ]
]

{ #category : 'accessing' }
EbiosRMGraphePresenter >> attendreTantQue: aBlock [
	"With #differer: do not draw while aBlock answers true (a cell of the table beside is being edited)."

	occupe := aBlock
]
