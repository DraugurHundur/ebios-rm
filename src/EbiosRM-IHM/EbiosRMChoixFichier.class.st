"
I let the user choose a study to open, or a file to save it to. I replace the file dialog of Pharo, which offers commands of the development environment (« File in », « Inspect »): they must not reach the closed application (J12).

	EbiosRMChoixFichier ouvrir: [ :fichier | ... ].
	EbiosRMChoixFichier enregistrer: 'Biotech' puis: [ :fichier | ... ].
	EbiosRMChoixFichier exporter: 'Biotech – échelles' extension: 'csv' titre: 'Exporter en CSV' puis: [ :fichier | ... ].
	EbiosRMChoixFichier importer: #( 'csv' 'json' ) titre: 'Importer' puis: [ :fichier | ... ].
	EbiosRMChoixFichier dossier: unDossier titre: 'Copie de secours' puis: [ :dossier | ... ].

I show the folders and the studies (.ebiosrm) of a folder, in French alphabetical order; hidden folders are left out. Double-click or Enter on a folder enters it. When saving, the extension is added if missing, and replacing an existing file asks a second click. The last folder is remembered (EbiosRMPreferences). The window is not modal (lesson of J12).
"
Class {
	#name : 'EbiosRMChoixFichier',
	#superclass : 'SpPresenter',
	#instVars : [
		'dossier',
		'enregistrement',
		'chemin',
		'parent',
		'raccourcis',
		'liste',
		'nom',
		'message',
		'valider',
		'annuler',
		'action',
		'remplacementDemande',
		'nomPropose',
		'extension',
		'titre'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMChoixFichier class >> enregistrer: unNom puis: aBlock [
	"aBlock receives the chosen file."

	^ (self on: { true. unNom. aBlock })
		  demarrer;
		  open
]

{ #category : 'instance creation' }
EbiosRMChoixFichier class >> exporter: unNom extension: uneExtension titre: unTitre puis: aBlock [
	"Choose a file of another kind than a study, to export to (J23). aBlock receives the chosen file."

	^ (self on: { true. unNom. aBlock. uneExtension. unTitre })
		  demarrer;
		  open
]

{ #category : 'accessing' }
EbiosRMChoixFichier class >> extension [

	^ 'ebiosrm'
]

{ #category : 'instance creation' }
EbiosRMChoixFichier class >> importer: desExtensions titre: unTitre puis: aBlock [
	"Choose a file to import (J24), among those with one of desExtensions. aBlock receives the chosen file."

	^ (self on: { false. nil. aBlock. desExtensions. unTitre })
		  demarrer;
		  open
]

{ #category : 'instance creation' }
EbiosRMChoixFichier class >> ouvrir: aBlock [
	"aBlock receives the chosen file."

	^ (self on: { false. nil. aBlock })
		  demarrer;
		  open
]

{ #category : 'actions' }
EbiosRMChoixFichier >> aller: unDossier [

	| contenu |
	contenu := [ self contenuDe: unDossier ]
		           on: Error
		           do: [ :e |
			           message label: 'Le dossier « ' , unDossier fullName , ' » ne peut pas être lu.'.
			           ^ self ].
	dossier := unDossier.
	chemin label: dossier fullName.
	parent enabled: dossier isRoot not.
	liste items: contenu.
	message label: ''.
	self oublierRemplacement
]

{ #category : 'actions' }
EbiosRMChoixFichier >> annuler [

	self fermer
]

{ #category : 'private' }
EbiosRMChoixFichier >> contenuDe: unDossier [

	| dossiers fichiers |
	dossiers := unDossier directories reject: [ :each | each basename first = $. ].
	fichiers := unDossier files select: [ :each | self extensions includes: each extension asLowercase ].
	^ (EbiosRMCleTexte trier: dossiers par: [ :each | each basename ]) , (EbiosRMCleTexte trier: fichiers par: [ :each | each basename ])
]

{ #category : 'layout' }
EbiosRMChoixFichier >> defaultLayout [

	| haut bas |
	haut := SpBoxLayout newLeftToRight spacing: 6.
	haut add: parent expand: false.
	raccourcis do: [ :each | haut add: each width: (StandardFonts defaultFont widthOfString: each label) * 1.3 + 30 ].
	bas := SpBoxLayout newLeftToRight spacing: 6.
	enregistrement ifTrue: [
		bas add: 'Nom :' expand: false.
		bas add: nom.
		"Added to the name if it is not typed: say it (W2)."
		bas add: '.' , extension expand: false ].
	self choisitUnDossier
		ifTrue: [ bas addLast: valider withConstraints: [ :c | c width: 260 ] ]
		ifFalse: [ bas addLast: valider expand: false ].
	bas addLast: annuler expand: false.
	^ SpBoxLayout newTopToBottom
		  spacing: 6;
		  add: haut expand: false;
		  add: chemin expand: false;
		  add: liste;
		  add: message expand: false;
		  add: bas expand: false;
		  yourself
]

{ #category : 'accessing' }
EbiosRMChoixFichier >> dossier [

	^ dossier
]

{ #category : 'private' }
EbiosRMChoixFichier >> entrer: unElement [
	"Double-click or Enter on a line."

	unElement ifNil: [ ^ self ].
	unElement isDirectory ifTrue: [ ^ self aller: unElement ].
	self valider
]

{ #category : 'actions' }
EbiosRMChoixFichier >> fermer [

	self withWindowDo: [ :w | w close ]
]

{ #category : 'private' }
EbiosRMChoixFichier >> fichierChoisi [
	"Answer the chosen file, or nil after telling why there is none."

	| texte |
	self choisitUnDossier ifTrue: [ ^ liste selectedItem ifNil: [ dossier ] ].
	enregistrement ifFalse: [
		^ (liste selectedItem notNil and: [ liste selectedItem isFile ])
			  ifTrue: [ liste selectedItem ]
			  ifFalse: [
				  message label: (self extensions = { self class extension }
						   ifTrue: [ 'Choisissez une étude dans la liste.' ]
						   ifFalse: [ 'Choisissez un fichier dans la liste.' ]).
				  nil ] ].
	texte := nom text asString trimBoth.
	texte ifEmpty: [
		message label: 'Donnez un nom au fichier.'.
		^ nil ].
	(texte anySatisfy: [ :c | '/\:*?"<>|' includes: c ]) ifTrue: [
		message label: 'Le nom ne peut pas contenir ces caractères : / \ : * ? " < > |'.
		^ nil ].
	(texte asLowercase endsWith: '.' , extension) ifFalse: [ texte := texte , '.' , extension ].
	^ dossier / texte
]

{ #category : 'initialization' }
EbiosRMChoixFichier >> initializePresenters [

	parent := self newButton
		          label: 'Dossier parent';
		          action: [ dossier isRoot ifFalse: [ self aller: dossier parent ] ];
		          yourself.
	raccourcis := self lieux collect: [ :each |
		              self newButton
			              label: each key;
			              action: [ self aller: each value ];
			              yourself ].
	chemin := self newLabel.
	liste := self newList.
	liste
		display: [ :each | each isDirectory ifTrue: [ each basename , '  (dossier)' ] ifFalse: [ each basename ] ];
		displayIcon: [ :each | self iconNamed: (each isDirectory ifTrue: [ #open ] ifFalse: [ #page ]) ];
		whenActivatedDo: [ :selection | self entrer: selection selectedItem ];
		whenSelectionChangedDo: [ :selection | self selectionner: selection selectedItem ].
	nom := self newTextInput.
	EbiosRMRaccourcis siEntreeDans: nom faire: [ :texte | self valider ].
	EbiosRMMenuChamp installerSur: nom.
	message := self newLabel.
	valider := self newButton
		           label: self libelleValider;
		           action: [ self valider ];
		           yourself.
	annuler := self newButton
		           label: 'Annuler';
		           action: [ self annuler ];
		           yourself
]

{ #category : 'initialization' }
EbiosRMChoixFichier >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: (titre ifNil: [ enregistrement ifTrue: [ 'Enregistrer l''étude' ] ifFalse: [ 'Ouvrir une étude' ] ]);
		initialExtent: 900 @ 560.
	aWindowPresenter addShortcutWith: [ :raccourci |
		raccourci
			shortcutKey: Character escape asKeyCombination;
			action: [ self annuler ] ].
	aWindowPresenter whenOpenedDo: [
		aWindowPresenter centered.
		(enregistrement ifTrue: [ nom ] ifFalse: [ liste ]) takeKeyboardFocus ]
]

{ #category : 'private' }
EbiosRMChoixFichier >> lieux [
	"Answer label -> folder, for the buttons of the usual places that exist."

	| lieux |
	lieux := OrderedCollection new.
	{
		('Documents' -> [ FileLocator documents ]).
		('Bureau' -> [ FileLocator desktop ]).
		('Dossier personnel' -> [ FileLocator home ]) } do: [ :each |
		[
		| f |
		f := each value value asFileReference.
		f isDirectory ifTrue: [ lieux add: each key -> f ] ]
			on: Error
			do: [ :e |  ] ].
	OSPlatform current isWindows ifTrue: [
		[ FileSystem disk root directories do: [ :lecteur | lieux add: lecteur fullName -> lecteur ] ]
			on: Error
			do: [ :e |  ] ].
	^ lieux
]

{ #category : 'accessing' }
EbiosRMChoixFichier >> liste [

	^ liste
]

{ #category : 'accessing' }
EbiosRMChoixFichier >> message [

	^ message
]

{ #category : 'accessing' }
EbiosRMChoixFichier >> nom [

	^ nom
]

{ #category : 'private' }
EbiosRMChoixFichier >> oublierRemplacement [

	remplacementDemande := nil.
	valider label: self libelleValider
]

{ #category : 'private' }
EbiosRMChoixFichier >> selectionner: unElement [

	self oublierRemplacement.
	(enregistrement and: [ unElement notNil and: [ unElement isFile ] ]) ifTrue: [ nom text: unElement basenameWithoutExtension ]
]

{ #category : 'initialization' }
EbiosRMChoixFichier >> demarrer [

	nomPropose ifNotNil: [ nom text: nomPropose ].
	self aller: EbiosRMPreferences courantes dernierDossier
]

{ #category : 'accessing - model' }
EbiosRMChoixFichier >> setModelBeforeInitialization: unTableau [
	"{ saving? . proposed name . action }, then optionally the extension of the files (a list of them when opening) and the title of the window."

	enregistrement := unTableau first.
	nomPropose := unTableau second.
	action := unTableau third.
	extension := unTableau size >= 4
		             ifTrue: [ unTableau fourth ]
		             ifFalse: [ self class extension ].
	unTableau size >= 5 ifTrue: [ titre := unTableau fifth ]
]

{ #category : 'accessing' }
EbiosRMChoixFichier >> extensions [
	"Answer the extensions of the files shown."

	^ extension isString
		  ifTrue: [ { extension } ]
		  ifFalse: [ extension ]
]

{ #category : 'actions' }
EbiosRMChoixFichier >> valider [

	| fichier |
	fichier := self fichierChoisi ifNil: [ ^ self ].
	(enregistrement and: [ fichier exists and: [ remplacementDemande ~= fichier ] ]) ifTrue: [
		remplacementDemande := fichier.
		message label: 'Le fichier « ' , fichier basename , ' » existe déjà.'.
		^ valider label: 'Remplacer' ].
	self choisitUnDossier ifFalse: [ EbiosRMPreferences courantes dernierDossier: dossier ].
	self fermer.
	action value: fichier
]

{ #category : 'instance creation' }
EbiosRMChoixFichier class >> dossier: unDossier titre: unTitre puis: aBlock [
	"Choose a folder, starting in unDossier: the one selected, else the one shown (J58). aBlock receives it."

	| choix |
	choix := self on: { false. nil. aBlock. #(  ). unTitre }.
	choix aller: unDossier.
	choix dossier ifNil: [ choix demarrer ].
	^ choix open
]

{ #category : 'testing' }
EbiosRMChoixFichier >> choisitUnDossier [

	^ extension isEmpty
]

{ #category : 'private' }
EbiosRMChoixFichier >> libelleValider [

	| choisi |
	enregistrement ifTrue: [ ^ 'Enregistrer' ].
	self choisitUnDossier ifFalse: [ ^ 'Ouvrir' ].
	choisi := liste ifNotNil: [ liste selectedItem ].
	^ choisi ifNil: [ 'Choisir ce dossier' ] ifNotNil: [ 'Choisir « ' , (choisi basename truncateWithElipsisTo: 24) , ' »' ]
]
