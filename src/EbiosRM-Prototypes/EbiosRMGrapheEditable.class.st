"
I am the attack graph edited with the mouse (prototype of J63, EXI_M4_02):
- an element of a table dropped on me creates an action in the phase of the band under it;
- the blue handle of an action, dragged to another action or to the objective, links them; the box aimed at turns green, or red when the link is refused;
- a box dragged to another band changes the phase of its action;
- a click near a link chooses it, and Suppr removes it.

I change nothing myself: I ask my #cible, which owns the study: deposer:colonne:, lier:a:, delier:de:, deplacer:colonne:, supprimerChoix and raisonDeRefuser:vers: (nil: allowed). The placement stays automatic: a drag never sets a position, so that the table and the graph always say the same thing.

The handles are drawn by #completer: they are on the screen only, not in the exports.
"
Class {
	#name : 'EbiosRMGrapheEditable',
	#superclass : 'EbiosRMGraphePresenter',
	#instVars : [
		'affiche',
		'toile',
		'cible',
		'poignees',
		'trait',
		'origine',
		'visee',
		'depart',
		'arcChoisi',
		'surligne'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'constants' }
EbiosRMGrapheEditable class >> tolerance [
	"How far from a link a click still chooses it, in pixels: a link is less than 2 pixels wide."

	^ 7
]

{ #category : 'accessing' }
EbiosRMGrapheEditable >> arcChoisi [

	^ arcChoisi
]

{ #category : 'private' }
EbiosRMGrapheEditable >> arcPres: unPoint [
	"The link nearest to unPoint, or nil when none is near enough."

	| meilleur distance limite |
	limite := self class tolerance / self canvas camera scale.
	distance := limite.
	affiche graphe arcs do: [ :arc |
		| points |
		points := (affiche disposition trajetDe: arc) asArray.
		1 to: points size - 1 do: [ :i |
			| d |
			d := self distanceDe: unPoint a: (points at: i) jusqua: (points at: i + 1).
			d <= distance ifTrue: [
				distance := d.
				meilleur := arc ] ] ].
	^ meilleur
]

{ #category : 'accessing' }
EbiosRMGrapheEditable >> canvas [

	^ toile
]

{ #category : 'accessing' }
EbiosRMGrapheEditable >> cible: unObjet [

	cible := unObjet
]

{ #category : 'events' }
EbiosRMGrapheEditable >> choisirLienEn: unPoint [
	"A click on the empty part of the drawing chooses the link near it, or none."

	surligne ifNotNil: [ surligne remove ].
	surligne := nil.
	arcChoisi := self arcPres: unPoint.
	arcChoisi ifNotNil: [
		surligne := RSPolyline new
			            controlPoints: (affiche disposition trajetDe: arcChoisi) asArray;
			            color: affiche class couleurSelection;
			            width: 5;
			            yourself.
		self canvas add: surligne ].
	cible lienChoisi: arcChoisi.
	self canvas invalidate
]

{ #category : 'private' }
EbiosRMGrapheEditable >> colonneEn: unPoint [
	"The number of the phase whose band is under unPoint, else the nearest one."

	| bandes |
	bandes := affiche disposition bandes.
	^ (1 to: bandes size) detectMin: [ :k |
		  | bande |
		  bande := bandes at: k.
		  (bande first - unPoint x max: unPoint x - bande last) max: 0 ]
]

{ #category : 'private' }
EbiosRMGrapheEditable >> completer: aCanvas [
	"The gestures use the graph shown, not #dessin: with #differer, a change gives a new #dessin a moment before it is drawn."

	affiche := dessin.
	toile := aCanvas.
	poignees := IdentityDictionary new.
	trait := origine := visee := arcChoisi := surligne := nil.
	affiche boites keysAndValuesDo: [ :noeud :boite |
		noeud estAction ifTrue: [
			self rendreMobile: boite noeud: noeud.
			poignees at: noeud put: (self poigneePour: noeud boite: boite dans: aCanvas) ] ].
	toutVoir ifTrue: [
		"A drop needs the phase on the screen: the whole graph is framed again at each drawing."
		cadrage := nil.
		self cadrer: aCanvas ].
	aCanvas when: RSMouseClick do: [ :evt | self choisirLienEn: evt position ] for: self.
	aCanvas when: RSKeyDown do: [ :evt | self touche: evt ] for: self
]

{ #category : 'private' }
EbiosRMGrapheEditable >> defiler: unPoint [
	"Move the view when a drag comes near its edge: a graph is often wider than the screen."

	| vu marge pas |
	vu := self canvas visibleRectangle.
	marge := 30 / self canvas camera scale.
	pas := (unPoint x > (vu right - marge) ifTrue: [ 1 ] ifFalse: [ unPoint x < (vu left + marge) ifTrue: [ -1 ] ifFalse: [ 0 ] ])
	       @ (unPoint y > (vu bottom - marge) ifTrue: [ 1 ] ifFalse: [ unPoint y < (vu top + marge) ifTrue: [ -1 ] ifFalse: [ 0 ] ]).
	pas = (0 @ 0) ifTrue: [ ^ self ].
	((affiche disposition bandes first first - 40 to: affiche disposition bandes last last + 40) rangeIncludes: unPoint x) ifFalse: [ ^ self ].
	self placer: self canvas coin: vu origin + (pas * marge / 2)
]

{ #category : 'private' }
EbiosRMGrapheEditable >> distanceDe: unPoint a: debut jusqua: fin [
	"The distance from unPoint to the segment from debut to fin."

	| d t |
	d := fin - debut.
	d = (0 @ 0) ifTrue: [ ^ unPoint distanceTo: debut ].
	t := ((unPoint - debut dotProduct: d) / (d dotProduct: d) max: 0) min: 1.
	^ unPoint distanceTo: debut + (d * t)
]

{ #category : 'initialization' }
EbiosRMGrapheEditable >> initializePresenters [

	super initializePresenters.
	vue := self instantiate: EbiosRMGrapheVue.
	vue whenDeposeDo: [ :elements :point | cible deposer: elements colonne: (self colonneEn: point) ]
]

{ #category : 'private' }
EbiosRMGrapheEditable >> noeudEn: unPoint [

	affiche boites keysAndValuesDo: [ :noeud :boite | (boite encompassingRectangle containsPoint: unPoint) ifTrue: [ ^ noeud ] ].
	^ nil
]

{ #category : 'accessing' }
EbiosRMGrapheEditable >> poigneeDe: unObjet [
	"The handle of the action unObjet."

	poignees keysAndValuesDo: [ :noeud :poignee | noeud objet == unObjet ifTrue: [ ^ poignee ] ].
	^ nil
]

{ #category : 'private' }
EbiosRMGrapheEditable >> poigneePour: unNoeud boite: uneBoite dans: aCanvas [

	| poignee |
	poignee := RSEllipse new
		           extent: 13 @ 13;
		           color: affiche class couleurSelection;
		           border: (RSBorder new
				            color: Color white;
				            width: 1.5;
				            yourself);
		           position: uneBoite encompassingRectangle rightCenter;
		           yourself.
	poignee
		when: RSMouseDragStart do: [ :evt | self tirerDepuis: unNoeud ] for: self;
		when: RSMouseDragging do: [ :evt | self tirerVers: evt position ] for: self;
		when: RSMouseDragEnd do: [ :evt | self relacherTrait ] for: self.
	aCanvas add: poignee.
	^ poignee
]

{ #category : 'accessing' }
EbiosRMGrapheEditable >> positions: aBlock numeros: unBlocNumero [
	"For outils/essai-glisser.sh: give aBlock the name and the place on the screen of each box, handle, link and band."

	| origineVue coin echelle ecran |
	(toile isNil or: [ dessin ~~ affiche or: [ vue adapter isNil or: [ vue adapter widget isNil ] ] ]) ifTrue: [ ^ self ].
	origineVue := vue adapter widget topLeft.
	coin := toile camera fromPixelToSpace: 0 @ 0.
	echelle := toile camera scale.
	ecran := [ :nom :point | aBlock value: nom value: point - coin * echelle + origineVue ].
	affiche boites keysAndValuesDo: [ :noeud :boite | ecran value: 'boite-' , (unBlocNumero value: noeud objet) value: boite position ].
	poignees keysAndValuesDo: [ :noeud :poignee | ecran value: 'poignee-' , (unBlocNumero value: noeud objet) value: poignee position ].
	affiche graphe arcs do: [ :arc |
		| points |
		points := affiche disposition trajetDe: arc.
		ecran value: 'lien-' , (unBlocNumero value: arc value objet) value: points last + (points at: points size - 1) / 2 ].
	affiche disposition bandes doWithIndex: [ :bande :k | ecran value: 'bande-' , k printString value: (bande first + bande last / 2) @ 5 ]
]

{ #category : 'private' }
EbiosRMGrapheEditable >> rendreMobile: uneBoite noeud: unNoeud [
	"The box follows the mouse, then goes to its new phase, or back to its place."

	uneBoite
		when: RSMouseDragStart do: [ :evt | depart := uneBoite position ] for: self;
		when: RSMouseDragging do: [ :evt |
			depart ifNotNil: [
				uneBoite position: evt position.
				(poignees at: unNoeud) position: uneBoite encompassingRectangle rightCenter.
				self defiler: evt position.
				self canvas invalidate ] ]
		for: self;
		when: RSMouseDragEnd do: [ :evt |
			depart ifNotNil: [
				| colonne |
				colonne := self colonneEn: uneBoite position.
				uneBoite position: depart.
				(poignees at: unNoeud) position: uneBoite encompassingRectangle rightCenter.
				depart := nil.
				self canvas invalidate.
				colonne = unNoeud phase ifFalse: [ cible deplacer: unNoeud objet colonne: colonne ] ] ]
		for: self
]

{ #category : 'events' }
EbiosRMGrapheEditable >> relacherTrait [
	"The end of a drag from a handle: link, or nothing when it is over no box."

	| de vers |
	origine ifNil: [ ^ self ].
	de := origine.
	vers := visee.
	trait remove.
	trait := origine := visee := nil.
	affiche selectionner: selection.
	self canvas invalidate.
	vers ifNotNil: [ cible lier: de objet a: vers objet ]
]

{ #category : 'events' }
EbiosRMGrapheEditable >> tirerDepuis: unNoeud [

	origine := unNoeud.
	visee := nil.
	trait := RSLine new
		         startPoint: (affiche boiteDe: unNoeud) encompassingRectangle rightCenter;
		         endPoint: (affiche boiteDe: unNoeud) encompassingRectangle rightCenter;
		         color: affiche class couleurSelection;
		         width: 2.5;
		         yourself.
	self canvas add: trait
]

{ #category : 'events' }
EbiosRMGrapheEditable >> tirerVers: unPoint [

	| dessus |
	origine ifNil: [ ^ self ].
	trait endPoint: unPoint.
	dessus := self noeudEn: unPoint.
	dessus == origine ifTrue: [ dessus := nil ].
	dessus == visee ifFalse: [
		visee := dessus.
		affiche selectionner: selection.
		visee ifNotNil: [
			(affiche boiteDe: visee) shapes first border
				width: 4;
				color: ((cible raisonDeRefuser: origine objet vers: visee objet)
						 ifNil: [ Color r: 0.1 g: 0.6 b: 0.2 ]
						 ifNotNil: [ Color r: 0.85 g: 0.1 b: 0.1 ]) ] ].
	self defiler: unPoint.
	self canvas invalidate
]

{ #category : 'events' }
EbiosRMGrapheEditable >> touche: unEvenement [

	(#( 'DELETE' 'KP_DELETE' 'BACKSPACE' ) includes: unEvenement keyName asString asUppercase) ifFalse: [ ^ self ].
	arcChoisi
		ifNil: [ cible supprimerChoix ]
		ifNotNil: [ :arc | cible delier: arc key objet de: arc value objet ]
]
