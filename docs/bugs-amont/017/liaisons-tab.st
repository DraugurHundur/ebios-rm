"Lists the Tab bindings of a text field after #addShortcutWith: on Tab: two entries, the shortcut and SpAbstractMorphicAdapter>>#addFocusRotationKeyBindings."
| p w morph tab liaisons |
p := SpTextInputFieldPresenter new.
p addShortcutWith: [ :action | action shortcutKey: Character tab asKeyCombination; action: [ 'mine' traceCr ] ].
w := p open.
morph := p adapter widget.
tab := Character tab asKeyCombination.
liaisons := OrderedCollection new.
morph allMorphsDo: [ :m |
	m kmDispatcher directKeymaps allEntries keymaps do: [ :km | km shortcut = tab ifTrue: [ liaisons add: m class name -> km ] ] ].
('Tab bindings: ', liaisons size printString) traceCr.
liaisons do: [ :a | (a key printString, ' ', a value printString) traceCr ].
w close.
SystemVersion current traceCr.
