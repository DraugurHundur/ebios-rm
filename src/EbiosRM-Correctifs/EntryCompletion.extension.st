Extension { #name : 'EntryCompletion' }

{ #category : '*EbiosRM-Correctifs' }
EntryCompletion >> openChooserWith: aToken from: aFieldMorph [
	"As in Pharo, but the list is reduced once open: before, it has no scroll pane yet, and a list going past the bottom of the screen raised an error (J20, bugs-amont/014). With more room above the field, it opens above."

	self closeChooser.
	self chooserWith: aToken.
	chooser ifNotNil: [
		| baseColor |
		baseColor := aFieldMorph window
			             ifNil: [ aFieldMorph color veryMuchLighter ]
			             ifNotNil: [ :w | w paneColor veryMuchLighter ].
		chooser baseColor: baseColor.
		chooser oneMenuOfWidth: (self ebiosRMLargeurSous: aFieldMorph).
		chooser fillStyle: (aFieldMorph theme textEditorNormalFillStyleFor: aFieldMorph).
		chooser requestor: aFieldMorph.
		chooser position: aFieldMorph bottomLeft + (aFieldMorph borderWidth @ 0).
		chooser open.
		(chooser boundsInWorld right > chooser allowedArea right and: [ chooser width > aFieldMorph width ]) ifTrue: [
			chooser position: (chooser allowedArea right - chooser width max: 0) @ chooser position y ].
		self ebiosRMPlacer: chooser sousOuSur: aFieldMorph ].
	^ chooser
]

{ #category : '*EbiosRM-Correctifs' }
EntryCompletion >> ebiosRMPlacer: unChoix sousOuSur: aFieldMorph [
	"The list is open below the field. If it goes past the usable area, reduce it there, or open it above the field where there is more room."

	| zone champ cadre dessous dessus |
	zone := unChoix allowedArea.
	champ := aFieldMorph boundsInWorld.
	unChoix boundsInWorld bottom <= zone bottom ifTrue: [ ^ self ].
	"#forcesHeight: gives the height of the scroll pane, inside the frame of the list."
	cadre := unChoix fullBounds height - unChoix scrollPane height.
	dessous := zone bottom - champ bottom - 2 - cadre.
	dessus := champ top - zone top - 2 - cadre.
	dessous >= dessus ifTrue: [
		unChoix forcesHeight: dessous.
		^ self ].
	unChoix scrollPane height > dessus ifTrue: [ unChoix forcesHeight: dessus ].
	unChoix position: unChoix position x @ (champ top - unChoix fullBounds height)
]

{ #category : '*EbiosRM-Correctifs' }
EntryCompletion >> closeChooser [
	"As in Pharo, but its place is drawn again at the next cycle: closed while the world is laid out or drawn, the list left a piece of itself on the screen (W3)."

	| monde zone |
	chooser ifNil: [ ^ self ].
	monde := chooser world.
	zone := chooser fullBounds.
	chooser close.
	chooser := nil.
	monde ifNotNil: [ monde defer: [ monde invalidRect: zone ] ]
]

{ #category : '*EbiosRM-Correctifs' }
EntryCompletion >> ebiosRMLargeurSous: aFieldMorph [
	"The width of the list: that of the field, as in Pharo; a subclass may want more (J50)."

	^ aFieldMorph bounds width - aFieldMorph layoutInset - (aFieldMorph borderWidth * 2) - 2
]
