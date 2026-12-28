"
I convert the value of a point into its distance to the centre of a radar, as a fraction of the radius: 0 is the centre, 1 is the edge. The more a point is a threat, the closer to the centre.

I also give what helps reading the distance: the circles, the filled zones and the graduations. My subclasses are the two scales of the method.
"
Class {
	#name : 'EbiosRMEchelleRadiale',
	#superclass : 'Object',
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'printing' }
EbiosRMEchelleRadiale class >> texte: aNumber [
	"French writing of a number, at most two decimals: 2,5 ; 0,25 ; 3."

	| texte |
	aNumber isInteger ifTrue: [ ^ aNumber printString ].
	texte := aNumber asFloat printShowingDecimalPlaces: 2.
	[ texte last = $0 ] whileTrue: [ texte := texte allButLast ].
	texte last = $. ifTrue: [ texte := texte allButLast ].
	^ texte copyReplaceAll: '.' with: ','
]

{ #category : 'accessing' }
EbiosRMEchelleRadiale >> cercles [
	"The circles to draw, with their label."

	^ #(  )
]

{ #category : 'converting' }
EbiosRMEchelleRadiale >> fractionDe: aValue [
	"The distance to the centre, from 0 to 1, or nil when there is no value."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
EbiosRMEchelleRadiale >> graduations [
	"Associations fraction -> text written along an axis."

	^ #(  )
]

{ #category : 'accessing' }
EbiosRMEchelleRadiale >> zones [
	"The bands to fill, from the centre outwards."

	^ #(  )
]
