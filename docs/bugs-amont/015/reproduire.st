"The parenthesis matching the one before the cursor is framed in a field that has not the focus.
Expected: nothing drawn without the focus."
| field window area draws without with |
draws := [ | decorator form |
         decorator := area paragraph.
         [ decorator isKindOf: RubOpeningClosingDelimiterDecorator ] whileFalse: [ decorator := decorator next ].
         form := Form extent: area extent depth: 32.
         form fillColor: Color white.
         form getCanvas translateBy: area topLeft negated during: [ :c | decorator drawOn: c ].
         (0 to: form width - 1) anySatisfy: [ :x | (0 to: form height - 1) anySatisfy: [ :y | (form colorAt: x @ y) ~= Color white ] ] ].
field := SpTextInputFieldPresenter new text: 'archives (86)'.
window := field open.
area := field adapter widget textArea.
area selectFrom: 14 to: 13.
World doOneCycle.
area world activeHand newKeyboardFocus: nil.
without := draws value.
area takeKeyboardFocus.
with := draws value.
Stdio stdout << 'framed without the focus: ' << without printString << ', with the focus: ' << with printString
	<< (without ifTrue: [ ' BUG' ] ifFalse: [ ' OK' ]); lf.
window close
