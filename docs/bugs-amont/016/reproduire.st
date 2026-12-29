"Moving a morph whose layout is invalid lays out its whole subtree at once. Expected: the layout stays invalid."
| outer inner valid |
outer := Morph new.
inner := Morph new.
outer addMorph: inner.
outer fullBounds.
inner layoutChanged.
outer position: 50 @ 40.
valid := (outer instVarNamed: 'fullBounds') notNil.
Stdio stdout << 'laid out by position: ' << valid printString << (valid ifTrue: [ ' BUG' ] ifFalse: [ ' OK' ]); lf
