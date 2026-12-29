# 004 – Tableau à lignes de hauteurs différentes : dernière ligne inaccessible

- **Revue du 28/12/2026** : **Corrigé dans Pharo 15**, pas dans Pharo 14. La demande n° 20568 (fusionnée le 17/12/2026) corrige `calculateExactVisibleRows`. Le 28/12/2026 : dernière ligne visible au build 367 de Pharo 15, toujours cachée aux builds 803 et 830 de Pharo 14. Aucune demande de report trouvée : **il reste à la demander, en commentaire de la n° 20568**.
- **Pour reproduire** : [004/reproduire.st](004/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo (Morphic-Widgets-FastTable).
- **Doublons** : recherche du 15/12/2026 (« FastTable last row », « FTTableMorph last row ») : aucun.
- **Pour nous** : évité par `EbiosRMTableauConteneur`, testé par `EbiosRMTableauTest`.
- **Limite** : pas de correctif testé dans Pharo même ; seule notre sous-classe l'est.

## Commentaire proposé pour la demande n° 20568 (en anglais)

Could this fix be backported to Pharo 14? The last row is still unreachable in Pharo 14 build 830; it is shown in Pharo 15 build 367. This script answers 99 instead of 100 in Pharo 14:

```smalltalk
| source table last |
(FTSimpleDataSource << #ZZSource package: 'ZZ') install.
(Smalltalk at: #ZZSource) compile: 'rowHeight: i ^ i \\ 3 = 0 ifTrue: [ 71 ] ifFalse: [ 20 ]'.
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
last := table container exposedRows keys max.
Stdio stdout << 'last row shown: ' << last printString << (last = 100 ifTrue: [ ' OK' ] ifFalse: [ ' BUG' ]); lf
```

## Ancien texte, gardé pour mémoire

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
