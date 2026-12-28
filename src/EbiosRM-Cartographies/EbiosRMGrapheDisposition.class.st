"
I lay out an attack graph from left to right, without drawing it.

- Columns: each phase of the attack sequence has its own columns; inside a phase, an action comes one column after its predecessors. The objective takes the last column.
- A link that spans several columns passes through a reserved place (EbiosRMGraphePassage) in each column between its ends: it never runs through an action.
- Order in the columns: sweeps by barycentre, then exchanges of neighbours, keeping the order with the fewest crossings.
- Heights: each action moves towards the mean height of its neighbours, without overlapping the others: chains stay straight.
- Links are routed with horizontal and vertical segments; the vertical ones use separate lanes between the columns. When an action has several predecessors, its incoming links meet at a junction, drawn with the operator (OU, ET).

The size of each action is given by a block, so that the drawing can measure its texts.
"
Class {
	#name : 'EbiosRMGrapheDisposition',
	#superclass : 'Object',
	#instVars : [
		'graphe',
		'blocTaille',
		'colonnes',
		'debutsPhases',
		'finsPhases',
		'couches',
		'chaines',
		'arcsArriere',
		'hauts',
		'bas',
		'largeurs',
		'xColonnes',
		'centres',
		'jonctions',
		'trajets',
		'xCanaux',
		'croisements'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'constants' }
EbiosRMGrapheDisposition class >> ecartColonnes [

	^ 84
]

{ #category : 'constants' }
EbiosRMGrapheDisposition class >> ecartLignes [

	^ 22
]

{ #category : 'instance creation' }
EbiosRMGrapheDisposition class >> graphe: unGraphe tailles: aBlock [
	"aBlock answers the extent of a node."

	^ self new
		  setGraphe: unGraphe tailles: aBlock;
		  calculer;
		  yourself
]

{ #category : 'constants' }
EbiosRMGrapheDisposition class >> hauteurPassage [

	^ 8
]

{ #category : 'constants' }
EbiosRMGrapheDisposition class >> margeBande [
	"Space between the band of a phase and its columns."

	^ 16
]

{ #category : 'constants' }
EbiosRMGrapheDisposition class >> retraitJonction [

	^ 24
]

{ #category : 'computing' }
EbiosRMGrapheDisposition >> aligner: c sur: voisins [
	"Move the elements of column c towards the mean height of their neighbours, keeping their order and their spacing."

	| couche ys demi ecart |
	couche := couches at: c.
	couche ifEmpty: [ ^ self ].
	ecart := self class ecartLignes.
	demi := couche collect: [ :e | (self tailleDe: e) y / 2 ].
	ys := couche collect: [ :e |
		      | vs |
		      vs := voisins at: e ifAbsent: [ #(  ) ].
		      vs
			      ifEmpty: [ centres at: e ]
			      ifNotEmpty: [ (vs inject: 0 into: [ :somme :v | somme + (centres at: v) ]) / vs size ] ].
	ys := ys asArray.
	2 to: ys size do: [ :i | ys at: i put: ((ys at: i) max: (ys at: i - 1) + (demi at: i - 1) + ecart + (demi at: i)) ].
	ys size - 1 to: 1 by: -1 do: [ :i | ys at: i put: ((ys at: i) min: (ys at: i + 1) - (demi at: i + 1) - ecart - (demi at: i)) ].
	2 to: ys size do: [ :i | ys at: i put: ((ys at: i) max: (ys at: i - 1) + (demi at: i - 1) + ecart + (demi at: i)) ].
	couche doWithIndex: [ :e :i | centres at: e put: (ys at: i) ]
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> arcsArriere [
	"Links that go back to an earlier column: a phase given after the phase of its successor."

	^ arcsArriere
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> bandes [
	"Answer, for each phase, the horizontal interval of its band."

	^ (1 to: graphe phases size) collect: [ :k |
		  ((xColonnes at: (debutsPhases at: k)) - self class margeBande) to:
		  (xColonnes at: (finsPhases at: k)) + (largeurs at: (finsPhases at: k)) + self class margeBande ]
]

{ #category : 'computing' }
EbiosRMGrapheDisposition >> calculer [

	self calculerColonnes.
	self construireCouches.
	self ordonner.
	self placerX.
	self placerY.
	self router
]

{ #category : 'computing' }
EbiosRMGrapheDisposition >> calculerColonnes [

	| debut ordre |
	colonnes := IdentityDictionary new.
	ordre := graphe ordreTopologique.
	debutsPhases := Array new: graphe phases size.
	finsPhases := Array new: graphe phases size.
	debut := 1.
	1 to: graphe phases size do: [ :k |
		| fin |
		fin := debut.
		(ordre select: [ :n | n phase = k ]) do: [ :n |
			| c |
			c := debut.
			(graphe predecesseursDe: n) do: [ :p | (colonnes at: p ifAbsent: [ nil ]) ifNotNil: [ :cp | c := c max: cp + 1 ] ].
			colonnes at: n put: c.
			fin := fin max: c ].
		debutsPhases at: k put: debut.
		finsPhases at: k put: fin.
		debut := fin + 1 ].
	(graphe noeuds select: [ :n | n estObjectif ]) do: [ :n | colonnes at: n put: finsPhases last ]
]

{ #category : 'computing' }
EbiosRMGrapheDisposition >> canauxEntre: c [
	"Place the vertical lanes between columns c and c + 1. The bends of a source that branches out share one lane, its trunk; the links that meet at a junction share another. The order of the lanes is the one with the fewest crossings with their horizontal segments."

	| segments groupes cles gauche droite ordre |
	segments := OrderedCollection new.
	chaines do: [ :each |
		each value overlappingPairsDo: [ :a :b |
			((colonnes at: a) = c and: [ (self sortieDe: a) y ~= (self entreeDe: b) y ]) ifTrue: [ segments add: a -> b ] ] ].
	segments ifEmpty: [ ^ self ].
	groupes := IdentityDictionary new.
	cles := OrderedCollection new.
	segments do: [ :seg |
		| cle |
		cle := (jonctions includesKey: seg value)
			       ifTrue: [ seg value ]
			       ifFalse: [
				       (segments count: [ :other | other key == seg key and: [ (jonctions includesKey: other value) not ] ]) > 1
					       ifTrue: [ seg key ]
					       ifFalse: [ seg value ] ].
		(groupes includesKey: cle) ifFalse: [ cles add: cle ].
		(groupes at: cle ifAbsentPut: [ OrderedCollection new ]) add: seg ].
	ordre := cles collect: [ :cle |
		         | gs |
		         gs := groupes at: cle.
		         EbiosRMGrapheCanal
			         gauches: (gs collect: [ :seg | (self sortieDe: seg key) y ]) asSet asArray
			         droites: (gs collect: [ :seg | (self entreeDe: seg value) y ]) asSet asArray
			         segments: gs ].
	ordre := (ordre asSortedCollection: [ :x :y | x milieu <= y milieu ]) asOrderedCollection.
	self ordonnerCanaux: ordre.
	gauche := (xColonnes at: c) + (largeurs at: c) + 10.
	droite := (xColonnes at: c + 1) - 10.
	(couches at: c + 1) do: [ :e | (jonctions at: e ifAbsent: [ nil ]) ifNotNil: [ :j | droite := droite min: j x - 19 ] ].
	ordre doWithIndex: [ :canal :i |
		canal segments do: [ :seg | xCanaux at: seg put: gauche + ((droite - gauche) * i / (ordre size + 1)) ] ]
]


{ #category : 'computing' }
EbiosRMGrapheDisposition >> ordonnerCanaux: desCanaux [
	"Move each lane to the place where it crosses the fewest segments, until no move helps. The crossings of each pair of lanes, in both orders, are counted once."

	| n numeros cout ameliore tours |
	n := desCanaux size.
	n < 2 ifTrue: [ ^ self ].
	numeros := IdentityDictionary new.
	desCanaux doWithIndex: [ :canal :i | numeros at: canal put: i ].
	cout := (1 to: n) collect: [ :i |
		        (1 to: n) collect: [ :j |
			        i = j
				        ifTrue: [ 0 ]
				        ifFalse: [ (desCanaux at: i) croisementsAGaucheDe: (desCanaux at: j) ] ] ].
	ameliore := true.
	tours := 0.
	[ ameliore and: [ tours < 10 ] ] whileTrue: [
		ameliore := false.
		tours := tours + 1.
		desCanaux copy do: [ :canal |
			| c depart autres actuel meilleur meilleurePlace courant |
			c := numeros at: canal.
			depart := desCanaux indexOf: canal.
			desCanaux removeAt: depart.
			autres := desCanaux collect: [ :each | numeros at: each ].
			"Cost of canal before all the others, then moving it right one place at a time."
			courant := autres inject: 0 into: [ :somme :o | somme + ((cout at: c) at: o) ].
			meilleur := courant.
			meilleurePlace := 1.
			actuel := nil.
			depart = 1 ifTrue: [ actuel := courant ].
			autres doWithIndex: [ :o :rang |
				courant := courant - ((cout at: c) at: o) + ((cout at: o) at: c).
				rang + 1 = depart ifTrue: [ actuel := courant ].
				courant < meilleur ifTrue: [
					meilleur := courant.
					meilleurePlace := rang + 1 ] ].
			meilleur < actuel
				ifTrue: [
					ameliore := true.
					desCanaux add: canal beforeIndex: meilleurePlace ]
				ifFalse: [ desCanaux add: canal beforeIndex: depart ] ] ]
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> centreDe: unElement [

	^ (self xCentreDe: unElement) @ (centres at: unElement)
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> colonneDe: unElement [

	^ colonnes at: unElement
]

{ #category : 'computing' }
EbiosRMGrapheDisposition >> compterCroisements [

	| total |
	total := 0.
	1 to: couches size - 1 do: [ :c | total := total + (self croisementsEntre: c et: c + 1) ].
	^ total
]

{ #category : 'computing' }
EbiosRMGrapheDisposition >> construireCouches [

	couches := (1 to: finsPhases last) collect: [ :i | OrderedCollection new ].
	graphe noeuds do: [ :n | (couches at: (colonnes at: n)) add: n ].
	chaines := OrderedCollection new.
	arcsArriere := OrderedCollection new.
	graphe arcs do: [ :arc |
		| cs ct chaine |
		cs := colonnes at: arc key.
		ct := colonnes at: arc value.
		ct <= cs
			ifTrue: [ arcsArriere add: arc ]
			ifFalse: [
				chaine := OrderedCollection with: arc key.
				cs + 1 to: ct - 1 do: [ :c |
					| passage |
					passage := EbiosRMGraphePassage arc: arc.
					colonnes at: passage put: c.
					(couches at: c) add: passage.
					chaine add: passage ].
				chaine add: arc value.
				chaines add: arc -> chaine asArray ] ].
	hauts := IdentityDictionary new.
	bas := IdentityDictionary new.
	chaines do: [ :each |
		each value overlappingPairsDo: [ :a :b |
			(bas at: a ifAbsentPut: [ OrderedCollection new ]) add: b.
			(hauts at: b ifAbsentPut: [ OrderedCollection new ]) add: a ] ]
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> croisements [
	"Number of crossings of links, counted between neighbouring columns."

	^ croisements
]

{ #category : 'computing' }
EbiosRMGrapheDisposition >> croisementsEntre: c et: d [

	| position segments total |
	position := IdentityDictionary new.
	(couches at: c) doWithIndex: [ :e :i | position at: e put: i ].
	(couches at: d) doWithIndex: [ :e :i | position at: e put: i ].
	segments := OrderedCollection new.
	(couches at: c) do: [ :a | (bas at: a ifAbsent: [ #(  ) ]) do: [ :b | segments add: (position at: a) @ (position at: b) ] ].
	total := 0.
	1 to: segments size do: [ :i |
		i + 1 to: segments size do: [ :j |
			| s t |
			s := segments at: i.
			t := segments at: j.
			(s x - t x) * (s y - t y) < 0 ifTrue: [ total := total + 1 ] ] ].
	^ total
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> entreeDe: unElement [
	"Where the links come into unElement: its left side, or its junction."

	(unElement isKindOf: EbiosRMGraphePassage) ifTrue: [ ^ (xColonnes at: (colonnes at: unElement)) @ (centres at: unElement) ].
	^ jonctions at: unElement ifAbsent: [ (self rectangleDe: unElement) leftCenter ]
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> graphe [

	^ graphe
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> hauteur [

	^ centres keys inject: 0 into: [ :max :e | max max: (centres at: e) + ((self tailleDe: e) y / 2) ]
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> jonctionDe: unNoeud [
	"The point where the links into unNoeud meet, or nil if it has a single predecessor."

	^ jonctions at: unNoeud ifAbsent: [ nil ]
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> largeur [

	^ (xColonnes at: couches size) + (largeurs at: couches size)
]

{ #category : 'computing' }
EbiosRMGrapheDisposition >> ordonner [

	| meilleur meilleurNombre |
	meilleur := couches collect: [ :each | each copy ].
	meilleurNombre := self compterCroisements.
	1 to: 12 do: [ :i |
		2 to: couches size do: [ :c | self trier: c selon: hauts voisine: c - 1 ].
		couches size - 1 to: 1 by: -1 do: [ :c | self trier: c selon: bas voisine: c + 1 ].
		self compterCroisements < meilleurNombre ifTrue: [
			meilleur := couches collect: [ :each | each copy ].
			meilleurNombre := self compterCroisements ] ].
	couches := meilleur.
	self transposer.
	croisements := self compterCroisements
]

{ #category : 'computing' }
EbiosRMGrapheDisposition >> placerX [

	| x |
	largeurs := couches collect: [ :couche | couche inject: 30 into: [ :max :e | max max: (self tailleDe: e) x ] ].
	xColonnes := Array new: couches size.
	x := 0.
	1 to: couches size do: [ :c |
		xColonnes at: c put: x.
		x := x + (largeurs at: c) + self class ecartColonnes.
		(finsPhases includes: c) ifTrue: [ x := x + (2 * self class margeBande) ] ]
]

{ #category : 'computing' }
EbiosRMGrapheDisposition >> placerY [

	| haut |
	centres := IdentityDictionary new.
	couches do: [ :couche |
		| y |
		y := 0.
		couche do: [ :e |
			| h |
			h := (self tailleDe: e) y.
			centres at: e put: y + (h / 2).
			y := y + h + self class ecartLignes ] ].
	4 timesRepeat: [
		2 to: couches size do: [ :c | self aligner: c sur: hauts ].
		couches size - 1 to: 1 by: -1 do: [ :c | self aligner: c sur: bas ] ].
	2 to: couches size do: [ :c | self aligner: c sur: hauts ].
	haut := centres keys inject: Float infinity into: [ :min :e | min min: (centres at: e) - ((self tailleDe: e) y / 2) ].
	centres keysAndValuesDo: [ :e :y | centres at: e put: y - haut ]
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> rectangleDe: unNoeud [

	^ Rectangle center: (self centreDe: unNoeud) extent: (self tailleDe: unNoeud)
]

{ #category : 'computing' }
EbiosRMGrapheDisposition >> router [

	jonctions := IdentityDictionary new.
	graphe noeuds do: [ :n |
		(chaines count: [ :each | each key value == n ]) > 1 ifTrue: [
			jonctions at: n put: ((self rectangleDe: n) left - self class retraitJonction) @ (centres at: n) ] ].
	xCanaux := Dictionary new.
	1 to: couches size - 1 do: [ :c | self canauxEntre: c ].
	trajets := IdentityDictionary new.
	chaines do: [ :each |
		| points |
		points := OrderedCollection new.
		each value overlappingPairsDo: [ :a :b |
			| p q |
			p := self sortieDe: a.
			q := self entreeDe: b.
			points add: p.
			p y = q y ifFalse: [
				| x |
				x := xCanaux at: a -> b.
				points
					add: x @ p y;
					add: x @ q y ].
			points add: q ].
		trajets at: each key put: (self sansDoublons: points) ].
	arcsArriere do: [ :arc |
		trajets at: arc put: (OrderedCollection with: (self rectangleDe: arc key) bottomCenter with: (self rectangleDe: arc value) bottomCenter) ]
]

{ #category : 'private' }
EbiosRMGrapheDisposition >> sansDoublons: desPoints [

	| resultat |
	resultat := OrderedCollection new.
	desPoints do: [ :each | (resultat notEmpty and: [ resultat last = each ]) ifFalse: [ resultat add: each ] ].
	^ resultat
]

{ #category : 'initialization' }
EbiosRMGrapheDisposition >> setGraphe: unGraphe tailles: aBlock [

	graphe := unGraphe.
	blocTaille := aBlock
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> sortieDe: unElement [

	(unElement isKindOf: EbiosRMGraphePassage) ifTrue: [
		| c |
		c := colonnes at: unElement.
		^ ((xColonnes at: c) + (largeurs at: c)) @ (centres at: unElement) ].
	^ (self rectangleDe: unElement) rightCenter
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> tailleDe: unElement [

	(unElement isKindOf: EbiosRMGraphePassage) ifTrue: [ ^ 0 @ self class hauteurPassage ].
	^ blocTaille value: unElement
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> trajetDe: unArc [
	"The points of the line of unArc, an Association from a node to its successor."

	^ trajets at: unArc
]

{ #category : 'computing' }
EbiosRMGrapheDisposition >> transposer [
	"Exchange neighbours in a column while it removes crossings."

	| ameliore tours |
	ameliore := true.
	tours := 0.
	[ ameliore and: [ tours < 20 ] ] whileTrue: [
		ameliore := false.
		tours := tours + 1.
		1 to: couches size do: [ :c |
			| couche |
			couche := couches at: c.
			1 to: couche size - 1 do: [ :i |
				| avant |
				avant := self voisinageDe: c.
				couche swap: i with: i + 1.
				(self voisinageDe: c) < avant
					ifTrue: [ ameliore := true ]
					ifFalse: [ couche swap: i with: i + 1 ] ] ] ]
]

{ #category : 'computing' }
EbiosRMGrapheDisposition >> trier: c selon: voisins voisine: d [
	"Sort column c by the mean place of the neighbours of each element in column d; an element without any keeps its place."

	| couche position cles |
	couche := couches at: c.
	position := IdentityDictionary new.
	(couches at: d) doWithIndex: [ :e :i | position at: e put: i ].
	cles := couche asArray withIndexCollect: [ :e :i |
		        | vs |
		        vs := (voisins at: e ifAbsent: [ #(  ) ]) select: [ :v | position includesKey: v ].
		        {
			        (vs
				         ifEmpty: [ i ]
				         ifNotEmpty: [ (vs inject: 0 into: [ :somme :v | somme + (position at: v) ]) / vs size ]).
			        i.
			        e } ].
	cles sort: [ :a :b | a first < b first or: [ a first = b first and: [ a second <= b second ] ] ].
	couches at: c put: (cles collect: [ :each | each third ]) asOrderedCollection
]

{ #category : 'computing' }
EbiosRMGrapheDisposition >> voisinageDe: c [

	| total |
	total := 0.
	c > 1 ifTrue: [ total := total + (self croisementsEntre: c - 1 et: c) ].
	c < couches size ifTrue: [ total := total + (self croisementsEntre: c et: c + 1) ].
	^ total
]

{ #category : 'accessing' }
EbiosRMGrapheDisposition >> xCentreDe: unElement [

	| c |
	c := colonnes at: unElement.
	^ (xColonnes at: c) + ((largeurs at: c) / 2)
]
