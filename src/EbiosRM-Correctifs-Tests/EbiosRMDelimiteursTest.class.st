"
I test the correction of bugs-amont/015: the parenthesis matching the one before the cursor is framed only in the text area that has the keyboard focus.
"
Class {
	#name : 'EbiosRMDelimiteursTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Correctifs-Tests',
	#package : 'EbiosRM-Correctifs-Tests'
}

{ #category : 'private' }
EbiosRMDelimiteursTest >> cadreDessineDans: uneZone [
	"Answer whether the decorator draws something, on a canvas that records the drawing."

	| decorateur forme canevas |
	decorateur := self decorateurDe: uneZone.
	forme := Form extent: uneZone extent depth: 32.
	forme fillColor: Color white.
	canevas := forme getCanvas.
	canevas translateBy: uneZone topLeft negated during: [ :c | decorateur drawOn: c ].
	^ self estMarquee: forme
]

{ #category : 'private' }
EbiosRMDelimiteursTest >> cadreDessineParAthensDans: uneZone [
	"The same with the other canvas of Pharo."

	| surface |
	surface := AthensCairoSurface extent: uneZone extent.
	surface drawDuring: [ :c |
		surface clear: Color white.
		c pathTransform restoreAfter: [
			c pathTransform translateBy: uneZone topLeft negated.
			(self decorateurDe: uneZone) drawOnAthensCanvas: c ] ].
	^ self estMarquee: surface asForm
]

{ #category : 'private' }
EbiosRMDelimiteursTest >> decorateurDe: uneZone [

	| decorateur |
	decorateur := uneZone paragraph.
	[ decorateur isKindOf: RubOpeningClosingDelimiterDecorator ] whileFalse: [ decorateur := decorateur next ].
	^ decorateur
]

{ #category : 'private' }
EbiosRMDelimiteursTest >> estMarquee: forme [

	^ (forme colorAt: 1 @ 1) ~= Color white or: [
		  (0 to: forme width - 1) anySatisfy: [ :x | (0 to: forme height - 1) anySatisfy: [ :y | (forme colorAt: x @ y) ~= Color white ] ] ]
]

{ #category : 'tests' }
EbiosRMDelimiteursTest >> testCadreSeulementAvecLeFocus [

	| champ fenetre zone |
	champ := SpTextInputFieldPresenter new text: 'archives (86)'.
	fenetre := champ open.
	[
	zone := champ adapter widget textArea.
	zone selectFrom: 14 to: 13.
	self currentWorld doOneCycle.
	zone world activeHand newKeyboardFocus: nil.
	self deny: (self cadreDessineDans: zone).
	self deny: (self cadreDessineParAthensDans: zone).
	zone takeKeyboardFocus.
	self assert: zone hasKeyboardFocus.
	self assert: (self cadreDessineDans: zone).
	self assert: (self cadreDessineParAthensDans: zone) ] ensure: [ fenetre close ]
]
