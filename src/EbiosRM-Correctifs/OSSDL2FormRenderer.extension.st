Extension { #name : 'OSSDL2FormRenderer' }

{ #category : '*EbiosRM-Correctifs' }
OSSDL2FormRenderer >> deferUpdatesWhile: aBlock [
	"Present the picture once, when the outermost deferral ends.
	In Pharo 14 the world renderer nests two deferrals for each frame, and each of them presents the whole window."

	deferUpdates ifTrue: [ ^ aBlock value ].
	deferUpdates := true.
	aBlock ensure: [ deferUpdates := false ].
	self useDeferredUpdates
]
