# 025 – Dans une fenêtre de largeur impaire, chaque boîte imbriquée est décalée d'un pixel

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367.
- **Pour reproduire** : [025/reproduire.st](025/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider. Peu urgent : défaut d'affichage.
- **Projet visé** : pharo-project/pharo (paquet Morphic-Core). Dernières lignes de la méthode identiques dans les branches `Pharo14` et `Pharo15` le 28/12/2026.
- **Doublons** : recherches « layoutInBounds », « cellPositioning » et « layout center odd pixel » le 28/12/2026 : rien sur ce sujet.
- **Contournement** : méthode corrigée dans `EbiosRM-Correctifs`, testée par `testBoitesImbriqueesSansDecalage` (échoue sans la correction).
- **Trouvé** : W4b, page « Options » dont la première lettre des libellés était coupée. **Reproduit** sous Linux à 1 229 × 649.

## Texte proposé (en anglais)

**Title**: Morph>>layoutInBounds: nested spaceFill morphs drift one pixel to the left per level

Pharo 14 (builds 803 and 830) and Pharo 15 (build 367), any platform. `Morph>>#layoutInBounds:` ends by aligning the centre of the new box with the centre of the cell:

```smalltalk
box := box align: (box perform: aSymbol) with: (cellBounds perform: aSymbol).
```

`Rectangle>>#center` uses `//`, so it rounds down. When the previous origin of the morph has a half pixel (which happens after a proportional layout) and the cell has an odd width, the two centres are not rounded by the same amount: the morph lands half a pixel to the left, then `#position:` truncates it to a whole one. Each nested box adds one more pixel. In a Spec presenter with a few nested `SpBoxLayout`, the first letters of the labels are clipped.

To reproduce:

```smalltalk
| boxes |
boxes := (1 to: 5) collect: [ :i |
	Morph new
		layoutPolicy: TableLayout new;
		hResizing: #spaceFill;
		vResizing: #spaceFill;
		yourself ].
boxes overlappingPairsDo: [ :outer :inner | outer addMorph: inner ].
boxes do: [ :each | each privateBounds: (404.5 @ 77 extent: 876 @ 540) ].
boxes first layoutInBounds: (388 @ 77 extent: 841 @ 540).
boxes first fullBounds.
boxes collect: [ :each | each left ] "expected: 388 for all"
```

Proposed fix: when the box already has the extent of the cell, there is nothing to align.

```smalltalk
box extent = cellBounds extent ifTrue: [ ^ self bounds: cellBounds ].
```

inserted before `"align accordingly"`. We use it in our application.
