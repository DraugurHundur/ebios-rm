"
I draw an attack graph with Roassal, as in fiche méthode 8 of ANSSI: one band per phase of the attack sequence, the actions as boxes with their ratings, the links with horizontal and vertical segments. EbiosRMGrapheDisposition places everything; I give it the size of each box, measured from its wrapped text.

Each box shows the probability of success (Pr) and the technical difficulty (Diff) of the action, with the cumulated indices in brackets. Where several links come into an action, they meet at a junction marked OU or ET. A link that goes back to an earlier phase is drawn dashed in orange: the graph is valid, but its phases are not in order.

Each operating mode has its own colour, with its number near its start and in the legend under the graph, as on the figures of fiche méthode 8 (EbiosRMGrapheAttaque>>#modesOperatoires). A link shared by several modes stays dark blue.

The most critical actions (EbiosRMNoeudAttaque>>#critique:) have a thick orange frame and say « Critique »; the links of the way brought out (EbiosRMGrapheAttaque>>#chemin:) are thick; a legend tells both (J46).

A click on an action gives the node to the block set with whenClicDo:.
"
Class {
	#name : 'EbiosRMGrapheDessin',
	#superclass : 'EbiosRMDessin',
	#instVars : [
		'graphe',
		'disposition',
		'boites',
		'selection',
		'blocClic',
		'lignes'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'colours' }
EbiosRMGrapheDessin class >> couleurBande [

	^ Color r: 0.72 g: 0.77 b: 0.84
]

{ #category : 'colours' }
EbiosRMGrapheDessin class >> couleurLien [

	^ Color r: 0.1 g: 0.2 b: 0.4
]

{ #category : 'colours' }
EbiosRMGrapheDessin class >> couleurMode: anInteger [
	"Red, green, blue as in fiche méthode 8, then other colours that stay apart from them."

	| couleurs |
	couleurs := {
		            (Color r: 0.86 g: 0.13 b: 0.13).
		            (Color r: 0.13 g: 0.6 b: 0.25).
		            (Color r: 0.1 g: 0.45 b: 0.8).
		            (Color r: 0.6 g: 0.25 b: 0.7).
		            (Color r: 0.9 g: 0.5 b: 0.05).
		            (Color r: 0.05 g: 0.6 b: 0.6).
		            (Color r: 0.55 g: 0.35 b: 0.2).
		            (Color r: 0.85 g: 0.3 b: 0.6) }.
	^ couleurs at: anInteger - 1 \\ couleurs size + 1
]

{ #category : 'colours' }
EbiosRMGrapheDessin class >> couleurObjectif [

	^ Color r: 0.98 g: 0.6 b: 0.6
]

{ #category : 'colours' }
EbiosRMGrapheDessin class >> couleurSelection [

	^ Color r: 0.1 g: 0.45 b: 0.95
]

{ #category : 'colours' }
EbiosRMGrapheDessin class >> couleurSource [

	^ Color r: 0.45 g: 0.17 b: 0.42
]

{ #category : 'instance creation' }
EbiosRMGrapheDessin class >> graphe: unGraphe [

	^ self new
		  setGraphe: unGraphe;
		  yourself
]

{ #category : 'constants' }
EbiosRMGrapheDessin class >> hauteurLigne [

	^ 12
]

{ #category : 'constants' }
EbiosRMGrapheDessin class >> hauteurPied [

	^ 17
]

{ #category : 'constants' }
EbiosRMGrapheDessin class >> largeurTexte [

	^ 132
]

{ #category : 'constants' }
EbiosRMGrapheDessin class >> taillePolice [

	^ 9
]

{ #category : 'private' }
EbiosRMGrapheDessin >> ajouterLien: desPoints fleche: aBoolean couleur: aColor epais: epais tirets: unBooleen dans: aCanvas [

	| ligne |
	ligne := RSPolyline new
		         controlPoints: desPoints asArray;
		         color: aColor;
		         width: (epais ifTrue: [ 4 ] ifFalse: [ 1.6 ]);
		         yourself.
	aBoolean ifTrue: [
		ligne markerEnd: (RSShapeFactory arrow
				 size: (epais ifTrue: [ 12 ] ifFalse: [ 8 ]);
				 color: aColor;
				 yourself) ].
	unBooleen ifTrue: [ ligne dashArray: #( 5 4 ) ].
	aCanvas add: ligne.
	lignes add: ligne.
	^ ligne
]

{ #category : 'private' }
EbiosRMGrapheDessin >> appliquerSelection [

	boites keysAndValuesDo: [ :noeud :boite |
		| choisi |
		choisi := selection notNil and: [ noeud == selection or: [ noeud objet == selection ] ].
		boite shapes first border
			color: (choisi
					 ifTrue: [ self class couleurSelection ]
					 ifFalse: [ self couleurBordDe: noeud ]);
			width: (choisi
					 ifTrue: [ 3 ]
					 ifFalse: [ noeud estCritique ifTrue: [ 3 ] ifFalse: [ 1 ] ]) ]
]

{ #category : 'accessing' }
EbiosRMGrapheDessin >> boiteDe: unObjet [
	"The shape of the node whose object, or node, is unObjet."

	boites keysAndValuesDo: [ :noeud :boite | (noeud == unObjet or: [ noeud objet == unObjet ]) ifTrue: [ ^ boite ] ].
	^ nil
]

{ #category : 'accessing' }
EbiosRMGrapheDessin >> boites [

	^ boites
]

{ #category : 'private' }
EbiosRMGrapheDessin >> couleurBordDe: unNoeud [

	unNoeud estObjectif ifTrue: [ ^ Color r: 0.85 g: 0.15 b: 0.2 ].
	unNoeud estCritique ifTrue: [ ^ self class couleurCritique ].
	unNoeud estEstompe ifTrue: [ ^ Color gray: 0.75 ].
	^ Color gray: 0.45
]

{ #category : 'private' }
EbiosRMGrapheDessin >> creerBoite: unNoeud [

	| taille forme texte formes y pied |
	taille := self tailleDe: unNoeud.
	forme := RSBox new
		         extent: taille;
		         cornerRadius: (unNoeud estSource
				          ifTrue: [ taille y / 2 ]
				          ifFalse: [ 5 ]);
		         color: (unNoeud estSource
				          ifTrue: [ self class couleurSource ]
				          ifFalse: [
					          unNoeud estObjectif
						          ifTrue: [ self class couleurObjectif ]
						          ifFalse: [ Color white ] ]);
		         border: (RSBorder new
				          color: (self couleurBordDe: unNoeud);
				          width: 1;
				          yourself);
		         yourself.
	formes := OrderedCollection with: forme.
	texte := self lignesDe: unNoeud.
	pied := self piedDe: unNoeud.
	y := taille y negated / 2 + 5 + (self class hauteurLigne / 2).
	texte do: [ :ligne |
		formes add: ((self
				  label: ligne
				  couleur: (unNoeud estSource
						   ifTrue: [ Color white ]
						   ifFalse: [ unNoeud estEstompe ifTrue: [ Color gray: 0.62 ] ifFalse: [ Color black ] ]))
				 position: 0 @ y;
				 yourself).
		y := y + self class hauteurLigne ].
	pied ifNotNil: [
		formes add: (RSLine new
				 startPoint: taille x negated / 2 @ (taille y / 2 - self class hauteurPied);
				 endPoint: taille x / 2 @ (taille y / 2 - self class hauteurPied);
				 color: (Color gray: 0.75);
				 yourself).
		formes add: ((self label: pied couleur: (Color gray: 0.15))
				 position: 0 @ (taille y / 2 - (self class hauteurPied / 2));
				 yourself) ].
	^ RSComposite new
		  shapes: formes;
		  model: unNoeud;
		  yourself
]

{ #category : 'drawing' }
EbiosRMGrapheDessin >> dessinerBandesDans: aCanvas hauteur: aNumber [

	disposition bandes doWithIndex: [ :intervalle :k |
		aCanvas add: (RSBox new
				 fromRectangle: (intervalle first @ -44 corner: intervalle last @ (aNumber + 16));
				 color: self class couleurBande;
				 yourself).
		self
			ajouterLibelle: (graphe phases at: k) asUppercase
			a: (intervalle first + intervalle last / 2) @ -28
			taille: 12
			couleur: (Color r: 0.1 g: 0.15 b: 0.3)
			dans: aCanvas ]
]

{ #category : 'drawing' }
EbiosRMGrapheDessin >> dessinerDans: aCanvas [

	| hauteur |
	graphe cumuler.
	lignes := OrderedCollection new.
	disposition := EbiosRMGrapheDisposition graphe: graphe tailles: [ :noeud | self tailleDe: noeud ].
	hauteur := disposition hauteur.
	self dessinerBandesDans: aCanvas hauteur: hauteur.
	self dessinerTitreDans: aCanvas.
	self dessinerLiensDans: aCanvas.
	self dessinerModesDans: aCanvas hauteur: hauteur.
	self dessinerPointsCritiquesDans: aCanvas hauteur: hauteur.
	boites := IdentityDictionary new.
	graphe noeuds do: [ :noeud |
		| boite |
		boite := self creerBoite: noeud.
		boite position: (disposition centreDe: noeud).
		boite @ (EbiosRMInfoBulle texte: [ :n | self infobulleDe: n ]).
		boite when: RSMouseClick do: [ :evt | blocClic ifNotNil: [ blocClic value: noeud ] ] for: self.
		aCanvas add: boite.
		boites at: noeud put: boite ].
	self appliquerSelection.
	^ aCanvas
]

{ #category : 'drawing' }
EbiosRMGrapheDessin >> dessinerLiensDans: aCanvas [

	| arrivees |
	arrivees := IdentitySet new.
	graphe arcs do: [ :arc |
		(disposition arcsArriere includes: arc)
			ifTrue: [ self ajouterLien: (disposition trajetDe: arc) fleche: true couleur: Color orange epais: (graphe surLeChemin: arc) tirets: true dans: aCanvas ]
			ifFalse: [
				| jonction |
				jonction := disposition jonctionDe: arc value.
				(graphe manque: arc)
					ifTrue: [ self ajouterLien: (disposition trajetDe: arc) fleche: jonction isNil couleur: self class couleurCritique epais: true tirets: true dans: aCanvas ]
					ifFalse: [ self ajouterLien: (disposition trajetDe: arc) fleche: jonction isNil couleur: (self couleurDe: { arc }) epais: (graphe surLeChemin: arc) tirets: false dans: aCanvas ].
				jonction ifNotNil: [ arrivees add: arc value ] ] ].
	arrivees do: [ :noeud |
		| jonction |
		jonction := disposition jonctionDe: noeud.
		self ajouterLien: { jonction. (disposition rectangleDe: noeud) leftCenter } fleche: true couleur: (self couleurDe: (graphe arcs select: [ :arc | arc value == noeud ])) epais: (graphe arcs anySatisfy: [ :arc | arc value == noeud and: [ graphe surLeChemin: arc ] ]) tirets: false dans: aCanvas.
		aCanvas add: (RSBox new
				 extent: 22 @ 14;
				 cornerRadius: 3;
				 color: (noeud estEt
						  ifTrue: [ Color r: 0.85 g: 0.45 b: 0.1 ]
						  ifFalse: [ Color r: 0.1 g: 0.6 b: 0.65 ]);
				 position: jonction;
				 yourself).
		aCanvas add: ((self label: (noeud estEt ifTrue: [ 'ET' ] ifFalse: [ 'OU' ]) couleur: Color white)
				 position: jonction;
				 yourself) ]
]

{ #category : 'drawing' }
EbiosRMGrapheDessin >> dessinerModesDans: aCanvas hauteur: aNumber [
	"The number of each operating mode at the end of its first link that belongs to it alone (two modes often start from the same action), and a legend under the bands."

	| modes y |
	modes := graphe modesOperatoires.
	modes size < 2 ifTrue: [ ^ self ].
	modes doWithIndex: [ :dernier :m |
		(graphe ordreTopologique
			 inject: nil
			 into: [ :trouve :noeud |
				 trouve ifNil: [
					 graphe arcs detect: [ :arc | arc key == noeud and: [ (graphe modesDe: arc) asArray = { m } ] ] ifNone: [ nil ] ] ])
			ifNotNil: [ :arc |
				| fin |
				fin := (disposition trajetDe: arc) last.
				(disposition jonctionDe: arc value) ifNotNil: [ fin := fin - (22 @ 0) ].
				self pastilleMode: m en: fin + (-18 @ -10) dans: aCanvas ] ].
	y := aNumber + 40.
	modes doWithIndex: [ :dernier :m |
		| texte label |
		self pastilleMode: m en: (disposition bandes first first + 8) @ y dans: aCanvas.
		texte := graphe nomModes , ' ' , m printString , ' : ' , (graphe libelleMode: m).
		(dernier notNil and: [ (self piedDe: dernier) notNil ]) ifTrue: [
			(graphe cumulsDuMode: m) ifNotNil: [ :cumuls | texte := texte , ' ; indices cumulés : ' , (self texteCumuls: cumuls) ] ].
		label := self ajouterLibelle: texte a: 0 @ y taille: 10 couleur: (self class couleurMode: m) dans: aCanvas.
		label position: (disposition bandes first first + 22 + (label width / 2)) @ y.
		y := y + 20 ]
]

{ #category : 'drawing' }
EbiosRMGrapheDessin >> dessinerTitreDans: aCanvas [

	| label |
	label := self ajouterLibelle: graphe titre a: 0 @ -70 taille: 14 couleur: Color black dans: aCanvas.
	label position: (label width / 2 + disposition bandes first first) @ -70
]

{ #category : 'private' }
EbiosRMGrapheDessin >> couleurDe: desArcs [
	"The colour of the mode that uses all of desArcs, or dark blue if they belong to several modes."

	| modes |
	graphe modesOperatoires size < 2 ifTrue: [ ^ self class couleurLien ].
	modes := (desArcs collect: [ :arc | (graphe modesDe: arc) asArray ]) asSet.
	^ (modes size = 1 and: [ modes anyOne size = 1 ])
		  ifTrue: [ self class couleurMode: modes anyOne first ]
		  ifFalse: [ self class couleurLien ]
]

{ #category : 'accessing' }
EbiosRMGrapheDessin >> disposition [

	^ disposition
]

{ #category : 'private' }
EbiosRMGrapheDessin >> indice: unNombre cumul: unCumul [

	| flux |
	flux := String new writeStream.
	flux nextPutAll: (unNombre ifNil: [ '-' ] ifNotNil: [ unNombre printString ]).
	unCumul ifNotNil: [ flux nextPutAll: ' (' , unCumul printString , ')' ].
	^ flux contents
]

{ #category : 'private' }
EbiosRMGrapheDessin >> texteCumuls: unePaire [
	"unePaire: the cumulated probability and difficulty of an operating mode."

	^ 'Pr ' , (self indice: unePaire first cumul: nil) , (self avecDifficulte ifTrue: [ ' · Diff ' , (self indice: unePaire second cumul: nil) ] ifFalse: [ '' ])
]

{ #category : 'private' }
EbiosRMGrapheDessin >> infobulleDe: unNoeud [

	| flux |
	flux := String new writeStream.
	flux nextPutAll: unNoeud libelle.
	unNoeud estAction ifTrue: [
		flux
			cr;
			nextPutAll: 'Phase : ' , (graphe phases at: unNoeud phase) ].
	(graphe predecesseursDe: unNoeud) size > 1 ifTrue: [
		flux
			cr;
			nextPutAll: (unNoeud estEt
					 ifTrue: [ 'Exige toutes les actions qui y mènent (ET)' ]
					 ifFalse: [ 'Une des actions qui y mènent suffit (OU)' ]) ].
	(self piedDe: unNoeud) ifNotNil: [ :pied |
		flux
			cr;
			nextPutAll: (self avecDifficulte ifTrue: [ 'Probabilité de succès, difficulté technique' ] ifFalse: [ 'Probabilité de succès' ]) , ' ; entre parenthèses, les indices cumulés : ';
			cr;
			nextPutAll: pied ].
	^ flux contents
]

{ #category : 'private' }
EbiosRMGrapheDessin >> label: aString couleur: aColor [

	^ RSLabel new
		  text: aString;
		  font: (self class police: self class taillePolice);
		  color: aColor;
		  yourself
]

{ #category : 'accessing' }
EbiosRMGrapheDessin >> lignes [
	"The lines of the links, as drawn."

	^ lignes
]

{ #category : 'private' }
EbiosRMGrapheDessin >> lignesDe: unNoeud [
	"The text of unNoeud, cut into lines that fit the width of a box."

	| police resultat courante |
	police := self class police: self class taillePolice.
	resultat := OrderedCollection new.
	courante := ''.
	(unNoeud libelle substrings: ' ') do: [ :mot |
		| essai |
		essai := courante isEmpty
			         ifTrue: [ mot ]
			         ifFalse: [ courante , ' ' , mot ].
		((police widthOfString: essai) > self class largeurTexte and: [ courante notEmpty ])
			ifTrue: [
				resultat add: courante.
				courante := mot ]
			ifFalse: [ courante := essai ] ].
	courante ifNotEmpty: [ resultat add: courante ].
	^ resultat ifEmpty: [ OrderedCollection with: '' ]
]

{ #category : 'private' }
EbiosRMGrapheDessin >> pastilleMode: anInteger en: aPoint dans: aCanvas [

	aCanvas add: (RSEllipse new
			 extent: 16 @ 16;
			 color: Color white;
			 border: (RSBorder new
					  color: (self class couleurMode: anInteger);
					  width: 1.5;
					  yourself);
			 position: aPoint;
			 yourself).
	aCanvas add: ((self label: anInteger printString couleur: (self class couleurMode: anInteger))
			 position: aPoint;
			 yourself)
]

{ #category : 'private' }
EbiosRMGrapheDessin >> piedDe: unNoeud [
	"The ratings shown under the text, or nil."

	unNoeud estSource ifTrue: [ ^ nil ].
	unNoeud estObjectif ifTrue: [
		(unNoeud probabiliteCumulee isNil and: [ unNoeud difficulteCumulee isNil ]) ifTrue: [ ^ nil ].
		^ 'Pr globale ' , (self indice: unNoeud probabiliteCumulee cumul: nil)
		  , (self avecDifficulte ifTrue: [ ' · Diff. globale ' , (self indice: unNoeud difficulteCumulee cumul: nil) ] ifFalse: [ '' ]) ].
	(unNoeud probabilite isNil and: [ unNoeud difficulte isNil ]) ifTrue: [ ^ nil ].
	^ (unNoeud estCritique ifTrue: [ 'Critique · ' ] ifFalse: [ '' ]) , 'Pr ' , (self indice: unNoeud probabilite cumul: unNoeud probabiliteCumulee)
	  , (self avecDifficulte ifTrue: [ ' · Diff ' , (self indice: unNoeud difficulte cumul: unNoeud difficulteCumulee) ] ifFalse: [ '' ])
]

{ #category : 'accessing' }
EbiosRMGrapheDessin >> selectionner: unObjet [
	"Frame the node whose object, or node, is unObjet; nil frames none."

	selection := unObjet.
	boites ifNil: [ ^ self ].
	self appliquerSelection.
	"#invalidate, not #signalUpdate: a border changed alone is not drawn again by it (J49)."
	boites ifNotEmpty: [ boites anyOne canvas ifNotNil: [ :c | c invalidate ] ]
]

{ #category : 'initialization' }
EbiosRMGrapheDessin >> setGraphe: unGraphe [

	graphe := unGraphe
]

{ #category : 'accessing' }
EbiosRMGrapheDessin >> tailleDe: unNoeud [

	| police texte largeur hauteur |
	police := self class police: self class taillePolice.
	texte := self lignesDe: unNoeud.
	largeur := (texte inject: 0 into: [ :max :ligne | max max: (police widthOfString: ligne) ]) + 16.
	(self piedDe: unNoeud) ifNotNil: [ :pied | largeur := largeur max: (police widthOfString: pied) + 12 ].
	hauteur := texte size * self class hauteurLigne + 10.
	(self piedDe: unNoeud) ifNotNil: [ hauteur := hauteur + self class hauteurPied ].
	^ (largeur max: 96) ceiling @ hauteur
]

{ #category : 'events' }
EbiosRMGrapheDessin >> whenClicDo: aBlock [
	"aBlock receives the node clicked."

	blocClic := aBlock
]

{ #category : 'accessing' }
EbiosRMGrapheDessin >> graphe [

	^ graphe
]

{ #category : 'testing' }
EbiosRMGrapheDessin >> avecDifficulte [
	"Whether some action is rated on its difficulty: the standard method only rates the probability (J45)."

	^ graphe noeuds anySatisfy: [ :n | n difficulte notNil ]
]

{ #category : 'colours' }
EbiosRMGrapheDessin class >> couleurCritique [

	^ Color r: 0.9 g: 0.42 b: 0.0
]

{ #category : 'drawing' }
EbiosRMGrapheDessin >> dessinerPointsCritiquesDans: aCanvas hauteur: aNumber [
	"What the thick frames and links mean, under the legend of the operating modes."

	| y modes textes |
	modes := graphe modesOperatoires size.
	y := aNumber + 40 + (modes < 2 ifTrue: [ 0 ] ifFalse: [ modes * 20 ]).
	textes := OrderedCollection new.
	graphe chemin ifNotEmpty: [ textes add: graphe legendeChemin -> self class couleurLien ].
	graphe liensManquants ifNotEmpty: [ textes add: 'Tirets orange : un lien qui manque à ce mode opératoire' -> self class couleurCritique ].
	(graphe noeuds anySatisfy: [ :n | n estCritique ]) ifTrue: [ textes add: 'Cadre orange, « Critique » : les actions les plus probables ou les plus faciles' -> self class couleurCritique ].
	textes do: [ :paire |
		| label |
		label := self ajouterLibelle: paire key a: 0 @ y taille: 10 couleur: paire value dans: aCanvas.
		label position: (disposition bandes first first + (label width / 2)) @ y.
		y := y + 20 ]
]
