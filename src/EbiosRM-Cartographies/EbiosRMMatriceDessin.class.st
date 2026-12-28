"
I draw a risk matrix with Roassal: coloured cells, the scales on both axes, a legend, and one rounded box (a pastille) per risk.

When a block is given with whenDeplacerDo:, the pastilles can be dragged to another cell. I never change the matrix: the pastille goes back to its place and the block receives the point, the severity and the likelihood of the target cell. The owner changes its model, then draws again.

With a block given with whenCaseDo:, a click on a cell gives its severity and likelihood to the block.

A risk that was moved (EbiosRMMatricePoint>>#estDeplace) is also shown at its initial place, dashed, with an arrow to its current place.

A cell is 150 units wide; its height grows with the number of risks in the fullest cell, so that no risk is ever hidden.
"
Class {
	#name : 'EbiosRMMatriceDessin',
	#superclass : 'EbiosRMDessin',
	#instVars : [
		'matrice',
		'pastilles',
		'fantomes',
		'cellules',
		'hauteurCellule',
		'cadreCible',
		'depart',
		'selection',
		'blocClic',
		'blocDeplacer',
		'blocCase'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'constants' }
EbiosRMMatriceDessin class >> couleurSelection [

	^ Color r: 0.1 g: 0.35 b: 0.8
]

{ #category : 'constants' }
EbiosRMMatriceDessin class >> ecart [

	^ 6
]

{ #category : 'constants' }
EbiosRMMatriceDessin class >> hauteurMinimale [

	^ 80
]

{ #category : 'constants' }
EbiosRMMatriceDessin class >> hauteurPastille [

	^ 24
]

{ #category : 'constants' }
EbiosRMMatriceDessin class >> largeurCellule [

	^ 150
]

{ #category : 'instance creation' }
EbiosRMMatriceDessin class >> matrice: uneMatrice [

	^ self new
		  setMatrice: uneMatrice;
		  yourself
]

{ #category : 'private' }
EbiosRMMatriceDessin >> ajouterLibelle: aString aDroiteEn: aPoint taille: aNumber couleur: aColor dans: aCanvas [
	"A label whose right end is at aPoint."

	| label |
	label := self ajouterLibelle: aString a: aPoint taille: aNumber couleur: aColor dans: aCanvas.
	label translateBy: (label extent x / 2) negated @ 0.
	^ label
]

{ #category : 'private' }
EbiosRMMatriceDessin >> appliquerSelection [

	pastilles keysAndValuesDo: [ :point :pastille |
		| choisi |
		choisi := selection notNil and: [ point == selection or: [ point objet == selection ] ].
		pastille shapes first border
			color: (choisi
					 ifTrue: [ self class couleurSelection ]
					 ifFalse: [ Color gray: 0.3 ]);
			width: (choisi
					 ifTrue: [ 3 ]
					 ifFalse: [ 1 ]) ]
]

{ #category : 'geometry' }
EbiosRMMatriceDessin >> celluleEn: aPoint [
	"Answer the cell under aPoint of the canvas, as gravite @ vraisemblance, or nil."

	| g v |
	(aPoint x < 0 or: [ aPoint y < 0 ]) ifTrue: [ ^ nil ].
	v := (aPoint x / self class largeurCellule) floor + 1.
	g := matrice nombreGravites - (aPoint y / hauteurCellule) floor.
	(matrice estGravite: g vraisemblance: v) ifFalse: [ ^ nil ].
	^ g @ v
]

{ #category : 'geometry' }
EbiosRMMatriceDessin >> centreDeGravite: g vraisemblance: v [

	^ (self origineDeGravite: g vraisemblance: v) + ((self class largeurCellule / 2) @ (hauteurCellule / 2))
]

{ #category : 'private' }
EbiosRMMatriceDessin >> deposer: unePastille [
	"End of a drag: the pastille goes back to its place; a move to another cell is given to the owner."

	| point cible |
	point := unePastille model.
	cible := self celluleEn: unePastille position.
	self montrerCible: nil.
	unePastille translateTo: depart.
	(cible notNil and: [ cible ~= (point gravite @ point vraisemblance) ]) ifTrue: [
		blocDeplacer value: point value: cible x value: cible y ]
]

{ #category : 'drawing' }
EbiosRMMatriceDessin >> dessinerAxesDans: aCanvas [

	| largeur hauteur couleur |
	largeur := matrice nombreVraisemblances * self class largeurCellule.
	hauteur := matrice nombreGravites * hauteurCellule.
	couleur := Color r: 0.05 g: 0.15 b: 0.3.
	{
		((0 @ hauteur) -> (0 @ -30)).
		((0 @ hauteur) -> ((largeur + 24) @ hauteur)) } do: [ :each |
		aCanvas add: (RSLine new
				 startPoint: each key;
				 endPoint: each value;
				 color: couleur;
				 width: 2;
				 markerEnd: (RSShapeFactory arrow
						  size: 10;
						  color: couleur;
						  yourself);
				 yourself) ].
	1 to: matrice nombreGravites do: [ :g |
		| y |
		y := (self centreDeGravite: g vraisemblance: 1) y.
		self ajouterLibelle: g printString aDroiteEn: -14 @ (y - 8) taille: 14 couleur: couleur dans: aCanvas.
		self ajouterLibelle: (matrice libellesGravite at: g) aDroiteEn: -14 @ (y + 10) taille: 9 couleur: Color darkGray dans: aCanvas ].
	1 to: matrice nombreVraisemblances do: [ :v |
		| x |
		x := (self centreDeGravite: 1 vraisemblance: v) x.
		self ajouterLibelle: v printString a: x @ (hauteur + 18) taille: 14 couleur: couleur dans: aCanvas.
		self ajouterLibelle: (matrice libellesVraisemblance at: v) a: x @ (hauteur + 36) taille: 9 couleur: Color darkGray dans: aCanvas ].
	self ajouterLibelle: 'Gravité' aDroiteEn: -14 @ -24 taille: 11 couleur: couleur dans: aCanvas.
	"Under the scale rather than at the end of the arrow: the matrix is narrower, so larger in its window."
	self ajouterLibelle: 'Vraisemblance' a: (largeur / 2) @ (hauteur + 56) taille: 11 couleur: couleur dans: aCanvas
]

{ #category : 'drawing' }
EbiosRMMatriceDessin >> dessinerCellulesDans: aCanvas [

	cellules := Dictionary new.
	1 to: matrice nombreGravites do: [ :g |
		1 to: matrice nombreVraisemblances do: [ :v |
			| boite |
			boite := RSBox new
				         extent: (self class largeurCellule - 3) @ (hauteurCellule - 3);
				         color: (self couleurDeCaseGravite: g vraisemblance: v);
				         position: (self centreDeGravite: g vraisemblance: v);
				         yourself.
			matrice montreStrategies ifFalse: [
				boite border: (RSBorder new
						 color: (Color gray: 0.6);
						 width: 1;
						 yourself) ].
			blocCase ifNotNil: [ boite when: RSMouseClick do: [ :evt | blocCase value: g value: v ] for: self ].
			cellules at: g @ v put: boite.
			aCanvas add: boite ] ]
]

{ #category : 'drawing' }
EbiosRMMatriceDessin >> dessinerDans: aCanvas [

	| groupes |
	groupes := self formesParCellule.
	hauteurCellule := self hauteurPour: groupes.
	self dessinerCellulesDans: aCanvas.
	self dessinerAxesDans: aCanvas.
	groupes keysAndValuesDo: [ :cellule :formes | self ranger: formes dansGravite: cellule x vraisemblance: cellule y ].
	"The arrows first: they pass under the pastilles."
	fantomes keysAndValuesDo: [ :point :fantome | aCanvas add: (self flecheDe: fantome vers: (pastilles at: point)) ].
	fantomes do: [ :each | aCanvas add: each ].
	pastilles do: [ :each | aCanvas add: each ].
	self dessinerLegendeDans: aCanvas.
	self dessinerTitreDans: aCanvas.
	cadreCible := RSBox new
		              extent: (self class largeurCellule - 3) @ (hauteurCellule - 3);
		              noPaint;
		              border: (RSBorder new
				               color: self class couleurSelection;
				               width: 3;
				               yourself);
		              yourself.
	self appliquerSelection.
	^ aCanvas
]

{ #category : 'drawing' }
EbiosRMMatriceDessin >> dessinerLegendeDans: aCanvas [

	| x y |
	x := 0.
	y := matrice nombreGravites * hauteurCellule + 84.
	(matrice montreStrategies ifTrue: [ EbiosRMMatrice strategies ] ifFalse: [ #(  ) ]) do: [ :each |
		| label |
		aCanvas add: (RSBox new
				 extent: 16 @ 16;
				 color: (Color white mixed: 0.45 with: (EbiosRMMatrice couleurDe: each));
				 position: (x + 8) @ y;
				 yourself).
		label := self ajouterLibelle: (EbiosRMMatrice libelleDe: each) a: 0 @ y taille: 10 couleur: Color black dans: aCanvas.
		label translateTo: (x + 24 + (label extent x / 2)) @ y.
		x := x + 24 + label extent x + 24 ].
	"The line is always there, even blank: the drawing keeps its size, and the camera its scale, when the first risk is moved."
	(self ajouterLibelle: self consigne a: 0 @ (y + 24) taille: 10 couleur: Color darkGray dans: aCanvas)
		in: [ :label | label translateTo: (label extent x / 2) @ (y + 24) ]
]

{ #category : 'drawing' }
EbiosRMMatriceDessin >> consigne [

	| phrases |
	phrases := OrderedCollection new.
	blocDeplacer ifNotNil: [ phrases add: 'Glissez un risque dans une autre case pour le réévaluer' ].
	blocCase ifNotNil: [ phrases add: 'Cliquez une case pour changer sa stratégie' ].
	fantomes ifNotEmpty: [ phrases add: 'en pointillés : position avant réévaluation' ].
	phrases ifEmpty: [ ^ ' ' ].
	^ (String streamContents: [ :flux | phrases do: [ :each | flux nextPutAll: each ] separatedBy: [ flux nextPutAll: ' ; ' ] ])
		  capitalized
]

{ #category : 'drawing' }
EbiosRMMatriceDessin >> dessinerTitreDans: aCanvas [

	matrice titre ifNil: [ ^ self ].
	self
		ajouterLibelle: matrice titre
		a: (matrice nombreVraisemblances * self class largeurCellule / 2) @ -56
		taille: 16
		couleur: Color black
		dans: aCanvas
]

{ #category : 'private' }
EbiosRMMatriceDessin >> fantome: unPoint [
	"The initial place of a moved risk."

	| label boite |
	label := RSLabel new
		         text: unPoint libelle;
		         font: (self class police: 10);
		         color: (Color gray: 0.4);
		         yourself.
	boite := RSBox new
		         extent: (label extent x + 16 max: 36) @ self class hauteurPastille;
		         cornerRadius: 12;
		         color: (Color white alpha: 0.6);
		         border: (RSBorder new
				          color: (Color gray: 0.4);
				          width: 1;
				          dashArray: #( 4 3 );
				          yourself);
		         yourself.
	^ RSComposite new
		  shapes: {
				  boite.
				  label };
		  model: unPoint;
		  @ (EbiosRMInfoBulle texte: [ :p | p libelle , ' : position avant réévaluation' ]);
		  yourself
]

{ #category : 'private' }
EbiosRMMatriceDessin >> flecheDe: unFantome vers: unePastille [
	"An arc from the initial place to the current one. It leaves and enters the pastilles on the same side, so that it does not run along the row through the other pastilles. It follows the pastille while it is dragged."

	^ RSBezier new
		  from: unFantome;
		  to: unePastille;
		  controlPointsController: (RSBlockCPController new
				   block: [ :ligne | self pointsDeControleDe: ligne from vers: ligne to ];
				   yourself);
		  color: (Color gray: 0.25);
		  width: 1.5;
		  markerEnd: (RSShapeFactory arrow
				   size: 8;
				   color: (Color gray: 0.25);
				   yourself);
		  yourself
]

{ #category : 'private' }
EbiosRMMatriceDessin >> formesParCellule [
	"Create the pastilles and the dashed shapes, grouped by cell: the pastilles first, then the shapes of the initial places."

	| groupes |
	pastilles := IdentityDictionary new.
	fantomes := IdentityDictionary new.
	groupes := Dictionary new.
	matrice points do: [ :each |
		(groupes at: each gravite @ each vraisemblance ifAbsentPut: [ OrderedCollection new ]) add: (pastilles at: each put: (self pastille: each)) ].
	(matrice points select: [ :each | each estDeplace ]) do: [ :each |
		(groupes at: each graviteInitiale @ each vraisemblanceInitiale ifAbsentPut: [ OrderedCollection new ]) add:
			(fantomes at: each put: (self fantome: each)) ].
	^ groupes
]

{ #category : 'geometry' }
EbiosRMMatriceDessin >> hauteurCellule [

	^ hauteurCellule
]

{ #category : 'private' }
EbiosRMMatriceDessin >> hauteurPour: desGroupes [

	| lignes |
	lignes := desGroupes inject: 1 into: [ :max :formes | max max: (self lignesDe: formes) size ].
	^ lignes * (self class hauteurPastille + self class ecart) - self class ecart + (2 * self class ecart) + 4 max: self class hauteurMinimale
]

{ #category : 'private' }
EbiosRMMatriceDessin >> lignesDe: desFormes [
	"Split the shapes of a cell into rows that fit its width."

	| lignes ligne largeur utile |
	utile := self class largeurCellule - (3 * self class ecart).
	lignes := OrderedCollection new.
	ligne := OrderedCollection new.
	largeur := 0.
	desFormes do: [ :each |
		| w |
		w := each encompassingRectangle width.
		(ligne notEmpty and: [ largeur + self class ecart + w > utile ]) ifTrue: [
			lignes add: ligne.
			ligne := OrderedCollection new.
			largeur := 0 ].
		largeur := ligne isEmpty
			           ifTrue: [ w ]
			           ifFalse: [ largeur + self class ecart + w ].
		ligne add: each ].
	ligne ifNotEmpty: [ lignes add: ligne ].
	^ lignes
]

{ #category : 'accessing' }
EbiosRMMatriceDessin >> matrice [

	^ matrice
]

{ #category : 'private' }
EbiosRMMatriceDessin >> montrerCible: uneCellule [
	"Frame the cell where a dragged pastille would go."

	| canvas |
	canvas := cellules anyOne canvas.
	uneCellule ifNil: [
		cadreCible isInACanvas ifTrue: [ cadreCible remove ].
		^ self ].
	cadreCible position: (self centreDeGravite: uneCellule x vraisemblance: uneCellule y).
	cadreCible isInACanvas ifFalse: [ canvas add: cadreCible ]
]

{ #category : 'geometry' }
EbiosRMMatriceDessin >> origineDeGravite: g vraisemblance: v [
	"Top left corner of the cell."

	^ (v - 1 * self class largeurCellule) @ (matrice nombreGravites - g * hauteurCellule)
]

{ #category : 'private' }
EbiosRMMatriceDessin >> pastille: unPoint [

	| label boite composite |
	label := RSLabel new
		         text: unPoint libelle;
		         font: (self class police: 10);
		         color: Color black;
		         yourself.
	boite := RSBox new
		         extent: (label extent x + 16 max: 36) @ self class hauteurPastille;
		         cornerRadius: 12;
		         color: (unPoint couleur ifNil: [ Color white ]);
		         border: (RSBorder new
				          color: (Color gray: 0.3);
				          width: 1;
				          yourself);
		         yourself.
	composite := RSComposite new
		             shapes: {
				             boite.
				             label };
		             model: unPoint;
		             yourself.
	composite @ (EbiosRMInfoBulle texte: [ :p | p infobulle ]).
	composite when: RSMouseClick do: [ :evt | blocClic ifNotNil: [ blocClic value: unPoint ] ] for: self.
	composite when: RSMouseDragStart do: [ :evt | self commencerGlisser: composite ] for: self.
	composite when: RSMouseDragging do: [ :evt | self glisser: composite de: (evt camera distanceFromPixelToSpace: evt step). evt signalUpdate ] for: self.
	composite when: RSMouseDragEnd do: [ :evt | blocDeplacer ifNotNil: [ self deposer: composite ]. evt signalUpdate ] for: self.
	^ composite
]

{ #category : 'accessing' }
EbiosRMMatriceDessin >> pastilleDe: unObjet [
	"The shape of the risk whose object, or point, is unObjet."

	pastilles keysAndValuesDo: [ :point :pastille | (point == unObjet or: [ point objet == unObjet ]) ifTrue: [ ^ pastille ] ].
	^ nil
]

{ #category : 'accessing' }
EbiosRMMatriceDessin >> fantomeDe: unObjet [

	fantomes keysAndValuesDo: [ :point :fantome | (point == unObjet or: [ point objet == unObjet ]) ifTrue: [ ^ fantome ] ].
	^ nil
]

{ #category : 'private' }
EbiosRMMatriceDessin >> commencerGlisser: unePastille [

	blocDeplacer ifNil: [ ^ self ].
	depart := unePastille position.
	unePastille pushFront
]

{ #category : 'private' }
EbiosRMMatriceDessin >> glisser: unePastille de: aPoint [

	blocDeplacer ifNil: [ ^ self ].
	unePastille translateBy: aPoint.
	self montrerCible: (self celluleEn: unePastille position)
]

{ #category : 'private' }
EbiosRMMatriceDessin >> pointsDeControleDe: uneForme vers: uneAutre [
	"The four points of a cubic Bezier curve, bent to the left of the move: above the row for a move to the left."

	| a b d longueur normale hauteur depart arrivee |
	a := uneForme position.
	b := uneAutre position.
	d := b - a.
	longueur := d r max: 1.
	normale := (d y negated / longueur) @ (d x / longueur).
	normale y > 0 ifTrue: [ normale := normale negated ].
	hauteur := longueur * 0.25 min: 30 max: 14.
	depart := a + (normale * (self demiTaille: uneForme selon: normale)).
	arrivee := b + (normale * (self demiTaille: uneAutre selon: normale)).
	^ {
		  depart.
		  (depart + (normale * hauteur)).
		  (arrivee + (normale * hauteur)).
		  arrivee }
]

{ #category : 'private' }
EbiosRMMatriceDessin >> demiTaille: uneForme selon: aDirection [
	"Distance from the centre of the box to its border, along aDirection."

	| e |
	e := uneForme encompassingRectangle extent / 2.
	^ aDirection x abs < 0.001
		  ifTrue: [ e y ]
		  ifFalse: [
			  aDirection y abs < 0.001
				  ifTrue: [ e x ]
				  ifFalse: [ e x / aDirection x abs min: e y / aDirection y abs ] ]
]

{ #category : 'private' }
EbiosRMMatriceDessin >> ranger: desFormes dansGravite: g vraisemblance: v [
	"Rows centred in the cell, the block of rows centred vertically."

	| lignes origine h y |
	lignes := self lignesDe: desFormes.
	origine := self origineDeGravite: g vraisemblance: v.
	h := self class hauteurPastille.
	y := origine y + (hauteurCellule - (lignes size * (h + self class ecart) - self class ecart) / 2) + (h / 2).
	lignes do: [ :ligne |
		| largeur x |
		largeur := (ligne inject: 0 into: [ :sum :each | sum + each encompassingRectangle width ]) + (ligne size - 1 * self class ecart).
		x := origine x + (self class largeurCellule - largeur / 2).
		ligne do: [ :each |
			each translateTo: (x + (each encompassingRectangle width / 2)) @ y.
			x := x + each encompassingRectangle width + self class ecart ].
		y := y + h + self class ecart ]
]

{ #category : 'accessing' }
EbiosRMMatriceDessin >> selectionner: unObjet [
	"Frame the pastille of the risk whose object, or point, is unObjet; nil frames none."

	selection := unObjet.
	pastilles ifNil: [ ^ self ].
	self appliquerSelection.
	"#invalidate, not #signalUpdate: a border changed alone is not drawn again by it (J49)."
	pastilles ifNotEmpty: [ pastilles anyOne canvas ifNotNil: [ :c | c invalidate ] ]
]

{ #category : 'initialization' }
EbiosRMMatriceDessin >> setMatrice: uneMatrice [

	matrice := uneMatrice
]

{ #category : 'events' }
EbiosRMMatriceDessin >> whenClicDo: aBlock [
	"aBlock receives the clicked point."

	blocClic := aBlock
]

{ #category : 'events' }
EbiosRMMatriceDessin >> whenDeplacerDo: aBlock [
	"Make the pastilles draggable. aBlock receives the point, then the severity and the likelihood of the target cell."

	blocDeplacer := aBlock
]

{ #category : 'private' }
EbiosRMMatriceDessin >> couleurDeCaseGravite: g vraisemblance: v [

	matrice montreStrategies ifFalse: [ ^ Color white ].
	^ Color white mixed: 0.45 with: (EbiosRMMatrice couleurDe: (matrice strategieEnGravite: g vraisemblance: v))
]

{ #category : 'accessing' }
EbiosRMMatriceDessin >> caseGravite: g vraisemblance: v [
	"The shape of a cell."

	^ cellules at: g @ v
]

{ #category : 'events' }
EbiosRMMatriceDessin >> whenCaseDo: aBlock [
	"Call before drawing. aBlock receives the severity and the likelihood of the cell clicked."

	blocCase := aBlock
]
