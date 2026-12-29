# 003 – Affichage flou aux échelles non entières

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367.
- **Pour reproduire** : [003/reproduire.st](003/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo (OSWindow-Core). Même code dans les branches Pharo14 et Pharo15 le 14/12/2026.
- **Doublons** : recherche du 15/12/2026 (« canvasScaleFactor ») : PR 15647, 15673, 16479 et 16880, qui ont introduit et réglé ce mécanisme ; aucun ticket sur le flou aux échelles non entières.
- **Contournement** : `EbiosRM-Correctifs`, testé par `EbiosRMRenduTest`.
- **Nature** : peut être un choix volontaire (mémoire, vitesse) ; à présenter comme une proposition.

## Texte proposé (en anglais)

**Title**: [OSWindow-Core] Blurred display at fractional scales (125 %, 150 %): canvasScaleFactor: truncates

Environment: Pharo 14 builds 803 (5dfdbc739b) and 830 (869e4afb96), Pharo 15 build 367 (c295508672), VM v12.0.8-beta, Linux x86_64 (Xvfb).

With `autoSetCanvasScaleFactor`, `OSWorldRenderer class>>canvasScaleFactor:` receives the screen scale and truncates it with `asInteger`. At 150 % the world is drawn at 100 % and enlarged, so all texts are blurred. 200 % is fine.

Reproduce (no window needed), then restore the previous value:

```smalltalk
OSWorldRenderer canvasScaleFactor: 1.5.
OSWorldRenderer canvasScaleFactor "1, expected 2"
```

To see the blur: `World zoomFactor: 1.5`, or a screen at 144 DPI.

Proposed change: draw at the next integer scale and let SDL reduce the picture. The rounding absorbs float errors.

```smalltalk
canvasScaleFactor: newScale

	canvasScaleFactor := 1 max: (newScale roundTo: 0.01) ceiling
```

Trade-off: the display form is up to four times larger at these scales. If that is not acceptable by default, a setting would help.

Test: 1 -> 1, 1.0000001 -> 1, 1.25 -> 2, 1.5 -> 2, 2.0 -> 2 (fails before, passes after). With this change and the `deferUpdatesWhile:` fix loaded together, `OSWindow-Tests` (6), `Morphic-Tests` (115) and `Graphics-Tests` (219) pass in a fresh image.
