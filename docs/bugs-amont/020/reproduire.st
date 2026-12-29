"The proposal list of a text field is closed by any layout computation, even when nothing moved.
Expected: true true. Pharo 14 build 803: true false."
| field completion |
completion := EntryCompletion new
	              dataSourceBlock: [ :token | #( 'one' 'two' ) ];
	              filterBlock: [ :each :token | true ];
	              yourself.
field := RubTextFieldMorph new
	         entryCompletion: completion;
	         width: 200;
	         yourself.
field openInWorld.
field openChooser.
Stdio stdout << 'Open: ' << (completion instVarNamed: #chooser) notNil printString.
field manageLayout.
Stdio stdout << ', after the same layout: ' << (completion instVarNamed: #chooser) notNil printString
	<< ((completion instVarNamed: #chooser) notNil ifTrue: [ ' OK' ] ifFalse: [ ' BUG' ]); lf.
completion closeChooser.
field delete
