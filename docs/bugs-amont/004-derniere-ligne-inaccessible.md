# 004 – Tableau à lignes de hauteurs différentes : dernière ligne inaccessible

- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo (Morphic-Widgets-FastTable).
- **Doublons** : recherche du 15/12/2026 (« FastTable last row », « FTTableMorph last row ») : aucun.
- **Pour nous** : évité par `EbiosRMTableauConteneur`, testé par `EbiosRMTableauTest`.
- **Limite** : pas de correctif testé dans Pharo même ; seule notre sous-classe l'est.

## Texte proposé (en anglais)

**Title**: [FastTable] Last row can be unreachable with beRowNotHomogeneous

Environment: Pharo 14 build 803 (5dfdbc739b), VM v12.0.8-beta, Linux x86_64.

```smalltalk
"A data source with rows of 20 or 71 pixels"
(FTSimpleDataSource << #ZZSource package: 'ZZ') install
	compile: 'rowHeight: i ^ i \\ 3 = 0 ifTrue: [ 71 ] ifFalse: [ 20 ]'.
source := (Smalltalk at: #ZZSource) new.
source instVarNamed: 'elements' put: ((1 to: 100) collect: #asString).
table := FTTableMorph new
	beRowNotHomogeneous;
	addColumn: (FTColumn id: 'a');
	yourself.
table dataSource: source.
table bounds: (0 @ 0 extent: 300 @ 250).
10 timesRepeat: [
	table verticalScrollBarValue: 1.0.
	table container drawRowsOn: nil ].
table container exposedRows keys
```

Expected: row 100 is shown when the scrollbar is at its end. Actual: rows 94 to 99 with a height of 250, rows 92 to 99 with 337. Row 100 is shown with 300.

Probable cause: `FTTableMorph>>verticalScrollBarValueToRowIndex:` uses `calculateMinVisibleRows`, computed from the rows visible at the current position, not from those visible at the end of the list.

Suggested fix: in `FTTableContainerRowNotHomogeneousMorph`, compute the first row to show at the end by adding the row heights from the last row upwards, and use it in `calculateMinVisibleRows` and `calculateStartIndexWhenShowing:`.
