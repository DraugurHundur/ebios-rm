"
I test the screens of the import (J24): the choice of the file, the preview, the policy for duplicates, the import undone in one step.
"
Class {
	#name : 'EbiosRMImportEcransTest',
	#superclass : 'TestCase',
	#instVars : [
		'base',
		'dossier',
		'fenetres'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'private' }
EbiosRMImportEcransTest >> presenterDe: uneClasse [

	^ (self currentWorld systemWindows detect: [ :each | (each model respondsTo: #presenter) and: [ each model presenter class == uneClasse ] ]) model presenter
]

{ #category : 'running' }
EbiosRMImportEcransTest >> setUp [

	super setUp.
	fenetres := OrderedCollection new.
	dossier := (FileLocator temp / ('ebiosrm-import-' , UUID new asString36)) asFileReference.
	dossier ensureCreateDirectory.
	EbiosRMPreferences oublier.
	EbiosRMPreferences courantes dernierDossier: dossier.
	base := EbiosRMEssaiBaseActions exemple.
	(dossier / 'actions.csv') writeStreamDo: [ :s |
		s nextPutAll: (String crlf join: #( 'Action élémentaire;Phase;Pr;Diff;Pr cumulée' 'Intrusion via un canal d''accès préexistant;Rentrer;2;1;2'
				   'Intrusion via le site du CE (point d''eau);Rentrer;4;1;3' 'Collecte;Exfiltrer;4;1;3' )) ]
]

{ #category : 'running' }
EbiosRMImportEcransTest >> tearDown [

	fenetres do: [ :each | each isOpen ifTrue: [ each close ] ].
	(self currentWorld systemWindows select: [ :each |
		 (each model respondsTo: #presenter) and: [ { EbiosRMChoixFichier. EbiosRMMessage. EbiosRMDemandeImport } includes: each model presenter class ] ]) do: [ :each | each delete ].
	EbiosRMPreferences oublier.
	dossier ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
EbiosRMImportEcransTest >> testApercuPuisImport [

	| demande phrase |
	fenetres add: (EbiosRMDemandeImport lire: dossier / 'actions.csv' pour: base modeleImport).
	demande := self presenterDe: EbiosRMDemandeImport.
	self assert: demande window title equals: 'Importer'.
	self assert: (demande liste colonnesVisibles collect: [ :each | each title ]) asArray equals: #( 'Ligne' 'Suite donnée' 'Action élémentaire' 'Phase' 'Pr' 'Diff' 'Pr cumulée' 'Remarque' ).
	self assert: (demande liste lignesRetenues collect: [ :each | demande import actionDe: each ]) asArray equals: #( 'Gardée telle quelle' 'Ajoutée' 'Non importée' ).
	self assert: (demande liste lignesRetenues last remarque) equals: 'Phase : Valeur attendue parmi : Connaître, Rentrer, Trouver, Exploiter.'.
	self assert: (demande remarques text asString includesSubstring: 'Colonne « Pr cumulée » calculée par l''application').
	self assert: (demande remarques text asString includesSubstring: '1 ligne(s) en erreur ne seront pas importées').
	self assert: demande conserver state.
	demande mettreAJour click.
	self assert: demande import politique equals: #mettreAJour.
	self assert: (demande liste lignesRetenues collect: [ :each | demande import actionDe: each ]) asArray equals: #( 'Mise à jour' 'Ajoutée' 'Non importée' ).
	self assert: demande bilan label equals: '3 lignes lues : 1 ajoutée(s), 1 mise(s) à jour, 1 en erreur, non importée(s).'.
	demande apresImport: [ :texte | phrase := texte ].
	demande boutonImporter click.
	self deny: demande window isOpen.
	self assert: (phrase includesSubstring: 'Édition > Annuler (Ctrl+Z)').
	self assert: base actions size equals: 4.
	self assert: base actions second probabilite equals: 2.
	base journal annuler.
	self assert: base actions size equals: 3.
	self assert: base actions second probabilite equals: 3
]

{ #category : 'tests' }
EbiosRMImportEcransTest >> testChoixDuFichier [
	"Only CSV and JSON files are offered."

	| choix |
	(dossier / 'notes.txt') writeStreamDo: [ :s | s nextPutAll: 'x' ].
	(dossier / 'base.json') writeStreamDo: [ :s | s nextPutAll: '[ { "Action élémentaire": "Collecte", "Phase": "Exploiter" } ]' ].
	fenetres add: (EbiosRMDemandeImport importerDans: base modeleImport).
	choix := self presenterDe: EbiosRMChoixFichier.
	self assert: choix window title equals: 'Importer des actions élémentaires : choisir un fichier CSV ou JSON'.
	self assert: (choix liste items collect: [ :each | each basename ]) asArray equals: #( 'actions.csv' 'base.json' ).
	choix valider.
	self assert: choix message label equals: 'Choisissez un fichier dans la liste.'.
	choix liste selectIndex: 2.
	choix valider.
	self assert: (self presenterDe: EbiosRMDemandeImport) import bilan equals: '1 ligne lue : 1 ajoutée(s).'
]

{ #category : 'tests' }
EbiosRMImportEcransTest >> testFichierIllisible [

	(dossier / 'casse.csv') writeStreamDo: [ :s | s nextPutAll: 'Action élémentaire;Phase' , String crlf , '"Collecte;Exploiter' ].
	self assert: (EbiosRMDemandeImport lire: dossier / 'casse.csv' pour: base modeleImport) isNil.
	self assert: (self presenterDe: EbiosRMMessage) texte text asString equals:
		'Le fichier « casse.csv » ne peut pas être importé.' , String cr , 'Ligne 2 : un guillemet ouvert n''est jamais fermé.'
]

{ #category : 'tests' }
EbiosRMImportEcransTest >> testRienAImporter [
	"A file that only repeats the base: the button stays disabled."

	| demande |
	(dossier / 'pareil.csv') writeStreamDo: [ :s | s nextPutAll: 'Action élémentaire;Phase;Pr' , String crlf , 'Intrusion via un canal d''accès préexistant;Rentrer;3' ].
	fenetres add: (EbiosRMDemandeImport lire: dossier / 'pareil.csv' pour: base modeleImport).
	demande := self presenterDe: EbiosRMDemandeImport.
	self deny: demande boutonImporter isEnabled.
	self deny: demande mettreAJour isEnabled.
	demande importer.
	self assert: demande window isOpen.
	self deny: base journal peutAnnuler
]

{ #category : 'tests' }
EbiosRMImportEcransTest >> testPlusieursTableaux [
	"A file of linked tables (J66): the preview; with an error, nothing can be imported; else all of it, undone at once."

	| etude demande phrase |
	etude := EbiosRMEtude nouvelle.
	(dossier / 'faux.json') writeStreamDo: [ :s | s nextPutAll: '{ "missions": [ { "libelle": "Produire" } ], "valeursMetier": [ { "libelle": "Atelier", "missions": [ "Vendre" ] } ] }' ].
	fenetres add: (EbiosRMDemandeImport lireTableaux: dossier / 'faux.json' dans: etude).
	demande := self presenterDe: EbiosRMDemandeImport.
	self assert: (demande liste lignesRetenues collect: [ :each | demande import actionDe: each ]) asArray equals: #( 'En attente' 'En erreur' ).
	self assert: (demande remarques text asString includesSubstring: 'aucun élément ne s''appelle « Vendre »').
	self assert: (demande remarques text asString includesSubstring: 'Rien ne sera importé').
	self deny: demande boutonImporter isEnabled.
	demande fermer.
	(dossier / 'bon.json') writeStreamDo: [ :s | s nextPutAll: '{ "missions": [ { "libelle": "Produire" } ], "valeursMetier": [ { "libelle": "Atelier", "missions": [ "produire" ] } ] }' ].
	fenetres add: (EbiosRMDemandeImport lireTableaux: dossier / 'bon.json' dans: etude).
	demande := self presenterDe: EbiosRMDemandeImport.
	self assert: (demande liste colonnesVisibles collect: [ :each | each title ]) asArray equals: #( 'Ligne' 'Suite donnée' 'Tableau' 'Élément' 'Remarque' ).
	demande apresImport: [ :texte | phrase := texte ].
	demande boutonImporter click.
	self assert: (phrase beginsWith: '2 éléments lus : 2 ajouté(s).').
	self assert: etude valeursMetier first missions first equals: etude missions first.
	etude journal annuler.
	self assertEmpty: etude missions , etude valeursMetier.
	(dossier / 'casse.json') writeStreamDo: [ :s | s nextPutAll: '{ "missions": [' ].
	self assert: (EbiosRMDemandeImport lireTableaux: dossier / 'casse.json' dans: etude) equals: nil
]
