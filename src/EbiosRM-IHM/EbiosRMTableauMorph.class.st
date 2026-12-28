"
I am the Morphic widget of an EbiosRMTableau.
"
Class {
	#name : 'EbiosRMTableauMorph',
	#superclass : 'SpFTTableMorph',
	#instVars : [
		'celluleVisee'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'initialization' }
EbiosRMTableauMorph >> defaultContainer [

	^ EbiosRMTableauConteneur new
]

{ #category : 'updating' }
EbiosRMTableauMorph >> ensureVisibleFirstSelection [

	| ligne |
	self hasSelection ifFalse: [ ^ self ].
	ligne := self selectionModeStrategy selectedRowIndex.
	(self container isRowIndexFullyVisible: ligne) ifTrue: [ ^ self ].
	self moveShowIndexTo: (ligne < self showIndex
			 ifTrue: [ self selectedIndex ]
			 ifFalse: [ self selectionModeStrategy indexForRow: (self container premiereLigneMontrant: ligne) ])
]

{ #category : 'event handling' }
EbiosRMTableauMorph >> click: event [
	"A click without modifier key on a cell does the action of its column (EbiosRMColonne>>#auClic:), or makes an editable cell a field (EbiosRMTableau>>#editer:colonne:)."

	| visee |
	visee := celluleVisee.
	celluleVisee := nil.
	super click: event.
	(event yellowButtonPressed or: [ event shiftPressed or: [ event commandKeyPressed or: [ event controlKeyPressed ] ] ]) ifTrue: [ ^ self ].
	(visee ifNil: [ self celluleEn: event cursorPoint ]) ifNotNil: [ :paire |
		((paire value respondsTo: #cliquer:) and: [ paire value cliquer: paire key ]) ifTrue: [ ^ self ].
		(self dataSource model respondsTo: #editer:colonne:) ifTrue: [ self dataSource model editer: paire key colonne: paire value ] ]
]

{ #category : 'event handling' }
EbiosRMTableauMorph >> celluleEn: aPoint [
	"Answer element -> column model of the cell at aPoint, or nil."

	| index ligne cellules position |
	index := self selectionModeStrategy selectableIndexContainingPoint: aPoint.
	index ifNil: [ ^ nil ].
	ligne := self container exposedRows at: index ifAbsent: [ ^ nil ].
	cellules := ligne submorphs.
	position := cellules findFirst: [ :each | each bounds containsPoint: aPoint ].
	(position = 0 or: [ position > self columns size ]) ifTrue: [ ^ nil ].
	^ (self dataSource elementAt: index) -> (self columns at: position) model
]

{ #category : 'event handling' }
EbiosRMTableauMorph >> mouseDown: event [
	"Keep the cell under the mouse: selecting a row partly visible scrolls to it, and at the end of the click another cell was there (J48)."

	celluleVisee := self celluleEn: event cursorPoint.
	super mouseDown: event
]

{ #category : 'event handling' }
EbiosRMTableauMorph >> handleKeyDown: event [
	"The keys of #traiterTouche: before the shortcuts: Spec binds Enter of a list to its activation, and Enter on a row did not edit it (J29)."

	(event wasHandled not and: [ self traiterTouche: event ]) ifTrue: [
		event wasHandled: true.
		event supressNextKeyPress: true.
		^ self ].
	^ super handleKeyDown: event
]

{ #category : 'event handling' }
EbiosRMTableauMorph >> keyDown: event [

	(self traiterTouche: event) ifTrue: [ ^ true ].
	^ super keyDown: event
]

{ #category : 'event handling' }
EbiosRMTableauMorph >> traiterTouche: event [
	"Suppr (or Backspace, on a Mac keyboard) asks to delete the selected rows; the space bar does the click action of the table on them (a check box, J28); F2 or Enter edits the first editable cell of the selected row. Here and not as shortcuts: a shortcut of the table would also take the keys typed in the field of a cell (J21). Answer whether the key was used. The event of a key that goes down gives its key, not always its character: a real space bar gave no character (J29)."

	| modele |
	modele := self dataSource model.
	event anyModifierKeyPressed ifTrue: [ ^ false ].
	((event key = KeyboardKey delete or: [ event key = KeyboardKey backspace ]) and: [
		 (modele respondsTo: #supprimerSelection) and: [ modele supprimerSelection ] ]) ifTrue: [ ^ true ].
	((event keyCharacter = Character space or: [ event key = KeyboardKey space ]) and: [
		 (modele respondsTo: #cliquerSelection) and: [ modele cliquerSelection ] ]) ifTrue: [ ^ true ].
	((event key = KeyboardKey F2 or: [ event key = KeyboardKey enter or: [ event key = KeyboardKey keypadEnter ] ]) and: [
		 (modele respondsTo: #editerSelection) and: [ modele editerSelection ] ]) ifTrue: [ ^ true ].
	((event key = KeyboardKey enter or: [ event key = KeyboardKey keypadEnter ]) and: [ (modele respondsTo: #valider) and: [ modele valider ] ]) ifTrue: [ ^ true ].
	^ false
]

{ #category : 'updating' }
EbiosRMTableauMorph >> montrer: unElement [
	"Scroll as little as needed so that the row of unElement is entirely visible."

	| ligne |
	self height < 10 ifTrue: [ ^ self ].
	ligne := (1 to: self numberOfRows) detect: [ :i | (self dataSource elementAt: i) == unElement ] ifNone: [ ^ self ].
	ligne < self showIndex ifTrue: [ ^ self moveShowIndexTo: ligne ].
	(self container premiereLigneMontrant: ligne) > (self showIndex max: 1) ifTrue: [ self moveShowIndexTo: (self container premiereLigneMontrant: ligne) ]
]
