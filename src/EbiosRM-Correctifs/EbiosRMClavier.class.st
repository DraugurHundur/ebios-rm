"
I keep the state of the modifier keys (SDL) at the last key pressed.

SDL gives the text of a key in a separate event, after the key itself. Reading the state of Ctrl when this text is handled (SDL2 modState) was too late when Ctrl was already released: Ctrl+1 typed quickly then gave « 1 » as text (J20, essai du paquet). The state at the key press is the right one (bugs-amont/012).
"
Class {
	#name : 'EbiosRMClavier',
	#superclass : 'Object',
	#classInstVars : [
		'etat'
	],
	#category : 'EbiosRM-Correctifs',
	#package : 'EbiosRM-Correctifs'
}

{ #category : 'accessing' }
EbiosRMClavier class >> etat [
	"The SDL modifiers at the last key pressed, 0 before any key."

	^ etat ifNil: [ 0 ]
]

{ #category : 'accessing' }
EbiosRMClavier class >> etat: unEtatSdl [

	etat := unEtatSdl
]
