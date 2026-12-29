"Nested boxes drift one pixel to the left per level. Expected: 388 for all."
| boxes lefts |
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
lefts := boxes collect: [ :each | each left ].
Stdio stdout << 'left sides: ' << lefts printString << ((lefts allSatisfy: [ :each | each = 388 ]) ifTrue: [ ' OK' ] ifFalse: [ ' BUG' ]); lf
