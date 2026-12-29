"An observer that deletes the selection when the focus is lost. Expected: no error.
The order of delivery depends on a Set, so the error does not occur every time: we try 50 times."
| errors last |
errors := 0.
50 timesRepeat: [
	| area selection |
	area := RubEditingArea new.
	area updateTextWith: 'hello'.
	area announcer when: MorphLostFocus do: [ :ann | selection delete ] for: area.
	selection := area newPrimarySelection.
	area addMorph: selection.
	[ area announcer announce: MorphLostFocus new ] on: Error do: [ :e |
		errors := errors + 1.
		last := e messageText ] ].
Stdio stdout << 'errors: ' << errors printString << ' out of 50 ' << last asString << (errors = 0 ifTrue: [ ' OK' ] ifFalse: [ ' BUG' ]); lf
