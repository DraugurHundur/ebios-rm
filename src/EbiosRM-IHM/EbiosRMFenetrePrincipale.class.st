"
I am the main window of the application (cahier des charges §3.1, §3.2, annexe A items 1, 2, 3, 7, 8, 10):
- the menus Fichier, Édition, Étude, Affichage, Aide, with their shortcuts;
- a band always visible: protection marking, study, version;
- the process of the method (EbiosRMSchemaProcessus), the current workshop highlighted;
- the tree of the workshops and activities: every activity is one click away;
- the page of the current activity (EbiosRMPage);
- the undo buttons and the state of the saving.

One study at a time (EbiosRMSession). Leaving a study with unsaved changes asks first (EbiosRMDemandeEnregistrement).

	EbiosRMFenetrePrincipale demarrer
"
Class {
	#name : 'EbiosRMFenetrePrincipale',
	#superclass : 'SpPresenter',
	#instVars : [
		'session',
		'menu',
		'bandeau',
		'schema',
		'arbre',
		'page',
		'contenu',
		'annulation',
		'etat',
		'actionQuitter',
		'fenetre',
		'propositions'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMFenetrePrincipale class >> demarrer [
	"Open the main window, then offer to resume the studies of a stopped application. Answer the window presenter."

	| principale fenetre |
	principale := self new.
	fenetre := principale open.
	EbiosRMDemandeReprise ouvrirSiNecessaire: [ :uneSession | principale adopter: uneSession ].
	^ fenetre
]

{ #category : 'accessing' }
EbiosRMFenetrePrincipale >> activite [
	"Answer the code of the activity shown, or nil."

	^ page ifNotNil: [ page code ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> adopter: uneSession [
	"Show uneSession, opened or resumed, in place of the current study."

	self quitterSession.
	session := uneSession.
	session whenSauvegardeAutoDo: [ self rafraichirEtat ].
	session demarrerSauvegardeAuto: EbiosRMPreferences courantes sauvegardeAuto.
	annulation journal: session etude journal.
	session etude journal whenModifieeDo: [ :annonce | self rafraichirEtude ] for: self.
	self aller: (session etude mention ifNil: [ '1a' ] ifNotNil: [ self activite ifNil: [ '1a' ] ]).
	self rafraichirEtude
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> aller: unCode [
	"Show the page of the activity unCode, or the welcome page without a study."

	page ifNotNil: [ page liberer ].
	session ifNil: [
		page := nil.
		contenu layout: (SpBoxLayout newTopToBottom add: self accueil; yourself).
		schema courant: nil.
		^ self ].
	page := EbiosRMPage pour: unCode session: session.
	contenu layout: (SpBoxLayout newTopToBottom add: page; yourself).
	schema courant: ((EbiosRMProcessus activites includesKey: unCode) ifTrue: [ EbiosRMProcessus atelierDe: unCode ] ifFalse: [ nil ]).
	self selectionnerDansLArbre: unCode.
	self garderLeClavier
]

{ #category : 'private' }
EbiosRMFenetrePrincipale >> garderLeClavier [
	"The keyboard was in a field of the page just replaced (Ctrl+1…5 typed in a field): give it to the tree, else the keys go nowhere."

	| focus |
	arbre adapter ifNil: [ ^ self ].
	focus := self currentHand keyboardFocus.
	(focus isNil or: [ focus world isNil ]) ifTrue: [ arbre takeKeyboardFocus ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> allerALAtelier: unNumero [

	session ifNil: [ ^ self ].
	self pageQuittable ifFalse: [ ^ self ].
	self aller: (EbiosRMProcessus activitesDeLAtelier: unNumero) first
]

{ #category : 'private' }
EbiosRMFenetrePrincipale >> pageQuittable [
	"A field of the page holds an input that its rule refuses: say so and stay, rather than lose the text (J20)."

	| champ |
	champ := page ifNotNil: [ page champEnErreur ].
	champ ifNil: [ ^ true ].
	"The tree is changing its selection: give back the current page after, in the next cycle of the world (UIManager>>#defer: is immediate without UI, as in tests)."
	self currentWorld defer: [ self selectionnerDansLArbre: self activite ].
	EbiosRMMessage
		afficher: (champ text asString trimBoth
				 ifEmpty: [ 'La saisie n''est pas acceptée : ' ]
				 ifNotEmpty: [ 'La saisie « ' , champ text asString , ' » n''est pas acceptée : ' ]) , champ erreur , String cr
			, 'Corrigez-la, ou annulez-la avec Ctrl+Z, avant de changer de page.'
		titre: 'Saisie à corriger'.
	^ false
]

{ #category : 'private' }
EbiosRMFenetrePrincipale >> accueil [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 10;
				   add: 'Aucune étude ouverte.' expand: false;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    add: (self newButton label: 'Nouvelle étude (Ctrl+N)'; action: [ self nouvelle ]; yourself) width: 220;
						    add: (self newButton label: 'Ouvrir une étude… (Ctrl+O)'; action: [ self ouvrir ]; yourself) width: 240;
						    add: (self newButton label: 'Ouvrir l''étude d''exemple'; action: [ self ouvrirExemple ]; yourself) width: 220;
						    yourself) expand: false;
				   yourself);
		  yourself
]

{ #category : 'accessing' }
EbiosRMFenetrePrincipale >> annulation [
	"The fields find the undo here (EbiosRMAnnulation class>>#de:)."

	^ annulation
]

{ #category : 'accessing' }
EbiosRMFenetrePrincipale >> arbre [

	^ arbre
]

{ #category : 'accessing' }
EbiosRMFenetrePrincipale >> bandeau [

	^ bandeau
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> confirmerAbandon: aBlock [
	"Evaluate aBlock now if the study has no unsaved change, else after asking. An input refused by its rule, which is not in the study, is announced first (decision 1 of the review of phase 2)."

	(page ifNotNil: [ page saisieRefusee ]) ifNotNil: [ :refus |
		^ EbiosRMDemandeSaisieRefusee pour: refus puis: [ self confirmerEnregistrement: aBlock ] ].
	^ self confirmerEnregistrement: aBlock
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> confirmerEnregistrement: aBlock [
	"Evaluate aBlock now if the study has no unsaved change, else after asking."

	(session isNil or: [ session estModifiee not ]) ifTrue: [ ^ aBlock value ].
	EbiosRMDemandeEnregistrement
		pour: session titre
		enregistrer: [ :suite | self enregistrerPuis: suite ]
		puis: aBlock
]

{ #category : 'layout' }
EbiosRMFenetrePrincipale >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: bandeau expand: false;
		  add: schema expand: false;
		  add: (EbiosRMVolets newLeftToRight
				   positionOfSlider: 0.3125;
				   add: arbre;
				   add: contenu;
				   yourself);
		  add: (SpBoxLayout newLeftToRight
				   spacing: 10;
				   add: annulation width: 520;
				   add: etat;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> enregistrer [

	self enregistrerPuis: [  ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> enregistrerPuis: aBlock [
	"Save, asking for a file if the study has none, then evaluate aBlock."

	session ifNil: [ ^ self ].
	session fichier ifNil: [ ^ self enregistrerSousPuis: aBlock ].
	(self essayer: [ session enregistrer ] titre: 'Enregistrer l''étude') ifTrue: [
		self rafraichirEtude.
		aBlock value ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> enregistrerSous [

	self enregistrerSousPuis: [  ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> enregistrerSousPuis: aBlock [

	session ifNil: [ ^ self ].
	EbiosRMChoixFichier enregistrer: session titre puis: [ :fichier |
		(self essayer: [ session enregistrerSous: fichier ] titre: 'Enregistrer l''étude') ifTrue: [
			self rafraichirEtude.
			aBlock value ] ]
]

{ #category : 'private' }
EbiosRMFenetrePrincipale >> essayer: aBlock titre: unTitre [
	"Answer whether aBlock ended normally; else tell the user why."

	aBlock
		on: EbiosRMEcritureImpossible , EbiosRMFichierIllisible , EbiosRMDejaOuverte
		do: [ :e |
			EbiosRMMessage afficher: e messageText titre: unTitre.
			^ false ].
	^ true
]

{ #category : 'accessing' }
EbiosRMFenetrePrincipale >> etat [

	^ etat
]

{ #category : 'accessing' }
EbiosRMFenetrePrincipale >> etatPourSonde [
	"One line for the tests of the package: activity, study, version, marking, modified."

	session ifNil: [ ^ 'aucune' ].
	^ String streamContents: [ :flux |
		  flux
			  nextPutAll: (self activite ifNil: [ '-' ]); nextPut: $|;
			  nextPutAll: (session etude nom ifNil: [ '' ]); nextPut: $|;
			  nextPutAll: session etude version; nextPut: $|;
			  nextPutAll: (session etude mention ifNil: [ '' ]); nextPut: $|;
			  print: session estModifiee; nextPut: $|;
			  nextPutAll: (session fichier ifNil: [ '' ] ifNotNil: [ :f | f fullName ]) ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> fermerEtude [

	self confirmerAbandon: [
		self quitterSession.
		self aller: nil.
		self rafraichirEtude ]
]

{ #category : 'initialization' }
EbiosRMFenetrePrincipale >> initialize [

	actionQuitter := [ self withWindowDo: [ :w | w close ] ].
	super initialize
]

{ #category : 'initialization' }
EbiosRMFenetrePrincipale >> initializeArbre [

	arbre := self newTree.
	arbre
		roots: EbiosRMProcessus ateliers keys asArray , #( 'versions' 'options' );
		children: [ :each | each isInteger ifTrue: [ EbiosRMProcessus activitesDeLAtelier: each ] ifFalse: [ #(  ) ] ];
		display: [ :each |
			each isInteger
				ifTrue: [ EbiosRMProcessus libelleAtelier: each ]
				ifFalse: [
					(EbiosRMProcessus activites includesKey: each)
						ifTrue: [ (each last: 1) , '. ' , (EbiosRMProcessus activites at: each) ]
						ifFalse: [ each = 'versions' ifTrue: [ 'Versions de l''étude' ] ifFalse: [ 'Options' ] ] ] ];
		expandAll;
		disableSearch;
		whenSelectionChangedDo: [ :selection | self selectionnerNoeud: selection selectedItem ]
]

{ #category : 'initialization' }
EbiosRMFenetrePrincipale >> initializeMenu [

	| entree |
	entree := [ :groupe :nom :raccourci :action |
	          groupe addItem: [ :item |
		          item
			          name: nom;
			          action: action.
		          raccourci ifNotNil: [ item shortcut: raccourci ] ] ].
	menu := self newMenuBar.
	menu addGroup: [ :groupe |
		groupe addItem: [ :item |
			item name: 'Fichier'; subMenu: (self newMenu addGroup: [ :g |
				entree value: g value: 'Nouvelle étude' value: $n ctrl value: [ self nouvelle ].
				entree value: g value: 'Ouvrir une étude…' value: $o ctrl value: [ self ouvrir ].
				entree value: g value: 'Enregistrer' value: $s ctrl value: [ self enregistrer ].
				entree value: g value: 'Enregistrer sous…' value: $s ctrl shift value: [ self enregistrerSous ].
				entree value: g value: 'Exporter la page…' value: $e ctrl value: [ self exporter ].
				entree value: g value: 'Exporter le rapport de l''étude…' value: $e ctrl shift value: [ self exporterRapport ].
				entree value: g value: 'Importer dans la page…' value: nil value: [ self importer ].
				entree value: g value: 'Importer plusieurs tableaux…' value: nil value: [ self importerTableaux ].
				entree value: g value: 'Fermer l''étude' value: $w ctrl value: [ self fermerEtude ].
				entree value: g value: 'Quitter' value: $q ctrl value: [ self quitter ] ]; yourself) ].
		groupe addItem: [ :item |
			item name: 'Édition'; subMenu: (self newMenu addGroup: [ :g |
				entree value: g value: 'Annuler' value: $z ctrl value: [ session ifNotNil: [ session etude journal annuler ] ].
				entree value: g value: 'Rétablir' value: $y ctrl value: [ session ifNotNil: [ session etude journal retablir ] ].
				entree value: g value: 'Ajouter un élément' value: $n ctrl shift value: [ self ajouterElement: 1 ].
				entree value: g value: 'Ajouter un détail (exigence, événement…)' value: $d ctrl shift value: [ self ajouterElement: 2 ] ]; yourself) ].
		groupe addItem: [ :item |
			item name: 'Étude'; subMenu: (self newMenu addGroup: [ :g |
				entree value: g value: 'Cadre de l''étude et mention de protection' value: nil value: [ session ifNotNil: [ self aller: '1a' ] ].
				entree value: g value: 'Demander à un robot…' value: nil value: [ self demanderAUnRobot ].
				entree value: g value: 'Reprendre la réponse d''un robot…' value: nil value: [ self reprendreReponse ].
				entree value: g value: 'Propositions à valider…' value: nil value: [ self montrerPropositions ].
				entree value: g value: 'Versions de l''étude' value: nil value: [ session ifNotNil: [ self aller: 'versions' ] ].
				entree value: g value: 'Commencer une nouvelle version…' value: nil value: [ session ifNotNil: [ (EbiosRMDemandeVersion on: session etude) open ] ].
				entree value: g value: 'Options' value: nil value: [ session ifNotNil: [ self aller: 'options' ] ] ]; yourself) ].
		groupe addItem: [ :item |
			item name: 'Affichage'; subMenu: (self newMenu addGroup: [ :g |
				entree value: g value: 'Affichage net (recommandé)' value: nil value: [ self affichageRapide: false ].
				entree value: g value: 'Affichage rapide (texte moins net à 125 % ou 150 %)' value: nil value: [ self affichageRapide: true ] ]; yourself) ].
		groupe addItem: [ :item |
			item name: 'Aide'; subMenu: (self newMenu addGroup: [ :g |
				entree value: g value: 'Guide d''utilisation' value: nil value: [ self ouvrirGuide ].
				entree value: g value: 'Ouvrir l''étude d''exemple' value: nil value: [ self ouvrirExemple ].
				entree value: g value: 'À propos' value: nil value: [ EbiosRMMessage afficher: EbiosRMProduit titre , String cr , 'Outil d''analyse de risque selon la méthode EBIOS Risk Manager.' titre: 'À propos' ] ]; yourself) ] ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> affichageRapide: aBoolean [

	EbiosRMPreferences courantes affichageRapide: aBoolean.
	EbiosRMRendu rapide: aBoolean.
	(page isKindOf: EbiosRMPageOptions) ifTrue: [ page rafraichir ]
]

{ #category : 'initialization' }
EbiosRMFenetrePrincipale >> initializePresenters [

	self initializeMenu.
	bandeau := self newLabel
		           displayBold: [ :x | session notNil ];
		           displayColor: [ :x | self mentionManquante ifTrue: [ EbiosRMChampTexte couleurErreur ] ifFalse: [ self theme textColor ] ];
		           yourself.
	schema := self instantiate: EbiosRMSchemaProcessus.
	schema whenAtelierChoisiDo: [ :n | self allerALAtelier: n ].
	self initializeArbre.
	contenu := self newPresenter.
	annulation := self instantiate: EbiosRMAnnulation.
	annulation journal: EbiosRMJournal new.
	etat := self newLabel
		        displayColor: [ :x | (session notNil and: [ session erreurAuto notNil ]) ifTrue: [ EbiosRMChampTexte couleurErreur ] ifFalse: [ self theme textColor ] ];
		        yourself.
	self aller: nil.
	self rafraichirEtude
]

{ #category : 'initialization' }
EbiosRMFenetrePrincipale >> initializeWindow: aWindowPresenter [

	fenetre := aWindowPresenter.
	aWindowPresenter
		title: EbiosRMProduit titre;
		initialExtent: 1280 @ 800;
		menu: menu.
	self surveillerFermeture: aWindowPresenter.
	annulation installerRaccourcisSur: aWindowPresenter.
	self installerRaccourcisSur: aWindowPresenter
]

{ #category : 'initialization' }
EbiosRMFenetrePrincipale >> installerRaccourcisSur: aWindowPresenter [

	| raccourcis |
	raccourcis := OrderedCollection new.
	raccourcis
		add: $n ctrl -> [ self nouvelle ];
		add: $o ctrl -> [ self ouvrir ];
		add: $s ctrl -> [ self enregistrer ];
		add: $s ctrl shift -> [ self enregistrerSous ];
		add: $e ctrl -> [ self exporter ];
		add: $e ctrl shift -> [ self exporterRapport ];
		add: $n ctrl shift -> [ self ajouterElement: 1 ];
		add: $d ctrl shift -> [ self ajouterElement: 2 ];
		add: $w ctrl -> [ self fermerEtude ];
		add: $q ctrl -> [ self quitter ].
	1 to: 5 do: [ :n | raccourcis add: (Character digitValue: n) ctrl -> [ self allerALAtelier: n ] ].
	"What is being typed in a cell is taken first, as when the field is left (W5)."
	EbiosRMRaccourcis installer: (raccourcis collect: [ :each | each key -> [ self terminerSaisie. each value value ] ]) sur: aWindowPresenter.
	aWindowPresenter whenOpenedDo: [ self garderLesRaccourcis: aWindowPresenter ].
	"Without focus, the keys go to what is under the mouse: nowhere after a click on « Restaurer » (W5)."
	aWindowPresenter whenResizingDo: [ UIManager default defer: [ self garderLeClavier ] ]
]

{ #category : 'testing' }
EbiosRMFenetrePrincipale >> mentionManquante [

	^ session notNil and: [ session etude mention isNil ]
]

{ #category : 'accessing' }
EbiosRMFenetrePrincipale >> menu [

	^ menu
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> nouvelle [

	"The keyboard goes to the name of the study, the first field to fill (W2), its text selected: what is typed replaces it (W4)."

	self confirmerAbandon: [
		self adopter: (EbiosRMSession nouvelleAvec: self baseDesNouvellesEtudes).
		UIManager default defer: [
			(self page respondsTo: #champNom) ifTrue: [
				self page champNom champ
					takeKeyboardFocus;
					selectAll ] ] ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> ouvrir [

	self confirmerAbandon: [ EbiosRMChoixFichier ouvrir: [ :fichier | self ouvrirFichier: fichier ] ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> ouvrirFichier: aFileReference [
	"Open the study, then ask about its version (cahier des charges §3.4)."

	| nouvelle |
	self essayer: [ nouvelle := EbiosRMSession ouvrir: aFileReference ] titre: 'Ouvrir une étude'.
	nouvelle ifNil: [ ^ self ].
	self quitterSession.
	self adopter: nouvelle.
	(EbiosRMDemandeVersion on: nouvelle etude) open
]

{ #category : 'accessing' }
EbiosRMFenetrePrincipale >> page [

	^ page
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> quitter [
	"Leave the application, after asking about unsaved changes."

	self confirmerAbandon: [
		self quitterSession.
		actionQuitter value ]
]

{ #category : 'private' }
EbiosRMFenetrePrincipale >> quitterSession [
	"Close the study: no automatic backup is left behind."

	session ifNil: [ ^ self ].
	(propositions notNil and: [ propositions isOpen ]) ifTrue: [ propositions close ].
	propositions := nil.
	session etude journal oublierObservateur: self.
	session fermer.
	session := nil.
	annulation journal: EbiosRMJournal new
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> rafraichirEtat [
	"The state first, then the time of the automatic save, then the name of the file; its full path in the help. The full path first pushed the rest out of a narrow window (W2). A backup that cannot be written comes before all, in red: there is none elsewhere (J58)."

	etat label: (String streamContents: [ :flux |
			 session ifNotNil: [
				 session erreurAuto ifNotNil: [ :erreur | flux nextPutAll: 'PAS DE COPIE DE SECOURS : '; nextPutAll: erreur; nextPutAll: ' – ' ].
				 session fichier
					 ifNil: [ flux nextPutAll: 'Étude jamais enregistrée – pas de copie de secours' ]
					 ifNotNil: [ flux nextPutAll: (session estModifiee ifTrue: [ 'Modifications non enregistrées' ] ifFalse: [ 'Enregistrée' ]) ].
				 session erreurAuto ifNil: [
						 session derniereSauvegardeAuto ifNotNil: [ :quand |
							 flux nextPutAll: ' – copie de secours à '; nextPutAll: (quand hour printPaddedWith: $0 to: 2); nextPut: $:; nextPutAll: (quand minute printPaddedWith: $0 to: 2) ] ].
				 session fichier ifNotNil: [ :f | flux nextPutAll: ' – '; nextPutAll: f basename ] ] ]).
	etat help: (session ifNotNil: [
			 session erreurAuto
				 ifNotNil: [ :erreur | 'Pas de copie de secours : ' , erreur , '. Enregistrez l''étude, ou choisissez un autre dossier dans Étude > Options.' ]
				 ifNil: [ session fichier ifNotNil: [ :f | f fullName ] ] ]).
	(page isKindOf: EbiosRMPageOptions) ifTrue: [ page rafraichirCopie ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> rafraichirEtude [
	"The band, the title and the state follow the study."

	| mention |
	session ifNil: [
		bandeau label: 'Aucune étude ouverte'.
		self titreDeFenetre: EbiosRMProduit titre.
		self rafraichirEtat.
		^ self ].
	mention := session etude mention.
	bandeau
		label: (mention ifNil: [ 'MENTION DE PROTECTION À CHOISIR' ] ifNotNil: [ mention asUppercase ]) , '   ·   Étude « '
			, (session etude nom ifNil: [ '' ]) , ' »   ·   version ' , session etude version , self texteDesPropositions.
	self titreDeFenetre: session titre , (session estModifiee ifTrue: [ ' *' ] ifFalse: [ '' ]) , ' – ' , EbiosRMProduit nom.
	self rafraichirEtat
]

{ #category : 'testing' }
EbiosRMFenetrePrincipale >> requestWindowClose [
	"Closing the window is quitting: ask first about unsaved changes."

	(session isNil or: [ session estModifiee not ]) ifTrue: [
		self quitterSession.
		^ true ].
	self quitter.
	^ false
]

{ #category : 'accessing' }
EbiosRMFenetrePrincipale >> schema [

	^ schema
]

{ #category : 'private' }
EbiosRMFenetrePrincipale >> selectionnerDansLArbre: unCode [

	| chemin |
	unCode ifNil: [ ^ self ].
	chemin := (EbiosRMProcessus activites includesKey: unCode)
		          ifTrue: [ { EbiosRMProcessus atelierDe: unCode. unCode } ]
		          ifFalse: [ { unCode } ].
	arbre selectedItem = unCode ifFalse: [ arbre selectPath: (self cheminDans: chemin) ]
]

{ #category : 'private' }
EbiosRMFenetrePrincipale >> cheminDans: desNoeuds [
	"Answer the indexes of desNoeuds in the tree."

	| racines |
	racines := arbre roots asArray.
	desNoeuds size = 1 ifTrue: [ ^ { racines indexOf: desNoeuds first } ].
	^ { racines indexOf: desNoeuds first. (EbiosRMProcessus activitesDeLAtelier: desNoeuds first) indexOf: desNoeuds second }
]

{ #category : 'private' }
EbiosRMFenetrePrincipale >> selectionnerNoeud: unNoeud [

	(unNoeud isNil or: [ session isNil ]) ifTrue: [ ^ self ].
	unNoeud isInteger ifTrue: [ ^ self allerALAtelier: unNoeud ].
	unNoeud = self activite ifTrue: [ ^ self ].
	self pageQuittable ifTrue: [ self aller: unNoeud ]
]

{ #category : 'accessing' }
EbiosRMFenetrePrincipale >> session [

	^ session
]

{ #category : 'events' }
EbiosRMFenetrePrincipale >> whenQuitterDo: aBlock [
	"In the closed application, quitting quits Pharo (EbiosRMDeploiement)."

	actionQuitter := aBlock
]

{ #category : 'accessing' }
EbiosRMFenetrePrincipale class >> tailleMinimale [
	"Below this, the tree, the band or the pages no longer fit (J14: minimum width)."

	^ 1024 @ 640
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> exportation [
	"The export of the current page (J23), or nil if it has nothing to export."

	| etude exportation |
	(session isNil or: [ page isNil ]) ifTrue: [ ^ nil ].
	page contenusExport ifEmpty: [ ^ nil ].
	etude := session etude.
	exportation := EbiosRMExportation
		               titre: (etude nom ifNil: [ 'Étude sans nom' ] ifNotNil: [ :nom | nom ifEmpty: [ 'Étude sans nom' ] ])
		               mention: (etude mention ifNil: [ '' ])
		               version: etude version.
	exportation sujet: page sujetExport.
	exportation ajouterTous: page contenusExportMarques.
	exportation onglet: page ongletAffiche.
	^ exportation
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> importer [
	"Import a CSV or JSON file into the current page (J24): preview, then one action that one undo takes back."

	session ifNil: [ ^ self ].
	^ (page ifNotNil: [ page modeleImport ])
		  ifNil: [ EbiosRMMessage afficher: (page ifNil: [ 'Cette page n''a rien à importer.' ] ifNotNil: [ page raisonSansImport ]) titre: 'Importer' ]
		  ifNotNil: [ :modele | EbiosRMDemandeImport importerDans: modele ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> importerTableaux [
	"Import a file that fills several tables at once (J66): preview, then one action that one undo takes back."

	session ifNil: [ ^ self ].
	^ EbiosRMDemandeImport importerTableauxDans: session etude
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> exporter [
	"Export the current page: HTML, CSV or PNG (Ctrl+E)."

	self pretAExporter ifFalse: [ ^ self ].
	^ self exportation
		  ifNil: [ EbiosRMMessage afficher: 'Cette page n''a encore rien à exporter.' titre: 'Exporter' ]
		  ifNotNil: [ :exportation | EbiosRMDemandeExport ouvrirPour: exportation ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> exporterRapport [
	"Export the report of the whole study (Ctrl+Shift+E, J54)."

	self pretAExporter ifFalse: [ ^ self ].
	^ EbiosRMDemandeRapport ouvrirPour: session
]

{ #category : 'private' }
EbiosRMFenetrePrincipale >> pretAExporter [
	"The marking is required (§3.2): without it, say so."

	session ifNil: [ ^ false ].
	self mentionManquante ifFalse: [ ^ true ].
	EbiosRMMessage afficher: 'Choisissez d''abord la mention de protection de l''étude : elle figure sur tout export.' titre: 'Exporter'.
	^ false
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> ouvrirExemple [
	"The example of the guide, as a new study to explore or change: the file delivered with the application is only read (J55)."

	self ouvrirExemple: EbiosRMProduit fichierExemple
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> ouvrirExemple: aFileReference [

	self confirmerAbandon: [
		aFileReference exists
			ifFalse: [ EbiosRMMessage afficher: 'L''étude d''exemple est absente du dossier de l''application : ' , aFileReference fullName titre: 'Étude d''exemple' ]
			ifTrue: [
				| nouvelle |
				self essayer: [ nouvelle := EbiosRMSession copieDe: aFileReference ] titre: 'Étude d''exemple'.
				nouvelle ifNotNil: [ self adopter: nouvelle ] ] ]
]

{ #category : 'private' }
EbiosRMFenetrePrincipale >> titreDeFenetre: unTexte [
	"The title of my window, and that of the window of the system when I am the application."

	fenetre ifNil: [ ^ self ].
	fenetre title = unTexte ifFalse: [ fenetre title: unTexte ].
	EbiosRMFenetre titre: unTexte de: fenetre
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> ajouterElement: unRang [
	"The keyboard for the buttons « Ajouter un… » of the tab shown (J56): the first one, or the second when the tab lists elements and what they are made of."

	| boutons |
	page ifNil: [ ^ self ].
	boutons := page boutonsAjouter.
	boutons size < unRang ifTrue: [ ^ self ].
	(boutons at: unRang) isEnabled ifTrue: [ (boutons at: unRang) click ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> ouvrirGuide [
	"The user guide, in the browser of the system. The message gives the file, for the systems that do not tell whether it opened (J57)."

	| fichier |
	fichier := EbiosRMProduit fichierGuide.
	fichier exists ifFalse: [
		^ EbiosRMMessage afficher: 'Le guide est absent du dossier de l''application : ' , fichier fullName titre: 'Guide d''utilisation' ].
	EbiosRMMessage
		afficher: ((EbiosRMProduit ouvrirDansNavigateur: fichier)
				 ifTrue: [ 'Le guide s''ouvre dans votre navigateur. Sinon, ouvrez vous-même ce fichier :' ]
				 ifFalse: [ 'Le guide n''a pas pu s''ouvrir. Ouvrez vous-même ce fichier :' ]) , String cr , fichier fullName
		titre: 'Guide d''utilisation'
]

{ #category : 'initialization' }
EbiosRMFenetrePrincipale >> surveillerFermeture: aWindowPresenter [
	"In a Pharo image, my window has a close button, which the delivered application has not: with unsaved changes it asks first, as Ctrl+Q does; closed at last, it leaves no study open (J57)."

	aWindowPresenter whenWillCloseDo: [ :annonce |
		(session notNil and: [ session estModifiee ]) ifTrue: [
			annonce denyClose.
			UIManager default defer: [ self quitter ] ] ].
	aWindowPresenter whenClosedDo: [ self quitterSession ]
]

{ #category : 'private' }
EbiosRMFenetrePrincipale >> baseDesNouvellesEtudes [
	"The knowledge base chosen in « Options »; if its file cannot be used, say so and start with that of the application."

	^ [ EbiosRMBaseConnaissances choisie ]
		  on: EbiosRMFichierIllisible
		  do: [ :e |
			  EbiosRMMessage afficher: e messageText , ' La nouvelle étude commence avec la base fournie.' titre: 'Base de connaissances'.
			  EbiosRMBaseConnaissances fournie ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> demanderAUnRobot [
	"Prepare a request to copy to a conversational robot, on the current activity if it has one (J68)."

	session ifNil: [ ^ self ].
	^ EbiosRMFenetreRobot ouvrirPour: session etude activite: self activite
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> montrerPropositions [
	"What a robot proposed and the user has not validated yet (J71)."

	session ifNil: [ ^ self ].
	session etude propositions ifEmpty: [ ^ EbiosRMMessage afficher: 'Aucune proposition de robot n''attend votre validation.' titre: 'Propositions à valider' ].
	(propositions notNil and: [ propositions isOpen ]) ifTrue: [
		propositions window activate.
		^ propositions ].
	^ propositions := EbiosRMFenetrePropositions ouvrirPour: session etude aller: [ :proposition |
		  self pageQuittable ifTrue: [
			  self aller: proposition activite.
			  page montrerElement: proposition element ] ]
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> reprendreReponse [
	"Paste the answer of a robot, or open it, then take or leave each proposition (J71)."

	session ifNil: [ ^ self ].
	^ EbiosRMFenetreReponse
		  ouvrirPour: session etude
		  activite: self activite
		  modele: [ :code | self modelePourReponse: code ]
		  apres: [ :code :phrase |
			  self aller: code.
			  EbiosRMMessage afficher: phrase titre: 'Reprendre la réponse d''un robot' ]
]

{ #category : 'private' }
EbiosRMFenetrePrincipale >> modelePourReponse: unCode [
	"The import of the page of the activity unCode, now shown, or a text that tells why there is none."

	self activite = unCode ifFalse: [
		self pageQuittable ifFalse: [ ^ 'Terminez d''abord la saisie en cours dans la page.' ].
		self aller: unCode ].
	^ page modeleImportReponse ifNil: [ page raisonSansImport ]
]

{ #category : 'private' }
EbiosRMFenetrePrincipale >> texteDesPropositions [
	"In the band: what a robot proposed and the user has not validated yet (J71); Étude > « Propositions à valider… » lists it."

	| nombre |
	nombre := session etude propositions size.
	nombre = 0 ifTrue: [ ^ '' ].
	^ '   ·   ' , nombre printString , (nombre = 1 ifTrue: [ ' proposition' ] ifFalse: [ ' propositions' ]) , ' de robot à valider'
]

{ #category : 'actions' }
EbiosRMFenetrePrincipale >> terminerSaisie [
	"Take the input in progress, as when its field loses the keyboard: a shortcut does not take it away."

	page ifNotNil: [ page terminerSaisie ]
]

{ #category : 'initialization' }
EbiosRMFenetrePrincipale >> garderLesRaccourcis: aWindowPresenter [
	"Every window of Pharo has its own Ctrl+W (« Meta + W »), « close this window », which does nothing here. Beside ours, the one done depended on the order of a Set, so on the build: Ctrl+W did nothing in W5."

	| morph raccourcis |
	morph := aWindowPresenter adapter ifNotNil: [ :a | a widget ].
	(morph isKindOf: SystemWindow) ifFalse: [ ^ self ].
	(morph kmDispatcher targets anySatisfy: [ :each | each category name = #WindowShortcuts ]) ifTrue: [ morph detachKeymapCategory: #WindowShortcuts ].
	raccourcis := morph kmDispatcher directKeymaps.
	(raccourcis allEntries keymaps select: [ :each | each shortcut = PharoShortcuts current closeWindowShortcut ]) do: [ :each | raccourcis removeKeymapEntry: each ].
	"The two are equal for Pharo: both are gone, ours comes back."
	morph bindKeyCombination: $w ctrl toAction: [
		self terminerSaisie.
		self fermerEtude ]
]
