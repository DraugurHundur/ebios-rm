| p table colours first second window |
p := SpPresenter new.
table := p newTable.
table
	addColumn: (SpStringTableColumn title: 'N' evaluated: [ :x | x printString ]);
	items: #( 1 2 3 );
	alternateRowsColor.
colours := [ (table adapter widget container instVarNamed: #rowColors) ifNil: [ 0 ] ifNotNil: [ :all | all size ] ].
p layout: (SpBoxLayout newTopToBottom add: table; yourself).
window := p open.
first := colours value.
p layout: (SpBoxLayout newTopToBottom add: 'Title' expand: false; add: table; yourself).
second := colours value.
window close.
Stdio stdout << 'Alternate colours, first layout: ' << first printString << ', second layout: ' << second printString
	<< (second = first ifTrue: [ ' OK' ] ifFalse: [ ' BUG' ]); lf
