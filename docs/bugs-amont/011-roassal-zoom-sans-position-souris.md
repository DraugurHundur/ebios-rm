# 011 – Roassal : le zoom à la molette échoue tant que la position de la souris n'est pas connue

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367.
- **Pour reproduire** : [011/reproduire.st](011/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-graphics/Roassal (interaction `RSZoomableCanvasInteraction`).
- **Doublons** : recherche du 15/12/2026 dans pharo-graphics/Roassal (« lastMousePosition zoom », « zoom wheel nil », « RSZoomableCanvasInteraction ») : aucun.
- **Constaté** : essai Windows W1 (J13), 15/12/2026. Dans l'application fermée sous Windows, chaque cran de molette sur le graphe d'attaque donnait « receiver of "-" is nil ». Le même message se reproduit dans l'image sous Linux en envoyant un événement de molette à un canevas sur lequel la souris n'est jamais passée.
- **Cause lue dans l'image** : `RSZoomableCanvasInteraction class>>zoomMove:newScale:useAnimation:` zoome autour de `aCanvas lastMousePosition`. Or `RSMorphicHost>>lastMousePosition` vaut `morph lastMousePosition - morph bounds origin`, et la position de la souris n'est enregistrée que par `RSAthensMorph>>handleMouseOver:`, à condition que la fenêtre du canevas soit `SystemWindow topWindow`. Si ce n'est pas le cas (fenêtre plein écran, dialogue ouvert puis fermé, autre fenêtre active), la position reste nil.
- **Contournement** : `EbiosRMZoomMolette` (sous-classe) zoome autour de la position portée par l'événement de molette lui-même. Testé par `EbiosRMZoomMoletteTest`, qui vérifie aussi que l'interaction d'origine échoue.

## Texte proposé (en anglais)

**Title**: Mouse-wheel zoom fails with « receiver of "-" is nil » when the last mouse position is unknown

Environment: Pharo 14 builds 803 and 830, Pharo 15 build 367, with the Roassal shipped in the image; Windows 10 and Linux.

`RSZoomableCanvasInteraction` zooms around `aCanvas lastMousePosition`. That position is recorded only by `RSAthensMorph>>handleMouseOver:`, and only when the morph's window is `SystemWindow topWindow`. When it was never recorded, `RSMorphicHost>>lastMousePosition` computes `nil - morph bounds origin` and every wheel event raises an error. We met it in a full-screen application under Windows, where the canvas window was never the top window.

Reproduce (no window needed):

```smalltalk
| canvas event |
canvas := RSCanvas new.
canvas add: (RSBox new size: 100).
event := RSMouseWheelEvent new
	canvas: canvas;
	direction: Character arrowUp;
	position: 20 @ 10;
	yourself.
RSZoomableCanvasInteraction new processEvent: event
"Error: receiver of #- is nil"
```

Proposed change: the wheel event already carries its position (in space coordinates, set by `RSEventProcessor>>eventMouseWheel:`); zoom around it instead of the last recorded position:

```smalltalk
RSZoomableCanvasInteraction >> processEvent: evt
	| delta camera |
	animation ifNotNil: [ ^ self ].
	delta := evt isUp ifTrue: [ 1.25 ] ifFalse: [ 0.8 ].
	camera := evt camera.
	self class
		zoomMove: evt canvas
		pixelPosition: (camera fromSpaceToPixel: evt position)
		spacePosition: evt position
		newScale: (self scaleFor: camera scale * delta)
		useAnimation: self configuration shouldAnimateZoom
```

Test:

```smalltalk
testWheelZoomWithoutRecordedMousePosition
	| canvas pixel |
	canvas := RSCanvas new.
	canvas add: (RSBox new size: 100).
	pixel := canvas camera fromSpaceToPixel: 20 @ 10.
	RSZoomableCanvasInteraction new processEvent: (RSMouseWheelEvent new
		canvas: canvas; direction: Character arrowUp; position: 20 @ 10; yourself).
	self assert: canvas camera scale equals: 1.25.
	self assert: (canvas camera fromSpaceToPixel: 20 @ 10) equals: pixel
```

Separately, the guard `self window = SystemWindow topWindow` in `RSAthensMorph>>handleMouseOver:` may deserve a look: a canvas in a window that is not the top window gets no mouse-over at all.
