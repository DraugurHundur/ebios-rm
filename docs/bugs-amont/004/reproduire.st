"With rows of 20 or 71 pixels, the last row is not shown when the scrollbar is at its end. Expected: 100."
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
