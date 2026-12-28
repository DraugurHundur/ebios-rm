"
I carry the shortcuts of a window into its fields. The editor of Pharo binds some of them in its text area (Ctrl+S « accept », Ctrl+N, Ctrl+O…) and would keep them: Ctrl+S typed in a field would not save (J19, as Ctrl+Z in J16).

- #installer:sur: puts the shortcuts (combination -> block) on the window and registers them there;
- #relayerDans:depuis: binds every combination of #combinaisons in a text area: the action is that of the window, if it has one.

The fields call #relayerDans:depuis: through EbiosRMAnnulation class>>#brancher:sur:.
"
Class {
	#name : 'EbiosRMRaccourcis',
	#superclass : 'Object',
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMRaccourcis class >> combinaisons [
	"The shortcuts of windows that a field must not keep."

	^ {
		  $n ctrl.
		  $o ctrl.
		  $s ctrl.
		  $s ctrl shift.
		  $e ctrl.
		  $e ctrl shift.
		  $n ctrl shift.
		  $d ctrl shift.
		  $w ctrl.
		  $q ctrl } , ((1 to: 5) collect: [ :n | (Character digitValue: n) ctrl ])
]

{ #category : 'installing' }
EbiosRMRaccourcis class >> installer: desPaires sur: aWindowPresenter [
	"desPaires: combination -> block, each one of #combinaisons."

	| table |
	table := Dictionary new.
	desPaires do: [ :each |
		(self combinaisons includes: each key) ifFalse: [ self error: 'Raccourci non relayé par les champs : ' , each key printString ].
		table at: each key put: each value.
		aWindowPresenter addShortcutWith: [ :item |
			item
				shortcutKey: each key;
				action: each value ] ].
	aWindowPresenter propertyAt: #ebiosRMRaccourcis put: table
]

{ #category : 'installing' }
EbiosRMRaccourcis class >> relayerDans: uneZone depuis: unPresenter [

	self combinaisons do: [ :combinaison |
		uneZone bindKeyCombination: combinaison toAction: [
			(self tableDe: unPresenter) ifNotNil: [ :table | (table at: combinaison ifAbsent: [ nil ]) ifNotNil: [ :action | action value ] ] ] ]
]

{ #category : 'installing' }
EbiosRMRaccourcis class >> siEntreeDans: unChamp faire: aBlock [
	"Evaluate aBlock with the text when Enter, that of the numeric keypad too (W3), is typed in unChamp, a one-line field. In place of SpTextInputFieldPresenter>>#whenSubmitDo:, which also takes Ctrl+S: in a field, Ctrl+S then saved or only validated the field, as the order of a Set decided (J20)."

	self entrees do: [ :touche |
		unChamp ensureInternalActions addShortcutWith: [ :action |
			action
				shortcutKey: touche;
				action: [ aBlock value: unChamp text ] ] ]
]

{ #category : 'private' }
EbiosRMRaccourcis class >> tableDe: unPresenter [
	"The shortcuts of the window of unPresenter, or nil."

	| courant |
	courant := unPresenter.
	[ courant isNil ] whileFalse: [
		(courant isKindOf: SpWindowPresenter) ifTrue: [ ^ courant propertyAt: #ebiosRMRaccourcis ifAbsent: [ nil ] ].
		courant := courant owner ].
	^ unPresenter window ifNotNil: [ :w | w propertyAt: #ebiosRMRaccourcis ifAbsent: [ nil ] ]
]

{ #category : 'accessing' }
EbiosRMRaccourcis class >> entrees [
	"The two Enter keys of a keyboard."

	^ { Character cr asKeyCombination. KeyboardKey keypadEnter asKeyCombination }
]
