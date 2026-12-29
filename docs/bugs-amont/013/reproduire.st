"The buttons of a dialog are 100 pixels wide, whatever their label. Expected: wider than the label."
| dialog window button needed |
dialog := (SpPresenter new
	           layout: SpBoxLayout newTopToBottom;
	           yourself) asDialogWindow.
dialog addButton: 'Do not save the changes' do: [ :d | d close ].
window := dialog open.
button := (dialog buttons detect: [ :each | each label = 'Do not save the changes' ]) adapter widget.
needed := StandardFonts buttonFont widthOfString: 'Do not save the changes'.
Stdio stdout << 'button: ' << button width printString << ', label: ' << needed printString
	<< (button width > needed ifTrue: [ ' OK' ] ifFalse: [ ' BUG' ]); lf.
dialog close
