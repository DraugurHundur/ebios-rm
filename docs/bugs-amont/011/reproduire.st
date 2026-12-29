"Mouse wheel on a canvas that the mouse never entered. Expected: the canvas zooms."
| canvas event |
canvas := RSCanvas new.
canvas add: (RSBox new size: 100).
event := RSMouseWheelEvent new
	         canvas: canvas;
	         direction: Character arrowUp;
	         position: 20 @ 10;
	         yourself.
[ RSZoomableCanvasInteraction new processEvent: event.
  Stdio stdout << 'OK'; lf ] on: Error do: [ :e | Stdio stdout << e messageText << ' BUG'; lf ]
