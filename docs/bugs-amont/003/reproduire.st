"The canvas scale factor is truncated: at 150 % the world is drawn at 100 %, then enlarged. Expected: 2."
| before after |
before := OSWorldRenderer canvasScaleFactor.
OSWorldRenderer canvasScaleFactor: 1.5.
after := OSWorldRenderer canvasScaleFactor.
OSWorldRenderer canvasScaleFactor: before.
Stdio stdout << 'canvas scale for 1.5: ' << after printString << (after >= 1.5 ifTrue: [ ' OK' ] ifFalse: [ ' BUG' ]); lf
