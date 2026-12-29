# 015 – Rubric encadre la parenthèse assortie dans un champ qui n'a pas le focus

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367.
- **Pour reproduire** : [015/reproduire.st](015/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo (paquet Rubric). Vérifié dans Pharo 15 le 28/12/2026.
- **Doublons** : recherche web du 16/12/2026 sur github.com (« RubOpeningClosingDelimiterDecorator Pharo parenthesis highlight without focus ») : aucun résultat sur Pharo. Recherche dans les tickets de pharo-project/pharo le 28/12/2026 : aucun ne décrit ce défaut.
- **Contournement** : `EbiosRM-Correctifs`, `RubOpeningClosingDelimiterDecorator>>drawOn:` et `drawOnAthensCanvas:` (ajout de `ebiosRMSansFocus`), testé par `EbiosRMDelimiteursTest>>testCadreSeulementAvecLeFocus`. Le test échoue sans le correctif (vérifié).
- **Trouvé** : J21, tableau de 1 000 lignes : chaque cellule saisissable dont le texte finit par « ) » montrait « ( » encadré.

## Texte proposé (en anglais)

**Title**: [Rubric] The delimiter matching the one before the cursor is framed even in a text area without keyboard focus

Environment: Pharo 14 builds 803 (5dfdbc739b) and 830 (869e4afb96), Pharo 15 build 367 (c295508672), VM v12.0.8-beta, Linux x86_64.

Every Rubric text area gets a `RubOpeningClosingDelimiterDecorator` (`RubAbstractTextArea>>newParagraph`). Its `drawOn:` frames the delimiter matching the character before the cursor, whether the text area has the keyboard focus or not. A text field whose text ends with `)` (the cursor is at the end after `text:`) shows a framed `(` while its cursor is not shown. In a table or form with many such fields, every one shows a frame. It looks like a drawing glitch to users.

Reproduce:

```smalltalk
| field |
field := SpTextInputFieldPresenter new text: 'archives (86)'.
field open.
"Click elsewhere: the field loses the focus, the '(' stays framed."
```

Proposed change: draw the frame only when the text area has the keyboard focus, in `drawOn:` and `drawOnAthensCanvas:`:

```smalltalk
	(self textArea isNil or: [ self textArea hasKeyboardFocus not ]) ifTrue: [ ^ self ].
```

Test: in an opened text field whose cursor is after `)`, the decorator draws nothing without the focus, and draws the frame with the focus (see `EbiosRMDelimiteursTest` for a version that draws the decorator on a Form).
