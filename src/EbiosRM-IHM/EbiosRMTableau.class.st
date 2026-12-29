"
I am the table of the application: header always visible, alternate row colours, and rows as high as their text requires.

Use me as a SpTablePresenter, with EbiosRMColonne columns.
Only one cell is a field at a time, the one edited (#editer:colonne:): a click on an editable cell, or F2 or Enter on the selected row. Enter in the field checks the input, Escape cancels it, leaving the field keeps it. Tab and Shift+Tab check it and edit the next or previous editable cell, in the next or previous row after the last one, and in the first row after the last row (J29, W3). A refused input says why under its field (EbiosRMMessageSaisie). The field of a new row (#editerNouveau:colonne:) opens with its text selected: what is typed replaces the default text.
I keep the inputs refused by the rule of an editable column (#refuser:message:pour:colonne:): the cells are built again at each redraw, and the text must not be lost.
Cahier des charges, annexe A, item 6.
"
Class {
	#name : 'EbiosRMTableau',
	#superclass : 'SpTablePresenter',
	#instVars : [
		'blocEntree',
		'refus',
		'actionSupprimer',
		'edition',
		'toutSelectionner',
		'champCourant',
		'champActif',
		'message'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'specs' }
EbiosRMTableau class >> adapterName [

	^ #EbiosRMTableauAdapter
]

{ #category : 'initialization' }
EbiosRMTableau >> initialize [

	refus := IdentityDictionary new.
	super initialize.
	"The search by typing of Pharo opens a field below the table (as in the tree, J20): the filters of EbiosRMListe do it better."
	self disableSearch
]

{ #category : 'accessing' }
EbiosRMTableau >> remplacerPar: aCollection [
	"Show other items, for instance after a filter, from the first one. To refresh the same items, use #items: or #refresh."

	self items: aCollection.
	self withAdapterDo: [ :unAdaptateur | unAdaptateur widgetDo: [ :w | w moveShowIndexTo: 1 ] ]
]

{ #category : 'editing' }
EbiosRMTableau >> oublierRefusDe: unElement colonne: uneColonne [

	| parElement |
	parElement := refus at: uneColonne ifAbsent: [ ^ self ].
	(parElement includesKey: unElement) ifFalse: [ ^ self ].
	parElement removeKey: unElement.
	(self estEnEdition: unElement colonne: uneColonne) ifFalse: [ self refresh ]
]

{ #category : 'editing' }
EbiosRMTableau >> refusDe: unElement colonne: uneColonne [
	"Answer { text. message } of the input refused in this cell, or nil."

	^ (refus at: uneColonne ifAbsent: [ ^ nil ]) at: unElement ifAbsent: [ nil ]
]

{ #category : 'editing' }
EbiosRMTableau >> refuser: unTexte message: unMessage pour: unElement colonne: uneColonne [
	"Keep the refused input. The field being edited shows it itself: building it again would lose the focus."

	(refus at: uneColonne ifAbsentPut: [ IdentityDictionary new ]) at: unElement put: { unTexte. unMessage }.
	(self estEnEdition: unElement colonne: uneColonne) ifFalse: [ self refresh ]
]

{ #category : 'editing' }
EbiosRMTableau >> premierRefus [
	"Answer { text. message. column } of an input refused in a cell, or nil."

	refus keysAndValuesDo: [ :colonne :parElement |
		parElement valuesDo: [ :paire | ^ paire , { colonne } ] ].
	^ nil
]

{ #category : 'testing' }
EbiosRMTableau >> aDesRefus [
	"Answer whether a cell holds an input refused by its rule."

	^ refus anySatisfy: [ :parElement | parElement notEmpty ]
]

{ #category : 'actions' }
EbiosRMTableau >> supprimerSelection [
	"Suppr or the menu: give the selected rows to the action of #whenSupprimerDo:. Answer whether there was something to do."

	| choisis |
	actionSupprimer ifNil: [ ^ false ].
	choisis := self selectedItems asArray.
	choisis ifEmpty: [ ^ false ].
	actionSupprimer value: choisis.
	^ true
]

{ #category : 'events' }
EbiosRMTableau >> whenSupprimerDo: aBlock [
	"aBlock receives the selected rows when the user asks to delete them (Suppr, or « Supprimer » in the menu of the table). It decides: the question of EbiosRMDemandeSuppression, for instance."

	actionSupprimer := aBlock
]

{ #category : 'testing' }
EbiosRMTableau >> peutSupprimer [

	^ actionSupprimer notNil and: [ self selectedItems notEmpty ]
]

{ #category : 'editing' }
EbiosRMTableau >> annulerEditionDe: unElement colonne: uneColonne [
	"Escape in the field: forget the input, show the value again."

	(refus at: uneColonne ifAbsent: [ nil ]) ifNotNil: [ :parElement | parElement removeKey: unElement ifAbsent: [  ] ].
	self finirEdition.
	self rendreLaMain
]

{ #category : 'editing' }
EbiosRMTableau >> editer: unElement colonne: uneColonne [
	"Make the cell a field, with the keyboard focus. Answer whether the cell can be edited."

	^ self editer: unElement colonne: uneColonne toutSelectionner: false
]

{ #category : 'editing' }
EbiosRMTableau >> editer: unElement colonne: uneColonne toutSelectionner: aBoolean [

	(self peutEditer: unElement colonne: uneColonne) ifFalse: [ ^ false ].
	(self estEnEdition: unElement colonne: uneColonne) ifTrue: [ ^ true ].
	self fermerCeQuiFlotte.
	edition := unElement -> uneColonne.
	toutSelectionner := aBoolean.
	champCourant := nil.
	self montrer: unElement.
	self refresh.
	self ouvrirLeChamp.
	^ true
]

{ #category : 'editing' }
EbiosRMTableau >> editerNouveau: unElement colonne: uneColonne [
	"Edit the cell of a row just added: its field opens with the text selected (J29)."

	^ self editer: unElement colonne: uneColonne toutSelectionner: true
]

{ #category : 'editing' }
EbiosRMTableau >> editerVoisine: unElement colonne: uneColonne sens: unPas [
	"Tab (unPas = 1) or Shift+Tab (-1) in a field: edit the next or previous editable cell, its text selected as when a form is browsed with Tab. After the last cell of a row, the next row; after the last row, the first one (asked in W3). The keyboard goes back to the table when the row is no longer shown. Answer whether a cell is edited."

	| colonnes elements index ligne |
	colonnes := self columns.
	elements := self elementsAffiches.
	index := colonnes indexOf: uneColonne.
	ligne := elements identityIndexOf: unElement.
	ligne = 0 ifFalse: [
		elements size * colonnes size timesRepeat: [
			| element |
			index := index + unPas.
			(index between: 1 and: colonnes size) ifFalse: [
				index := unPas > 0 ifTrue: [ 1 ] ifFalse: [ colonnes size ].
				ligne := ligne + unPas - 1 \\ elements size + 1 ].
			element := elements at: ligne.
			(self peutEditer: element colonne: (colonnes at: index)) ifTrue: [
				element == unElement ifFalse: [ self choisirLigne: element ].
				^ self editer: element colonne: (colonnes at: index) toutSelectionner: true ] ] ].
	self finirEdition.
	self rendreLaMain.
	^ false
]

{ #category : 'editing' }
EbiosRMTableau >> toutSelectionner [
	"Whether the field of the cell edited opens with its text selected. The field may be built more than once (the page refreshed by the addition of the row, J29): the answer stays the same until the edition ends."

	^ toutSelectionner == true
]

{ #category : 'editing' }
EbiosRMTableau >> champCourant: unChamp [
	"unChamp, the field of the cell edited, has just been built: the last one built is the one shown (J29). Answer the one that it replaces, or nil."

	| precedent |
	precedent := champCourant.
	champCourant := unChamp.
	^ precedent
]

{ #category : 'editing' }
EbiosRMTableau >> estChampCourant: unChamp [
	"The rows of the table are built again at each redraw, the field of the cell edited too, and the old field may stay on the screen a moment. Only the last field built takes the keyboard, and only its loss of the focus ends the edition: else the old and new fields took the keyboard from each other, and the edition ended at once (J29)."

	^ edition notNil and: [ champCourant == unChamp ]
]

{ #category : 'editing' }
EbiosRMTableau >> editerSelection [
	"F2 or Enter: edit the first editable cell of the selected row."

	| element |
	element := self selectedItem ifNil: [ ^ false ].
	self columns do: [ :each | (self editer: element colonne: each) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'editing' }
EbiosRMTableau >> estEnEdition: unElement colonne: uneColonne [

	^ edition notNil and: [ edition key == unElement and: [ edition value == uneColonne ] ]
]

{ #category : 'editing' }
EbiosRMTableau >> finirEdition [
	"The cell edited becomes text again."

	edition ifNil: [ ^ self ].
	self fermerCeQuiFlotte.
	edition := nil.
	toutSelectionner := false.
	champCourant := nil.
	champActif := nil.
	self refresh
]

{ #category : 'editing' }
EbiosRMTableau >> quitter: unTexte pour: unElement colonne: uneColonne [
	"The field lost the focus: an input changed is checked as with Enter and kept, refused or not."

	(self estEnEdition: unElement colonne: uneColonne) ifFalse: [ ^ self ].
	(unTexte = (uneColonne texteDe: unElement) and: [ (self refusDe: unElement colonne: uneColonne) isNil ]) ifFalse: [
		uneColonne accepter: unTexte pour: unElement dans: self ].
	self finirEdition
]

{ #category : 'editing' }
EbiosRMTableau >> rendreLaMain [
	"After Enter or Escape in a field, the keyboard goes back to the table."

	self adapter ifNotNil: [ :adapter | adapter widget ifNotNil: [ :widget | widget world ifNotNil: [ widget takeKeyboardFocus ] ] ]
]

{ #category : 'actions' }
EbiosRMTableau >> cliquerSelection [
	"The space bar: do the click action of the column marked for it (EbiosRMColonne>>#aussiParEspace) on the selected rows. Answer whether there was something to do."

	| colonne choisis |
	colonne := self columns detect: [ :each | (each respondsTo: #estParEspace) and: [ each estParEspace ] ] ifNone: [ ^ false ].
	choisis := self selectedItems asArray.
	choisis ifEmpty: [ ^ false ].
	choisis do: [ :each | colonne cliquer: each ].
	^ true
]

{ #category : 'editing' }
EbiosRMTableau >> montrer: unElement [
	"Scroll to the row of unElement when it is not entirely visible. A field exists only in a row that is drawn: a row added below the last one shown got none, and what was typed went to the button that had added it (J48)."

	self withAdapterDo: [ :unAdaptateur | unAdaptateur widgetDo: [ :w | w montrer: unElement ] ]
]

{ #category : 'testing' }
EbiosRMTableau >> estEnSaisie [
	"Whether a cell is being edited."

	^ edition notNil
]

{ #category : 'editing' }
EbiosRMTableau >> activer: unChamp apres: unPrecedent [
	"Give the keyboard to unChamp, the field of the cell edited, once. When it replaces another one (the table was drawn again), what was typed in the other one meanwhile goes on in it, at the same place (J48)."

	| initial tape position |
	((self estChampCourant: unChamp) and: [ unChamp adapter notNil and: [ unChamp adapter widget world notNil ] ]) ifFalse: [ ^ self ].
	champActif == unChamp ifTrue: [ ^ self ].
	champActif := unChamp.
	initial := unChamp text asString.
	unPrecedent ifNotNil: [
		unPrecedent entryCompletion ifNotNil: [ :completion | completion closeChooser ].
		tape := unPrecedent text asString.
		position := unPrecedent cursorPositionIndex.
		tape = initial ifFalse: [ unChamp text: tape ] ].
	unChamp takeKeyboardFocus.
	(tape notNil and: [ tape ~= initial ]) ifTrue: [ ^ unChamp cursorPositionIndex: position ].
	self toutSelectionner
		ifTrue: [ unChamp selectAll ]
		ifFalse: [ unChamp cursorPositionIndex: initial size + 1 ]
]

{ #category : 'editing' }
EbiosRMTableau >> ouvrirLeChamp [
	"Build the field at once and give it the keyboard, without waiting for the next drawing: the keys already typed after the click or Tab that opened the cell went to the button or were lost (J48)."

	self withAdapterDo: [ :unAdaptateur | unAdaptateur widgetDo: [ :w | w world ifNotNil: [ w container updateAllRows ] ] ].
	champCourant ifNotNil: [ :champ | self activer: champ apres: nil ]
]

{ #category : 'editing' }
EbiosRMTableau >> champCourant [
	"Answer the field of the cell edited, or nil."

	^ champCourant
]

{ #category : 'testing' }
EbiosRMTableau >> peutEditer: unElement colonne: uneColonne [

	^ uneColonne isEditable and: [ (uneColonne respondsTo: #estModifiablePour:) not or: [ uneColonne estModifiablePour: unElement ] ]
]

{ #category : 'accessing' }
EbiosRMTableau >> elementsAffiches [
	"The rows in the order of the screen: a click on a title sorts them in the widget only."

	self withAdapterDo: [ :unAdaptateur | unAdaptateur widget ifNotNil: [ :w | w dataSource ifNotNil: [ :source | ^ source elements asArray ] ] ].
	^ self items asArray
]

{ #category : 'actions' }
EbiosRMTableau >> choisirLigne: unElement [
	"Select the row of unElement alone."

	self unselectAll.
	self selectItem: unElement
]

{ #category : 'private' }
EbiosRMTableau >> fermerCeQuiFlotte [
	"Close the proposals and the message shown under the field. The cell is about to become text again: nothing else would close them at once (W3; see also EbiosRMCompletion>>#closeChooser)."

	champCourant ifNotNil: [ :champ | champ entryCompletion ifNotNil: [ :completion | completion closeChooser ] ].
	self effacerMessage
]

{ #category : 'actions' }
EbiosRMTableau >> effacerMessage [

	message ifNotNil: [ message delete ].
	message := nil
]

{ #category : 'actions' }
EbiosRMTableau >> afficherMessage: unTexte [
	"Say under the field why its input is refused."

	self effacerMessage.
	message := EbiosRMMessageSaisie texte: unTexte tableau: self.
	message ouvrir
]

{ #category : 'accessing' }
EbiosRMTableau >> message [
	"The message shown under the field, or nil."

	^ message
]

{ #category : 'events' }
EbiosRMTableau >> whenEntreeDo: aBlock [
	"What Enter does when there is no cell to edit: in a dialog, its main button (J54). Without it, the list keeps the key for its activation, that a double click does as well."

	blocEntree := aBlock
]

{ #category : 'events' }
EbiosRMTableau >> valider [
	"Enter, with no cell to edit. Answer whether there was something to do."

	blocEntree ifNil: [ ^ false ].
	blocEntree value.
	^ true
]

{ #category : 'editing' }
EbiosRMTableau >> terminerSaisie [
	"As when the field of the cell edited loses the keyboard, which then goes back to me."

	(edition isNil or: [ champCourant isNil ]) ifTrue: [ ^ self ].
	self quitter: champCourant text asString pour: edition key colonne: edition value.
	self rendreLaMain
]
