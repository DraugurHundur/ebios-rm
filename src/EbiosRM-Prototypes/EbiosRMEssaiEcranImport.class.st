"
I am the trial screen of J24 (criterion: an import undone in one step; errors located by line). I show a small base of elementary actions (EbiosRMEssaiBaseActions) and its journal: « Importer… » asks for a CSV or JSON file and shows its preview (EbiosRMDemandeImport); « Annuler » and « Rétablir » (Ctrl+Z, Ctrl+Y) take the whole import back, and redo it.

The CSV of the table exported by the trial screen of J23 (`ecran-actions.csv`) is the natural file to import here: two of its rows are already in the base, one of them with another probability.

`EbiosRMEssaiEcranImport ecrireExemplesDans: aDirectory` writes two files with errors, for outils/tout.sh: a CSV as a French spreadsheet saves it (Windows-1252, semicolons), and a JSON file.
"
Class {
	#name : 'EbiosRMEssaiEcranImport',
	#superclass : 'SpPresenter',
	#instVars : [
		'base',
		'liste',
		'etat',
		'importer',
		'annuler',
		'retablir'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'writing' }
EbiosRMEssaiEcranImport class >> ecrireExemplesDans: aDirectory [
	"Answer the files written."

	| csv json |
	aDirectory ensureCreateDirectory.
	csv := aDirectory / 'actions-tableur.csv'.
	csv ensureDelete.
	csv binaryWriteStreamDo: [ :s |
		s nextPutAll: ((ZnCharacterEncoder newForEncoding: 'cp1252') encodeString: (String crlf join: #(
				   'Action élémentaire;Phase;Probabilité;Difficulté;Commentaire' 'Intrusion via un canal d''accès préexistant;Rentrer;2;1;déjà dans la base'
				   'Reconnaissance interne réseaux bureautique & IT site de Paris;Trouver;3;2;' 'Latéralisation vers réseaux LAN et R&D;Trouver;5;3;probabilité hors échelle'
				   ';Exploiter;4;1;sans libellé' 'Exploitation maliciel de collecte et d''exfiltration;Exfiltrer;4;1;phase inconnue'
				   'Création et maintien d''un canal d''exfiltration via un poste internet;Exploiter;3;3;' '' )) ) ].
	json := aDirectory / 'actions.json'.
	json ensureDelete.
	json writeStreamDo: [ :s |
		s nextPutAll: (String lf join: #(
				   '['
				   '  { "Action élémentaire": "Reconnaissance externe avancée", "Phase": "Connaître", "Pr": 2, "Diff": 2 },'
				   '  { "Action élémentaire": "Corruption d''un prestataire d''entretien des locaux", "Phase": "Rentrer", "Pr": "deux", "Diff": 2 },'
				   '  { "Action élémentaire": "Clé USB piégée connectée sur un poste R&D", "Phase": "Rentrer", "Pr": 3, "Diff": 1 }'
				   ']' '' )) ].
	^ { csv. json }
]

{ #category : 'writing' }
EbiosRMEssaiEcranImport class >> essayer: unCsvExporte dans: aDirectory [
	"For outils/tout.sh: import unCsvExporte, written by the trial screen of J23, then the example files, each into a new trial base; write what happened in aDirectory / 'rapport.txt', one line per fact."

	| lignes |
	lignes := OrderedCollection new.
	({ unCsvExporte asFileReference } , (self ecrireExemplesDans: aDirectory)) do: [ :fichier |
		| base import nombre |
		base := EbiosRMEssaiBaseActions exemple.
		import := EbiosRMImport donnees: (EbiosRMDonneesImport lireFichier: fichier) modele: base modeleImport.
		import politique: #mettreAJour.
		import analyser.
		lignes add: fichier basename , ' : ' , import bilan.
		lignes addAll: import avertissements.
		lignes addAll: import messages.
		nombre := import importer.
		lignes add: fichier basename , ' : ' , nombre printString , ' élément(s) importé(s), ' , base actions size printString , ' actions ; annuler : « '
			, base journal libelleAnnuler , ' »'.
		base journal annuler.
		lignes add: fichier basename , ' : après annulation, ' , base actions size printString , ' actions' , (base journal peutAnnuler
				 ifTrue: [ ', encore annulable' ]
				 ifFalse: [ '' ]) ].
	(aDirectory / 'rapport.txt') ensureDelete; writeStreamDo: [ :s | lignes do: [ :each | s nextPutAll: each; lf ] ].
	^ lignes
]

{ #category : 'instance creation' }
EbiosRMEssaiEcranImport class >> ouvrirAvecApercuDe: unFichier [
	"Open me as the only window, then the preview of the import of unFichier (outils/scenarios/import.sh). Answer my window."

	| ecran fenetre |
	ecran := self new.
	fenetre := EbiosRMFenetre ouvrir: ecran.
	EbiosRMFenetre executerDansInterface: [ ecran importerFichier: unFichier asFileReference ].
	^ fenetre
]

{ #category : 'accessing' }
EbiosRMEssaiEcranImport >> base [

	^ base
]

{ #category : 'layout' }
EbiosRMEssaiEcranImport >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 8;
		  spacing: 8;
		  add: (self newLabel label: 'Base d''actions élémentaires d''essai : importez un fichier CSV ou JSON, puis annulez l''import d''un seul coup.'; yourself) expand: false;
		  add: liste;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   vAlignCenter;
				   add: etat;
				   addLast: importer expand: false;
				   addLast: annuler expand: false;
				   addLast: retablir expand: false;
				   yourself)
		  height: 30;
		  yourself
]

{ #category : 'actions' }
EbiosRMEssaiEcranImport >> importer [

	^ EbiosRMDemandeImport importerDans: base modeleImport
]

{ #category : 'actions' }
EbiosRMEssaiEcranImport >> importerFichier: unFichier [
	"Answer the window of the preview."

	^ EbiosRMDemandeImport lire: unFichier pour: base modeleImport
]

{ #category : 'initialization' }
EbiosRMEssaiEcranImport >> initializePresenters [

	| phases |
	base := EbiosRMEssaiBaseActions exemple.
	phases := EbiosRMEssaiBaseActions phases.
	liste := self instantiate: EbiosRMListe.
	liste ajouterColonne: (EbiosRMColonne title: 'Action élémentaire' evaluated: [ :a | a intitule ]).
	liste ajouterColonne: (EbiosRMColonne title: 'Phase' evaluated: [ :a | phases at: a phase ]) filtrable: true.
	liste ajouterColonne: (EbiosRMColonne title: 'Pr' evaluated: [ :a | a probabilite ]).
	liste ajouterColonne: (EbiosRMColonne title: 'Diff' evaluated: [ :a | a difficulte ]).
	etat := self newLabel.
	importer := self newButton
		            label: 'Importer…';
		            action: [ self importer ];
		            yourself.
	annuler := self newButton
		           label: 'Annuler';
		           help: 'Annuler la dernière action (Ctrl+Z)';
		           action: [ base journal annuler ];
		           yourself.
	retablir := self newButton
		            label: 'Rétablir';
		            help: 'Rétablir l''action annulée (Ctrl+Y)';
		            action: [ base journal retablir ];
		            yourself.
	base journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'initialization' }
EbiosRMEssaiEcranImport >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Imports (essai J24)';
		initialExtent: 1080 @ 610.
	aWindowPresenter addShortcutWith: [ :raccourci |
		raccourci
			shortcutKey: $z ctrl;
			action: [ base journal annuler ] ].
	aWindowPresenter addShortcutWith: [ :raccourci |
		raccourci
			shortcutKey: $y ctrl;
			action: [ base journal retablir ] ].
	aWindowPresenter whenClosedDo: [ base journal oublierObservateur: self ]
]

{ #category : 'accessing' }
EbiosRMEssaiEcranImport >> liste [

	^ liste
]

{ #category : 'private' }
EbiosRMEssaiEcranImport >> rafraichir [

	liste elements: base actions.
	annuler enabled: base journal peutAnnuler.
	retablir enabled: base journal peutRetablir.
	etat label: base actions size printString , ' actions' , (base journal libelleAnnuler
		 ifNil: [ '' ]
		 ifNotNil: [ :libelle | ' – dernière action : ' , libelle ])
]
