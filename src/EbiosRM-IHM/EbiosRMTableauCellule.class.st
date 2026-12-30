"
I build a cell made of several lines of text. The colour and emphasis of the column apply to each line.

In an EbiosRMTableau, a cell of an editable column is shown as text, like the others, and becomes a field only while it is edited (EbiosRMTableau>>#editer:colonne:): a field per visible cell made a table of 1 000 rows scroll in a second (J21). An empty cell shows the indication of its column in grey; an input refused by the rule of the column is shown framed in red, with the message as help.
In another table, an editable cell is always a field, as in Spec.
"
Class {
	#name : 'EbiosRMTableauCellule',
	#superclass : 'SpMorphicTableCellBuilder',
	#instVars : [
		'lignes'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'private' }
EbiosRMTableauCellule >> afficher: aTableColumn [
	"The cell as text: its lines, or the indication of an empty editable cell, or the refused input."

	| refuse textes gris |
	refuse := self refusDe: aTableColumn.
	textes := lignes.
	gris := false.
	refuse ifNotNil: [ textes := refuse first lines ifEmpty: [ #( '' ) ] ].
	(refuse isNil and: [
		 (lignes allSatisfy: [ :each | each isEmpty ]) and: [ (self estModifiable: aTableColumn) and: [ (self indicationDe: aTableColumn) notNil ] ] ])
		ifTrue: [
			textes := { (self indicationDe: aTableColumn) }.
			gris := true ].
	cell
		listDirection: #topToBottom;
		wrapCentering: #topLeft;
		cellPositioning: #topLeft.
	(aTableColumn respondsTo: #iconeDe:) ifTrue: [
		(aTableColumn iconeDe: self item) ifNotNil: [ :forme |
			cell addMorphBack: (ImageMorph withForm: forme).
			(textes allSatisfy: [ :each | each isEmpty ]) ifTrue: [ textes := #(  ) ].
			"Under the icon, a text of one line was cut in a row of one line (J76)."
			textes size = 1 ifTrue: [
				cell
					listDirection: #leftToRight;
					cellInset: 4 @ 0 ] ] ].
	textes do: [ :ligne |
		| contenu |
		contenu := gris
			           ifTrue: [ ligne asText addAttribute: (TextColor color: Color gray) ]
			           ifFalse: [ self addColorColumn: aTableColumn item: self item to: ligne ].
		contenu := self addItalicColumn: aTableColumn item: self item to: contenu.
		contenu := self addBoldColumn: aTableColumn item: self item to: contenu.
		cell addMorphBack: contenu asMorph asReadOnlyMorph ].
	((aTableColumn respondsTo: #lignesMaximum) and: [ aTableColumn lignesMaximum = lignes size ]) ifTrue: [ cell setBalloonText: (aTableColumn texteDe: self item) ].
	refuse ifNotNil: [
		cell
			borderColor: EbiosRMChampTexte couleurErreur;
			borderWidth: 2;
			setBalloonText: refuse second ].
	self addBackgroundColorColumn: aTableColumn item: self item toMorph: cell
]

{ #category : 'private' }
EbiosRMTableauCellule >> estEditee: aTableColumn [
	"Answer whether the cell is a field: always in another table than ours, else only while it is edited."

	(self tableau respondsTo: #estEnEdition:colonne:) ifFalse: [ ^ true ].
	^ (self estModifiable: aTableColumn) and: [ self tableau estEnEdition: self item colonne: aTableColumn ]
]

{ #category : 'private' }
EbiosRMTableauCellule >> estModifiable: aTableColumn [

	^ (aTableColumn respondsTo: #estModifiablePour:)
		  ifTrue: [ aTableColumn estModifiablePour: self item ]
		  ifFalse: [ aTableColumn isEditable ]
]

{ #category : 'private' }
EbiosRMTableauCellule >> indicationDe: aTableColumn [

	^ (aTableColumn respondsTo: #indicationPour:) ifTrue: [ aTableColumn indicationPour: self item ]
]

{ #category : 'accessing' }
EbiosRMTableauCellule >> lignes: aCollection [

	lignes := aCollection
]

{ #category : 'private' }
EbiosRMTableauCellule >> refusDe: aTableColumn [

	^ (self tableau respondsTo: #refusDe:colonne:) ifTrue: [ self tableau refusDe: self item colonne: aTableColumn ]
]

{ #category : 'private' }
EbiosRMTableauCellule >> remplacer: uneCombinaison dans: unPresenter par: aBlock [
	"Bind uneCombinaison to aBlock in the field unPresenter, in place of what Spec binds to it. Spec binds Tab and Shift+Tab of every field to the next and previous widget (SpAbstractMorphicAdapter>>#addFocusRotationKeyBindings), and Escape to its own action (SpMorphicBaseTextAdapter>>#addKeyBindingsTo:); a shortcut added beside them was done or not, as the order of a Set decided (J29)."

	| dispatcher entree |
	dispatcher := unPresenter adapter widget kmDispatcher.
	[
	entree := dispatcher directKeymaps allEntries keymaps detect: [ :each | each shortcut = uneCombinaison ] ifNone: [ nil ].
	entree notNil ] whileTrue: [ dispatcher directKeymaps removeKeymapEntry: entree ].
	unPresenter adapter bindKeyCombination: uneCombinaison toAction: aBlock
]

{ #category : 'private' }
EbiosRMTableauCellule >> signaler: unRefus dans: unChamp [

	unChamp help: unRefus second.
	unChamp adapter ifNotNil: [ :adapter |
		adapter widget
			borderColor: EbiosRMChampTexte couleurErreur;
			borderWidth: 2 ]
]

{ #category : 'accessing' }
EbiosRMTableauCellule >> tableau [

	^ self dataSource model
]

{ #category : 'visiting' }
EbiosRMTableauCellule >> visitStringColumn: aTableColumn [

	"Every cell not being edited is drawn here, read-only ones too: the drawing of Spec centres one line vertically, and the references (Réf.) were lower than the texts beside them (J29)."

	(aTableColumn isEditable and: [ self estEditee: aTableColumn ]) ifTrue: [ ^ super visitStringColumn: aTableColumn ].
	"The lines are cut only for the columns of the application (EbiosRMTableauSource>>#lignesDe:ligne:)."
	(aTableColumn isKindOf: EbiosRMColonne) ifFalse: [ ^ super visitStringColumn: aTableColumn ].
	^ self afficher: aTableColumn
]

{ #category : 'visiting' }
EbiosRMTableauCellule >> visitStringColumnEditable: aTableColumn on: content [
	"The field of the cell. In an EbiosRMTableau: Enter checks the input with the rule of the column, Escape cancels it, leaving the field keeps it (refused: framed in red); Tab and Shift+Tab check it and go to the next or previous editable cell (J29)."

	| presenter morph refuse element tableau |
	(self estModifiable: aTableColumn) ifFalse: [
		self addCell: (self addAlignmentColumn: aTableColumn item: self item to: content) column: aTableColumn.
		^ self addBackgroundColorColumn: aTableColumn item: self item toMorph: cell ].
	tableau := self tableau.
	element := self item.
	refuse := self refusDe: aTableColumn.
	presenter := tableau newTextInput
		             addStyle: 'compact';
		             text: (refuse
				       ifNil: [ "An empty cell gives an empty field, not « nil » (J29)."
					       content ifNil: [ '' ] ifNotNil: [ content asString ] ]
				       ifNotNil: [ refuse first ]);
		             yourself.
	(self indicationDe: aTableColumn) ifNotNil: [ :indication | presenter placeholder: indication ].
	"The proposals of the rule, under the field as the user types (decision 3 of the review of phase 3)."
	((aTableColumn respondsTo: #regle) and: [ aTableColumn regle notNil ]) ifTrue: [
		(EbiosRMCompletionCellule regle: aTableColumn regle champ: presenter) ifNotNil: [ :completion | presenter entryCompletion: completion ] ].
	(aTableColumn respondsTo: #accepter:pour:dans:)
		ifTrue: [
			EbiosRMRaccourcis siEntreeDans: presenter faire: [ :aString |
				(aTableColumn accepter: aString pour: element dans: tableau)
					ifTrue: [ tableau rendreLaMain ]
					ifFalse: [ self refuser: (tableau refusDe: element colonne: aTableColumn) dans: presenter ] ].
			presenter eventHandler whenFocusLostDo: [
				(tableau estChampCourant: presenter) ifTrue: [
					presenter entryCompletion
						ifNil: [ tableau quitter: presenter text asString pour: element colonne: aTableColumn ]
						ifNotNil: [ :completion |
							"The down arrow gives the keyboard to the proposal list: the input goes on."
							tableau currentWorld defer: [
								((tableau estChampCourant: presenter) and: [ completion aLeFocus not ]) ifTrue: [
									tableau quitter: presenter text asString pour: element colonne: aTableColumn ] ] ] ] ] ]
		ifFalse: [
			aTableColumn acceptAction ifNotNil: [ :valuable |
				EbiosRMRaccourcis siEntreeDans: presenter faire: [ :aString | valuable cull: element cull: aString ] ] ].
	aTableColumn textChanged ifNotNil: [ :valuable | presenter whenTextChangedDo: [ :aString | valuable cull: element cull: aString ] ].
	(tableau respondsTo: #effacerMessage) ifTrue: [ presenter whenTextChangedDo: [ :aString | tableau effacerMessage ] ].
	EbiosRMMenuChamp installerSur: presenter.
	morph := presenter build.
	"No arrow in the narrow field of a cell: the down arrow key shows every proposal."
	presenter entryCompletion ifNotNil: [ morph withoutDropListButton ].
	(aTableColumn respondsTo: #accepter:pour:dans:) ifTrue: [
		self remplacer: Character escape asKeyCombination dans: presenter par: [ tableau annulerEditionDe: element colonne: aTableColumn ].
		{ Character tab asKeyCombination -> 1. Character tab shift asKeyCombination -> -1 } do: [ :paire |
			self remplacer: paire key dans: presenter par: [
				((presenter text asString = (aTableColumn texteDe: element) and: [ (tableau refusDe: element colonne: aTableColumn) isNil ]) or: [
					 aTableColumn accepter: presenter text asString pour: element dans: tableau ])
					ifTrue: [ tableau editerVoisine: element colonne: aTableColumn sens: paire value ]
					ifFalse: [ self refuser: (tableau refusDe: element colonne: aTableColumn) dans: presenter ] ] ] ].
	"Else the editor of Pharo keeps Ctrl+S: nothing was saved (W5)."
	EbiosRMRaccourcis relayerDans: morph textArea depuis: tableau.
	presenter adapter applyStyle.
	refuse ifNotNil: [ self signaler: refuse dans: presenter ].
	self addCellMorph: morph column: aTableColumn.
	(tableau respondsTo: #estEnEdition:colonne:) ifTrue: [
		| precedent |
		precedent := tableau champCourant: presenter.
		tableau currentWorld defer: [ tableau activer: presenter apres: precedent ] ]
]

{ #category : 'private' }
EbiosRMTableauCellule >> refuser: unRefus dans: unChamp [
	"The input just typed is refused: frame the field in red and say why."

	self signaler: unRefus dans: unChamp.
	(self tableau respondsTo: #afficherMessage:) ifTrue: [ self tableau afficherMessage: unRefus second ]
]
