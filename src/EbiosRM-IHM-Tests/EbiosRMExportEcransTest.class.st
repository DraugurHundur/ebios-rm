"
I test the screens of the export (J23): the question of the format and of the content, and what a table gives to the export.
"
Class {
	#name : 'EbiosRMExportEcransTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'exportation',
		'dossier',
		'fenetres'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'private' }
EbiosRMExportEcransTest >> choixFichier [

	^ (self currentWorld systemWindows detect: [ :each | (each model respondsTo: #presenter) and: [ each model presenter class == EbiosRMChoixFichier ] ]) model presenter
]

{ #category : 'running' }
EbiosRMExportEcransTest >> setUp [

	super setUp.
	fenetres := OrderedCollection new.
	dossier := (FileLocator temp / ('ebiosrm-export-' , UUID new asString36)) asFileReference.
	dossier ensureCreateDirectory.
	EbiosRMPreferences oublier.
	EbiosRMPreferences courantes dernierDossier: dossier.
	exportation := EbiosRMExportation titre: 'Biotech' mention: 'Diffusion restreinte' version: '1.2'.
	exportation ajouter: (EbiosRMContenuTexte titre: 'Périmètre' source: 'Le site de Lyon').
	exportation ajouter: (EbiosRMContenuTableau titre: 'Échelle de gravité' entetes: #( 'Niveau' ) lignes: #( #( 'G1' ) )).
	exportation ajouter: (EbiosRMContenuTableau titre: 'Échelle de vraisemblance' entetes: #( 'Niveau' ) lignes: #( #( 'V1' ) ))
]

{ #category : 'running' }
EbiosRMExportEcransTest >> tearDown [

	fenetres do: [ :each | each isOpen ifTrue: [ each close ] ].
	(self currentWorld systemWindows select: [ :each |
		 (each model respondsTo: #presenter) and: [ { EbiosRMChoixFichier. EbiosRMMessage. EbiosRMDemandeExport } includes: each model presenter class ] ]) do: [ :each | each delete ].
	EbiosRMPreferences oublier.
	dossier ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
EbiosRMExportEcransTest >> testExporterUnTableauEnCsv [

	| demande fichier choix |
	demande := EbiosRMDemandeExport on: exportation.
	fenetres add: demande open.
	demande apresEcriture: [ :f | fichier := f ].
	(demande bouton: #csv) click.
	self assert: demande format equals: #csv.
	self assert: demande contenu choix titre equals: 'Échelle de gravité'.
	self assert: (demande explication text asString includesSubstring: 'tableur').
	demande contenu choisirLibelle: 'Échelle de vraisemblance'.
	demande exporter.
	choix := self choixFichier.
	self assert: choix window title equals: 'Exporter : Tableau CSV'.
	self assert: choix nom text asString equals: 'Biotech – Échelle de vraisemblance'.
	choix valider.
	self assert: fichier equals: dossier / 'Biotech – Échelle de vraisemblance.csv'.
	self assert: (fichier binaryReadStream upToEnd utf8Decoded includesSubstring: 'Tableau;Échelle de vraisemblance')
]

{ #category : 'tests' }
EbiosRMExportEcransTest >> testFormatsProposes [
	"A format without content is not offered; HTML exports the whole page."

	| demande |
	demande := EbiosRMDemandeExport on: exportation.
	fenetres add: demande open.
	self assert: demande format equals: #html.
	self deny: demande contenu champ isEnabled.
	self should: [ demande bouton: #png ] raise: KeyNotFound.
	demande format: #csv.
	self assert: demande contenu champ isEnabled.
	self assert: (demande contenu libelles includesAll: #( 'Échelle de gravité' 'Échelle de vraisemblance' )).
	self assert: (EbiosRMDemandeExport nomDeFichier: 'Étude : A/B') equals: 'Étude A B'
]

{ #category : 'tests' }
EbiosRMExportEcransTest >> testListeFiltreeEtTriee [
	"The table gives what it shows: the visible columns, the rows kept by the filter, in the order shown, and a note of the filter."

	| liste contenu fenetre gravite |
	liste := EbiosRMListe new.
	liste ajouterColonne: (EbiosRMColonne title: 'Événement' evaluated: [ :e | e first ]).
	liste ajouterColonne: (gravite := EbiosRMColonne title: 'Gravité' evaluated: [ :e | e second ]) filtrable: true.
	liste ajouterColonne: (EbiosRMColonne title: 'Note' evaluated: [ :e | e third ]).
	liste elements: #( #( 'Vol' 'G3' 'a' ) #( 'Arrêt' 'G4' 'b' ) #( 'Fuite' 'G3' 'c' ) ).
	fenetre := liste open.
	fenetres add: fenetre.
	contenu := liste contenuExport: 'Événements redoutés'.
	self assert: contenu note isNil.
	self assert: contenu lignes size equals: 3.
	liste basculer: liste colonnesVisibles last.
	(liste critereDe: gravite) choix: 'G3'.
	liste rafraichir.
	liste tableau adapter widget dataSource sortByColumn: liste tableau adapter widget columns first.
	contenu := liste contenuExport: 'Événements redoutés'.
	self assert: contenu entetes equals: #( 'Événement' 'Gravité' ).
	self assert: contenu lignes equals: #( #( 'Fuite' 'G3' ) #( 'Vol' 'G3' ) ).
	self assert: contenu note equals: 'Gravité = G3 – 2 sur 3 lignes'
]
