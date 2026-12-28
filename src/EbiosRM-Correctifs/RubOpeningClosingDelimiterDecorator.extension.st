Extension { #name : 'RubOpeningClosingDelimiterDecorator' }

{ #category : '*EbiosRM-Correctifs' }
RubOpeningClosingDelimiterDecorator >> drawOn: aCanvas [
	"As in Rubric, but only in the text area that has the keyboard focus: elsewhere the cursor is not shown, and the frame around a parenthesis looks like a glitch (bugs-amont/015, J21)."

	| cursorPosition delimiter oppositePos rect previousOppositeBlock |
	self ebiosRMSansFocus ifTrue: [ ^ self ].
	cursorPosition := self paragraph pointIndex ifNil: [ ^ self ].
	cursorPosition < 2 ifTrue: [ ^ self ].

	(self closingDelimiters includes: (delimiter := self paragraph string at: cursorPosition - 1)) ifFalse: [
		(self openingDelimiters includes: (delimiter := self paragraph string at: cursorPosition - 1)) ifFalse: [ ^ self ] ].

	oppositePos := self positionOfOppositeDelimiter: delimiter startingAt: cursorPosition in: aCanvas clipRect.
	oppositePos = 0 ifTrue: [ ^ self ].

	previousOppositeBlock := self characterBlockForIndex: oppositePos.
	rect := previousOppositeBlock.
	rect privateSetCorner: rect corner + (1 @ 1).
	rect privateSetOrigin: rect origin + (-1 @ 0).
	aCanvas fillRectangle: rect color: RubTextSelectionColor oppositeDelimiterSelection backgroundColor.
	aCanvas frameRectangle: rect color: RubTextSelectionColor oppositeDelimiterSelection textColor
]

{ #category : '*EbiosRM-Correctifs' }
RubOpeningClosingDelimiterDecorator >> drawOnAthensCanvas: anAthensCanvas [
	"As in Rubric, but only in the text area that has the keyboard focus (see #drawOn:)."

	| cursorPosition delimiter oppositePos rect previousOppositeBlock |
	self ebiosRMSansFocus ifTrue: [ ^ self ].
	cursorPosition := self paragraph pointIndex.
	cursorPosition ifNil: [ ^ self ].
	cursorPosition < 2 ifTrue: [ ^ self ].
	(self closingDelimiters includes: (delimiter := self paragraph string at: cursorPosition - 1)) ifFalse: [
		(self openingDelimiters includes: (delimiter := self paragraph string at: cursorPosition - 1)) ifFalse: [ ^ self ] ].
	oppositePos := self positionOfOppositeDelimiter: delimiter startingAt: cursorPosition in: anAthensCanvas clipRect.
	oppositePos = 0 ifTrue: [ ^ self ].
	previousOppositeBlock := self characterBlockForIndex: oppositePos.
	rect := previousOppositeBlock.
	rect privateSetCorner: (rect corner min: anAthensCanvas clipRect bottomRight) + (0 @ 1).
	rect privateSetOrigin: rect origin.
	anAthensCanvas setPaint: RubTextSelectionColor oppositeDelimiterSelection backgroundColor.
	anAthensCanvas setShape: rect surface expanded.
	anAthensCanvas draw.
	anAthensCanvas setShape: (rect surface insetBy: 0.5).
	(anAthensCanvas setStrokePaint: Color black) width: 1.
	anAthensCanvas draw
]

{ #category : '*EbiosRM-Correctifs' }
RubOpeningClosingDelimiterDecorator >> ebiosRMSansFocus [

	^ self textArea isNil or: [ self textArea hasKeyboardFocus not ]
]
