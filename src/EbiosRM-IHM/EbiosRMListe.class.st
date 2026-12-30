"
I am a table with its tools (annexe A 6, J21): a search, a criterion for each column declared filterable, all combined (EbiosRMFiltre); the number of rows shown; « Effacer les filtres »; « Colonnes… » to hide or show columns. The table sorts by a click on a header, keeps its sort when the filter changes, and its columns can be widened.

	liste := EbiosRMListe new.
	liste ajouterColonne: (EbiosRMColonne title: 'Événement redouté' evaluated: #intitule).
	liste ajouterColonne: (EbiosRMColonne title: 'Gravité' evaluated: #gravite) filtrable: true.
	liste elements: etude evenements.
	liste whenSupprimerDo: [ :desEvenements | ... ].

After a change of the study, #elements: or #rafraichir show it again, keeping the filter, the selection and the scrolling.
With #cle:, given once the columns are added, the hidden columns are kept in the preferences under that name, and hidden again the next time (J26).
"
Class {
	#name : 'EbiosRMListe',
	#superclass : 'SpPresenter',
	#instVars : [
		'recherche',
		'criteres',
		'effacer',
		'boutonColonnes',
		'compteur',
		'tableau',
		'elements',
		'filtre',
		'colonnes',
		'masquees',
		'cle',
		'blocLignes',
		'masquageParDefaut'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMListe class >> texteDuNombre: unEntier [
	"1000 -> '1 000', with a narrow no-break space as in French."

	| chiffres |
	chiffres := unEntier printString.
	^ String streamContents: [ :s |
		  chiffres doWithIndex: [ :c :i |
			  (i > 1 and: [ (chiffres size - i + 1) \\ 3 = 0 ]) ifTrue: [ s nextPut: (Character value: 16r202F) ].
			  s nextPut: c ] ]
]

{ #category : 'columns' }
EbiosRMListe >> ajouterColonne: uneColonne [

	colonnes add: uneColonne.
	self afficherColonnes
]

{ #category : 'columns' }
EbiosRMListe >> ajouterColonne: uneColonne filtrable: aBoolean [
	"A filterable column has a criterion in the bar: one of its values, or all (empty field)."

	| selecteur |
	self ajouterColonne: uneColonne.
	aBoolean ifFalse: [ ^ self ].
	selecteur := self instantiate: EbiosRMSelecteur.
	selecteur
		accepteVide: true;
		indication: uneColonne title , ' : sans filtre';
		whenChoixDo: [ :each | self appliquer ].
	criteres at: uneColonne put: selecteur.
	self rafraichirCriteres.
	self layout: self defaultLayout
]

{ #category : 'private' }
EbiosRMListe >> afficherColonnes [

	tableau columns: self colonnesVisibles asArray
]

{ #category : 'actions' }
EbiosRMListe >> appliquer [
	"The filter changed: show the rows it keeps, from the first one."

	tableau remplacerPar: self lignesRetenues.
	self rafraichirCompteur
]

{ #category : 'actions' }
EbiosRMListe >> basculer: uneColonne [
	"Hide uneColonne, or show it again. The last visible column stays."

	(masquees includes: uneColonne)
		ifTrue: [ masquees remove: uneColonne ]
		ifFalse: [
			self colonnesVisibles size > 1 ifFalse: [ ^ self ].
			masquees add: uneColonne ].
	masquageParDefaut := false.
	cle ifNotNil: [ EbiosRMPreferences courantes colonnesMasquees: (colonnes select: [ :each | masquees includes: each ] thenCollect: [ :each | each title ]) asArray de: cle ].
	self afficherColonnes.
	self appliquer
]

{ #category : 'accessing' }
EbiosRMListe >> boutonColonnes [

	^ boutonColonnes
]

{ #category : 'accessing' }
EbiosRMListe >> colonnesVisibles [

	^ colonnes reject: [ :each | masquees includes: each ]
]

{ #category : 'accessing' }
EbiosRMListe >> compteur [

	^ compteur
]

{ #category : 'accessing' }
EbiosRMListe >> critereDe: uneColonne [
	"Answer the EbiosRMSelecteur of a filterable column."

	^ criteres at: uneColonne
]

{ #category : 'layout' }
EbiosRMListe >> defaultLayout [
	"The search, « Colonnes… » and the count on a first row; the criteria, sharing the width, and « Effacer les filtres » on a second one, so that the bar fits in the window of 1 024 pixels (J26, J27); with many criteria, on two rows (J50)."

	| ligne criteresLigne disposition parLigne |
	ligne := SpBoxLayout newLeftToRight
		         spacing: 8;
		         vAlignCenter;
		         yourself.
	ligne add: recherche.
	criteres ifEmpty: [ ligne add: effacer expand: false ].
	ligne
		add: boutonColonnes expand: false;
		add: compteur width: 170.
	disposition := SpBoxLayout newTopToBottom
		               spacing: 6;
		               add: ligne expand: false;
		               yourself.
	criteres ifNotEmpty: [
		parLigne := criteres size > self class criteresMaximumParLigne
			            ifTrue: [ criteres size + 1 // 2 ]
			            ifFalse: [ criteres size ].
		(1 to: criteres size by: parLigne) do: [ :debut |
			criteresLigne := SpBoxLayout newLeftToRight
				                 spacing: 8;
				                 vAlignCenter;
				                 yourself.
			(criteres values asArray copyFrom: debut to: (debut + parLigne - 1 min: criteres size)) do: [ :selecteur | criteresLigne add: selecteur ].
			debut + parLigne > criteres size ifTrue: [ criteresLigne add: effacer width: 140 ].
			disposition add: criteresLigne expand: false ] ].
	^ disposition
		  add: tableau;
		  yourself
]

{ #category : 'actions' }
EbiosRMListe >> effacerFiltres [

	recherche text: ''.
	criteres do: [ :selecteur | selecteur choix: nil ].
	self appliquer
]

{ #category : 'accessing' }
EbiosRMListe >> effacer [

	^ effacer
]

{ #category : 'accessing' }
EbiosRMListe >> elements [

	^ elements
]

{ #category : 'accessing' }
EbiosRMListe >> elements: aCollection [
	"Show aCollection (after a change of the study, the same one again), keeping the filter, the selection and the scrolling."

	elements := aCollection asArray.
	self rafraichir
]

{ #category : 'initialization' }
EbiosRMListe >> initialize [

	elements := #(  ).
	colonnes := OrderedCollection new.
	masquees := IdentitySet new.
	criteres := OrderedDictionary new.
	filtre := EbiosRMFiltre new.
	filtre texteDe: [ :each | self texteRecherchable: each ].
	super initialize
]

{ #category : 'initialization' }
EbiosRMListe >> initializePresenters [

	recherche := self newTextInput.
	recherche
		placeholder: 'Rechercher : tous les mots, sans tenir compte des accents';
		whenTextChangedDo: [ self appliquer ].
	recherche whenBuiltDo: [ :annonce | annonce widget textArea ifNotNil: [ :zone | EbiosRMRaccourcis relayerDans: zone depuis: recherche ] ].
	EbiosRMMenuChamp installerSur: recherche.
	effacer := self newButton.
	effacer
		label: 'Effacer les filtres';
		action: [ self effacerFiltres ].
	boutonColonnes := self newButton.
	boutonColonnes
		label: 'Colonnes…';
		help: 'Masquer ou afficher des colonnes';
		action: [ self menuColonnes openWithSpecAtPointer ].
	compteur := self newLabel.
	tableau := self instantiate: EbiosRMTableau.
	tableau
		beMultipleSelection;
		beResizable.
	tableau actions: (SpActionGroup new
			 add: (SpAction new
					  name: 'Supprimer (Suppr)';
					  action: [ tableau supprimerSelection ];
					  actionEnabled: [ tableau peutSupprimer ];
					  yourself);
			 yourself).
	self rafraichirCompteur
]

{ #category : 'private' }
EbiosRMListe >> lignesRetenues [

	criteres keysAndValuesDo: [ :colonne :selecteur |
		filtre critere: colonne title valeurDe: [ :each | colonne valeurFiltreDe: each ] parmi: (selecteur choix ifNil: [ #(  ) ] ifNotNil: [ :valeur | { valeur } ]) ].
	filtre recherche: recherche text asString.
	^ filtre filtrer: elements
]

{ #category : 'private' }
EbiosRMListe >> menuColonnes [

	| menu |
	menu := self newMenu.
	menu addGroup: [ :groupe |
		colonnes do: [ :colonne |
			groupe addItem: [ :item |
				item
					name: ((masquees includes: colonne)
							 ifTrue: [ 'Afficher « ' , colonne title , ' »' ]
							 ifFalse: [ 'Masquer « ' , colonne title , ' »' ]);
					enabled: ((masquees includes: colonne) or: [ self colonnesVisibles size > 1 ]);
					action: [ self basculer: colonne ] ] ] ].
	^ menu
]

{ #category : 'actions' }
EbiosRMListe >> rafraichir [
	"The elements or their values changed: filter again, keeping the selection and the scrolling."

	| choisis retenus |
	self rafraichirCriteres.
	choisis := tableau selectedItems.
	retenus := self lignesRetenues.
	tableau items: retenus.
	choisis := choisis select: [ :each | retenus includes: each ].
	choisis ifNotEmpty: [ tableau selectItems: choisis ].
	self rafraichirCompteur
]

{ #category : 'private' }
EbiosRMListe >> rafraichirCompteur [

	| total retenus |
	total := elements size.
	retenus := tableau items size.
	compteur label: (retenus = total
			 ifTrue: [ (self class texteDuNombre: total) , (total > 1 ifTrue: [ ' lignes' ] ifFalse: [ ' ligne' ]) ]
			 ifFalse: [ (self class texteDuNombre: retenus) , ' sur ' , (self class texteDuNombre: total) , ' lignes' ]).
	effacer enabled: (recherche text asString trimBoth notEmpty or: [ criteres anySatisfy: [ :each | each choix notNil ] ]).
	blocLignes ifNotNil: [ :bloc | bloc value: tableau items asArray ]
]

{ #category : 'private' }
EbiosRMListe >> rafraichirCriteres [
	"The values of each criterion are those of the elements."

	criteres keysAndValuesDo: [ :colonne :selecteur |
		selecteur valeurs: ((elements flatCollect: [ :each | colonne valeursFiltreDe: each ]) asSet reject: [ :texte | texte isEmpty ]) asArray ]
]

{ #category : 'accessing' }
EbiosRMListe >> recherche [

	^ recherche
]

{ #category : 'accessing' }
EbiosRMListe >> tableau [

	^ tableau
]

{ #category : 'private' }
EbiosRMListe >> texteRecherchable: unElement [
	"The search looks in the visible columns: what the user sees."

	^ String space join: (self colonnesVisibles collect: [ :colonne | colonne texteDe: unElement ])
]

{ #category : 'events' }
EbiosRMListe >> whenSelectionDo: aBlock [
	"aBlock receives the selected row, or nil."

	tableau whenSelectionChangedDo: [ aBlock value: tableau selectedItem ]
]

{ #category : 'events' }
EbiosRMListe >> whenSupprimerDo: aBlock [

	tableau whenSupprimerDo: aBlock
]

{ #category : 'exporting' }
EbiosRMListe >> contenuExport: unTitre [
	"What the table shows, for an export (J23): the visible columns, the rows kept by the filter in the order shown. A partial table says so in a note."

	| tableauExport |
	tableauExport := EbiosRMExportEcran tableau: tableau titre: unTitre colonnes: self colonnesVisibles.
	self noteDeFiltre ifNotNil: [ :note | tableauExport note: note ].
	^ tableauExport
]

{ #category : 'exporting' }
EbiosRMListe >> noteDeFiltre [
	"Answer the filter in words with the count of rows, or nil when every row is shown."

	| parties |
	tableau items size = elements size ifTrue: [ ^ nil ].
	parties := OrderedCollection new.
	recherche text asString trimBoth ifNotEmpty: [ :texte | parties add: 'recherche « ' , texte , ' »' ].
	criteres keysAndValuesDo: [ :colonne :selecteur | selecteur choix ifNotNil: [ :valeur | parties add: colonne title , ' = ' , valeur asString ] ].
	^ (', ' join: parties) , ' – ' , compteur label
]

{ #category : 'columns' }
EbiosRMListe >> cle: unNom [
	"Keep the hidden columns in the preferences under unNom, and hide those kept there."

	self cle: unNom masqueesParDefaut: #(  )
]

{ #category : 'columns' }
EbiosRMListe >> cle: unNom masqueesParDefaut: desTitres [
	"Keep the hidden columns in the preferences under unNom, and hide those kept there; while the user has chosen nothing, hide the columns titled desTitres (a narrow screen, J33)."

	| titres |
	cle := unNom.
	titres := EbiosRMPreferences courantes colonnesMasqueesDe: unNom parDefaut: desTitres.
	masquageParDefaut := (EbiosRMPreferences courantes aUnChoixDeColonnesPour: unNom) not.
	masquees removeAll.
	colonnes do: [ :each | (titres includes: each title) ifTrue: [ masquees add: each ] ].
	masquees size = colonnes size ifTrue: [ masquees remove: colonnes first ].
	self afficherColonnes.
	self appliquer
]

{ #category : 'events' }
EbiosRMListe >> whenLignesDo: aBlock [
	"aBlock receives the rows shown, each time the filter or the elements change: a map that follows the list (J49)."

	blocLignes := aBlock
]

{ #category : 'accessing' }
EbiosRMListe class >> criteresMaximumParLigne [

	^ 5
]

{ #category : 'accessing' }
EbiosRMListe >> choixDuCritere: unTitre [
	"Answer the value chosen in the filter of the column titled unTitre, or nil."

	criteres keysAndValuesDo: [ :colonne :selecteur | colonne title = unTitre ifTrue: [ ^ selecteur choix ] ].
	^ nil
]

{ #category : 'accessing' }
EbiosRMListe >> colonnesMasquees [

	^ (colonnes select: [ :each | masquees includes: each ]) asArray
]

{ #category : 'accessing' }
EbiosRMListe >> colonnes [

	^ colonnes asArray
]

{ #category : 'testing' }
EbiosRMListe >> masquageParDefaut [
	"Whether the hidden columns are those hidden from the start: the user has chosen nothing."

	^ masquageParDefaut ifNil: [ true ]
]

{ #category : 'exporting' }
EbiosRMListe >> montrerColonnesRemplies [
	"For the report of the study (J54): every column that holds something, whatever the user hides on the screen; the preferences do not change."

	masquageParDefaut := true.
	masquees := (colonnes select: [ :c | elements noneSatisfy: [ :e | (c texteDe: e) notEmpty ] ]) asIdentitySet.
	masquees size = colonnes size ifTrue: [ masquees remove: colonnes first ].
	self afficherColonnes
]

{ #category : 'accessing' }
EbiosRMListe >> choisir: uneValeur auCritere: unTitre [
	"Set the filter of the column titled unTitre, as the user would; a value it does not offer changes nothing."

	criteres keysAndValuesDo: [ :colonne :selecteur |
		(colonne title = unTitre and: [ elements anySatisfy: [ :e | (colonne valeursFiltreDe: e) includes: uneValeur ] ]) ifTrue: [
			selecteur choix: uneValeur.
			self appliquer ] ]
]
