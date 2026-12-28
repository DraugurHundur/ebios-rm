"
I am a field for a formatted text: buttons, the text as typed, and its preview beside it.

The user types a small subset of Microdown (see EbiosRMTexteEnrichi) or uses the buttons: bold, italic, bulleted list, numbered list, link. Shortcuts: Ctrl+G or Ctrl+B for bold, Ctrl+I for italic, Ctrl+K for a link. The preview is beside the text, or below it in a narrow page (button « Aperçu dessous »). The preview follows each key. As with EbiosRMChampTexte, the text is validated when the focus leaves, and then makes one undoable action (#whenValideDo:). Ctrl+Z first cancels the input in progress, and Ctrl+Y gives it back (EbiosRMAnnulation).

Lines end with a line feed in the value, whatever the text widget uses.
"
Class {
	#name : 'EbiosRMChampMicrodown',
	#superclass : 'SpPresenter',
	#instVars : [
		'gras',
		'italique',
		'puces',
		'numeros',
		'lien',
		'saisie',
		'apercu',
		'valeur',
		'actionValider',
		'saisieAnnulee',
		'disposition',
		'apercuDessous'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'actions' }
EbiosRMChampMicrodown >> appliquer: aBlock [
	"aBlock receives the text and the selection and answers { new text. new selection }."

	| selection resultat |
	selection := self selectionCourante.
	resultat := aBlock value: self texte value: selection.
	saisie text: resultat first withInternalLineEndings.
	saisie selectionInterval: resultat second.
	saisie takeKeyboardFocus.
	self rafraichirApercu
]

{ #category : 'private' }
EbiosRMChampMicrodown >> selectionCourante [
	"The selection, or the place of the cursor as an empty interval. Read from the editor of the field: SpTextPresenter>>#cursorPosition answers a Point (column@line), not an index, and #selectionInterval loses the cursor when nothing is selected (essai W1)."

	saisie adapter ifNotNil: [ :adapter |
		adapter widget ifNotNil: [ :widget | ^ widget textArea editor selectionInterval ] ].
	^ saisie selectionInterval ifNil: [ 1 to: 0 ]
]

{ #category : 'actions' }
EbiosRMChampMicrodown >> annulerSaisie [
	"Come back to the validated text; keep the input for #retablirSaisie."

	saisieAnnulee := self texte.
	self montrer: valeur.
	self curseurALaFin
]

{ #category : 'private' }
EbiosRMChampMicrodown >> montrer: aString [

	saisie text: aString withInternalLineEndings.
	self rafraichirApercu
]

{ #category : 'actions' }
EbiosRMChampMicrodown >> retablirSaisie [
	"Give back the input cancelled just before, if nothing was typed since. Answer whether it was done."

	(saisieAnnulee isNil or: [ self enSaisie ]) ifTrue: [ ^ false ].
	self montrer: saisieAnnulee.
	self curseurALaFin.
	saisieAnnulee := nil.
	^ true
]

{ #category : 'accessing' }
EbiosRMChampMicrodown >> apercu [

	^ apercu
]

{ #category : 'accessing' }
EbiosRMChampMicrodown >> boutons [

	^ { gras. italique. puces. numeros. lien }
]

{ #category : 'accessing' }
EbiosRMChampMicrodown >> apercuDessous [

	^ apercuDessous
]

{ #category : 'accessing' }
EbiosRMChampMicrodown >> apercuDessous: aBoolean [
	"Show the preview below the text (narrow page) or beside it."

	apercuDessous = aBoolean ifTrue: [ ^ self ].
	apercuDessous := aBoolean.
	disposition label: self libelleDisposition.
	self layout: self defaultLayout
]

{ #category : 'accessing' }
EbiosRMChampMicrodown >> disposition [

	^ disposition
]

{ #category : 'private' }
EbiosRMChampMicrodown >> libelleDisposition [

	^ apercuDessous
		  ifTrue: [ 'Aperçu à côté' ]
		  ifFalse: [ 'Aperçu dessous' ]
]

{ #category : 'private' }
EbiosRMChampMicrodown >> raccourcis [
	"The formatting shortcuts, bound in the text area. Ctrl+G is the usual one in French, Ctrl+B in English."

	^ {
		  ($g ctrl -> [ self enGras ]).
		  ($b ctrl -> [ self enGras ]).
		  ($i ctrl -> [ self enItalique ]).
		  ($k ctrl -> [ self enLien ]) }
]

{ #category : 'layout' }
EbiosRMChampMicrodown >> defaultLayout [

	| barre |
	barre := SpBoxLayout newLeftToRight spacing: 4.
	self boutons do: [ :b | barre add: b expand: false ].
	barre add: SpBoxLayout newLeftToRight.
	barre add: disposition expand: false.
	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: barre expand: false;
		  add: ((apercuDessous
				    ifTrue: [ SpBoxLayout newTopToBottom ]
				    ifFalse: [ SpBoxLayout newLeftToRight ])
				   spacing: 8;
				   add: saisie;
				   add: apercu;
				   yourself);
		  yourself
]

{ #category : 'testing' }
EbiosRMChampMicrodown >> enSaisie [

	^ self texte ~= valeur
]

{ #category : 'actions' }
EbiosRMChampMicrodown >> enGras [

	self appliquer: [ :t :s | EbiosRMTexteEnrichi entourer: t de: s par: '**' ]
]

{ #category : 'actions' }
EbiosRMChampMicrodown >> enItalique [

	self appliquer: [ :t :s | EbiosRMTexteEnrichi entourer: t de: s par: '_' ]
]

{ #category : 'actions' }
EbiosRMChampMicrodown >> enLien [

	self appliquer: [ :t :s | EbiosRMTexteEnrichi lier: t de: s ]
]

{ #category : 'actions' }
EbiosRMChampMicrodown >> enListe: estNumerotee [

	self appliquer: [ :t :s | EbiosRMTexteEnrichi lister: t de: s numerotee: estNumerotee ]
]

{ #category : 'initialization' }
EbiosRMChampMicrodown >> initialize [

	valeur := ''.
	actionValider := [ :texte |  ].
	apercuDessous := false.
	super initialize
]

{ #category : 'initialization' }
EbiosRMChampMicrodown >> initializePresenters [

	gras := self newButton
		        label: 'Gras';
		        help: 'Met le texte choisi en gras (Ctrl+G) : **texte**';
		        action: [ self enGras ];
		        yourself.
	italique := self newButton
		            label: 'Italique';
		            help: 'Met le texte choisi en italique (Ctrl+I) : _texte_';
		            action: [ self enItalique ];
		            yourself.
	puces := self newButton
		         label: 'Liste à puces';
		         help: 'Fait des lignes choisies une liste à puces : - ligne';
		         action: [ self enListe: false ];
		         yourself.
	numeros := self newButton
		           label: 'Liste numérotée';
		           help: 'Fait des lignes choisies une liste numérotée : 1. ligne';
		           action: [ self enListe: true ];
		           yourself.
	lien := self newButton
		        label: 'Lien';
		        help: 'Fait du texte choisi un lien (Ctrl+K) : [texte](https://adresse)';
		        action: [ self enLien ];
		        yourself.
	disposition := self newButton
		               label: self libelleDisposition;
		               help: 'Place l''aperçu à côté du texte, ou dessous quand la page est étroite';
		               action: [ self apercuDessous: apercuDessous not ];
		               yourself.
	saisie := self newText.
	saisie whenBuiltDo: [ :annonce |
		annonce widget textArea ifNotNil: [ :zone | self raccourcis do: [ :each | zone bindKeyCombination: each key toAction: each value ] ] ].
	saisie whenTextChangedDo: [ self rafraichirApercu ].
	saisie eventHandler whenFocusLostDo: [ self valider ].
	EbiosRMAnnulation brancher: self sur: saisie.
	EbiosRMMenuChamp installerSur: saisie champ: self.
	apercu := self instantiate: MicTextPresenter.
	EbiosRMMenuChamp installerSur: apercu.
	self rafraichirApercu
]

{ #category : 'actions' }
EbiosRMChampMicrodown >> rafraichirApercu [

	| nouveau |
	apercu ifNil: [ ^ self ].
	nouveau := EbiosRMTexteApercu texteDe: self texte.
	"Spec compares texts without their attributes: a change of formatting alone (« Gras ») would not reach the widget (essai W1b). An empty text first forces it."
	apercu text asString = nouveau asString ifTrue: [ apercu text: '' ].
	apercu text: nouveau
]

{ #category : 'accessing' }
EbiosRMChampMicrodown >> saisie [

	^ saisie
]

{ #category : 'accessing' }
EbiosRMChampMicrodown >> texte [
	"Answer the text as typed, lines ending with a line feed."

	^ saisie text asString withUnixLineEndings
]

{ #category : 'actions' }
EbiosRMChampMicrodown >> valider [

	self enSaisie ifFalse: [ ^ self ].
	valeur := self texte.
	actionValider value: valeur
]

{ #category : 'accessing' }
EbiosRMChampMicrodown >> valeur [

	^ valeur
]

{ #category : 'accessing' }
EbiosRMChampMicrodown >> valeur: aString [
	"Show the text of the study. It replaces the input in progress."

	valeur := (aString ifNil: [ '' ]) asString withUnixLineEndings.
	saisieAnnulee := nil.
	self enSaisie ifTrue: [ self montrer: valeur ]
]

{ #category : 'events' }
EbiosRMChampMicrodown >> whenValideDo: aBlock [
	"aBlock receives the new text."

	actionValider := aBlock
]

{ #category : 'private' }
EbiosRMChampMicrodown >> curseurALaFin [
	"Rubric selects the whole text that replaces another: the next key would erase it (W2)."

	saisie selectionInterval: (saisie text size + 1 to: saisie text size)
]
