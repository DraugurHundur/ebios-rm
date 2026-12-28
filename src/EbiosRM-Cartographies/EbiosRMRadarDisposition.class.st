"
I compute where everything of a radar goes, without drawing: the slice of each visible sector, and the position of each visible point.

The distance of a point to the centre is given by the scale. Its angle is free inside its slice: the points of a slice are spread evenly, from the centre outwards (points on the same circle are spread among themselves), then each one is moved along its circle, as little as possible, until it overlaps no point already placed. When its circle is full, the point may move up to ecartMaximal units (3 % of the radius) towards or away from the centre, without leaving its zone. When the slice is too crowded, the point goes where it overlaps the least.
"
Class {
	#name : 'EbiosRMRadarDisposition',
	#superclass : 'Object',
	#instVars : [
		'radar',
		'rayon',
		'tranches',
		'positions'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'instance creation' }
EbiosRMRadarDisposition class >> radar: aRadar rayon: aNumber [

	^ self new
		  setRadar: aRadar rayon: aNumber;
		  calculer;
		  yourself
]

{ #category : 'private' }
EbiosRMRadarDisposition >> anglesPour: unPoint distance: r dans: uneTranche prefere: anAngle [
	"The possible angles in the slice, nearest to anAngle first."

	| marge debut fin |
	r < 1.0e-6 ifTrue: [ ^ { anAngle } ].
	marge := ((unPoint diametre / 2 + 3) / r min: 1) arcSin min: uneTranche fin - uneTranche debut * 0.45.
	debut := uneTranche debut + marge.
	fin := uneTranche fin - marge.
	^ ((0 to: 60) collect: [ :i | debut + (fin - debut * i / 60) ]) asSortedCollection: [ :a :b |
		  (a - anAngle) abs <= (b - anAngle) abs ]
]

{ #category : 'computing' }
EbiosRMRadarDisposition >> calculer [

	positions := IdentityDictionary new.
	tranches := self calculerTranches.
	tranches do: [ :tranche |
		tranche tranches do: [ :sousTranche |
			self placer: (radar pointsVisibles select: [ :each |
					 each secteur = tranche libelle and: [ each sousSecteur = sousTranche libelle ] ]) dans: sousTranche ].
		self placer: (radar pointsVisibles select: [ :each | each secteur = tranche libelle and: [ each sousSecteur isNil ] ]) dans: tranche ]
]

{ #category : 'private' }
EbiosRMRadarDisposition >> calculerTranches [

	| secteurs largeur |
	secteurs := radar secteursVisibles.
	secteurs ifEmpty: [ ^ #(  ) ].
	largeur := Float twoPi / secteurs size.
	^ secteurs withIndexCollect: [ :secteur :i |
		  | debut tranche n |
		  debut := Float halfPi negated + (i - 1 * largeur).
		  tranche := EbiosRMRadarTranche libelle: secteur libelle de: debut a: debut + largeur.
		  n := secteur sousSecteurs size.
		  tranche tranches: (secteur sousSecteurs withIndexCollect: [ :each :j |
				   EbiosRMRadarTranche libelle: each de: debut + (j - 1 * largeur / n) a: debut + (j * largeur / n) ]).
		  tranche ]
]

{ #category : 'accessing' }
EbiosRMRadarDisposition >> chevauchements [
	"The number of pairs of placed points whose discs overlap."

	| liste total |
	liste := positions associations.
	total := 0.
	1 to: liste size do: [ :i |
		i + 1 to: liste size do: [ :j |
			((liste at: i) value distanceTo: (liste at: j) value) < ((liste at: i) key diametre + (liste at: j) key diametre / 2) ifTrue: [
				total := total + 1 ] ] ].
	^ total
]

{ #category : 'private' }
EbiosRMRadarDisposition >> ecartDe: unPoint en: aPosition [
	"The smallest free space between the disc of unPoint at aPosition and the discs already placed: negative when they overlap."

	| ecart |
	ecart := Float infinity.
	positions keysAndValuesDo: [ :autre :position |
		ecart := ecart min: (aPosition distanceTo: position) - (unPoint diametre + autre diametre / 2) - 2 ].
	^ ecart
]

{ #category : 'private' }
EbiosRMRadarDisposition >> distancesPour: aFraction [
	"The distances where a point may go, its own first: when there is no room on its circle, it may move a little, inside its zone."

	| bande r |
	r := aFraction * rayon.
	bande := radar echelle cercles detect: [ :each | aFraction <= each fin ] ifNone: [ nil ].
	^ (#( 0 2 -2 4 -4 6 -6 ) collect: [ :each | r + each ]) select: [ :each |
		  each >= 0 and: [ bande isNil or: [ each / rayon between: bande debut and: bande fin ] ] ]
]

{ #category : 'accessing' }
EbiosRMRadarDisposition >> ecartMaximal [
	"How far a point may be moved from its exact distance to the centre."

	^ 6
]

{ #category : 'private' }
EbiosRMRadarDisposition >> placer: desPoints dans: uneTranche [

	| tries |
	tries := desPoints asSortedCollection: [ :a :b |
		         | fa fb |
		         fa := radar echelle fractionDe: a valeur.
		         fb := radar echelle fractionDe: b valeur.
		         fa < fb or: [ fa = fb and: [ a libelle <= b libelle ] ] ].
	tries withIndexDo: [ :each :i |
		| fraction memeCercle rang nombre prefere |
		fraction := radar echelle fractionDe: each valeur.
		memeCercle := tries select: [ :autre | (radar echelle fractionDe: autre valeur) = fraction ].
		memeCercle size > 1
			ifTrue: [
				rang := memeCercle indexOf: each.
				nombre := memeCercle size ]
			ifFalse: [
				rang := i.
				nombre := tries size ].
		prefere := uneTranche debut + (uneTranche fin - uneTranche debut * (rang - (1 / 2)) / nombre).
		positions at: each put: (self positionPour: each dans: uneTranche prefere: prefere) ]
]

{ #category : 'private' }
EbiosRMRadarDisposition >> positionPour: unPoint dans: uneTranche prefere: anAngle [
	"The first free position, searching along the circle of the point, then along nearby circles; else the one that overlaps the least."

	| meilleure meilleurEcart |
	meilleurEcart := Float infinity negated.
	(self distancesPour: (radar echelle fractionDe: unPoint valeur)) do: [ :r |
		(self anglesPour: unPoint distance: r dans: uneTranche prefere: anAngle) do: [ :angle |
			| position ecart |
			position := self positionAngle: angle distance: r.
			ecart := self ecartDe: unPoint en: position.
			ecart >= 0 ifTrue: [ ^ position ].
			ecart > meilleurEcart ifTrue: [
				meilleure := position.
				meilleurEcart := ecart ] ] ].
	^ meilleure
]

{ #category : 'accessing' }
EbiosRMRadarDisposition >> positionAngle: anAngle distance: r [

	^ anAngle cos @ anAngle sin * r
]

{ #category : 'accessing' }
EbiosRMRadarDisposition >> positionDe: unPoint [
	"The centre of the disc, the centre of the radar being 0@0, or nil if the point is not shown."

	^ positions at: unPoint ifAbsent: [ nil ]
]

{ #category : 'accessing' }
EbiosRMRadarDisposition >> positions [

	^ positions
]

{ #category : 'accessing' }
EbiosRMRadarDisposition >> radar [

	^ radar
]

{ #category : 'accessing' }
EbiosRMRadarDisposition >> rayon [

	^ rayon
]

{ #category : 'initialization' }
EbiosRMRadarDisposition >> setRadar: aRadar rayon: aNumber [

	radar := aRadar.
	rayon := aNumber
]

{ #category : 'accessing' }
EbiosRMRadarDisposition >> tranches [

	^ tranches
]
