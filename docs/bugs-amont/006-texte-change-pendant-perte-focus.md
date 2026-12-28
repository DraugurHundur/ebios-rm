# 006 – Erreur quand le texte change pendant la perte de focus

- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo (Rubric). Même code dans la branche Pharo14 le 14/12/2026 ; fichier absent à cet emplacement dans la branche Pharo15, à vérifier avant envoi.
- **Doublons** : recherche du 15/12/2026 (« Rubric focus lost text changed », « RubScrolledTextMorph focus ») : aucun.
- **Contournement** : `EbiosRM-Correctifs`, testé par `EbiosRMRenduTest>>testTexteChangePendantLaPerteDeFocus`.

## Texte proposé (en anglais)

**Title**: [Rubric] `#hasFocus was sent to nil` when an observer changes the text during MorphLostFocus

Environment: Pharo 14 build 803 (5dfdbc739b), VM v12.0.8-beta, Linux x86_64.

An application may validate a field when the focus leaves, and then set its text. This deletes the `RubPrimarySelectionMorph`. The selection unsubscribes, but the announcement in progress is still delivered to it, and its `textArea` is now nil.

Reproduce:

```smalltalk
| area selection |
area := RubEditingArea new.
area updateTextWith: 'hello'.
area announcer when: MorphLostFocus do: [ :ann | selection delete ] for: area.
selection := area newPrimarySelection.
area addMorph: selection.
area announcer announce: MorphLostFocus new. "Error: receiver of hasFocus is nil"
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
