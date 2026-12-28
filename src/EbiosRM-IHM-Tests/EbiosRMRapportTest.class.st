"
I test the report of the whole study (J54): what it takes from the pages, the choice of its parts, the document, the dialog.
"
Class {
	#name : 'EbiosRMRapportTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'session',
		'dossier'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'private' }
EbiosRMRapportTest >> feuille: unTitre dans: unRapport [

	^ (unRapport parties flatCollect: [ :p | p feuilles ]) detect: [ :f | f titre = unTitre ]
]

{ #category : 'running' }
EbiosRMRapportTest >> setUp [

	super setUp.
	EbiosRMPreferences oublier.
	dossier := (FileLocator temp / ('ebiosrm-rapport-' , UUID new asString36)) asFileReference.
	dossier ensureCreateDirectory.
	EbiosRMPreferences courantes dernierDossier: dossier.
	session := EbiosRMSession etude: EbiosRMExempleBiotech atelier5 format: EbiosRMFormatEtude new fichier: nil
]

{ #category : 'running' }
EbiosRMRapportTest >> tearDown [

	(self currentWorld systemWindows select: [ :each |
		 (each model respondsTo: #presenter) and: [ { EbiosRMChoixFichier. EbiosRMMessage. EbiosRMDemandeRapport. EbiosRMEcritureRapport } includes: each model presenter class ] ]) do: [ :each | each delete ].
	EbiosRMPreferences oublier.
	dossier ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
EbiosRMRapportTest >> testColonnesMasquees [
	"The columns hidden on the screen are in the report when they hold something; the choice of the user does not change."

	| rapport tableau |
	session etude journal executer: 'Essai' pendant: [ session etude risques first description: 'Un détail' ].
	EbiosRMPreferences courantes colonnesMasquees: #( 'Description' 'Vraisemblance' ) de: 'risques.synthese'.
	EbiosRMPreferences courantes colonnesMasquees: #( 'Responsable' ) de: 'traitement.mesures'.
	rapport := EbiosRMRapport session: session.
	tableau := (self feuille: 'Synthèse des scénarios de risque' dans: rapport) contenu.
	self assert: (tableau entetes includesAll: #( 'Description' 'Vraisemblance' )).
	tableau := (self feuille: 'Plan de traitement du risque' dans: rapport) contenu.
	self assert: (tableau entetes includesAll: #( 'Responsable' 'Freins et difficultés' )).
	self deny: (tableau entetes includes: 'Commentaires').
	self assert: tableau remarque isNil.
	self assert: (EbiosRMPreferences courantes colonnesMasqueesDe: 'risques.synthese' parDefaut: #(  )) asArray equals: #( 'Description' 'Vraisemblance' )
]

{ #category : 'tests' }
EbiosRMRapportTest >> testDemande [
	"The dialog: the boxes, the shortcuts, the file."

	| demande fichier premiere html |
	demande := EbiosRMDemandeRapport on: (EbiosRMRapport session: session).
	demande apresEcriture: [ :f | fichier := f ].
	demande open.
	self assert: demande liste items first titre equals: 'Versions de l''étude'.
	demande toutDecocherBouton click.
	self deny: demande exporterBouton isEnabled.
	premiere := demande liste items detect: [ :p | p titre beginsWith: 'Atelier 1' ].
	(demande liste columns first) cliquer: premiere.
	self assert: premiere etat equals: true.
	self assert: demande exporterBouton isEnabled.
	(demande liste columns first) cliquer: premiere feuilles first.
	self assert: premiere etat equals: #partiel.
	self assert: demande compte label equals: (premiere feuilles size - 1) printString , ' sur ' , (demande rapport parties flatCollect: [ :p | p feuilles ]) size printString.
	"Enter, with the keyboard in the list."
	self assert: demande liste valider.
	((self currentWorld systemWindows detect: [ :each | (each model respondsTo: #presenter) and: [ each model presenter class == EbiosRMChoixFichier ] ]) model presenter) valider.
	[ fichier isNil ] whileTrue: [ self currentWorld doOneCycleNow ].
	self assert: fichier basename equals: 'Société de biotechnologie (exemple du guide) – Rapport d''analyse de risque.html'.
	html := fichier binaryReadStream upToEnd utf8Decoded.
	self assert: (html includesSubstring: '>Atelier 1 – Cadrage et socle de sécurité').
	self deny: (html includesSubstring: '>Atelier 2 – Sources de risque').
	self assert: (html includesSubstring: 'Laissé hors de ce rapport : Versions de l''étude ; Cadre de l''étude ; Atelier 2 – Sources de risque')
]

{ #category : 'tests' }
EbiosRMRapportTest >> testEtudeVide [
	"A new study gives a report: what is empty is unticked, and named."

	| rapport html |
	rapport := EbiosRMRapport session: EbiosRMSession nouvelle.
	self deny: (self feuille: 'Missions' dans: rapport) etat.
	html := rapport html contenu.
	self assert: (html includesSubstring: 'Nouvelle étude – Rapport d''analyse de risque').
	self assert: (html includesSubstring: 'Non renseigné dans l''étude : ').
	self deny: (html includesSubstring: '1b. Définir le périmètre métier et technique</h3>')
]

{ #category : 'tests' }
EbiosRMRapportTest >> testRapportComplet [
	"The five workshops of the example, each activity in the table of contents, each piece once, the bases in the annexes; the study does not change."

	| rapport titres html avant |
	avant := EbiosRMFormatEtude new texteDe: session etude.
	rapport := EbiosRMRapport session: session.
	self assert: (rapport parties collect: [ :p | p titre ]) asArray equals: { 'Versions de l''étude' } , (EbiosRMProcessus ateliers keys collect: [ :n | EbiosRMProcessus libelleAtelier: n ]) asArray , #( 'Annexes' ).
	self assert: ((rapport parties copyFrom: 2 to: 6) flatCollect: [ :p | p enfants ]) size equals: 16.
	titres := (rapport parties flatCollect: [ :p | p feuilles ]) collect: [ :f | f titre ].
	self assert: titres asSet size equals: titres size.
	self assert: ((rapport annexes feuilles collect: [ :f | f titre ]) includesAll: #( 'Actions élémentaires' 'Exigences des référentiels' 'Aide à la cotation des actions élémentaires' )).
	self assert: ((self feuille: 'Cadre de suivi des risques' dans: rapport) etat) equals: false.
	html := rapport html contenu.
	EbiosRMProcessus activites keysAndValuesDo: [ :code :titre |
		self assert: (html includesSubstring: '. ' , (EbiosRMTexteHtml echapper: titre) , '</a></li>') ].
	self assert: (html includesSubstring: 'Non renseigné dans l''étude : Cadre de suivi des risques.').
	self deny: (html includesSubstring: 'Laissé hors de ce rapport').
	self assert: (EbiosRMFormatEtude new texteDe: session etude) equals: avant
]

{ #category : 'tests' }
EbiosRMRapportTest >> testEcritureParEtapes [
	"J56: piece by piece, the same document; given up, no file."

	| rapport direct ecriture fichier attendu |
	rapport := EbiosRMRapport session: session.
	rapport parties allButFirst do: [ :p | p choisir: false ].
	rapport parties second feuilles first setChoisie: true.
	direct := dossier / 'direct.html'.
	rapport ecrireDans: direct.
	fichier := nil.
	attendu := dossier / 'etapes.html'.
	ecriture := EbiosRMEcritureRapport on: { rapport. attendu. [ :f | fichier := f ] }.
	ecriture open.
	self assert: (ecriture texte label beginsWith: '1 sur 5 : Versions de l').
	ecriture continuer.
	10 timesRepeat: [ self currentWorld doOneCycleNow ].
	self assert: fichier equals: attendu.
	self assert: attendu contents equals: direct contents.
	ecriture := EbiosRMEcritureRapport on: { rapport. dossier / 'arrete.html'. nil }.
	ecriture open.
	ecriture arreter.
	ecriture continuer.
	10 timesRepeat: [ self currentWorld doOneCycleNow ].
	self deny: (dossier / 'arrete.html') exists
]

{ #category : 'tests' }
EbiosRMRapportTest >> testRisquesAbsentsDeChaqueCarte [
	"Review after J56: each map says which risks it lacks; that of the residual risks lost its note, whose title was the same."

	| rapport titres |
	session etude journal executer: 'Essai' pendant: [ session etude ajouter: (EbiosRMRisque libelle: 'Panne') dans: #risques ].
	rapport := EbiosRMRapport session: session.
	titres := (rapport parties flatCollect: [ :p | p feuilles ]) collect: [ :f | f titre ].
	self assert: (titres includes: 'Cartographie du risque initial : risques absents').
	self assert: (titres includes: 'Cartographie du risque résiduel : risques absents')
]
