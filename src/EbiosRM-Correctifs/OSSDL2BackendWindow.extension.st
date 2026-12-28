Extension { #name : 'OSSDL2BackendWindow' }

{ #category : '*EbiosRM-Correctifs' }
OSSDL2BackendWindow >> ebiosRMMarquerControle: unEtatSdl sur: desModificateurs [
	"Mark Ctrl in desModificateurs when it is held without AltGr. AltGr is Right Alt (Linux), or Left Ctrl + Right Alt (Windows), or Mode_switch: the characters it gives (@ # { }) must stay typed (bugs-amont/012)."

	| controleSeul |
	controleSeul := (unEtatSdl bitAnd: KMOD_CTRL) ~= 0 and: [ (unEtatSdl bitAnd: (KMOD_RALT bitOr: KMOD_MODE)) = 0 ].
	desModificateurs
		leftCtrl: controleSeul;
		rightCtrl: false
]

{ #category : '*EbiosRM-Correctifs' }
OSSDL2BackendWindow >> visitTextInputEvent: event [
	"As in Pharo, plus the state of Ctrl at the key press (EbiosRMClavier): without it, OSWindowMorphicEventHandler>>#visitTextInputEvent: cannot drop the text that SDL gives for Ctrl+1 under X11, and « 1 » was typed in the field (J19, bugs-amont/012)."

	| osEvent |
	osEvent := OSTextInputEvent for: osWindow.
	osEvent
		text: (ZnUTF8Encoder new decodeBytes: event text);
		position: self mousePosition.
	self ebiosRMMarquerControle: EbiosRMClavier etat sur: osEvent modifiers.
	^ osEvent deliver
]

{ #category : '*EbiosRM-Correctifs' }
OSSDL2BackendWindow >> visitKeyDownEvent: event [
	"As in Pharo, and keep the modifiers of the key for the text that SDL sends after it (EbiosRMClavier, bugs-amont/012)."

	| osEvent keysym |
	keysym := event keysym.
	EbiosRMClavier etat: keysym mod.
	osEvent := OSKeyDownEvent for: osWindow.
	osEvent
		scanCode: keysym scancode;
		symbol: keysym sym;
		repeat: event repeat;
		position: self mousePosition;
		character: (self mapSpecialCharacter: keysym sym).
	self convertButtonState: SDL2 mouseState modState: keysym mod modifiers: osEvent modifiers.
	self convertNumpadKeysOf: osEvent.
	^ osEvent deliver
]

{ #category : '*EbiosRM-Correctifs' }
OSSDL2BackendWindow >> icon: aForm [
	"As in Pharo, without its explicit SDL_FreeSurface: from the second icon on, it freed the new surface, which the garbage collector frees again once the window is gone: the application crashed when Windows was unlocked (bugs-amont/021). SDL keeps its own copy of the picture."

	| convertedIcon surface |
	aForm ifNil: [ ^ self ].
	convertedIcon := aForm unhibernate; asFormOfDepth: 32.
	surface := SDL2
		           createRGBSurfaceFromPixels: convertedIcon bits
		           width: convertedIcon width
		           height: convertedIcon height
		           depth: 32
		           pitch: convertedIcon width * 4
		           rmask: 16r00ff0000
		           gmask: 16r0000ff00
		           bmask: 16r000000ff
		           amask: 16rff000000.
	sdl2Window icon: surface.
	iconSurface := surface
]
