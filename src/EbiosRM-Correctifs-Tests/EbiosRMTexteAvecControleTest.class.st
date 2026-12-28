"
I test the correction of bugs-amont/012: the text that SDL gives while Ctrl is held is dropped, but not the characters of AltGr.
"
Class {
	#name : 'EbiosRMTexteAvecControleTest',
	#superclass : 'TestCase',
	#pools : [
		'SDL2Constants'
	],
	#category : 'EbiosRM-Correctifs-Tests',
	#package : 'EbiosRM-Correctifs-Tests'
}

{ #category : 'private' }
EbiosRMTexteAvecControleTest >> clavier: unEtatSdl [
	"Answer the Morphic event made from the text « 1 » typed with the modifiers unEtatSdl, or nil if it is dropped."

	| modificateurs osEvent |
	modificateurs := OSStateModifiers new.
	OSSDL2BackendWindow basicNew ebiosRMMarquerControle: unEtatSdl sur: modificateurs.
	osEvent := OSTextInputEvent new.
	osEvent
		text: '1';
		position: 0 @ 0.
	osEvent modifiers leftCtrl: modificateurs leftCtrl; rightCtrl: modificateurs rightCtrl.
	^ (OSWindowMorphicEventHandler for: self currentWorld) visitTextInputEvent: osEvent
]

{ #category : 'tests' }
EbiosRMTexteAvecControleTest >> testAltGr [
	"AltGr under Linux (Right Alt), under Windows (Left Ctrl + Right Alt), and Mode_switch."

	self assert: (self clavier: KMOD_RALT) notNil.
	self assert: (self clavier: (KMOD_LCTRL bitOr: KMOD_RALT)) notNil.
	self assert: (self clavier: (KMOD_LCTRL bitOr: KMOD_MODE)) notNil
]

{ #category : 'tests' }
EbiosRMTexteAvecControleTest >> testControle [

	self assert: (self clavier: KMOD_LCTRL) isNil.
	self assert: (self clavier: KMOD_RCTRL) isNil.
	self assert: (self clavier: (KMOD_LCTRL bitOr: KMOD_LSHIFT)) isNil
]

{ #category : 'tests' }
EbiosRMTexteAvecControleTest >> testSansModificateur [

	self assert: (self clavier: 0) keyCharacter equals: $1.
	self assert: (self clavier: KMOD_LSHIFT) keyCharacter equals: $1.
	self assert: (self clavier: KMOD_NUM) keyCharacter equals: $1
]
