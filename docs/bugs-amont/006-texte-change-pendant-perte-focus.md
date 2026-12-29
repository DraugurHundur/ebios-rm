# 006 – Erreur quand le texte change pendant la perte de focus

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367. L'erreur dépend de l'ordre d'un ensemble : environ une fois sur deux. Le script fait donc 50 essais.
- **Pour reproduire** : [006/reproduire.st](006/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo (Rubric). Même code dans la branche Pharo14 le 14/12/2026 ; défaut vérifié dans l'image Pharo 15 le 28/12/2026, où le code a changé de dossier.
- **Doublons** : recherche du 15/12/2026 (« Rubric focus lost text changed », « RubScrolledTextMorph focus ») : aucun.
- **Contournement** : `EbiosRM-Correctifs`, testé par `EbiosRMRenduTest>>testTexteChangePendantLaPerteDeFocus`.

## Texte proposé (en anglais)

**Title**: [Rubric] `#hasFocus was sent to nil` when an observer changes the text during MorphLostFocus

Environment: Pharo 14 builds 803 (5dfdbc739b) and 830 (869e4afb96), Pharo 15 build 367 (c295508672), VM v12.0.8-beta, Linux x86_64.

An application may validate a field when the focus leaves, and then set its text. This deletes the `RubPrimarySelectionMorph`. The selection unsubscribes, but the announcement in progress is still delivered to it, and its `textArea` is now nil.

The order of delivery depends on a Set, so the error does not occur every time (about one time in two).

Reproduce:

```smalltalk
50 timesRepeat: [
	| area selection |
	area := RubEditingArea new.
	area updateTextWith: 'hello'.
	area announcer when: MorphLostFocus do: [ :ann | selection delete ] for: area.
	selection := area newPrimarySelection.
	area addMorph: selection.
	area announcer announce: MorphLostFocus new ] "Error: receiver of hasFocus is nil"
```

Proposed change:

```smalltalk
whenTextAreaLostFocus: anAnnouncement

	textArea ifNil: [ ^ self ].
	self color: self selectionColor

whenTextAreaGotFocus: anAnnouncement

	textArea ifNil: [ ^ self ].
	self color: self selectionColor
```

Test: the code above, then `self assert: selection textArea isNil` (error before, passes after).
