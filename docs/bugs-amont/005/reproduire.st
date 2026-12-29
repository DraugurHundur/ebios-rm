"A fixed width also constrains the height of the content, and the other way round.
Expected: the label is inside its button, and the text field fills the row."
| p b t window button label |
p := SpPresenter new.
p layout: (SpBoxLayout newTopToBottom
		 add: (SpBoxLayout newLeftToRight
				  add: (b := p newButton
						       label: 'OK';
						       yourself) width: 100;
				  yourself) height: 28;
		 add: (SpBoxLayout newLeftToRight
				  add: (t := p newTextInput);
				  yourself) height: 28;
		 yourself).
window := p open.
World doOneCycle.
button := b adapter widget.
label := button labelMorph.
Stdio stdout << 'button: ' << button bounds printString << ', label: ' << label bounds printString; lf.
Stdio stdout << 'text field: ' << t adapter widget width printString << ' wide in a panel of ' << p adapter widget width printString; lf.
Stdio stdout << ((button height <= 28 and: [ button bounds containsRect: label bounds ]) ifTrue: [ 'OK' ] ifFalse: [ 'BUG' ]); lf.
window close
