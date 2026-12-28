"
I am the J09 prototype: the input of an operational scenario as a list, with its attack graph drawn again after each input.

One row per elementary action, then the targeted objective. In each row: the title, the phase, the numbers of the actions that come just before (« 3, 4, 5 »), the operator when there are several (OU, ET: EXI_M4_06), the probability of success and the technical difficulty. A link that would close a loop is refused with a message. Every input is an undoable action of the journal.

A click on an action of the graph chooses its row, and the reverse.
"
Class {
	#name : 'EbiosRMEcranSaisieGraphe',
	#superclass : 'SpPresenter',
	#instVars : [
		'scenario',
		'journal',
		'annulation',
		'message',
		'tableau',
		'ajouter',
		'supprimer',
		'avertissement',
		'vue',
		'affichage'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'accessing' }
EbiosRMEcranSaisieGraphe >> annulation [
	"The fields find the undo here (EbiosRMAnnulation class>>#de:), also inside the tabs of the demonstrator."

	^ annulation
]

{ #category : 'instance creation' }
EbiosRMEcranSaisieGraphe class >> sur: unScenario [

	^ self basicNew
		  setScenario: unScenario;
		  initialize;
		  yourself
]

{ #category : 'actions' }
EbiosRMEcranSaisieGraphe >> ajouterAction [
	"A new action after the chosen one, in the same phase, and chosen in turn."

	| choisie nouvelle place |
	choisie := tableau selectedItem.
	nouvelle := EbiosRMEssaiAction
		            intitule: 'Nouvelle action'
		            phase: ((choisie notNil and: [ choisie estObjectif not ])
				             ifTrue: [ choisie phase ]
				             ifFalse: [ 1 ]).
	place := (choisie isNil or: [ choisie estObjectif ])
		         ifTrue: [ scenario actions size ]
		         ifFalse: [ scenario actions indexOf: choisie ].
	self
		executer: 'Ajouter une action'
		pendant: [ scenario actions: (scenario actions copyFrom: 1 to: place) , { nouvelle } , (scenario actions copyFrom: place + 1 to: scenario actions size) ].
	self montrer: nouvelle
]

{ #category : 'private' }
EbiosRMEcranSaisieGraphe >> colonne: aString texte: aBlock largeur: aNumber indication: uneIndication saisir: unBloc [

	^ (EbiosRMColonne title: aString evaluated: aBlock)
		  width: aNumber;
		  indication: uneIndication;
		  beEditable;
		  onAcceptEdition: unBloc;
		  yourself
]

{ #category : 'initialization' }
EbiosRMEcranSaisieGraphe >> connectPresenters [

	tableau whenSelectedItemChangedDo: [ :action |
		affichage ifFalse: [
			vue selectionner: action.
			action ifNotNil: [ vue rendreVisible: action ].
			supprimer enabled: (action notNil and: [ action estObjectif not ]) ] ].
	vue whenClicDo: [ :noeud | self montrer: noeud objet ].
	ajouter action: [ self ajouterAction ].
	supprimer action: [ tableau selectedItem ifNotNil: [ :action | self supprimer: action ] ].
	journal whenModifieeDo: [ :annonce |
		message label: ''.
		self rafraichir ] for: self.
	annulation journal: journal.
	self rafraichir
]

{ #category : 'layout' }
EbiosRMEcranSaisieGraphe >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 8;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 10;
				   add: annulation width: 420;
				   add: ajouter width: 150;
				   add: supprimer width: 150;
				   add: message;
				   yourself)
		  height: 28;
		  add: tableau height: 300;
		  add: avertissement height: 20;
		  add: vue;
		  yourself
]

{ #category : 'actions' }
EbiosRMEcranSaisieGraphe >> executer: aString pendant: aBlock [

	message label: ''.
	journal executer: aString pendant: aBlock
]

{ #category : 'graph' }
EbiosRMEcranSaisieGraphe >> graphe [
	"The attack graph of the scenario as it is now."

	| graphe noeuds |
	graphe := EbiosRMGrapheAttaque titre: scenario titre.
	noeuds := IdentityDictionary new.
	scenario actions do: [ :action |
		noeuds at: action put: (graphe ajouter: ((EbiosRMNoeudAttaque action: (self libelleDe: action) phase: action phase)
					  probabilite: action probabilite difficulte: action difficulte;
					  operateur: action operateur;
					  objet: action;
					  yourself)) ].
	noeuds at: scenario objectif put: (graphe ajouter: ((EbiosRMNoeudAttaque objectif: scenario objectif intitule)
				  operateur: scenario objectif operateur;
				  objet: scenario objectif;
				  yourself)).
	scenario lignes do: [ :action | action precedents do: [ :avant | graphe relier: (noeuds at: avant) a: (noeuds at: action) ] ].
	graphe cumuler.
	^ graphe
]

{ #category : 'initialization' }
EbiosRMEcranSaisieGraphe >> initialize [

	affichage := false.
	scenario ifNil: [ scenario := EbiosRMEssaiScenario titre: 'Nouveau scénario opérationnel' objectif: 'Objectif visé' ].
	journal := EbiosRMJournal sur: scenario.
	super initialize
]

{ #category : 'initialization' }
EbiosRMEcranSaisieGraphe >> initializePresenters [

	annulation := self instantiate: EbiosRMAnnulation.
	message := self newLabel.
	avertissement := self newLabel.
	ajouter := self newButton
		           label: 'Ajouter une action';
		           yourself.
	supprimer := self newButton
		             label: 'Supprimer l''action';
		             disable;
		             yourself.
	tableau := self instantiate: EbiosRMTableau.
	tableau
		addColumn: ((EbiosRMColonne title: 'N°' evaluated: [ :action | action estObjectif ifTrue: [ '' ] ifFalse: [ scenario numeroDe: action ] ])
				 width: 40;
				 yourself);
		addColumn: (self colonne: 'Action élémentaire' texte: [ :action | action intitule ] largeur: 420 indication: 'Intitulé' saisir: [ :action :texte | self saisir: texte intitulePour: action ]);
		addColumn: ((self colonne: 'Phase' texte: [ :action | self texteDePhase: action ] largeur: 110 indication: '1 à 4, ou C, R, T, E' saisir: [ :action :texte | self saisir: texte phasePour: action ]) modifiableSi: [ :action | action estObjectif not ]; yourself);
		addColumn: (self colonne: 'Précédée de' texte: [ :action | self texteDePrecedents: action ] largeur: 120 indication: 'ex. : 3, 4' saisir: [ :action :texte | self saisir: texte precedentsPour: action ]);
		addColumn: ((self colonne: 'Opérateur' texte: [ :action | self texteDOperateur: action ] largeur: 90 indication: 'OU ou ET' saisir: [ :action :texte | self saisir: texte operateurPour: action ]) modifiableSi: [ :action | action precedents size > 1 ]; yourself);
		addColumn: ((self colonne: 'Pr' texte: [ :action | self texteDeNiveau: action probabilite pour: action ] largeur: 60 indication: '1 à 4' saisir: [ :action :texte | self saisir: texte probabilitePour: action ]) modifiableSi: [ :action | action estObjectif not ]; yourself);
		addColumn: ((self colonne: 'Diff' texte: [ :action | self texteDeNiveau: action difficulte pour: action ] largeur: 60 indication: '0 à 4' saisir: [ :action :texte | self saisir: texte difficultePour: action ]) modifiableSi: [ :action | action estObjectif not ]; yourself).
	vue := self instantiate: EbiosRMGraphePresenter
]

{ #category : 'initialization' }
EbiosRMEcranSaisieGraphe >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: EbiosRMProduit titre;
		initialExtent: 1280 @ 800.
	annulation installerRaccourcisSur: aWindowPresenter
]

{ #category : 'accessing' }
EbiosRMEcranSaisieGraphe >> avertissement [

	^ avertissement
]

{ #category : 'accessing' }
EbiosRMEcranSaisieGraphe >> journal [

	^ journal
]

{ #category : 'private' }
EbiosRMEcranSaisieGraphe >> libelleDe: uneAction [

	^ (scenario numeroDe: uneAction) printString , '. ' , uneAction intitule
]

{ #category : 'accessing' }
EbiosRMEcranSaisieGraphe >> message [

	^ message
]

{ #category : 'actions' }
EbiosRMEcranSaisieGraphe >> montrer: uneAction [

	tableau selectItem: uneAction scrollToSelection: true
]

{ #category : 'private' }
EbiosRMEcranSaisieGraphe >> niveau: aString de: min a: max [
	"Answer the level typed, 0 for an empty text (no rating), or nil if refused."

	| texte |
	texte := aString trimBoth.
	texte isEmpty ifTrue: [ ^ 0 ].
	(texte isAllDigits and: [ texte asNumber between: min and: max ]) ifFalse: [ ^ nil ].
	^ texte asNumber
]

{ #category : 'actions' }
EbiosRMEcranSaisieGraphe >> rafraichir [
	"Show the scenario as it is now, in the table and on the graph."

	| choisie orphelines |
	choisie := tableau selectedItem.
	(choisie notNil and: [ (scenario lignes identityIncludes: choisie) not ]) ifTrue: [ choisie := nil ].
	affichage := true.
	[
	tableau items: scenario lignes.
	choisie ifNotNil: [ tableau selectItem: choisie ] ] ensure: [ affichage := false ].
	supprimer enabled: (choisie notNil and: [ choisie estObjectif not ]).
	vue selectionner: choisie.
	vue graphe: self graphe.
	choisie ifNotNil: [ vue rendreVisible: choisie ].
	orphelines := scenario actions reject: [ :action | (scenario ancetresDe: scenario objectif) includes: action ].
	avertissement label: (orphelines
			 ifEmpty: [ '' ]
			 ifNotEmpty: [
				 (orphelines size = 1
					  ifTrue: [ 'Ne mène pas encore à l''objectif visé : action ' ]
					  ifFalse: [ 'Ne mènent pas encore à l''objectif visé : actions ' ])
				 , (', ' join: (orphelines collect: [ :each | (scenario numeroDe: each) printString ])) ])
]

{ #category : 'private' }
EbiosRMEcranSaisieGraphe >> refuser: aString [
	"Show why the input is refused, and the value that stays."

	self rafraichir.
	message label: aString
]

{ #category : 'actions' }
EbiosRMEcranSaisieGraphe >> saisir: aString difficultePour: uneAction [

	| n |
	uneAction estObjectif ifTrue: [ ^ self refuser: 'L''objectif visé n''a pas de difficulté propre : elle découle des actions qui y mènent.' ].
	n := self niveau: aString de: 0 a: 4.
	n ifNil: [ ^ self refuser: 'La difficulté technique est un nombre entier de 0 à 4, ou rien.' ].
	self executer: 'Coter l''action ' , (scenario numeroDe: uneAction) printString pendant: [ uneAction difficulte: (aString trimBoth ifEmpty: [ nil ] ifNotEmpty: [ n ]) ]
]

{ #category : 'actions' }
EbiosRMEcranSaisieGraphe >> saisir: aString intitulePour: uneAction [

	aString trimBoth ifEmpty: [ ^ self refuser: 'Une action a toujours un intitulé.' ].
	self executer: 'Renommer l''action ' , (scenario numeroDe: uneAction) printString pendant: [ uneAction intitule: aString trimBoth ]
]

{ #category : 'actions' }
EbiosRMEcranSaisieGraphe >> saisir: aString operateurPour: uneAction [

	| texte |
	texte := aString trimBoth asLowercase.
	(#( 'ou' 'et' ) includes: texte) ifFalse: [ ^ self refuser: 'L''opérateur est OU (une des actions suffit) ou ET (il les faut toutes).' ].
	uneAction precedents size < 2 ifTrue: [ ^ self refuser: 'Un opérateur ne sert que si plusieurs actions précèdent celle-ci.' ].
	self executer: 'Changer l''opérateur de ' , (self texteDeNumero: uneAction) pendant: [ uneAction operateur: texte asSymbol ]
]

{ #category : 'actions' }
EbiosRMEcranSaisieGraphe >> saisir: aString phasePour: uneAction [

	| texte phases trouvee |
	uneAction estObjectif ifTrue: [ ^ self refuser: 'L''objectif visé est toujours dans la dernière phase.' ].
	texte := aString trimBoth asLowercase.
	phases := EbiosRMGrapheAttaque phasesParDefaut.
	trouvee := (texte notEmpty and: [ texte isAllDigits ])
		           ifTrue: [ texte asNumber ]
		           ifFalse: [
			           texte ifEmpty: [ nil ] ifNotEmpty: [
				           (1 to: phases size)
					           detect: [ :k | (EbiosRMCleTexte de: (phases at: k)) beginsWith: (EbiosRMCleTexte de: texte) ]
					           ifNone: [ nil ] ] ].
	(trouvee notNil and: [ trouvee between: 1 and: phases size ]) ifFalse: [
		^ self refuser: 'La phase est un numéro de 1 à 4 ou le début de son nom : Connaître, Rentrer, Trouver, Exploiter.' ].
	self executer: 'Changer la phase de l''action ' , (scenario numeroDe: uneAction) printString pendant: [ uneAction phase: trouvee ]
]

{ #category : 'actions' }
EbiosRMEcranSaisieGraphe >> saisir: aString precedentsPour: uneAction [
	"aString holds numbers of rows, separated by commas, semicolons or spaces."

	| morceaux precedents |
	morceaux := (aString substrings: ', ;') reject: [ :each | each isEmpty ].
	(morceaux allSatisfy: [ :each | each isAllDigits ]) ifFalse: [
		^ self refuser: 'Indiquez les numéros des actions qui précèdent, séparés par des virgules, par exemple : 3, 4.' ].
	precedents := OrderedCollection new.
	morceaux do: [ :each |
		| n avant |
		n := each asNumber.
		(n between: 1 and: scenario actions size) ifFalse: [ ^ self refuser: 'Il n''y a pas d''action ' , n printString , '.' ].
		avant := scenario actions at: n.
		avant == uneAction ifTrue: [ ^ self refuser: 'Une action ne peut pas se précéder elle-même.' ].
		(scenario peutPreceder: uneAction par: avant) ifFalse: [
			^ self refuser: 'Refusé : ' , (self texteDeNumero: uneAction) , ' mène déjà à l''action ' , n printString , ' ; ce lien fermerait une boucle.' ].
		(precedents identityIncludes: avant) ifFalse: [ precedents add: avant ] ].
	self executer: 'Relier ' , (self texteDeNumero: uneAction) pendant: [
		uneAction precedents: precedents asArray.
		precedents size < 2 ifTrue: [ uneAction operateur: nil ] ]
]

{ #category : 'actions' }
EbiosRMEcranSaisieGraphe >> saisir: aString probabilitePour: uneAction [

	| n |
	uneAction estObjectif ifTrue: [ ^ self refuser: 'L''objectif visé n''a pas de probabilité propre : elle découle des actions qui y mènent.' ].
	n := self niveau: aString de: 1 a: 4.
	n ifNil: [ ^ self refuser: 'La probabilité de succès est un nombre entier de 1 à 4, ou rien.' ].
	self executer: 'Coter l''action ' , (scenario numeroDe: uneAction) printString pendant: [ uneAction probabilite: (aString trimBoth ifEmpty: [ nil ] ifNotEmpty: [ n ]) ]
]

{ #category : 'accessing' }
EbiosRMEcranSaisieGraphe >> scenario [

	^ scenario
]

{ #category : 'initialization' }
EbiosRMEcranSaisieGraphe >> setScenario: unScenario [

	scenario := unScenario
]

{ #category : 'actions' }
EbiosRMEcranSaisieGraphe >> supprimer: uneAction [

	uneAction estObjectif ifTrue: [ ^ self refuser: 'L''objectif visé ne se supprime pas.' ].
	self executer: 'Supprimer l''action ' , (scenario numeroDe: uneAction) printString pendant: [ scenario supprimer: uneAction ]
]

{ #category : 'accessing' }
EbiosRMEcranSaisieGraphe >> tableau [

	^ tableau
]

{ #category : 'private' }
EbiosRMEcranSaisieGraphe >> texteDOperateur: uneAction [

	uneAction precedents size < 2 ifTrue: [ ^ '' ].
	^ uneAction estEt
		  ifTrue: [ 'ET' ]
		  ifFalse: [ 'OU' ]
]

{ #category : 'private' }
EbiosRMEcranSaisieGraphe >> texteDeNiveau: unNombre pour: uneAction [

	uneAction estObjectif ifTrue: [ ^ '' ].
	^ unNombre ifNil: [ '' ] ifNotNil: [ unNombre printString ]
]

{ #category : 'private' }
EbiosRMEcranSaisieGraphe >> texteDeNumero: uneAction [

	^ uneAction estObjectif
		  ifTrue: [ 'l''objectif visé' ]
		  ifFalse: [ 'l''action ' , (scenario numeroDe: uneAction) printString ]
]

{ #category : 'private' }
EbiosRMEcranSaisieGraphe >> texteDePhase: uneAction [

	uneAction estObjectif ifTrue: [ ^ 'Objectif visé' ].
	^ EbiosRMGrapheAttaque phasesParDefaut at: uneAction phase
]

{ #category : 'private' }
EbiosRMEcranSaisieGraphe >> texteDePrecedents: uneAction [

	^ ', ' join: (uneAction precedents collect: [ :each | (scenario numeroDe: each) printString ])
]

{ #category : 'accessing' }
EbiosRMEcranSaisieGraphe >> vue [

	^ vue
]
