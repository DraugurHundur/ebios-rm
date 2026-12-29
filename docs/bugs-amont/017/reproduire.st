"Minimal case: a Spec text field gets a shortcut on Tab with #addShortcutWith:. Its morph then holds two Tab bindings (this one and the focus rotation of the adapter), and which one runs depends on the order of a Set: about one field in three runs the shortcut. Run headless: pharo Pharo.image st --quit reproduire.st"
| propre total |
propre := 0. total := 30.
total timesRepeat: [
	| p w morph compte evt |
	compte := 0.
	p := SpTextInputFieldPresenter new.
	p addShortcutWith: [ :action | action shortcutKey: Character tab asKeyCombination; action: [ compte := compte + 1 ] ].
	w := p open.
	morph := p adapter widget.
	evt := KeyboardEvent new setType: #keyDown buttons: 0 position: 0@0 keyValue: 9 charCode: 9 hand: self currentHand stamp: 0.
	evt key: KeyboardKey tab.
	[ morph kmDispatcher dispatchKeystroke: evt ] on: Error do: [ :e | ('error: ', e messageText) traceCr ].
	propre := propre + compte.
	w close ].
('own Tab action run in ', propre printString, ' fields out of ', total printString, (propre = total ifTrue: [ ' OK' ] ifFalse: [ ' BUG' ])) traceCr.
