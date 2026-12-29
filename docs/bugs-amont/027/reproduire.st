"After a drag of a row that was already selected, the next mouse press on the list is ignored.
The events go through the hand, as with a real mouse. Expected: 3. Without the fix: 1."
| list window table hand at send |
list := SpListPresenter new
	        items: #( 'one' 'two' 'three' );
	        dragEnabled: true;
	        yourself.
window := list open.
World doOneCycle.
table := list adapter widget.
hand := World activeHand.
at := [ :row | (table container bounds topCenter + (0 @ (row - 1 * table rowHeight + 5))) rounded ].
send := [ :type :point :buttons |
        | event |
        event := type = #mouseMove
	                 ifTrue: [ MouseMoveEvent new setType: type startPoint: hand position endPoint: point trail: { hand position. point } buttons: buttons hand: hand stamp: Time millisecondClockValue ]
	                 ifFalse: [ MouseButtonEvent new setType: type position: point which: MouseButtonEvent redButton buttons: buttons hand: hand stamp: Time millisecondClockValue ].
        hand handleEvent: event ].
list selectIndex: 1.
"Drag row 1, already selected, and drop it out of the list."
send value: #mouseMove value: (at value: 1) value: 0.
send value: #mouseDown value: (at value: 1) value: MouseButtonEvent redButton.
send value: #mouseMove value: (at value: 1) + (30 @ 0) value: MouseButtonEvent redButton.
Stdio stdout << 'Dragging: ' << hand hasSubmorphs printString.
send value: #mouseMove value: window adapter widget bounds bottomRight + (50 @ 50) value: MouseButtonEvent redButton.
send value: #mouseUp value: window adapter widget bounds bottomRight + (50 @ 50) value: 0.
"Click row 3."
send value: #mouseMove value: (at value: 3) value: 0.
send value: #mouseDown value: (at value: 3) value: MouseButtonEvent redButton.
Stdio stdout << ', selected row: ' << list selection selectedIndex printString
	<< (list selection selectedIndex = 3 ifTrue: [ ' OK' ] ifFalse: [ ' BUG' ]); lf.
window close
