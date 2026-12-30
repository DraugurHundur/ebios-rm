"A check box added with expand: false to a horizontal box is 200 pixels wide, whatever its label: a long label is drawn out of its bounds.
Expected: OK. Without the fix: BUG."
| presenter box window morph |
presenter := SpPresenter new.
box := presenter newCheckBox
	       label: 'A label that needs more than two hundred pixels to be drawn';
	       yourself.
presenter layout: (SpBoxLayout newLeftToRight
		 add: box expand: false;
		 yourself).
window := presenter open.
World doOneCycle.
morph := box adapter widget.
Stdio stdout
	<< (morph width >= morph minExtent x ifTrue: [ 'OK' ] ifFalse: [ 'BUG' ]);
	<< ': width ';
	<< morph width printString;
	<< ', needed ';
	<< morph minExtent x printString;
	lf.
window close
