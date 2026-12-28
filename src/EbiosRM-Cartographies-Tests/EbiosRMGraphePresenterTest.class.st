"
The view of the graph when it is drawn again.
"
Class {
	#name : 'EbiosRMGraphePresenterTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Cartographies-Tests',
	#package : 'EbiosRM-Cartographies-Tests'
}

{ #category : 'tests' }
EbiosRMGraphePresenterTest >> testVueGardeeQuandLeGrapheChange [
	"Essai W1: after a change of the model, the new canvas got its size once shown and was framed again: the view went back to the left of the graph."

	| graphe presenter fenetre coin canvas |
	graphe := EbiosRMExemplesGraphe fiche8.
	presenter := EbiosRMGraphePresenter new.
	presenter graphe: graphe.
	fenetre := presenter open.
	[
	self currentWorld doOneCycleNow.
	presenter vue canvas camera translateTo: 900 @ 100.
	coin := presenter vue canvas camera fromPixelToSpace: 0 @ 0.
	presenter graphe: graphe.
	self currentWorld doOneCycleNow.
	self assert: ((presenter vue canvas camera fromPixelToSpace: 0 @ 0) distanceTo: coin) < 1.
	"Essai W1b: the new canvas gets its size later; the corner must not move then."
	canvas := presenter vue canvas.
	canvas extent: canvas extent + (600 @ 0).
	self assert: ((canvas camera fromPixelToSpace: 0 @ 0) distanceTo: coin) < 1 ] ensure: [ fenetre close ]
]

{ #category : 'tests' }
EbiosRMGraphePresenterTest >> testRendreVisibleSansBandeVide [
	"Essai W1b: bringing an action of the first column into view centred it, leaving an empty band on the left. The view now moves as little as needed, never past the left edge of the drawing; a canvas still without size waits for it."

	| graphe presenter fenetre canvas premiere bord |
	graphe := EbiosRMExemplesGraphe fiche8.
	premiere := graphe noeuds first.
	presenter := EbiosRMGraphePresenter new.
	presenter graphe: graphe.
	fenetre := presenter open.
	[
	fenetre resize: 600 @ 400.
	self currentWorld doOneCycleNow.
	canvas := presenter vue canvas.
	bord := canvas encompassingRectangle left.
	canvas camera translateTo: (canvas camera positionFromSpace: (canvas encompassingRectangle right - 100) @ canvas encompassingRectangle center y).
	presenter rendreVisible: premiere.
	self assert: canvas visibleRectangle left >= (bord - 11).
	self assert: (canvas visibleRectangle containsRect: canvas encompassingRectangle) not.
	self assert: canvas visibleRectangle left < (bord + 50).
	"Given again then shown at once: the action shows, from the left edge."
	canvas camera translateTo: (canvas camera positionFromSpace: (canvas encompassingRectangle right - 100) @ canvas encompassingRectangle center y).
	presenter graphe: graphe.
	presenter rendreVisible: premiere.
	self currentWorld doOneCycleNow.
	self assert: presenter vue canvas visibleRectangle left >= (bord - 11).
	self assert: presenter vue canvas visibleRectangle left < (bord + 50) ] ensure: [ fenetre close ]
]

{ #category : 'tests' }
EbiosRMGraphePresenterTest >> testMemeGraphe [
	"J56: the same graph is not drawn again; a node, an operator, a rating or a link that changes is."

	| presenter dessin graphe |
	presenter := EbiosRMGraphePresenter new.
	presenter graphe: EbiosRMExemplesGraphe fiche8.
	dessin := presenter dessin.
	presenter graphe: EbiosRMExemplesGraphe fiche8.
	self assert: presenter dessin identicalTo: dessin.
	dessin graphe cumuler.
	presenter graphe: EbiosRMExemplesGraphe fiche8.
	self assert: presenter dessin identicalTo: dessin.
	graphe := EbiosRMExemplesGraphe fiche8.
	graphe noeuds third probabilite: 1.
	presenter graphe: graphe.
	self deny: presenter dessin == dessin.
	dessin := presenter dessin.
	graphe chemin: { graphe noeuds first }.
	presenter graphe: graphe.
	self deny: presenter dessin == dessin
]
