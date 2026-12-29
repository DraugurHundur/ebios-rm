"OSWorldRenderer restart loses the close action set by the application. Needs a display. Expected: kept."
[
World worldState worldRenderer windowCloseAction: [ #mine ].
UIManager default defer: [ OSWorldRenderer restart ].
(Delay forSeconds: 4) wait.
Stdio stdout << 'close action after restart: '
	<< (([ World worldState worldRenderer windowCloseAction value ] on: Error do: [ :e | e messageText ]) = #mine
			 ifTrue: [ 'kept OK' ]
			 ifFalse: [ 'lost BUG' ]); lf.
Smalltalk snapshot: false andQuit: true ] fork
