Extension { #name : 'RubPrimarySelectionMorph' }

{ #category : '*EbiosRM-Correctifs' }
RubPrimarySelectionMorph >> whenTextAreaGotFocus: anAnnouncement [
	"I may have been deleted by a previous observer of the same announcement."

	textArea ifNil: [ ^ self ].
	self color: self selectionColor
]

{ #category : '*EbiosRM-Correctifs' }
RubPrimarySelectionMorph >> whenTextAreaLostFocus: anAnnouncement [
	"I may have been deleted by a previous observer of the same announcement."

	textArea ifNil: [ ^ self ].
	self color: self selectionColor
]
