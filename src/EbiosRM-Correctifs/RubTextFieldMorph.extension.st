Extension { #name : 'RubTextFieldMorph' }

{ #category : '*EbiosRM-Correctifs' }
RubTextFieldMorph >> manageLayoutInBounds: aRectangle [
	"As in Pharo, but the proposals are closed only when the field has moved or changed its size. Pharo closed them each time that the layout was computed, for instance just after the last letter of a table cell was erased: the list just open was dead, though still on the screen (W3)."

	super manageLayoutInBounds: aRectangle.
	(self valueOfProperty: #ebiosRMCadre) = aRectangle ifTrue: [ ^ self ].
	self setProperty: #ebiosRMCadre toValue: aRectangle.
	self closeChooser
]
