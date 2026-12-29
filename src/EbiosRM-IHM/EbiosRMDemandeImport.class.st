"
For the answer of a robot (EbiosRMReponseRobot, J71), each row has a box to take it or leave it, and the row selected is shown whole under the table.

I show the preview of an import (EbiosRMImport, J24) before it is done: each row of the file with the number of its line, what will become of it (« Ajoutée », « Mise à jour », « Non importée »…) and why; the columns not imported; the choice for the elements already in the study. « Importer » does it as one action: Édition > Annuler takes it all back.

	EbiosRMDemandeImport importerDans: unModeleImport.	""asks for the file, then shows me""
	EbiosRMDemandeImport ouvrirPour: unImport.
"
Class {
	#name : 'EbiosRMDemandeImport',
	#superclass : 'SpPresenter',
	#instVars : [
		'import',
		'liste',
		'conserver',
		'mettreAJour',
		'bilan',
		'remarques',
		'boutonImporter',
		'apresImport',
		'detail'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMDemandeImport class >> importerDans: unModele [
	"Ask for a CSV or JSON file, then show its preview."

	^ EbiosRMChoixFichier
		  importer: #( 'csv' 'json' )
		  titre: unModele titre , ' : choisir un fichier CSV ou JSON'
		  puis: [ :fichier | self lire: fichier pour: unModele ]
]

{ #category : 'instance creation' }
EbiosRMDemandeImport class >> importerTableauxDans: uneEtude [
	"Ask for a JSON file of linked tables (EbiosRMImportLie, J66), then show its preview."

	^ EbiosRMChoixFichier
		  importer: #( 'json' )
		  titre: 'Importer plusieurs tableaux : choisir un fichier JSON'
		  puis: [ :fichier | self lireTableaux: fichier dans: uneEtude ]
]

{ #category : 'instance creation' }
EbiosRMDemandeImport class >> lireTableaux: unFichier dans: uneEtude [
	"Answer the window of the preview, or nil if the file cannot be read: a message tells why."

	| import |
	import := [ (EbiosRMImportLie lireFichier: unFichier etude: uneEtude) analyser; yourself ]
		          on: EbiosRMFichierIllisible , FileException
		          do: [ :e |
			          EbiosRMMessage
				          afficher: 'Le fichier « ' , unFichier basename , ' » ne peut pas être importé.' , String cr
					          , ((e isKindOf: EbiosRMFichierIllisible) ifTrue: [ e messageText ] ifFalse: [ 'Il n''a pas pu être lu.' ])
				          titre: 'Importer plusieurs tableaux'.
			          ^ nil ].
	^ self ouvrirPour: import
]

{ #category : 'instance creation' }
EbiosRMDemandeImport class >> lire: unFichier pour: unModele [
	"Answer the window of the preview, or nil if the file cannot be read: a message tells why."

	| import |
	import := [ EbiosRMImport donnees: (EbiosRMDonneesImport lireFichier: unFichier) modele: unModele ]
		           on: Error
		           do: [ :e |
			           EbiosRMMessage
				           afficher: 'Le fichier « ' , unFichier basename , ' » ne peut pas être importé.' , String cr
					           , ((e isKindOf: EbiosRMFichierIllisible)
							            ifTrue: [ e messageText ]
							            ifFalse: [ 'Il n''a pas pu être lu.' ])
				           titre: unModele titre.
			           ^ nil ].
	import analyser.
	^ self ouvrirPour: import
]

{ #category : 'instance creation' }
EbiosRMDemandeImport class >> ouvrirPour: unImport [
	"Answer the window. unImport is analysed."

	^ (self on: unImport) open
]

{ #category : 'events' }
EbiosRMDemandeImport >> apresImport: aBlock [
	"aBlock receives the sentence telling what was done; by default, a message shows it."

	apresImport := aBlock
]

{ #category : 'accessing' }
EbiosRMDemandeImport >> bilan [

	^ bilan
]

{ #category : 'accessing' }
EbiosRMDemandeImport >> boutonImporter [

	^ boutonImporter
]

{ #category : 'accessing' }
EbiosRMDemandeImport >> conserver [

	^ conserver
]

{ #category : 'layout' }
EbiosRMDemandeImport >> defaultLayout [

	| page |
	page := SpBoxLayout newTopToBottom
		        borderWidth: 10;
		        spacing: 8;
		        add: (self newLabel
				         label: (import estReponse ifTrue: [ 'Propositions du robot' ] ifFalse: [ import modele titre , ' depuis « ' , import donnees nomFichier , ' »' ]);
				         displayBold: [ :x | true ];
				         yourself)
		        expand: false;
		        add: remarques height: 70;
		        yourself.
	import peutMettreAJour ifTrue: [
		page
			add: (SpBoxLayout newLeftToRight
					 spacing: 12;
					 vAlignCenter;
					 add: 'Déjà dans l''étude :' expand: false;
					 add: conserver expand: false;
					 add: mettreAJour expand: false;
					 yourself)
			expand: false ].
	page add: liste.
	import estReponse ifTrue: [ page add: detail height: 170 ].
	^ page
		  add: bilan expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   addLast: boutonImporter expand: false;
				   addLast: (self newButton label: 'Annuler'; action: [ self fermer ]; yourself) expand: false;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'actions' }
EbiosRMDemandeImport >> fermer [

	self withWindowDo: [ :w | w close ]
]

{ #category : 'accessing' }
EbiosRMDemandeImport >> import [

	^ import
]

{ #category : 'actions' }
EbiosRMDemandeImport >> importer [
	"Do the import, close, then tell what was done and how to take it back."

	| phrase |
	import peutImporter ifFalse: [ ^ self ].
	phrase := import bilan.
	[ import importer ]
		on: Error
		do: [ :e |
			EbiosRMMessage afficher: 'L''import n''a pas pu se faire ; l''étude n''a pas changé.' , String cr , (e messageText ifNil: [ '' ]) titre: import modele titre.
			^ nil ].
	self fermer.
	phrase := phrase , String cr , 'Pour revenir en arrière : Édition > Annuler (Ctrl+Z), d''un seul coup.'.
	apresImport
		ifNil: [ EbiosRMMessage afficher: phrase titre: import modele titre ]
		ifNotNil: [ apresImport value: phrase ].
	^ phrase
]

{ #category : 'initialization' }
EbiosRMDemandeImport >> initializePresenters [

	liste := self instantiate: EbiosRMListe.
	import estReponse ifTrue: [
		liste ajouterColonne: ((EbiosRMColonne title: 'Accepter' evaluated: [ :ligne | (import choixDe: ligne) ifNil: [ '–' ] ifNotNil: [ :oui | '' ] ])
				 width: 85;
				 icone: [ :ligne | (import choixDe: ligne) ifNotNil: [ :oui | EbiosRMPageSocle iconeCase: oui ] ];
				 auClic: [ :ligne | self basculer: ligne ];
				 aussiParEspace;
				 yourself) ].
	detail := self newText beNotEditable; yourself.
	liste whenSelectionDo: [ :choisies | self montrerDetail ].
	liste ajouterColonne: ((EbiosRMColonne title: 'Ligne' evaluated: [ :ligne | ligne numero ]) width: 60; yourself).
	liste ajouterColonne: ((EbiosRMColonne title: 'Suite donnée' evaluated: [ :ligne | import actionDe: ligne ]) width: 150; yourself) filtrable: true.
	import donnees colonnes do: [ :nom |
		liste ajouterColonne: (EbiosRMColonne title: nom evaluated: [ :ligne | ligne valeurs at: nom ifAbsent: [ '' ] ]) ].
	liste ajouterColonne: (EbiosRMColonne title: 'Remarque' evaluated: [ :ligne | ligne remarque ]).
	liste elements: import lignes.
	conserver := self newRadioButton
		             label: 'les garder tels quels';
		             yourself.
	mettreAJour := self newRadioButton
		               label: 'les mettre à jour avec les valeurs du fichier';
		               yourself.
	conserver associatedRadioButtons: { mettreAJour }.
	conserver state: import politique = #conserver.
	mettreAJour state: import politique = #mettreAJour.
	"whenActivatedDo: is not run by a click of the user: follow the state (J23)."
	conserver whenChangedDo: [ :actif | actif ifTrue: [ self politique: #conserver ] ].
	mettreAJour whenChangedDo: [ :actif | actif ifTrue: [ self politique: #mettreAJour ] ].
	remarques := self newText
		             beNotEditable;
		             yourself.
	bilan := self newLabel.
	boutonImporter := self newButton
		                  label: 'Importer';
		                  action: [ self importer ];
		                  yourself.
	self rafraichir
]

{ #category : 'initialization' }
EbiosRMDemandeImport >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Importer';
		initialExtent: 1000 @ (import estReponse ifTrue: [ 680 ] ifFalse: [ 600 ]).
	aWindowPresenter addShortcutWith: [ :raccourci |
		raccourci
			shortcutKey: Character escape asKeyCombination;
			action: [ self fermer ] ].
	"Enter validates, as the button does: the keyboard alone can export or import (J29). A field that uses Enter itself keeps it."
	EbiosRMRaccourcis entrees do: [ :touche |
		aWindowPresenter addShortcutWith: [ :raccourci |
			raccourci
				shortcutKey: touche;
				action: [ boutonImporter isEnabled ifTrue: [ self importer ] ] ] ].
	aWindowPresenter whenOpenedDo: [ aWindowPresenter centered ]
]

{ #category : 'accessing' }
EbiosRMDemandeImport >> liste [

	^ liste
]

{ #category : 'accessing' }
EbiosRMDemandeImport >> mettreAJour [

	^ mettreAJour
]

{ #category : 'actions' }
EbiosRMDemandeImport >> politique: unSymbole [

	import politique: unSymbole.
	self rafraichir
]

{ #category : 'private' }
EbiosRMDemandeImport >> rafraichir [

	| doublons |
	liste rafraichir.
	doublons := import lignes anySatisfy: [ :each | each statut = #doublon ].
	conserver enabled: doublons.
	mettreAJour enabled: doublons.
	bilan label: import bilan.
	boutonImporter enabled: import peutImporter.
	remarques text: (String cr join: self texteDesRemarques)
]

{ #category : 'accessing' }
EbiosRMDemandeImport >> remarques [

	^ remarques
]

{ #category : 'accessing - model' }
EbiosRMDemandeImport >> setModelBeforeInitialization: unImport [

	import := unImport
]

{ #category : 'private' }
EbiosRMDemandeImport >> texteDesRemarques [
	"What the user should know before importing: where the file comes from, what stops the import, the columns left out, the rows not imported."

	| provenance textes nonImportees |
	textes := OrderedCollection new.
	provenance := import donnees provenance.
	provenance ifNotEmpty: [
		textes add: 'Fichier exporté de l''étude « ' , (provenance at: 'Étude' ifAbsent: [ '?' ]) , ' », version '
			, (provenance at: 'Version' ifAbsent: [ '?' ]) , ', le ' , (provenance at: 'Date' ifAbsent: [ '?' ]) , ' : tableau « '
			, (provenance at: 'Tableau' ifAbsent: [ '?' ]) , ' »' , ((provenance at: 'Filtre' ifAbsent: [ nil ])
				 ifNil: [ '.' ]
				 ifNotNil: [ :filtre | ', filtré (' , filtre , ').' ]) ].
	textes addAll: import erreurs.
	textes addAll: import avertissements.
	nonImportees := import lignes count: [ :each | each statut = #erreur ].
	nonImportees > 0 ifTrue: [
		textes add: (import phraseNonImportees: nonImportees) ].
	import estReponse ifTrue: [ textes add: 'Relisez chaque proposition avant de l''accepter. Ce qui est importé sera marqué « à valider ».' ].
	textes ifEmpty: [ textes add: 'Le fichier se lit sans erreur.' ].
	^ textes
]

{ #category : 'accessing' }
EbiosRMDemandeImport >> detail [

	^ detail
]

{ #category : 'actions' }
EbiosRMDemandeImport >> basculer: uneLigne [
	"Take or leave uneLigne. The rows may be new ones, in the same order: the selection stays at its place."

	| rang |
	rang := import lignes identityIndexOf: uneLigne.
	import basculer: uneLigne.
	liste elements: import lignes.
	liste tableau selectItems: { (import lignes at: rang) }.
	self rafraichir.
	self montrerDetail
]

{ #category : 'private' }
EbiosRMDemandeImport >> montrerDetail [

	detail text: (liste tableau selectedItems ifEmpty: [ 'Sélectionnez une ligne pour la lire en entier.' ] ifNotEmpty: [ :choisies | import detailDe: choisies first ])
]
