"
I draw a radar with Roassal, in a canvas or into a PNG file.

The radar has a radius of 200 units in the canvas; the camera fits the drawing to the window or to the width of the image. Each disc keeps its point as model: a click gives the point to the block set with whenClicDo:, the mouse over it shows its tooltip.
"
Class {
	#name : 'EbiosRMRadarDessin',
	#superclass : 'EbiosRMDessin',
	#instVars : [
		'radar',
		'disposition',
		'disques',
		'blocClic'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'instance creation' }
EbiosRMRadarDessin class >> radar: aRadar [

	^ self new
		  setRadar: aRadar;
		  yourself
]

{ #category : 'constants' }
EbiosRMRadarDessin class >> rayon [

	^ 200
]

{ #category : 'private' }
EbiosRMRadarDessin >> ajouterLibelle: aString angle: anAngle distance: r taille: aNumber dans: aCanvas [
	"A label outside the circle of radius r, its nearest side towards the centre."

	| label direction |
	label := self ajouterLibelle: aString a: 0 @ 0 taille: aNumber couleur: (Color gray: 0.25) dans: aCanvas.
	direction := anAngle cos @ anAngle sin.
	label position: direction * r + (direction * label extent / 2).
	^ label
]

{ #category : 'private' }
EbiosRMRadarDessin >> cercle: unRayon couleur: aColor bord: unBord largeur: uneLargeur [

	^ RSEllipse new
		  extent: unRayon * 2 @ (unRayon * 2);
		  color: aColor;
		  border: (RSBorder new
				   color: unBord;
				   width: uneLargeur;
				   yourself);
		  position: 0 @ 0;
		  yourself
]

{ #category : 'drawing' }
EbiosRMRadarDessin >> dessinerCerclesDans: aCanvas [

	| rayon |
	rayon := self class rayon.
	radar echelle zones reverseDo: [ :zone |
		aCanvas add: (self
				 cercle: zone fin * rayon
				 couleur: (Color white mixed: 0.86 with: zone couleur)
				 bord: Color transparent
				 largeur: 0) ].
	self dessinerRayonsDans: aCanvas.
	radar echelle cercles do: [ :cercle |
		aCanvas add: (self
				 cercle: cercle fin * rayon
				 couleur: Color transparent
				 bord: cercle couleur
				 largeur: (cercle libelle ifNil: [ 1 ] ifNotNil: [ 3 ])) ].
	radar echelle cercles do: [ :cercle | cercle libelle ifNotNil: [ :texte | self etiquette: texte couleur: cercle couleur a: 0 @ (cercle fin * rayon) negated dans: aCanvas ] ].
	radar echelle graduations do: [ :graduation |
		| label |
		label := self
			         ajouterLibelle: graduation value
			         a: 0 @ (graduation key * rayon) negated
			         taille: 9
			         couleur: (Color gray: 0.35)
			         dans: aCanvas.
		label translateBy: label width / 2 + 4 @ 0 ].
	aCanvas add: (self cercle: 5 couleur: (Color r: 0.16 g: 0.6 b: 0.88) bord: Color white largeur: 1)
]

{ #category : 'drawing' }
EbiosRMRadarDessin >> dessinerDans: aCanvas [

	disposition := EbiosRMRadarDisposition radar: radar rayon: self class rayon.
	disques := IdentityDictionary new.
	aCanvas color: Color white.
	self dessinerCerclesDans: aCanvas.
	self dessinerSecteursDans: aCanvas.
	self dessinerPointsDans: aCanvas.
	self dessinerLegendesDans: aCanvas.
	radar titre ifNotNil: [ :titre |
		self
			ajouterLibelle: titre
			a: 0 @ (self class rayon + 62) negated
			taille: 15
			couleur: Color black
			dans: aCanvas ].
	^ aCanvas
]

{ #category : 'drawing' }
EbiosRMRadarDessin >> dessinerLegendesDans: aCanvas [

	| x y |
	x := (aCanvas encompassingRectangle right max: self class rayon) + 40.
	y := self class rayon negated.
	radar legendes do: [ :legende |
		| titre |
		titre := self ajouterLibelle: legende titre a: 0 @ 0 taille: 11 couleur: Color black dans: aCanvas.
		titre position: x + (titre width / 2) @ y.
		y := y + 20.
		legende entrees do: [ :entree |
			| disque texte hauteur |
			hauteur := entree diametre max: 14.
			disque := self disque: entree.
			disque position: x + 14 @ (y + (hauteur / 2)).
			aCanvas add: disque.
			texte := self ajouterLibelle: entree libelle a: 0 @ 0 taille: 10 couleur: Color black dans: aCanvas.
			texte position: x + 34 + (texte width / 2) @ (y + (hauteur / 2)).
			y := y + hauteur + 6 ].
		y := y + 14 ]
]

{ #category : 'drawing' }
EbiosRMRadarDessin >> dessinerPointsDans: aCanvas [

	| occupes |
	disposition positions keysAndValuesDo: [ :point :position |
		| disque |
		disque := self disque: point.
		disque
			model: point;
			position: position.
		disque @ (EbiosRMInfoBulle texte: [ :each | each infobulle ]).
		disque when: RSMouseClick do: [ :evenement | blocClic ifNotNil: [ blocClic value: evenement shape model ] ] for: self.
		aCanvas add: disque.
		disques at: point put: disque ].
	occupes := (disposition positions associations collect: [ :each |
		            Rectangle center: each value extent: each key diametre @ each key diametre ]) asOrderedCollection.
	(disposition positions associations asSortedCollection: [ :a :b | a value r <= b value r ]) do: [ :each |
		self libelleDe: each key a: each value dans: aCanvas occupes: occupes ]
]

{ #category : 'private' }
EbiosRMRadarDessin >> dessinerRayonsDans: aCanvas [

	| rayon |
	rayon := self class rayon.
	disposition tranches do: [ :tranche |
		tranche tranches allButFirstDo: [ :sousTranche |
			aCanvas add: (self rayonA: sousTranche debut longueur: rayon couleur: (Color gray: 0.7) largeur: 1) ].
		aCanvas add: (self rayonA: tranche debut longueur: rayon + 8 couleur: (Color gray: 0.35) largeur: 2) ]
]

{ #category : 'drawing' }
EbiosRMRadarDessin >> dessinerSecteursDans: aCanvas [
	"Sub-sector labels just outside the circle, sector labels beyond them."

	| rayon |
	rayon := self class rayon.
	disposition tranches do: [ :tranche |
		| profondeur direction |
		direction := tranche milieu cos abs @ tranche milieu sin abs.
		profondeur := 0.
		tranche tranches do: [ :sousTranche |
			| label |
			label := self
				         ajouterLibelle: sousTranche libelle
				         angle: sousTranche milieu
				         distance: rayon + 6
				         taille: 10
				         dans: aCanvas.
			profondeur := profondeur max: (label extent * direction) x + (label extent * direction) y + 6 ].
		self
			ajouterLibelle: tranche libelle
			angle: tranche milieu
			distance: rayon + 10 + profondeur
			taille: 12
			dans: aCanvas ]
]

{ #category : 'private' }
EbiosRMRadarDessin >> disque: unPoint [

	^ RSEllipse new
		  extent: unPoint diametre @ unPoint diametre;
		  color: unPoint couleur;
		  border: (RSBorder new
				   color: (unPoint critique
						    ifTrue: [ Color black ]
						    ifFalse: [ unPoint couleur muchDarker ]);
				   width: (unPoint critique
						    ifTrue: [ 3 ]
						    ifFalse: [ 1 ]);
				   yourself);
		  yourself
]

{ #category : 'accessing' }
EbiosRMRadarDessin >> disqueDe: unPoint [
	"The Roassal shape of the point, after drawing."

	^ disques at: unPoint ifAbsent: [ nil ]
]

{ #category : 'accessing' }
EbiosRMRadarDessin >> disposition [

	^ disposition
]

{ #category : 'private' }
EbiosRMRadarDessin >> etiquette: aString couleur: aColor a: aPoint dans: aCanvas [
	"A label on a rounded box, as the thresholds of fiche méthode 5."

	| label fond |
	label := RSLabel new
		         text: aString;
		         font: (self class police: 9);
		         color: Color white;
		         yourself.
	fond := RSBox new
		        extent: label extent + (10 @ 4);
		        cornerRadius: 6;
		        color: aColor;
		        position: aPoint;
		        yourself.
	label position: aPoint.
	aCanvas
		add: fond;
		add: label
]

{ #category : 'private' }
EbiosRMRadarDessin >> libelleDe: unPoint a: aPosition dans: aCanvas occupes: desRectangles [
	"Write the label inside the disc, or beside it where it hides no other disc and no other label: on the outer side first."

	| label demi ecart candidats |
	label := self
		         ajouterLibelle: unPoint libelle
		         a: aPosition
		         taille: 9
		         couleur: Color black
		         dans: aCanvas.
	radar libellesDedans ifTrue: [
		label color: (unPoint couleur luminance < 0.55
				 ifTrue: [ Color white ]
				 ifFalse: [ Color black ]).
		^ label ].
	demi := label extent / 2.
	ecart := unPoint diametre / 2 + 3.
	candidats := {
		             (ecart + demi x @ 0).
		             (ecart + demi x) negated @ 0.
		             (0 @ (ecart + demi y) negated).
		             (0 @ (ecart + demi y)) }.
	aPosition x < 0 ifTrue: [ candidats swap: 1 with: 2 ].
	label position: aPosition + (candidats
			 detect: [ :decalage |
				 | cadre |
				 cadre := Rectangle center: aPosition + decalage extent: label extent.
				 desRectangles noneSatisfy: [ :each | each intersects: cadre ] ]
			 ifNone: [ candidats first ]).
	desRectangles add: label encompassingRectangle.
	^ label
]

{ #category : 'accessing' }
EbiosRMRadarDessin >> radar [

	^ radar
]

{ #category : 'private' }
EbiosRMRadarDessin >> rayonA: anAngle longueur: aNumber couleur: aColor largeur: uneLargeur [

	^ RSLine new
		  startPoint: 0 @ 0;
		  endPoint: anAngle cos @ anAngle sin * aNumber;
		  color: aColor;
		  width: uneLargeur;
		  yourself
]

{ #category : 'initialization' }
EbiosRMRadarDessin >> setRadar: aRadar [

	radar := aRadar
]

{ #category : 'events' }
EbiosRMRadarDessin >> whenClicDo: aBlock [
	"aBlock receives the clicked point."

	blocClic := aBlock
]
