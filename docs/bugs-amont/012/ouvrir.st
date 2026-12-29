"Opens a text field, then writes its text to the file named by ZZ_OUT each half second."
| field window out |
out := (Smalltalk os environment at: 'ZZ_OUT') asFileReference.
field := SpTextInputFieldPresenter new.
window := field open.
window window position: 0 @ 30.
field takeKeyboardFocus.
[ [ (Delay forMilliseconds: 500) wait.
    out ensureDelete; writeStreamDo: [ :s | s nextPutAll: 'text=[' , field text , ']' ] ] repeat ] fork
