"
I show the text of an EbiosRMInfoBulle in the world. I check at each step that the mouse is still over my drawing: a fast mouse can leave it without any event of the shape.
"
Class {
	#name : 'EbiosRMInfoBulleMorph',
	#superclass : 'Morph',
	#instVars : [
		'source',
		'dessin'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'instance creation' }
EbiosRMInfoBulleMorph class >> texte: aString source: aShape dessin: aMorph [

	^ self new
		  setTexte: aString source: aShape dessin: aMorph;
		  yourself
]

{ #category : 'accessing' }
EbiosRMInfoBulleMorph >> dessin [

	^ dessin
]

{ #category : 'testing' }
EbiosRMInfoBulleMorph >> handlesMouseOver: anEvent [
	"The mouse may pass over me: I must not take its events from the drawing."

	^ false
]

{ #category : 'initialization' }
EbiosRMInfoBulleMorph >> setTexte: aString source: aShape dessin: aMorph [

	| libelle |
	source := aShape.
	dessin := aMorph.
	self
		color: (Color r: 1 g: 1 b: 0.88);
		borderColor: Color gray;
		borderWidth: 1;
		changeTableLayout;
		hResizing: #shrinkWrap;
		vResizing: #shrinkWrap;
		layoutInset: 6 @ 4;
		cellPositioning: #topLeft;
		lock.
	(aString lines first: (aString lines size min: 20)) do: [ :ligne |
		libelle := StringMorph contents: ligne font: StandardFonts balloonFont.
		libelle color: Color black.
		self addMorphBack: libelle ]
]

{ #category : 'accessing' }
EbiosRMInfoBulleMorph >> source [

	^ source
]

{ #category : 'stepping' }
EbiosRMInfoBulleMorph >> step [

	| monde |
	monde := self world ifNil: [ ^ self ].
	(dessin world isNil or: [ (dessin boundsInWorld containsPoint: monde activeHand position) not ]) ifTrue: [
		EbiosRMInfoBulle effacer ]
]

{ #category : 'stepping' }
EbiosRMInfoBulleMorph >> stepTime [

	^ 100
]

{ #category : 'stepping' }
EbiosRMInfoBulleMorph >> wantsSteps [

	^ true
]
