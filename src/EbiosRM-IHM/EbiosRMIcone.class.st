"
I draw the icon of the application for the window of the operating system (J55): a small risk map, in the colours of the treatment strategy, on the blue of the reports.
"
Class {
	#name : 'EbiosRMIcone',
	#superclass : 'Object',
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMIcone class >> forme [
	"Answer a square Form of 64 pixels; the system reduces it."

	^ self forme: 64
]

{ #category : 'accessing' }
EbiosRMIcone class >> forme: unCote [
	"Three by three cells: the higher and the further right, the higher the risk."

	| forme marge pas couleurs |
	forme := Form extent: unCote asPoint depth: 32.
	forme fillColor: (Color fromHexString: '35507A').
	couleurs := EbiosRMStrategie toutes collect: [ :s | EbiosRMCartographieRisques couleurDe: s ].
	marge := unCote // 10.
	pas := unCote - marge // 3.
	0 to: 2 do: [ :colonne |
		0 to: 2 do: [ :ligne |
			| rang |
			rang := (colonne + (2 - ligne)) // 2 + 1.
			forme
				fill: ((marge + (colonne * pas)) @ (marge + (ligne * pas)) extent: (pas - marge) asPoint)
				fillColor: (couleurs at: rang) ] ].
	^ forme
]

{ #category : 'accessing' }
EbiosRMIcone class >> pixels: unCote [
	"Answer the bytes blue, green, red, alpha of each pixel, by rows from the top: outils/paquet.sh puts them in the Windows program (J58)."

	| forme |
	forme := self forme: unCote.
	forme unhibernate.
	^ ByteArray streamContents: [ :flux | forme bits do: [ :mot | 0 to: 3 do: [ :i | flux nextPut: ((mot bitShift: -8 * i) bitAnd: 255) ] ] ]
]
