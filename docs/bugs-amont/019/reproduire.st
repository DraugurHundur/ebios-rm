"disableSearch before the widget is built has no effect on lists and tables.
Expected: FTNilFunction four times. Pharo 14 build 803: FTSearchFunction, then FTNilFunction, for each."
{ (SpTablePresenter new
	   addColumn: (SpStringTableColumn title: 'A' evaluated: #asString);
	   yourself).
  SpListPresenter new } do: [ :presenter |
	| widget |
	presenter items: #( 1 2 ); disableSearch.
	widget := presenter build.
	Stdio stdout << presenter class name << ' isSearchEnabled: ' << presenter isSearchEnabled printString
		<< ', widget: ' << (widget instVarNamed: #function) class name
		<< (((widget instVarNamed: #function) isKindOf: FTNilFunction) ifTrue: [ ' OK' ] ifFalse: [ ' BUG' ]).
	presenter enableSearch; disableSearch.
	Stdio stdout << ', after enable and disable: ' << (widget instVarNamed: #function) class name; lf ]
