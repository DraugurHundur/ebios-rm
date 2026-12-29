# 002 – Chaque image est présentée deux fois

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367.
- **Pour reproduire** : [002/reproduire.st](002/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo (OSWindow-SDL2). Même code dans les branches Pharo14 et Pharo15 le 14/12/2026.
- **Doublons** : recherche du 15/12/2026 dans pharo-project/pharo (« present twice », « SDL2 displayed twice », « OSSDL2 render twice ») : aucun.
- **Contournement** : `EbiosRM-Correctifs`, testé par `EbiosRMRenduTest`.

## Texte proposé (en anglais)

**Title**: [OSWindow-SDL2] Nested deferUpdatesWhile: presents the window twice per frame

Environment: Pharo 14 builds 803 (5dfdbc739b) and 830 (869e4afb96), Pharo 15 build 367 (c295508672), VM v12.0.8-beta, Linux x86_64, no GPU.

`OSWorldRenderer>>deferUpdatesDuring:` and `OSWorldRenderer>>drawDuring:` both call `OSSDL2FormRenderer>>deferUpdatesWhile:`, one inside the other. Each call ends with `useDeferredUpdates`, so every frame copies and presents the whole window twice. The inner call also resets `deferUpdates` to false while the outer one is still active.

Reproduce, with a subclass that counts the presentations (no window needed):

```smalltalk
| class renderer |
(OSSDL2FormRenderer << #ZZCountingRenderer slots: { #count }; package: 'ZZ') install.
class := Smalltalk at: #ZZCountingRenderer.
class compile: 'count ^ count ifNil: [ 0 ]'.
class compile: 'useDeferredUpdates count := self count + 1'.
renderer := class basicNew.
renderer instVarNamed: #deferUpdates put: false.
renderer deferUpdatesWhile: [ renderer deferUpdatesWhile: [  ] ].
Stdio stdout << 'presentations: ' << renderer count printString << (renderer count = 1 ifTrue: [ ' OK' ] ifFalse: [ ' BUG' ]); lf
```

Expected 1, got 2.

Cost without GPU: one presentation takes about 24 ms at 1920x1080 and 90 ms at 3840x2160.

Proposed fix:

```smalltalk
deferUpdatesWhile: aBlock
	"Deferrals can be nested: present only when the outermost one ends."

	deferUpdates ifTrue: [ ^ aBlock value ].
	deferUpdates := true.
	aBlock ensure: [ deferUpdates := false ].
	self useDeferredUpdates
```

Test: the counting subclass above, expecting 1 (fails before, passes after). With this fix and the one for `canvasScaleFactor:` loaded together, `OSWindow-Tests` (6), `Morphic-Tests` (115) and `Graphics-Tests` (219) pass in a fresh image. They also pass without the fixes, so they do not cover this case.
