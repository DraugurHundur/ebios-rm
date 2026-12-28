Extension { #name : 'OSWorldRenderer' }

{ #category : '*EbiosRM-Correctifs' }
OSWorldRenderer class >> canvasScaleFactor: newScale [
	"Draw at the next integer scale and let the system reduce the picture, unless the user prefers the fast display (EbiosRMRendu).
	Pharo 14 truncates the scale: at 150 % it draws at 100 % and enlarges, so every text is blurred.
	The rounding to 1/100 absorbs float errors: 1.0000001 must stay 1."

	canvasScaleFactor := EbiosRMRendu facteurPour: newScale.
	EbiosRMRendu changementEchelle: newScale
]
