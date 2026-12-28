"
I am the window of the delivered package of phase 1: the prototypes of J03 to J11 in tabs, and a tab of tests for the Windows trial W1 (export to a folder with accents, error handling, log).
"
Class {
	#name : 'EbiosRMDemonstrateur',
	#superclass : 'SpPresenter',
	#instVars : [
		'onglets',
		'message'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'accessing' }
EbiosRMDemonstrateur class >> dossierEssais [
	"A folder with accents and a space, in the documents of the user (W1)."

	^ FileLocator documents asFileReference / 'EbiosRM essais é'
]

{ #category : 'testing' }
EbiosRMDemonstrateur class >> essaiFichier [
	"Save a study of 500 elements 20 times over the same file in the folder of tests, then read it again (J05, W1). Answer a sentence for the user."

	| reference fichier etude duree relue |
	self dossierEssais ensureCreateDirectory.
	reference := self dossierEssais / 'étude d''essai.ebiosrm'.
	fichier := EbiosRMFichier sur: reference format: EbiosRMEssaiFormat new.
	etude := EbiosRMEssaiEtude avecValeurs: 100 evenements: 400.
	duree := [ 20 timesRepeat: [ fichier enregistrer: etude ] ] timeToRun.
	relue := fichier lire.
	^ 'Étude enregistrée 20 fois en {1} ms, relue avec {2} événements : {3}' format: {
			  duree asMilliSeconds.
			  relue evenements size.
			  reference fullName }
]

{ #category : 'layout' }
EbiosRMDemonstrateur >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: onglets;
		  yourself
]

{ #category : 'private' }
EbiosRMDemonstrateur >> essais [

	| presenter exporter erreur journal fichier mesure mesureTableau |
	presenter := SpPresenter new.
	message := presenter newLabel.
	exporter := presenter newButton
		            label: 'Exporter le rapport d''essai';
		            action: [
			            EbiosRMRapportEssai ecrireDans: self class dossierEssais.
			            message label: 'Rapport, actions.csv et mesures.csv écrits dans ' , self class dossierEssais fullName ];
		            yourself.
	erreur := presenter newButton
		          label: 'Provoquer une erreur';
		          action: [ self error: 'Erreur provoquée depuis l''onglet Essais' ];
		          yourself.
	journal := presenter newButton
		           label: 'Où est le journal des erreurs ?';
		           action: [ message label: (Smalltalk at: #EbiosRMJournalErreurs ifPresent: [ :c | c fichier fullName ] ifAbsent: [ 'pas de journal dans l''image de développement' ]) ];
		           yourself.
	fichier := presenter newButton
		           label: 'Enregistrer une étude 20 fois';
		           action: [ message label: self class essaiFichier ];
		           yourself.
	mesure := presenter newButton
		          label: 'Mesurer la fluidité de l''écran type';
		          action: [ self mesurerAffichage ];
		          yourself.
	mesureTableau := presenter newButton
		                 label: 'Mesurer le tableau de 1 000 lignes';
		                 action: [ self mesurerTableau ];
		                 yourself.
	presenter layout: (SpBoxLayout newTopToBottom
			 spacing: 8;
			 add: exporter expand: false;
			 add: fichier expand: false;
			 add: mesure expand: false;
			 add: erreur expand: false;
			 add: journal expand: false;
			 add: mesureTableau expand: false;
			 add: message expand: false;
			 yourself).
	^ presenter
]

{ #category : 'initialization' }
EbiosRMDemonstrateur >> initializePresenters [

	onglets := self newNotebook.
	{
		('Écran type' -> [ EbiosRMEcranType new ]).
		('Annulation' -> [ EbiosRMEcranAnnulation new ]).
		('Radar' -> [ EbiosRMEcranRadar new ]).
		('Matrice' -> [ EbiosRMEcranMatrice new ]).
		('Graphe d''attaque' -> [ EbiosRMEcranGraphe new ]).
		('Saisie du graphe' -> [ EbiosRMEcranSaisieGraphe sur: EbiosRMEssaiScenario fiche8 ]).
		('Texte' -> [ EbiosRMEcranTexte new ]).
		('Essais' -> [ self essais ]).
		"Last, so that the tabs of the trial of the package (outils/essai-paquet.sh) keep their place."
		('Tableau de 1 000 lignes' -> [ EbiosRMEcranTableau new ]).
		('Exports' -> [ EbiosRMEssaiEcranExport new ]).
		('Imports' -> [ EbiosRMEssaiEcranImport new ]) } do: [ :page |
		onglets addPageTitle: page key provider: page value ]
]

{ #category : 'accessing' }
EbiosRMDemonstrateur >> message [

	^ message
]

{ #category : 'private' }
EbiosRMDemonstrateur >> mesurerAffichage [
	"Show the first tab, measure its scrolling once drawn, then come back here with the result (J03, W1)."

	| retour |
	retour := onglets selectedPage.
	onglets selectPageIndex: 1.
	UIManager default defer: [
		| resultat |
		resultat := EbiosRMMesureAffichage rapport.
		onglets selectPage: retour.
		message label: resultat ]
]

{ #category : 'private' }
EbiosRMDemonstrateur >> mesurerTableau [
	"Show the table of 1 000 rows, measure it once drawn (EbiosRMMesureAffichage class>>#mesurerTableau), write the report beside the other trials, then come back here with it (W2, J29)."

	| retour |
	retour := onglets selectedPage.
	onglets selectPage: (onglets pages detect: [ :each | each title = 'Tableau de 1 000 lignes' ]).
	UIManager default defer: [
		UIManager default defer: [
			| resultat |
			resultat := EbiosRMMesureAffichage mesurerTableau.
			self class dossierEssais ensureCreateDirectory.
			(self class dossierEssais / 'mesure-tableau.txt') ensureDelete; writeStreamDo: [ :s | s nextPutAll: resultat ].
			onglets selectPage: retour.
			message label: 'Écrit dans ' , (self class dossierEssais / 'mesure-tableau.txt') fullName , ' : ' , (resultat lines first) ] ]
]

{ #category : 'accessing' }
EbiosRMDemonstrateur >> onglets [

	^ onglets
]
