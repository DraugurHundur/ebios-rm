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
	^ super openChooserWith: aToken from: aFieldMorph
]

{ #category : 'opening' }
EbiosRMCompletion >> ouvrirToutDepuis: aFieldMorph [

	chooser ifNotNil: [ ^ self closeChooser ].
	super openChooserWith: '' from: aFieldMorph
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
