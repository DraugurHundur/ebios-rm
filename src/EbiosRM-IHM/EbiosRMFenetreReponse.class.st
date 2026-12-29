"
I take back the answer of a conversational robot (J71): pasted here, or read from a file. « Lire la réponse » shows its preview (EbiosRMDemandeImport), where the user takes or leaves each proposition; nothing enters the study before.

An answer that names its tables goes where they are. An answer that is a plain list completes a page: the activity chosen tells which one, and #modelePour: gives its import.

	EbiosRMFenetreReponse ouvrirPour: etude activite: '1c' modele: [ :code | … ] apres: [ :code :phrase | … ]
"
Class {
	#name : 'EbiosRMFenetreReponse',
	#superclass : 'SpPresenter',
	#instVars : [
		'etude',
		'demandes',
		'choix',
		'texte',
		'message',
		'lire',
		'modele',
		'apres'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMFenetreReponse class >> ouvrirPour: uneEtude activite: unCode modele: unBloc apres: unAutreBloc [
	"unBloc: code of an activity -> import of its page, or a text that tells why there is none. unAutreBloc receives, once the import is done, the code of the activity and the sentence to show."

	| fenetre |
	fenetre := self on: uneEtude.
	fenetre modele: unBloc apres: unAutreBloc.
	fenetre choisir: unCode.
	^ fenetre open
]

{ #category : 'accessing' }
EbiosRMFenetreReponse >> choix [

	^ choix
]

{ #category : 'actions' }
EbiosRMFenetreReponse >> choisir: unCode [

	demandes detect: [ :d | d code = unCode ] ifFound: [ :d | choix choix: d ]
]

{ #category : 'actions' }
EbiosRMFenetreReponse >> coller [

	texte text: Clipboard clipboardText asString
]

{ #category : 'layout' }
EbiosRMFenetreReponse >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 8;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   vAlignCenter;
				   add: 'Réponse à la demande :' width: 160;
				   add: choix;
				   yourself)
		  expand: false;
		  add: (self newLabel label: 'Collez toute la réponse du robot : ce qui entoure le JSON est laissé de côté.'; yourself) expand: false;
		  add: texte;
		  add: message height: 60;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   add: (self newButton label: 'Coller'; action: [ self coller ]; yourself) expand: false;
				   add: (self newButton label: 'Fichier…'; help: 'Lire la réponse dans un fichier'; action: [ self ouvrirFichier ]; yourself) expand: false;
				   addLast: lire expand: false;
				   addLast: (self newButton label: 'Fermer'; action: [ self fermer ]; yourself) expand: false;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'actions' }
EbiosRMFenetreReponse >> fermer [

	self withWindowDo: [ :w | w close ]
]

{ #category : 'initialization' }
EbiosRMFenetreReponse >> initializePresenters [

	demandes := EbiosRMDemandeRobot toutesPour: etude.
	choix := self instantiate: EbiosRMSelecteur.
	choix
		libelle: [ :d | d titreComplet ];
		valeurs: demandes.
	choix choix: demandes first.
	texte := self newText.
	message := self newText beNotEditable; yourself.
	lire := self newButton
		        label: 'Lire la réponse';
		        help: 'Montre les propositions ; rien n''entre dans l''étude sans votre accord.';
		        action: [ self lireLaReponse ];
		        yourself.
	texte whenTextChangedDo: [ :t |
		message text: ''.
		lire enabled: t asString trimBoth notEmpty ].
	lire enabled: false
]

{ #category : 'initialization' }
EbiosRMFenetreReponse >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Reprendre la réponse d''un robot';
		initialExtent: 820 @ 560.
	aWindowPresenter addShortcutWith: [ :raccourci |
		raccourci
			shortcutKey: Character escape asKeyCombination;
			action: [ self fermer ] ].
	aWindowPresenter whenOpenedDo: [ aWindowPresenter centered ]
]

{ #category : 'accessing' }
EbiosRMFenetreReponse >> lire [

	^ lire
]

{ #category : 'actions' }
EbiosRMFenetreReponse >> lireLaReponse [
	"Answer the window of the preview, or nil: #message tells why."

	| import code |
	code := choix choix code.
	import := [ self importPour: code ] on: EbiosRMFichierIllisible do: [ :e |
		          message text: e messageText.
		          ^ nil ].
	import ifNil: [ ^ nil ].
	import lignes ifEmpty: [
		message text: (String cr join: import erreurs , import avertissements).
		^ nil ].
	^ self montrer: import code: code
]

{ #category : 'accessing' }
EbiosRMFenetreReponse >> message [

	^ message
]

{ #category : 'initialization' }
EbiosRMFenetreReponse >> modele: unBloc apres: unAutreBloc [

	modele := unBloc.
	apres := unAutreBloc
]

{ #category : 'private' }
EbiosRMFenetreReponse >> importPour: unCode [

	| reponse trouve |
	reponse := EbiosRMReponseRobot texte: texte text etude: etude.
	reponse estPourUnePage ifFalse: [ ^ reponse import ].
	(choix choix destination = #page) ifFalse: [
		message text: 'Cette réponse est une simple liste : choisissez en haut la demande à laquelle elle répond.'.
		^ nil ].
	trouve := modele value: unCode.
	trouve isString ifTrue: [
		message text: trouve.
		^ nil ].
	^ reponse importDans: trouve activite: unCode
]

{ #category : 'private' }
EbiosRMFenetreReponse >> montrer: unImport code: unCode [
	"This window closes once the import is done, and stays to correct the text otherwise."

	| apercu |
	apercu := EbiosRMDemandeImport on: unImport.
	apercu apresImport: [ :phrase |
		self fermer.
		apres value: (etude propositions ifEmpty: [ unCode ] ifNotEmpty: [ :toutes | toutes last activite ]) value: phrase ].
	apercu open.
	^ apercu
]

{ #category : 'actions' }
EbiosRMFenetreReponse >> ouvrirFichier [

	^ EbiosRMChoixFichier importer: #( 'txt' 'json' 'md' ) titre: 'Choisir le fichier de la réponse' puis: [ :fichier | self lireFichier: fichier ]
]

{ #category : 'actions' }
EbiosRMFenetreReponse >> lireFichier: unFichier [

	[
	unFichier size > EbiosRMDonneesImport tailleMaximale ifTrue: [ EbiosRMFichierIllisible signal: 'Ce fichier est trop volumineux.' ].
	texte text: (EbiosRMLecteurCsv decoder: (unFichier binaryReadStreamDo: [ :s | s upToEnd ])) ]
		on: EbiosRMFichierIllisible , FileException
		do: [ :e | message text: ((e isKindOf: EbiosRMFichierIllisible) ifTrue: [ e messageText ] ifFalse: [ 'Ce fichier n''a pas pu être lu.' ]) ]
]

{ #category : 'initialization' }
EbiosRMFenetreReponse >> setModelBeforeInitialization: uneEtude [

	etude := uneEtude
]

{ #category : 'accessing' }
EbiosRMFenetreReponse >> texte [

	^ texte
]
