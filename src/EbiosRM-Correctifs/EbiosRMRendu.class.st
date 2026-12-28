"
I choose how the world is drawn at a fractional scale (125 %, 150 %): sharp, at the next integer scale then reduced by the system (the default, see docs/bugs-amont/003), or fast, at the integer scale below then enlarged, as Pharo does (decision 1 of J14: 61 ms per scroll at 125 % in full screen on an old laptop, W1).

The change is applied at the next check of the screen size, without restarting.
"
Class {
	#name : 'EbiosRMRendu',
	#superclass : 'Object',
	#classVars : [
		'Echelle',
		'Minimum',
		'Rapide'
	],
	#category : 'EbiosRM-Correctifs',
	#package : 'EbiosRM-Correctifs'
}

{ #category : 'accessing' }
EbiosRMRendu class >> estRapide [

	^ Rapide == true
]

{ #category : 'accessing' }
EbiosRMRendu class >> facteurPour: uneEchelle [
	"Answer the integer scale at which to draw for the scale of the screen."

	| arrondie |
	arrondie := uneEchelle roundTo: 0.01.
	^ 1 max: (self estRapide
			   ifTrue: [ arrondie floor ]
			   ifFalse: [ arrondie ceiling ])
]

{ #category : 'accessing' }
EbiosRMRendu class >> rapide: aBoolean [

	Rapide := aBoolean
]

{ #category : 'window' }
EbiosRMRendu class >> appliquerTailleMinimale [
	"Give the window of the system its minimum size. Answer whether it could be done (no window of the system without a display, as in the tests).
	The minimum is in points of the world; SDL counts in points of the window. At 125 % under Windows, the world has 1 536 points across a window of 1 920: given as is, 1 024 became 819 points of the world, and the pages no longer fitted (W2)."

	| sdl rendu |
	Minimum ifNil: [ ^ false ].
	rendu := [ self currentWorld worldState worldRenderer ] on: Error do: [ :e | nil ].
	sdl := [ rendu osWindow backendWindow sdl2Window ] on: Error do: [ :e | nil ].
	sdl ifNil: [ ^ false ].
	[
	| facteur taille |
	facteur := self facteurFenetre: rendu windowExtent monde: self currentWorld extent.
	taille := (Minimum * facteur) ceiling.
	sdl ebiosRMSetMinimumSizeW: taille x h: taille y ]
		on: Error
		do: [ :e | ^ false ].
	^ true
]

{ #category : 'window' }
EbiosRMRendu class >> changementEchelle: uneEchelle [
	"Called at each check of the screen (OSWorldRenderer class>>#canvasScaleFactor:). When the scale changes (start, another screen), the minimum size is given again, once the world has its new extent."

	uneEchelle = Echelle ifTrue: [ ^ self ].
	Echelle := uneEchelle.
	Minimum ifNotNil: [ UIManager default defer: [ self appliquerTailleMinimale ] ]
]

{ #category : 'window' }
EbiosRMRendu class >> facteurFenetre: uneFenetre monde: unMonde [
	"Points of the window for one point of the world, never below 1."

	(unMonde x > 0 and: [ unMonde y > 0 ]) ifFalse: [ ^ 1 ].
	^ (uneFenetre x / unMonde x) asFloat max: 1
]

{ #category : 'window' }
EbiosRMRendu class >> tailleMinimale: unPoint [
	"Forbid the window of the system to become smaller than unPoint, in points of the world, now and after each change of scale. Answer whether it could be done now."

	Minimum := unPoint.
	^ self appliquerTailleMinimale
]

{ #category : 'window' }
EbiosRMRendu class >> etatFenetre [
	"Answer { size of the window of the system, in its own points. whether it is maximized. its position }, or nil without display (J56, W4)."

	^ [
	  | fenetre |
	  fenetre := self currentWorld worldState worldRenderer osWindow.
	  { fenetre extent. (fenetre backendWindow sdl2Window getFlags bitAnd: 16r80) > 0. fenetre position } ]
		  on: Error
		  do: [ :e | nil ]
]

{ #category : 'window' }
EbiosRMRendu class >> restaurerFenetre: unEtat [
	"Give the window the state of #etatFenetre, brought back into its screen: Windows chose the place, and a large window went past the edge (W4). Without position, as after the version 1.0.0, it stays where it is. Answer whether it could be done.
	The minimum size is taken off first: it was computed for the screen of the start, and too large for one at another scale (W4b: 1 280 x 800 instead of 1 024 x 640, past the edge). It is given again once the world knows its new scale, and the window put back in its screen if it had to grow."

	unEtat ifNil: [ ^ false ].
	^ [
	  | fenetre place |
	  fenetre := self currentWorld worldState worldRenderer osWindow.
	  fenetre backendWindow sdl2Window ebiosRMSetMinimumSizeW: 1 h: 1.
	  unEtat third ifNotNil: [ :position | fenetre position: position ].
	  unEtat second
		  ifTrue: [ fenetre maximize ]
		  ifFalse: [
			  place := (unEtat third ifNil: [ fenetre position ]) extent: unEtat first.
			  (self ecranDe: fenetre) ifNotNil: [ :ecran | place := self placer: place bords: (self bordsDe: fenetre) dans: ecran ].
			  fenetre extent: place extent.
			  fenetre position: place origin ].
	  [
	  (Delay forMilliseconds: 600) wait.
	  UIManager default defer: [
		  self appliquerTailleMinimale.
		  self ramenerDansLEcran ] ] fork.
	  true ]
		  on: Error
		  do: [ :e | false ]
]

{ #category : 'window' }
EbiosRMRendu class >> placer: unRectangle bords: desBords dans: unEcran [
	"Answer unRectangle, the inside of a window whose frame adds desBords ({ left. top. right. bottom }), made smaller if it must and moved so that the whole window is in unEcran."

	| libre taille |
	libre := (unEcran left + desBords first) @ (unEcran top + desBords second) corner: (unEcran right - desBords third) @ (unEcran bottom - desBords fourth).
	taille := unRectangle extent min: libre extent.
	^ ((unRectangle origin min: libre corner - taille) max: libre origin) extent: taille
]

{ #category : 'window' }
EbiosRMRendu class >> ecranDe: uneFenetre [
	"The usable area (without the task bar) of the screen that holds most of uneFenetre, or of the nearest one; nil if the system does not tell."

	| sdl zone |
	sdl := uneFenetre backendWindow sdl2Window.
	zone := SDL_Rect new.
	(sdl ebiosRMGetUsableBounds: sdl getDisplayIndex into: zone) = 0 ifFalse: [ ^ nil ].
	^ zone x @ zone y extent: zone w @ zone h
]

{ #category : 'window' }
EbiosRMRendu class >> bordsDe: uneFenetre [
	"What the frame and the title bar add around uneFenetre: { left. top. right. bottom }, zeros if the system does not tell."

	| sdl valeurs |
	sdl := uneFenetre backendWindow sdl2Window.
	valeurs := (1 to: 4) collect: [ :i | ExternalAddress allocate: 4 ].
	^ [
	  (sdl ebiosRMGetBordersTop: valeurs second left: valeurs first bottom: valeurs fourth right: valeurs third) = 0
		  ifTrue: [ valeurs collect: [ :v | v signedLongAt: 1 ] ]
		  ifFalse: [ #( 0 0 0 0 ) ] ] ensure: [ valeurs do: [ :v | v free ] ]
]

{ #category : 'window' }
EbiosRMRendu class >> ramenerDansLEcran [
	"Move the window, as large as it is now, so that all of it is in its screen. Nothing changes if it is already, or if it is maximized."

	| etat |
	etat := self etatFenetre ifNil: [ ^ self ].
	etat second ifTrue: [ ^ self ].
	[
	| fenetre place voulue |
	fenetre := self currentWorld worldState worldRenderer osWindow.
	place := etat third extent: etat first.
	voulue := (self ecranDe: fenetre) ifNil: [ place ] ifNotNil: [ :ecran | self placer: place bords: (self bordsDe: fenetre) dans: ecran ].
	voulue extent = place extent ifFalse: [ fenetre extent: voulue extent ].
	voulue origin = place origin ifFalse: [ fenetre position: voulue origin ] ]
		on: Error
		do: [ :e |  ]
]
