"
I test the layout of the attack graphs on the drawn examples: the boxes do not overlap and stay in the band of their phase, no link runs through a box, the links do not cross.
"
Class {
	#name : 'EbiosRMGrapheDispositionTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Cartographies-Tests',
	#package : 'EbiosRM-Cartographies-Tests'
}

{ #category : 'private' }
EbiosRMGrapheDispositionTest >> croisementsReelsDe: uneDisposition [
	"Count the points where a horizontal segment of a link crosses a vertical segment of another link, inside both."

	| horizontaux verticaux total |
	horizontaux := OrderedCollection new.
	verticaux := OrderedCollection new.
	uneDisposition graphe arcs do: [ :arc |
		(uneDisposition trajetDe: arc) overlappingPairsDo: [ :p :q |
			p y = q y ifTrue: [ horizontaux add: { arc. p y. p x min: q x. p x max: q x } ].
			p x = q x ifTrue: [ verticaux add: { arc. p x. p y min: q y. p y max: q y } ] ] ].
	total := 0.
	horizontaux do: [ :h |
		verticaux do: [ :v |
			(h first ~~ v first and: [
				 (v second between: (h third + 0.5) and: (h fourth - 0.5)) and: [ h second between: (v third + 0.5) and: (v fourth - 0.5) ] ])
				ifTrue: [ total := total + 1 ] ] ].
	^ total
]

{ #category : 'private' }
EbiosRMGrapheDispositionTest >> disposer: unGraphe [

	| dessin |
	dessin := EbiosRMGrapheDessin graphe: unGraphe.
	dessin dessinerDans: RSCanvas new.
	^ dessin disposition
]

{ #category : 'private' }
EbiosRMGrapheDispositionTest >> exemples [

	^ {
		  EbiosRMExemplesGraphe fiche8.
		  EbiosRMExemplesGraphe mairie.
		  EbiosRMExemplesGraphe avecEt }
]

{ #category : 'private' }
EbiosRMGrapheDispositionTest >> segment: p a: q traverse: unRectangle [
	"Whether the horizontal or vertical segment from p to q enters the inside of unRectangle."

	| interieur |
	interieur := unRectangle insetBy: 2.
	p y = q y ifTrue: [ ^ (p y between: interieur top and: interieur bottom) and: [ (p x max: q x) > interieur left and: [ (p x min: q x) < interieur right ] ] ].
	^ (p x between: interieur left and: interieur right) and: [ (p y max: q y) > interieur top and: [ (p y min: q y) < interieur bottom ] ]
]

{ #category : 'tests' }
EbiosRMGrapheDispositionTest >> testAleatoiresLisibles [
	"Random graphs: no box overlaps another, no link runs through a box; crossings stay few."

	#( 1 2 3 4 5 ) do: [ :graine |
		| d |
		d := self disposer: (EbiosRMExemplesGraphe aleatoire: 24 graine: graine).
		self verifierBoitesDe: d.
		self verifierLiensDe: d.
		self assert: (self croisementsReelsDe: d) <= 12 ]
]

{ #category : 'tests' }
EbiosRMGrapheDispositionTest >> testBoitesDansLeurPhase [

	self exemples do: [ :g |
		| d bandes |
		d := self disposer: g.
		bandes := d bandes.
		g noeuds do: [ :n |
			| r |
			r := d rectangleDe: n.
			self assert: r left >= (bandes at: n phase) first.
			self assert: r right <= (bandes at: n phase) last ] ]
]

{ #category : 'tests' }
EbiosRMGrapheDispositionTest >> testBoitesSansChevauchement [

	self exemples do: [ :g | self verifierBoitesDe: (self disposer: g) ]
]

{ #category : 'tests' }
EbiosRMGrapheDispositionTest >> testChaineDroite [
	"A chain of single links stays on one line: Latéralisation follows Reconnaissance interne without a bend."

	| d g |
	g := EbiosRMExemplesGraphe fiche8.
	d := self disposer: g.
	g arcs
		detect: [ :arc | arc key libelle beginsWith: 'Latéralisation' ]
		ifFound: [ :arc | self assert: (d trajetDe: arc) size equals: 2 ]
		ifNone: [ self fail ]
]

{ #category : 'tests' }
EbiosRMGrapheDispositionTest >> testColonnes [
	"Inside a phase, an action comes after its predecessors."

	self exemples do: [ :g |
		| d |
		d := self disposer: g.
		g arcs do: [ :arc | self assert: (d colonneDe: arc key) < (d colonneDe: arc value) ] ]
]

{ #category : 'tests' }
EbiosRMGrapheDispositionTest >> testJonctions [
	"The links into an action with several predecessors meet at one point; the others have none."

	| d g |
	g := EbiosRMExemplesGraphe fiche8.
	d := self disposer: g.
	g noeuds do: [ :n |
		| nombre |
		nombre := (g predecesseursDe: n) size.
		self assert: (d jonctionDe: n) notNil equals: nombre > 1.
		nombre > 1 ifTrue: [
			(g arcs select: [ :arc | arc value == n ]) do: [ :arc | self assert: (d trajetDe: arc) last equals: (d jonctionDe: n) ] ] ]
]

{ #category : 'tests' }
EbiosRMGrapheDispositionTest >> testLiensHorizontauxEtVerticaux [

	self exemples do: [ :g |
		| d |
		d := self disposer: g.
		g arcs do: [ :arc |
			(d trajetDe: arc) overlappingPairsDo: [ :p :q | self assert: (p x = q x or: [ p y = q y ]) ] ] ]
]

{ #category : 'tests' }
EbiosRMGrapheDispositionTest >> testLiensHorsDesBoites [

	self exemples do: [ :g | self verifierLiensDe: (self disposer: g) ]
]

{ #category : 'tests' }
EbiosRMGrapheDispositionTest >> testSansCroisement [
	"The examples of fiche 8 and of the Club EBIOS guide are drawn without any crossing."

	self exemples do: [ :g |
		| d |
		d := self disposer: g.
		self assert: d croisements equals: 0.
		self assert: (self croisementsReelsDe: d) equals: 0 ]
]

{ #category : 'private' }
EbiosRMGrapheDispositionTest >> verifierBoitesDe: uneDisposition [

	| rectangles |
	rectangles := uneDisposition graphe noeuds collect: [ :n | uneDisposition rectangleDe: n ].
	rectangles doWithIndex: [ :r :i |
		i + 1 to: rectangles size do: [ :j | self deny: (r intersects: (rectangles at: j)) ] ]
]

{ #category : 'private' }
EbiosRMGrapheDispositionTest >> verifierLiensDe: uneDisposition [

	uneDisposition graphe arcs do: [ :arc |
		(uneDisposition arcsArriere includes: arc) ifFalse: [
			(uneDisposition trajetDe: arc) overlappingPairsDo: [ :p :q |
				uneDisposition graphe noeuds do: [ :n |
					self deny: (self segment: p a: q traverse: (uneDisposition rectangleDe: n)) ] ] ] ]
]
