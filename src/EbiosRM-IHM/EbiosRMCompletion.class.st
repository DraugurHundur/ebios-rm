"
I am the proposal list of an EbiosRMSelecteur.

I stay closed while the text is the current choice, so that displaying a value never opens me. With the arrow key or the button, I show every value.

Once the arrow key has given me the keyboard, Tab and Shift+Tab take the value chosen, then do what they do in the field (W4).
"
Class {
	#name : 'EbiosRMCompletion',
	#superclass : 'EntryCompletion',
	#instVars : [
		'texteCourant'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'testing' }
EbiosRMCompletion >> aLeFocus [

	^ chooser isNotNil and: [ chooser hasKeyboardFocus ]
]

{ #category : 'opening' }
EbiosRMCompletion >> keystroke: anEvent from: aMorph [

	(chooser isNil and: [
		 anEvent keyCharacter = Character arrowDown and: [ self montreLeChoix: aMorph textMorph text string ] ]) ifTrue: [
		self ouvrirToutDepuis: aMorph.
		^ true ].
	^ super keystroke: anEvent from: aMorph
]

{ #category : 'testing' }
EbiosRMCompletion >> montreLeChoix: aString [

	^ texteCourant isNotNil and: [ texteCourant value = aString asString ]
]

{ #category : 'opening' }
EbiosRMCompletion >> openChooserWith: aToken from: aFieldMorph [

	(self montreLeChoix: aToken) ifTrue: [
		self closeChooser.
		^ nil ].
	^ self ouvrirAvec: aToken sous: aFieldMorph
]

{ #category : 'opening' }
EbiosRMCompletion >> ouvrirToutDepuis: aFieldMorph [

	chooser ifNotNil: [ ^ self closeChooser ].
	self ouvrirAvec: '' sous: aFieldMorph
]

{ #category : 'opening' }
EbiosRMCompletion >> closeChooser [
	"As in Pharo, but its place is drawn again at the next cycle: closed while the world is laid out or drawn, the list left a piece of itself on the screen (W3)."

	| monde zone |
	chooser ifNil: [ ^ self ].
	monde := chooser world.
	zone := chooser fullBounds.
	super closeChooser.
	monde ifNotNil: [ monde defer: [ monde invalidRect: zone ] ]
]

{ #category : 'opening' }
EbiosRMCompletion >> largeurSous: aFieldMorph [
	"The width of the list: that of the field, as in Pharo; a subclass may want more (J50)."

	^ aFieldMorph bounds width - aFieldMorph layoutInset - (aFieldMorph borderWidth * 2) - 2
]

{ #category : 'opening' }
EbiosRMCompletion >> ouvrirAvec: aToken sous: aFieldMorph [
	"As EntryCompletion>>#openChooserWith:from:, with the width of my choice; a list wider than its field is moved left when it would go past the right edge (J50)."

	self closeChooser.
	self chooserWith: aToken.
	chooser ifNotNil: [
		| baseColor |
		baseColor := aFieldMorph window
			             ifNil: [ aFieldMorph color veryMuchLighter ]
			             ifNotNil: [ :w | w paneColor veryMuchLighter ].
		chooser baseColor: baseColor.
		chooser oneMenuOfWidth: (self largeurSous: aFieldMorph).
		chooser fillStyle: (aFieldMorph theme textEditorNormalFillStyleFor: aFieldMorph).
		chooser requestor: aFieldMorph.
		chooser position: aFieldMorph bottomLeft + (aFieldMorph borderWidth @ 0).
		chooser open.
		(chooser boundsInWorld right > chooser allowedArea right and: [ chooser width > aFieldMorph width ]) ifTrue: [
			chooser position: (chooser allowedArea right - chooser width max: 0) @ chooser position y ].
		self placer: chooser sousOuSur: aFieldMorph ].
	^ chooser
]

{ #category : 'private' }
EbiosRMCompletion >> placer: unChoix sousOuSur: aFieldMorph [
	"The list is open below the field. If it goes past the usable area, reduce it there, or open it above the field where there is more room. Pharo's own #fitChooserNextTo: forgets the frame of the list, which then covers a part of the field (bugs-amont/014)."

	| zone champ cadre dessous dessus |
	zone := unChoix allowedArea.
	champ := aFieldMorph boundsInWorld.
	unChoix boundsInWorld bottom <= zone bottom ifTrue: [ ^ self ].
	"#forcesHeight: gives the height of the scroll pane, inside the frame of the list."
	cadre := unChoix fullBounds height - unChoix scrollPane height.
	dessous := zone bottom - champ bottom - 2 - cadre.
	dessus := champ top - zone top - 2 - cadre.
	dessous >= dessus ifTrue: [
		unChoix forcesHeight: dessous.
		^ self ].
	unChoix scrollPane height > dessus ifTrue: [ unChoix forcesHeight: dessus ].
	unChoix position: unChoix position x @ (champ top - unChoix fullBounds height)
]

{ #category : 'accessing' }
EbiosRMCompletion >> texteCourant: aBlock [
	"aBlock answers the text of the current choice."

	texteCourant := aBlock
]

{ #category : 'opening' }
EbiosRMCompletion >> setChooserWith: aToken labels: labels [
	"In Pharo, Tab did nothing in the list, and the keys typed next were lost (W4)."

	super setChooserWith: aToken labels: labels.
	{ Character tab asKeyCombination. Character tab shift asKeyCombination } do: [ :touche |
		chooser bindKeyCombination: touche toAction: [ self valider: touche ] ].
	^ chooser
]

{ #category : 'private' }
EbiosRMCompletion >> valider: uneCombinaison [
	"Take the value chosen in the list, if any, then give uneCombinaison to the field: a cell validates and goes to the next one."

	| liste champ choisi |
	liste := chooser ifNil: [ ^ self ].
	champ := liste requestor.
	choisi := nil.
	liste choiceMenus do: [ :menu | menu selectedItem ifNotNil: [ :ligne | choisi := ligne ] ].
	choisi
		ifNil: [ self closeChooser ]
		ifNotNil: [ liste choose: choisi arguments first ].
	champ ifNil: [ ^ self ].
	champ takeKeyboardFocus.
	(self actionDe: uneCombinaison dans: champ) ifNotNil: [ :action | action value ]
]

{ #category : 'private' }
EbiosRMCompletion >> actionDe: uneCombinaison dans: unMorph [
	"What unMorph, or the first of its owners that has one, does with uneCombinaison; or nil."

	| courant |
	courant := unMorph.
	[ courant isNil ] whileFalse: [
		(courant kmDispatcher directKeymaps allEntries keymaps detect: [ :each | each shortcut = uneCombinaison ] ifNone: [ nil ]) ifNotNil: [ :entree | ^ entree action ].
		courant := courant owner ].
	^ nil
]
