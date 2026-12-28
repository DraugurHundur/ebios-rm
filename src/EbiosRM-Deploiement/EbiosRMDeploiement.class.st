"
I turn the image into a closed application, for delivery (decision T18):
- at each start, I open the application window (EbiosRMFenetre) and nothing else; closing it, or the window of the system, quits without saving the image;
- no Pharo menu, task bar, world menu, halo, global shortcut (Playground, Spotter…), user interrupt (Ctrl+.) nor file dropped on the desktop;
- no debugger: an unexpected error is logged and reported to the user (EbiosRMGestionnaireErreurs);
- no command line: the arguments given to the image (`eval`, `st`…) are ignored, otherwise anyone could run Pharo code in it.

`outils/paquet.sh` calls `EbiosRMDeploiement fermerSur: #EbiosRMFenetrePrincipale` in a copy of the image, then saves it. In the development image, my class is loaded but nothing is closed (#estFerme answers false).

For the tests of the package only (outils/essai-paquet.sh):
- the environment variable `EBIOSRM_ESSAI_ERREUR` makes the application raise an error once its window is open, in the user interface and in a background process;
- the environment variable `EBIOSRM_SONDE`, a file name, makes it write in that file, every half second, the kinds of the morphs on the desktop and a counter that only the user interface process increments: what is open, whether the interface still answers, and which morph has the keyboard focus (with its owners).
"
Class {
	#name : 'EbiosRMDeploiement',
	#superclass : 'Object',
	#classVars : [
		'Application',
		'Ferme',
		'Principale'
	],
	#category : 'EbiosRM-Deploiement',
	#package : 'EbiosRM-Deploiement'
}

{ #category : 'closing' }
EbiosRMDeploiement class >> appliquerFermetures [
	"Close every way into Pharo. Called at each start: some settings come back with a new session."

	MenubarMorph showMenubar: false.
	TaskbarMorph showTaskbar: false.
	Morph halosEnabled: false.
	Morph cmdGesturesEnabled: false.
	UserInterruptHandler cmdDotEnabled: false.
	WorldMorph allowDropFiles: false.
	KMRepository default globalCategories removeAll.
	ErrorHandler default: EbiosRMGestionnaireErreurs new.
	self currentWorld worldState worldRenderer ifNotNil: [ :rendu |
		(rendu respondsTo: #windowCloseAction:) ifTrue: [ rendu windowCloseAction: [ self demanderFermeture ] ] ]
]

{ #category : 'testing' }
EbiosRMDeploiement class >> estFerme [

	^ Ferme == true
]

{ #category : 'closing' }
EbiosRMDeploiement class >> fermerSur: aClassName [
	"Make the image a closed application that opens the presenter class named aClassName. To be saved right after."

	Application := aClassName.
	Ferme := true.
	SessionManager default registerUserClassNamed: self name.
	SessionManager default unregisterHandler: 'commandLineHandler'.
	self toujoursInteractive.
	EbiosRMTheme beCurrent.
	self appliquerFermetures
]

{ #category : 'closing' }
EbiosRMDeploiement class >> demanderFermeture [
	"The window of the system is being closed (Alt+F4, its close button): the main window asks first about unsaved changes."

	Principale ifNil: [ ^ self quitter ].
	Principale quitter
]

{ #category : 'opening' }
EbiosRMDeploiement class >> ouvrirApplication [
	"Open the application."

	| classe fenetre |
	classe := self environment at: Application.
	Principale := nil.
	(classe includesBehavior: EbiosRMFenetrePrincipale)
		ifTrue: [
			EbiosRMRendu rapide: EbiosRMPreferences courantes affichageRapide.
			Principale := classe new.
			Principale whenQuitterDo: [ self quitter ].
			fenetre := EbiosRMFenetre ouvrir: Principale.
			self restaurerFenetre: EbiosRMPreferences courantes fenetre.
			self surveillerNouvelleFenetre.
			EbiosRMRendu tailleMinimale: EbiosRMFenetrePrincipale tailleMinimale.
			EbiosRMDemandeReprise ouvrirSiNecessaire: [ :uneSession | Principale adopter: uneSession ] ]
		ifFalse: [
			fenetre := EbiosRMFenetre ouvrir: classe new.
			fenetre whenClosedDo: [ self quitter ] ].
	(OSEnvironment current at: 'EBIOSRM_SONDE' ifAbsent: [ nil ]) ifNotNil: [ :fichier | self sonder: fichier asFileReference ].
	(OSEnvironment current at: 'EBIOSRM_ESSAI_ERREUR' ifAbsent: [ nil ]) ifNotNil: [ self provoquerErreurs ]
]

{ #category : 'testing' }
EbiosRMDeploiement class >> provoquerErreurs [
	"For the tests of the package: an error in the user interface, then one in a background process."

	UIManager default defer: [ self error: 'Erreur d''essai dans l''interface' ].
	[
	(Delay forSeconds: 3) wait.
	self error: 'Erreur d''essai en tâche de fond' ] forkNamed: 'Essai d''erreur'
]

{ #category : 'closing' }
EbiosRMDeploiement class >> quitter [
	"Quit without saving: the delivered image never changes. The size and the place of the window are kept for the next start."

	EbiosRMRendu etatFenetre ifNotNil: [ :etat | EbiosRMPreferences courantes fenetre: etat first maximisee: etat second position: etat third ].
	Smalltalk snapshot: false andQuit: true
]

{ #category : 'system startup' }
EbiosRMDeploiement class >> startUp: isImageStarting [

	(isImageStarting and: [ self estFerme ]) ifFalse: [ ^ self ].
	"Those of this computer, not of the one that built the image."
	EbiosRMPreferences oublier.
	UIManager default defer: [
		self appliquerFermetures.
		self ouvrirApplication ]
]

{ #category : 'testing' }
EbiosRMDeploiement class >> sonder: aFileReference [
	"For the tests of the package: see the class comment."

	| tours |
	tours := 0.
	[
	[
	UIManager default defer: [ tours := tours + 1 ].
	"outils/essai-verrouillage.sh asks for what Pharo does when the session of Windows is unlocked."
	(aFileReference parent / 'redemarrer') in: [ :demande |
		demande exists ifTrue: [
			demande ensureDelete.
			UIManager default defer: [ OSWorldRenderer restart ] ] ].
	[
	| temporaire |
	"Written beside, then renamed: the reader never sees a half-written file."
	temporaire := aFileReference parent / (aFileReference basename , '.partiel').
	temporaire ensureDelete.
	temporaire writeStreamDo: [ :s |
		s
			nextPutAll: 'interface=';
			print: tours;
			lf;
			nextPutAll: 'morphes='.
		self currentWorld submorphs
			do: [ :m | s nextPutAll: m class name ]
			separatedBy: [ s nextPut: $, ].
		s lf.
		"The morph with the keyboard focus and its owners, up to the first one built by Spec (J29)."
		s nextPutAll: 'focus='.
		self currentWorld activeHand keyboardFocus ifNotNil: [ :morph |
			| courant |
			courant := morph.
			[ courant notNil and: [ courant ~~ self currentWorld ] ] whileTrue: [
				s nextPutAll: courant class name; nextPut: $/.
				courant := courant owner ] ].
		s lf.
		Principale ifNotNil: [ s nextPutAll: 'etude='; nextPutAll: Principale etatPourSonde; lf ] ].
	aFileReference ensureDelete.
	temporaire renameTo: aFileReference basename ]
		on: Error
		do: [ :e | "the next turn will do" ].
	(Delay forMilliseconds: 500) wait ] repeat ] forkAt: Processor userBackgroundPriority named: 'Sonde des essais'
]

{ #category : 'closing' }
EbiosRMDeploiement class >> toujoursInteractive [
	"Pharo opens its window only if the option --interactive is among its arguments (SmalltalkImage>>#isInteractive, OSWorldRenderer class>>#isApplicableFor:), and a double click on the program under Windows gives none. The closed image always opens its window: both methods are replaced in this image only, never in the development image."

	SmalltalkImage
		compile: 'isInteractive
	"Closed application (EbiosRMDeploiement class>>#toujoursInteractive): always a window."

	^ true'
		classified: 'EbiosRM-Deploiement'.
	OSWorldRenderer class
		compile: 'isApplicableFor: aWorld
	"Closed application (EbiosRMDeploiement class>>#toujoursInteractive): always a window."

	^ true'
		classified: 'EbiosRM-Deploiement'
]

{ #category : 'closing' }
EbiosRMDeploiement class >> paquetsDeDeveloppement [
	"The packages of the image that users have no use for: the tests, and the prototypes of phase 1 (J54)."

	^ PackageOrganizer default packages select: [ :each |
		  (each name beginsWith: 'EbiosRM-') and: [ (each name endsWith: '-Tests') or: [ each name = 'EbiosRM-Prototypes' ] ] ]
]

{ #category : 'closing' }
EbiosRMDeploiement class >> retirerLeDeveloppement [
	"Take the tests and the prototypes out of the image to deliver. Called by outils/paquet.sh in its copy, never in the development image."

	self paquetsDeDeveloppement do: [ :each | each removeFromSystem ]
]

{ #category : 'opening' }
EbiosRMDeploiement class >> restaurerFenetre: unEtat [
	"The size and the place of the last end. After a short while: the window of the system takes its own size once it is shown, and forgot the one given before."

	unEtat ifNil: [ ^ self ].
	[
	(Delay forMilliseconds: 400) wait.
	UIManager default defer: [ EbiosRMRendu restaurerFenetre: unEtat ] ] fork
]

{ #category : 'opening' }
EbiosRMDeploiement class >> surveillerNouvelleFenetre [
	"Under Windows, Pharo destroys the window of the system and makes another one when the session is unlocked (SDLWindowsPlatform>>#handleWTSessionChange:). The new one had the icon of Pharo and, worse, closing it quit without asking about unsaved changes (found after W4)."

	UIManager default when: #aboutToLeaveWorld send: #fenetreRemplacee to: self
]

{ #category : 'opening' }
EbiosRMDeploiement class >> fenetreRemplacee [
	"The window is about to go: note its state, and give it to the new one, once it is there, with all that the first one had. When the application quits, this deferred part never runs."

	| etat |
	etat := EbiosRMRendu etatFenetre.
	UIManager default defer: [
		"« OSWorldRenderer class restarted », of no use to the user."
		(self currentWorld submorphs select: [ :each | each isKindOf: GrowlMorph ]) do: [ :each | each delete ].
		self appliquerFermetures.
		EbiosRMFenetre habiller.
		EbiosRMRendu appliquerTailleMinimale.
		self restaurerFenetre: etat ]
]
