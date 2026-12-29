# 014 – La liste de propositions d'un champ plante quand elle dépasse le bas de l'écran

- **Revue du 28/12/2026** : **Corrigé dans Pharo, rien à déposer.** Demandes n° 20517 (Pharo 14) et 20518 (Pharo 15), fusionnées le 16/12/2026, avec la même solution. Vérifié le 28/12/2026 : l'erreur existe au build 803, plus aux builds 830 (Pharo 14) et 367 (Pharo 15).
- **Pour reproduire** : [014/reproduire.st](014/reproduire.st).
- **État** : rien à déposer, voir la revue.
- **Projet visé** : pharo-project/pharo (Morphic-Widgets-Extra, `EntryCompletion`).
- **Doublons** : recherche web du 16/12/2026 sur github.com (« EntryCompletion forcesHeight minHeight nil IdentifierChooserMorph ») : aucun. Voisins à citer : pharo-spec/Spec#1954 (état de la complétion des champs), #990. Les demandes 20517 et 20518 ont été trouvées le 28/12/2026.
- **Contournement** : retiré de Pharo le 29/12/2026, avec le build 830 (T78). Notre sous-classe `EbiosRMCompletion` garde son propre placement, testé par `EbiosRMBoutonsEtListesTest>>testListeEnBasDeLEcran`.
- **Reste, sans rapport à déposer** : quand la liste est raccourcie au-dessus du champ, `fitChooserNextTo:` oublie son cadre et elle recouvre le haut du champ : 2 pixels dans une image neuve (build 830), 21 avec notre champ, avant notre placement.
- **Trouvé** : J20, en essayant la molette dans une liste de 40 valeurs (annexe A 11).

## Texte proposé (en anglais)

**Title**: [Morphic] `EntryCompletion`: `#minHeight: was sent to nil` when the proposal list goes past the bottom of the screen

Environment: Pharo 14 build 803 (5dfdbc739b), VM v12.0.8-beta, Linux x86_64.

`EntryCompletion>>openChooserWith:from:` reduces the list with `chooser forcesHeight:` when it would go past the usable area, then sends `chooser open`. But `IdentifierChooserMorph` builds its scroll pane in `#open` (`newContentMorph`): before, `#scrollPane` answers nil and `#forcesHeight:` fails. So a text field with completion near the bottom of the screen raises an error as soon as its list is longer than the room below it.

Reproduce (any field with many proposals, its window near the bottom of the screen):

```smalltalk
| field window |
field := SpTextInputFieldPresenter new.
field entryCompletion: (EntryCompletion new
	dataSourceBlock: [ :text | (1 to: 60) collect: [ :i | 'Item ' , i printString ] ];
	filterBlock: [ :each :text | true ];
	yourself).
window := field open.
window window position: 0 @ (World height - window window height).
field withAdapterDo: [ :a | a widgetDo: [ :w | field entryCompletion openChooserWith: '' from: w ] ].
"Error: #minHeight: was sent to nil, in IdentifierChooserMorph>>#forcesHeight:"
```

Proposed change: open the chooser first, then reduce it. The height given to `#forcesHeight:` is that of the scroll pane: the frame of the chooser must be taken off. When there is more room above the field than below, the list can open above.

```smalltalk
openChooserWith: aToken from: aFieldMorph

	self closeChooser.
	self chooserWith: aToken.
	chooser ifNotNil: [
		| baseColor |
		baseColor := aFieldMorph window
			ifNil: [ aFieldMorph color veryMuchLighter ]
			ifNotNil: [ :w | w paneColor veryMuchLighter ].
		chooser baseColor: baseColor.
		chooser oneMenuOfWidth: aFieldMorph bounds width - aFieldMorph layoutInset - (aFieldMorph borderWidth * 2) - 2.
		chooser fillStyle: (aFieldMorph theme textEditorNormalFillStyleFor: aFieldMorph).
		chooser requestor: aFieldMorph.
		chooser position: aFieldMorph bottomLeft + (aFieldMorph borderWidth @ 0).
		chooser open.
		self fit: chooser near: aFieldMorph ].
	^ chooser

fit: aChooser near: aFieldMorph

	| area field frame below above |
	area := aChooser allowedArea.
	field := aFieldMorph boundsInWorld.
	aChooser boundsInWorld bottom <= area bottom ifTrue: [ ^ self ].
	frame := aChooser fullBounds height - aChooser scrollPane height.
	below := area bottom - field bottom - 2 - frame.
	above := field top - area top - 2 - frame.
	below >= above ifTrue: [
		aChooser forcesHeight: below.
		^ self ].
	aChooser scrollPane height > above ifTrue: [ aChooser forcesHeight: above ].
	aChooser position: aChooser position x @ (field top - aChooser fullBounds height)
```

Test: with the window at the bottom of the screen, the list opens without error, has a scroll pane, and does not cover the field.
