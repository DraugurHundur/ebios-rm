"
I say, under the field of a cell of an EbiosRMTableau, why its input is refused (asked in W3: a red frame alone did not tell it, and its help only shows when the mouse stays on it).

I am in the world, above the windows, and follow the field at each step; I leave when the edition ends, when the text changes, or when the field is no longer shown.
"
Class {
	#name : 'EbiosRMMessageSaisie',
	#superclass : 'Morph',
	#instVars : [
		'tableau',
		'texte'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMMessageSaisie class >> texte: unTexte tableau: unTableau [

	^ self new
		  setTexte: unTexte tableau: unTableau;
		  yourself
]

{ #category : 'private' }
EbiosRMMessageSaisie >> champ [
	"The widget of the field, or nil when it is not on the screen."

	^ tableau champCourant ifNotNil: [ :champ | champ adapter ifNotNil: [ :adapter | adapter widget ifNotNil: [ :w | w world ifNotNil: [ w ] ] ] ]
]

{ #category : 'testing' }
EbiosRMMessageSaisie >> handlesMouseOver: anEvent [

	^ false
]

{ #category : 'actions' }
EbiosRMMessageSaisie >> ouvrir [

	self champ ifNotNil: [ :w |
		self placerSous: w.
		w world addMorphFront: self ]
]

{ #category : 'private' }
EbiosRMMessageSaisie >> placerSous: unMorph [
	"Below the field, else above it, inside the world."

	| cadre zone y |
	cadre := unMorph boundsInWorld.
	zone := unMorph world bounds.
	y := cadre bottom + 2.
	y + self height > zone bottom ifTrue: [ y := cadre top - 2 - self height ].
	self position: ((cadre left min: zone right - self width) max: zone left) @ (y max: zone top)
]

{ #category : 'initialization' }
EbiosRMMessageSaisie >> setTexte: unTexte tableau: unTableau [

	texte := unTexte.
	tableau := unTableau.
	self
		color: (Color r: 1 g: 0.93 b: 0.92);
		borderColor: EbiosRMChampTexte couleurErreur;
		borderWidth: 1;
		changeTableLayout;
		hResizing: #shrinkWrap;
		vResizing: #shrinkWrap;
		layoutInset: 6 @ 4;
		cellPositioning: #topLeft;
		lock.
	(EbiosRMDecoupeTexte lignesDe: unTexte largeur: 340 police: StandardFonts defaultFont) do: [ :ligne |
		self addMorphBack: ((StringMorph contents: ligne font: StandardFonts defaultFont)
				 color: Color black;
				 yourself) ].
	self fullBounds
]

{ #category : 'stepping' }
EbiosRMMessageSaisie >> step [

	self champ ifNil: [ ^ self delete ] ifNotNil: [ :w | self placerSous: w ]
]

{ #category : 'stepping' }
EbiosRMMessageSaisie >> stepTime [

	^ 100
]

{ #category : 'accessing' }
EbiosRMMessageSaisie >> texte [

	^ texte
]

{ #category : 'stepping' }
EbiosRMMessageSaisie >> wantsSteps [

	^ true
]
