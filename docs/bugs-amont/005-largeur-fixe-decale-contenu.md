# 005 – Contenu décalé par une largeur ou une hauteur fixe

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367.
- **Pour reproduire** : [005/reproduire.st](005/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-spec/Spec (Spec2-Adapters-Morphic). Même code dans les branches Pharo14 et Pharo15 le 14/12/2026.
- **Doublons** : recherche du 15/12/2026 dans pharo-spec/Spec (« width fixed offset ») : aucun ; le ticket voisin 1830 reste à citer.
- **Contournement** : `EbiosRM-Correctifs`, testé par `EbiosRMRenduTest>>testLargeurFixeNeDecalePasLeContenu`.

## Texte proposé (en anglais)

**Title**: [Morphic] `add:width:` and `add:height:` also constrain the other dimension of the child's content

Environment: Pharo 14 builds 803 (5dfdbc739b) and 830 (869e4afb96), Pharo 15 build 367 (c295508672), VM v12.0.8-beta, Linux x86_64.

`setFixedWidth:toMorph:` and `setFixedHeight:toMorph:` send `minCellSize:` and `maxCellSize:` with a number. The table layout converts it with `asPoint`, so it applies to both dimensions of the cells **inside** the child. Two visible effects:

- A button with `width: 100` in a row 28 pixels high has a content at least 100 pixels high. Its label is drawn below the button and is invisible.
- A row with `height: 28` gets an empty end panel 28 pixels wide: its content stops 28 pixels before the right edge.

Reproduce:

```smalltalk
| p b t |
p := SpPresenter new.
p layout: (SpBoxLayout newTopToBottom
	add: (SpBoxLayout newLeftToRight
		add: (b := p newButton label: 'OK'; yourself) width: 100;
		yourself) height: 28;
	add: (SpBoxLayout newLeftToRight
		add: (t := p newTextInput);
		yourself) height: 28;
	yourself).
p open.
World doOneCycle.
b adapter widget bounds.             "(5@46) corner: (105@152), expected height 28"
b adapter widget labelMorph bounds.  "(50@88) corner: (68@110), below the row"
t adapter widget width.              "202, the window content is 230 wide"
```

Proposed change: give points, and compare along the direction of the layout in `hasFixedSize:`.

```smalltalk
setFixedWidth: aNumber toMorph: aMorph

	aMorph
		minCellSize: aNumber @ 0;
		maxCellSize: aNumber @ SmallInteger maxVal;
		width: aNumber

setFixedHeight: aNumber toMorph: aMorph

	aMorph
		minCellSize: 0 @ aNumber;
		maxCellSize: SmallInteger maxVal @ aNumber;
		height: aNumber

hasFixedSize: aPanel

	| props min max |
	props := aPanel layoutProperties ifNil: [ ^ false ].
	min := (props minCellSize ifNil: [ ^ false ]) asPoint.
	max := props maxCellSize asPoint.
	^ layout isVertical
		  ifTrue: [ min y = max y ]
		  ifFalse: [ min x = max x ]
```

Test: with the code above, the button bounds contain the label bounds, and the text field is as wide as the presenter (fails before, passes after). With this change and the Rubric one (selection deleted during a focus announcement), the Spec2 and Rubric tests (3214) pass in a fresh image, as before.
