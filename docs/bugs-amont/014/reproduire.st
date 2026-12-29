"A long proposal list, in a field at the bottom of the screen. Expected: the list opens."
| field window |
field := SpTextInputFieldPresenter new.
field entryCompletion: (EntryCompletion new
		 dataSourceBlock: [ :text | (1 to: 60) collect: [ :i | 'Item ' , i printString ] ];
		 filterBlock: [ :each :text | true ];
		 yourself).
window := field open.
window window position: 0 @ (World height - window window height).
[ field withAdapterDo: [ :a | a widgetDo: [ :w | field entryCompletion openChooserWith: '' from: w ] ].
  Stdio stdout << 'OK'; lf ] on: Error do: [ :e | Stdio stdout << e messageText << ' BUG'; lf ].
field entryCompletion closeChooser.
window close
