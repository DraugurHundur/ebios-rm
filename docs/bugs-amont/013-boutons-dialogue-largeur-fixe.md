# 013 – Les boutons d'un dialogue Spec ont une largeur fixe de 100 pixels

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367.
- **Pour reproduire** : [013/reproduire.st](013/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-spec/Spec (Spec2-Adapters-Morphic). Vérifié dans Pharo 15 le 28/12/2026.
- **Doublons** : recherche web du 16/12/2026 sur github.com (« SpMorphicButtonBarAdapter button width 100 label cut dialog ») : aucun. Voisins à citer : pharo-spec/Spec#2033 (API des dialogues), PR #2007 (message coupé, pas les boutons). Recherche dans les tickets de pharo-spec/Spec le 28/12/2026 : aucun ne décrit ce défaut.
- **Contournement** : `EbiosRM-Correctifs`, `SpMorphicButtonBarAdapter>>addModelTo:`, testé par `EbiosRMBoutonsEtListesTest>>testBoutonsALaLargeurDuLibelle`.
- **Trouvé** : J19, question de fermeture : « Ne pas enregistrer » était coupé.

## Texte proposé (en anglais)

**Title**: [Morphic] Buttons of a dialog window are always 100 pixels wide: longer labels are cut

Environment: Pharo 14 builds 803 (5dfdbc739b) and 830 (869e4afb96), Pharo 15 build 367 (c295508672), VM v12.0.8-beta, Linux x86_64.

`SpMorphicButtonBarAdapter>>addModelTo:` gives every button `width: 100` and `hResizing: #rigid`. A label wider than 100 pixels is cut, whatever the font, the language or the display scale. Labels in other languages than English are often longer (French « Ne pas enregistrer » for « Don't save »).

Reproduce:

```smalltalk
| dialog button |
dialog := (SpPresenter new layout: SpBoxLayout newTopToBottom; yourself) asDialogWindow.
dialog addButton: 'Do not save the changes' do: [ :d | d close ].
dialog open.
button := (dialog buttons detect: [ :each | each label = 'Do not save the changes' ]) adapter widget.
button width.                                                     "100"
StandardFonts buttonFont widthOfString: 'Do not save the changes'. "more than 100"
```

Proposed change: keep 100 pixels as a minimum, and make the button wide enough for its label and icon.

```smalltalk
addModelTo: panelMorph

	self model items do: [ :each |
		| morph |
		self model focusOrder add: each.
		morph := each build.
		morph
			width: (self widthOf: morph for: each);
			hResizing: #rigid.
		panelMorph addMorph: morph ]

widthOf: aMorph for: aButtonPresenter

	| font label |
	label := aButtonPresenter label ifNil: [ '' ] ifNotNil: [ :l | l asString ].
	font := aMorph font ifNil: [ StandardFonts buttonFont ].
	^ 100 max: (font widthOfString: label) + (2 * (font widthOfString: 'M'))
		+ (aButtonPresenter icon ifNil: [ 0 ] ifNotNil: [ :icon | icon width + 4 ])
```

Test: a button labelled 'Do not save the changes' is wider than its label; a button labelled 'No' stays 100 pixels wide.
