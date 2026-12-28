"
I am the tooltip of the drawings (radar, risk matrix, attack graph; J21). RSPopup draws its tooltip inside the Roassal canvas: it is cut by the edge of the drawing, and it stays when the mouse leaves the drawing without crossing a shape (J08, J19).

I am put in the world, above the windows, next to the mouse, and moved inside the screen. Only one of me is shown at a time. I remove myself when the mouse leaves the shape, when it leaves the drawing, when the drawing leaves the world, and on a click.

	forme @ (EbiosRMInfoBulle texte: [ :modele | modele infobulle ])
"
Class {
	#name : 'EbiosRMInfoBulle',
	#superclass : 'RSInteraction',
	#instVars : [
		'texte'
	],
	#classVars : [
		'Affichee'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'accessing' }
EbiosRMInfoBulle class >> affichee [
	"The tooltip shown, or nil."

	^ Affichee ifNotNil: [ :bulle | bulle world ifNil: [ Affichee := nil ] ifNotNil: [ bulle ] ]
]

{ #category : 'actions' }
EbiosRMInfoBulle class >> effacer [

	Affichee ifNotNil: [ :bulle | bulle delete ].
	Affichee := nil
]

{ #category : 'geometry' }
EbiosRMInfoBulle class >> placer: unRectangle pres: unPoint dans: uneZone [
	"Answer the top left corner: below right of the mouse, else above or to the left, always inside uneZone."

	| x y |
	x := unPoint x + 12.
	x + unRectangle width > uneZone right ifTrue: [ x := unPoint x - 12 - unRectangle width ].
	y := unPoint y + 20.
	y + unRectangle height > uneZone bottom ifTrue: [ y := unPoint y - 8 - unRectangle height ].
	^ (x max: uneZone left) @ (y max: uneZone top)
]

{ #category : 'instance creation' }
EbiosRMInfoBulle class >> texte: aBlock [
	"aBlock receives the model of the shape and answers the text."

	^ self new
		  texte: aBlock;
		  yourself
]

{ #category : 'private' }
EbiosRMInfoBulle >> afficherPour: unEvenement [

	| dessin monde morph main |
	dessin := unEvenement canvas morph.
	(dessin isNil or: [ dessin world isNil ]) ifTrue: [ ^ self ].
	monde := dessin world.
	main := monde activeHand position.
	morph := self class affichee.
	(morph notNil and: [ morph source == unEvenement shape ]) ifFalse: [
		self class effacer.
		morph := EbiosRMInfoBulleMorph
			         texte: (texte value: unEvenement shape model) asString
			         source: unEvenement shape
			         dessin: dessin.
		monde addMorphFront: morph.
		Affichee := morph ].
	morph position: (self class placer: morph bounds pres: main dans: monde bounds)
]

{ #category : 'hooks' }
EbiosRMInfoBulle >> onShape: aShape [

	aShape removeInteractionIfPresent: self class.
	aShape when: RSMouseEnter do: [ :evt | self afficherPour: evt ] for: self.
	aShape when: RSMouseMove do: [ :evt | self afficherPour: evt ] for: self.
	aShape when: RSMouseLeave do: [ :evt | self class effacer ] for: self.
	aShape when: RSMouseClick do: [ :evt | self class effacer ] for: self.
	aShape when: RSMouseDragStart do: [ :evt | self class effacer ] for: self
]

{ #category : 'accessing' }
EbiosRMInfoBulle >> texte: aBlock [

	texte := aBlock
]
