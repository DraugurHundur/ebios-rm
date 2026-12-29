# 012 – Sous X11, Ctrl+1 tape « 1 » dans un champ de texte

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367, avec une vraie frappe sous Xvfb.
- **Pour reproduire** : [012/reproduire.sh](012/reproduire.sh).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo (OSWindow-SDL2). Vérifié dans Pharo 15 le 28/12/2026.
- **Doublons** : recherche web du 16/12/2026 sur github.com (« SDL2 text input event modifiers ctrl digit OSTextInputEvent ») : aucun ticket Pharo. Le ticket SDL libsdl-org/SDL#5977 décrit le comportement de SDL avec Ctrl. Recherche dans les tickets de pharo-project/pharo le 28/12/2026 : aucun ne décrit ce défaut.
- **Contournement** : `EbiosRM-Correctifs`, `OSSDL2BackendWindow>>visitKeyDownEvent:` et `>>visitTextInputEvent:` (état des modificateurs à l'appui, `EbiosRMClavier`, depuis J20), testé par `EbiosRMTexteAvecControleTest` et par l'essai du paquet.
- **Trouvé** : J19, essai du paquet : Ctrl+1 (raccourci de l'application) tapé dans un champ y écrivait aussi « 1 ».

## Texte proposé (en anglais)

**Title**: [OSWindow-SDL2] Ctrl+digit types the digit in text fields on X11: `OSTextInputEvent` has no modifiers

Environment: Pharo 14 builds 803 (5dfdbc739b) and 830 (869e4afb96), Pharo 15 build 367 (c295508672), VM v12.0.8-beta, Linux x86_64 (X11), French and US keyboard layouts.

Under X11, SDL sends an `SDL_TEXTINPUT` event for Ctrl+1 (for Ctrl+letter it sends nothing, as the control character is filtered). `OSWindowMorphicEventHandler>>#visitTextInputEvent:` is meant to drop such text (`(mods alt or: [ mods ctrl or: [ mods cmd ] ]) ifTrue: [ ^ nil ]`), but `OSSDL2BackendWindow>>#visitTextInputEvent:` never sets the modifiers of the `OSTextInputEvent`: they are always empty, and the digit is inserted. Every application that binds Ctrl+digit gets the digit typed as well in the focused text field.

Reproduce: in a Playground on Linux, put the cursor in the text and press Ctrl+1. « 1 » is inserted.

Proposed change: set Ctrl from the modifiers of the key press that produced the text, but only when AltGr is not held. AltGr is reported as Right Alt (X11), as Left Ctrl + Right Alt (Windows), or as Mode_switch; it gives characters such as `@ # { }` on many layouts, which must still be typed. Setting all the modifiers would drop them.

`SDL_GetModState` (the state when the text event is handled) is not enough: with a fast Ctrl+1, Ctrl is often released before Pharo handles the text, and « 1 » is typed again (seen with synthetic keys under Xvfb). The `SDL_KEYDOWN` event that comes just before carries the right state in `keysym mod`; the backend window keeps it.

```smalltalk
OSSDL2BackendWindow >> visitKeyDownEvent: event
	"as today, plus:"
	lastKeyDownModState := event keysym mod.
	...

OSSDL2BackendWindow >> visitTextInputEvent: event
	| osEvent ctrlOnly |
	osEvent := OSTextInputEvent for: osWindow.
	osEvent text: (ZnUTF8Encoder new decodeBytes: event text);
			position: self mousePosition.
	ctrlOnly := (lastKeyDownModState bitAnd: KMOD_CTRL) ~= 0
		and: [ (lastKeyDownModState bitAnd: (KMOD_RALT bitOr: KMOD_MODE)) = 0 ].
	osEvent modifiers leftCtrl: ctrlOnly.
	^ osEvent deliver
```

(`lastKeyDownModState` is a new instance variable, 0 initially. Our workaround keeps it in a class of the application, `EbiosRMClavier`.)

Tests (as in `EbiosRMTexteAvecControleTest`): an `OSTextInputEvent` « 1 » converted by `OSWindowMorphicEventHandler` gives no keystroke with KMOD_LCTRL, KMOD_RCTRL, KMOD_LCTRL + KMOD_LSHIFT; gives the keystroke with 0, KMOD_LSHIFT, KMOD_NUM, KMOD_RALT, KMOD_LCTRL + KMOD_RALT, KMOD_LCTRL + KMOD_MODE.

Not checked: macOS (Cmd), and whether SDL under Windows sends a text event for Ctrl+digit (WM_CHAR is not sent for it, so probably not).
