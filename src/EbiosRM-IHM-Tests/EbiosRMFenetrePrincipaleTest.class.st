"
I test the main window (J19) in open windows, with the folders of the application in a temporary place.
"
Class {
	#name : 'EbiosRMFenetrePrincipaleTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'dossier',
		'principale',
		'fenetre',
		'quitte'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'private' }
EbiosRMFenetrePrincipaleTest >> appuyer: unCaractere [
	"Ctrl+unCaractere, received by the tree as if typed."

	| evenement |
	evenement := KeyboardEvent new
		             setType: #keyDown
		             buttons: 16
		             position: 0 @ 0
		             keyValue: unCaractere asInteger
		             charCode: unCaractere asInteger
		             hand: self currentHand
		             stamp: Time millisecondClockValue.
	evenement key: (KeyboardKey fromCharacter: unCaractere).
	self dansLInterface: [  ].
	self dansLInterface: [
		KMBuffer uniqueInstance clearBuffer.
		principale arbre adapter widget handleKeyDown: evenement ]
]

{ #category : 'private' }
EbiosRMFenetrePrincipaleTest >> appuyer: unCaractere dans: unMorph [
	"Ctrl+unCaractere, received by unMorph as if typed. In the development image, a Ctrl+O typed before starts a sequence of the Pharo tools (Ctrl+O, W…) and the next key would be taken for its end: forget it, as the closed application has no such sequence (EbiosRMDeploiement)."

	| evenement |
	evenement := KeyboardEvent new
		             setType: #keyDown
		             buttons: 16
		             position: 0 @ 0
		             keyValue: unCaractere asInteger
		             charCode: unCaractere asInteger
		             hand: self currentHand
		             stamp: Time millisecondClockValue.
	evenement key: (KeyboardKey fromCharacter: unCaractere).
	"A user cannot type before the page is shown: let the interface end its cycle."
	self dansLInterface: [  ].
	"The keys follow the focus: give it to unMorph, as a click would."
	self dansLInterface: [
		unMorph takeKeyboardFocus.
		KMBuffer uniqueInstance clearBuffer.
		unMorph handleKeyDown: evenement ]
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testRaccourcisDepuisUnChamp [
	"The editor of Pharo keeps Ctrl+S in its text area: the fields hand it to the window."

	principale nouvelle.
	self appuyer: $s dans: principale page nom adapter widget textArea.
	self assert: (self fenetresDe: EbiosRMChoixFichier) size equals: 1.
	(self fenetresDe: EbiosRMChoixFichier) do: [ :each | each delete ].
	self appuyer: $3 dans: principale page mention champ adapter widget textArea.
	self assert: principale activite equals: '3a'
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testRaccourcisDepuisUneListeDeroulante [
	"The text area of a drop list kept Ctrl+S: after a click on the tab of the map in 3c, the keyboard is there (J40)."

	| zone |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier3c format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '3c'.
	principale page onglets selectPageIndex: 3.
	zone := principale page vue adapter widget allMorphs detect: [ :each | each isKindOf: RubAbstractTextArea ].
	self appuyer: $s dans: zone.
	self assert: (self fenetresDe: EbiosRMChoixFichier) size equals: 1.
	(self fenetresDe: EbiosRMChoixFichier) do: [ :each | each delete ]
]

{ #category : 'private' }
EbiosRMFenetrePrincipaleTest >> fenetresDe: uneClasse [

	^ self currentWorld systemWindows select: [ :each |
		  (each model respondsTo: #presenter) and: [ each model presenter class == uneClasse ] ]
]

{ #category : 'private' }
EbiosRMFenetrePrincipaleTest >> presenterDe: uneClasse [

	^ (self fenetresDe: uneClasse) first model presenter
]

{ #category : 'private' }
EbiosRMFenetrePrincipaleTest >> repondre: unLibelle [
	"Click unLibelle in the question about unsaved changes."

	| dialogue |
	dialogue := (self fenetresDe: EbiosRMDemandeEnregistrement) first model.
	(dialogue buttons detect: [ :each | each label = unLibelle ]) click
]

{ #category : 'running' }
EbiosRMFenetrePrincipaleTest >> defaultTimeLimit [
	"Each opening or activation of the main window lays out the whole page; with the frame of J25 (tabs, formatted texts, tables), #testEnregistrerSousPuisRouvrir takes 8 to 13 s on the 2-core server without graphics card, in a command-line image (1 to 3 s in a development image)."

	^ 30 seconds
]

{ #category : 'running' }
EbiosRMFenetrePrincipaleTest >> setUp [

	super setUp.
	dossier := (FileLocator temp / ('ebiosrm-principale-' , UUID new asString36)) asFileReference.
	(dossier / 'études') ensureCreateDirectory.
	EbiosRMSysteme dossierDonnees: dossier / 'donnees'.
	EbiosRMPreferences oublier.
	EbiosRMPreferences courantes dernierDossier: dossier / 'études'.
	quitte := false.
	principale := EbiosRMFenetrePrincipale new.
	principale whenQuitterDo: [ quitte := true ].
	fenetre := principale open
]

{ #category : 'running' }
EbiosRMFenetrePrincipaleTest >> tearDown [

	{ EbiosRMChoixFichier. EbiosRMDemandeEnregistrement. EbiosRMDemandeVersion. EbiosRMMessage. EbiosRMDemandeExport. EbiosRMDemandeImport. EbiosRMDemandeSaisieRefusee. EbiosRMDemandeSuppression } do: [ :classe |
		(self fenetresDe: classe) do: [ :each | each delete ] ].
	principale session ifNotNil: [ :s |
		s etude journal marquerEnregistree.
		s fermer ].
	fenetre isOpen ifTrue: [ fenetre close ].
	EbiosRMSysteme dossierDonnees: nil.
	EbiosRMPreferences oublier.
	EbiosRMRendu rapide: false.
	dossier ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testAffichageRapide [

	principale affichageRapide: true.
	self assert: EbiosRMRendu estRapide.
	EbiosRMPreferences oublier.
	self assert: EbiosRMPreferences courantes affichageRapide.
	principale affichageRapide: false.
	self deny: EbiosRMRendu estRapide
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testEnregistrerSousPuisRouvrir [

	| choix f |
	principale nouvelle.
	principale page nom text: 'Biotech'; valider.
	principale enregistrer.
	choix := self presenterDe: EbiosRMChoixFichier.
	choix nom text: 'biotech'.
	choix valider.
	f := dossier / 'études' / 'biotech.ebiosrm'.
	self assert: principale session fichier equals: f.
	self deny: principale session estModifiee.
	self assert: (principale etat label beginsWith: 'Enregistrée').
	self assert: (principale etat label endsWith: 'biotech.ebiosrm').
	principale fermerEtude.
	self assert: principale session isNil.
	principale ouvrirFichier: f.
	self assert: principale session etude nom equals: 'Biotech'.
	self assert: (self fenetresDe: EbiosRMDemandeVersion) size equals: 1
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testFermerAvecModifications [

	principale nouvelle.
	principale page nom text: 'Biotech'; valider.
	principale fermerEtude.
	self assert: principale session notNil.
	self
		assert: (((self fenetresDe: EbiosRMDemandeEnregistrement) first model buttons) collect: [ :each | each label ]) asArray
		equals: #( 'Enregistrer' 'Ne pas enregistrer' 'Annuler' ).
	self repondre: 'Annuler'.
	self assert: principale session notNil.
	principale fermerEtude.
	self repondre: 'Ne pas enregistrer'.
	self assert: principale session isNil.
	self assert: EbiosRMReprise toutes isEmpty description: 'No backup left behind'
]

{ #category : 'private' }
EbiosRMFenetrePrincipaleTest >> estRouge: uneCouleur [

	"Dark red on a light theme, light red on a dark one: readable on both (J58)."

	^ uneCouleur red > 0.5 and: [
		  uneCouleur red - uneCouleur green > 0.3 and: [ (uneCouleur luminance - Smalltalk ui theme backgroundColor luminance) abs > 0.3 ] ]
]

{ #category : 'private' }
EbiosRMFenetrePrincipaleTest >> visible: unPresenter [
	"Shown in the window, with a real size."

	| morph |
	morph := unPresenter adapter widget.
	self currentWorld doOneCycle.
	^ (morph withAllOwners includes: fenetre window) and: [ morph height > 5 and: [ morph width > 50 ] ]
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testMention [
	"The marking is required (§3.2): the band asks for it until it is chosen, and always shows it."

	principale nouvelle.
	self assert: principale activite equals: '1a'.
	self assert: (principale bandeau label beginsWith: 'MENTION DE PROTECTION À CHOISIR').
	self assert: principale page alerte label notEmpty.
	self assert: principale mentionManquante.
	self assert: (self visible: principale page mention champ) description: 'The marking is on the page'.
	self assert: (self estRouge: principale bandeau adapter widget color).
	principale page mention choisirLibelle: 'Diffusion restreinte'.
	self assert: principale session etude mention equals: 'Diffusion restreinte'.
	self assert: (principale bandeau label beginsWith: 'DIFFUSION RESTREINTE').
	self deny: (self estRouge: principale bandeau adapter widget color).
	self assert: (principale bandeau label includesSubstring: 'version 1.0').
	principale session etude journal annuler.
	self assert: (principale bandeau label beginsWith: 'MENTION DE PROTECTION À CHOISIR')
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testNavigation [
	"Annexe A, item 8: every activity in one click of the tree; the workshop highlighted in the process."

	principale nouvelle.
	EbiosRMProcessus activites keysDo: [ :code |
		principale arbre selectPath: (principale cheminDans: { EbiosRMProcessus atelierDe: code. code }).
		self assert: principale activite equals: code.
		self assert: principale schema courant equals: (EbiosRMProcessus atelierDe: code) ].
	(principale schema boutons at: 2) click.
	self assert: principale activite equals: '2a'.
	self appuyer: $4.
	self assert: principale activite equals: '4a'.
	principale arbre selectPath: (principale cheminDans: #( 'versions' )).
	self assert: principale activite equals: 'versions'.
	self assert: principale schema courant isNil
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testPagesLiberees [
	"A page that is no longer shown no longer follows the study."

	| premiere |
	principale nouvelle.
	premiere := principale page.
	principale aller: '1b'.
	principale aller: '1a'.
	principale session etude journal executer: 'Renommer' pendant: [ principale session etude nom: 'Biotech' ].
	self assert: principale page nom text equals: 'Biotech'.
	self assert: premiere nom text equals: 'Nouvelle étude'
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testQuitter [

	principale quitter.
	self assert: quitte.
	quitte := false.
	principale nouvelle.
	principale page nom text: 'Biotech'; valider.
	principale quitter.
	self deny: quitte.
	self repondre: 'Ne pas enregistrer'.
	self assert: quitte
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testSansEtude [

	self assert: principale session isNil.
	self assert: principale page isNil.
	self assert: principale bandeau label equals: 'Aucune étude ouverte'.
	self appuyer: $1.
	self assert: principale page isNil
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testCadreDeLEtude [
	"J25: the frame entered on the page of activity 1a, undone, then exported (EXI_M1_01 to EXI_M1_03)."

	| page etude participant etape html |
	principale nouvelle.
	page := principale page.
	etude := principale session etude.
	self assert: (page onglets pages collect: [ :each | each title ]) asArray equals: #( 'Objectifs' 'Participants' 'Contraintes et hypothèses' 'Planning' 'Échelles' ).
	page objectifs saisie text: 'Évaluer les risques du **SI de R&D**'.
	page objectifs valider.
	self assert: etude objectifs equals: 'Évaluer les risques du **SI de R&D**'.
	page cycleStrategique champ text: '36'; valider.
	page cycleOperationnel champ text: '0'; valider.
	self assert: etude cycleStrategique equals: 36.
	self assert: page cycleOperationnel erreur equals: 'La valeur doit être comprise entre 1 et 240.'.
	page cycleOperationnel champ text: '12'; valider.
	self assert: etude cycleOperationnel equals: 12.
	page ajouterParticipantBouton click.
	participant := etude participants first.
	self assert: page participants selectedItem identicalTo: participant.
	page participants columns first accepter: 'RSSI' pour: participant dans: page participants.
	(page participants columns at: 3) accepter: 'r' pour: participant dans: page participants.
	(page participants columns at: 4) accepter: 'X' pour: participant dans: page participants.
	self assert: participant nom equals: 'RSSI'.
	self assert: (participant role: 1) equals: 'R'.
	self assert: (participant role: 2) isNil.
	self assert: (page participants refusDe: participant colonne: (page participants columns at: 4)) second equals: 'Valeur attendue parmi : R, A, C, I.'.
	(page participants columns at: 4) accepter: 'C' pour: participant dans: page participants.
	page ajouterEtapeBouton click.
	etape := etude planning first.
	page planning columns first accepter: 'Atelier 1' pour: etape dans: page planning.
	page planning columns second accepter: '15/1/2027' pour: etape dans: page planning.
	page planning columns third accepter: '1' pour: etape dans: page planning.
	self assert: etape date equals: (Date year: 2027 month: 1 day: 15).
	self assert: etape atelier equals: 1.
	self assert: principale session etude journal libelleAnnuler equals: 'Changer l''atelier de l''étape'.
	page planning selectItem: etape.
	page planning supprimerSelection.
	self assert: etude planning isEmpty.
	principale session etude journal annuler.
	self assert: etude planning size equals: 1.
	page mention choisirLibelle: 'Diffusion restreinte'.
	html := principale exportation html contenu.
	self assert: (html includesSubstring: '<td>Cycle stratégique</td><td>36 mois</td>').
	self assert: (html includesSubstring: 'Évaluer les risques du <strong>SI de R&amp;D</strong>').
	self assert: (html includesSubstring: '<td>RSSI</td><td></td><td>R</td><td>C</td>').
	self assert: (html includesSubstring: '<td>15/01/2027</td><td>Atelier 1</td><td class="nombre">1</td>')
]

{ #category : 'private' }
EbiosRMFenetrePrincipaleTest >> saisir: unTexte dans: unTitre de: uneListe pour: unElement [
	"Type unTexte in a cell, then Enter."

	(uneListe colonnesVisibles detect: [ :each | each title = unTitre ]) accepter: unTexte pour: unElement dans: uneListe tableau
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testEvenementsRedoutes [
	"J27: part of the example of the guide (p. 27), entered on the page of activity 1c, filtered, exported and imported (EXI_M1_09 to EXI_M1_16)."

	| page etude rd fab er1 er2 er3 html import |
	principale nouvelle.
	etude := principale session etude.
	etude journal executer: 'Périmètre' pendant: [
		etude mention: 'Diffusion restreinte'.
		rd := etude ajouter: (EbiosRMValeurMetier libelle: 'R&D' nature: 'Processus') dans: #valeursMetier.
		fab := etude ajouter: (EbiosRMValeurMetier libelle: 'Fabriquer des vaccins' nature: 'Processus') dans: #valeursMetier ].
	principale aller: '1c'.
	page := principale page.
	self assert: (page echelle label includesSubstring: 'G3 Grave').
	page ajouterBouton click.
	er1 := etude evenementsRedoutes first.
	self assert: page liste tableau selectedItem identicalTo: er1.
	self saisir: 'Fuite des informations d''études et recherches de l''entreprise' dans: 'Événement redouté' de: page liste pour: er1.
	self saisir: 'vm1' dans: 'Valeur métier' de: page liste pour: er1.
	self saisir: 'gouvernance; financ' dans: 'Impacts' de: page liste pour: er1.
	self saisir: '5' dans: 'Gravité' de: page liste pour: er1.
	self assert: page liste tableau aDesRefus.
	self assert: page liste tableau premierRefus second equals: 'Niveau attendu parmi : G1 Mineure, G2 Significative, G3 Grave, G4 Critique.'.
	self saisir: 'grave' dans: 'Gravité' de: page liste pour: er1.
	self saisir: 'Perte d''avance sur la concurrence' dans: 'Justification des impacts' de: page liste pour: er1.
	self assert: er1 valeurMetier identicalTo: rd.
	self assert: er1 impacts asArray equals: #( 'Impacts sur la gouvernance de l''organisme' 'Impacts financiers' ).
	self assert: er1 gravite texte equals: 'G3'.
	self assert: etude journal libelleAnnuler equals: 'Justifier les impacts de l''événement redouté'.
	"A new event takes the business asset of the criterion."
	(page liste critereDe: (page liste colonnesVisibles detect: [ :each | each title = 'Valeur métier' ])) choisirLibelle: 'VM1 R&D'.
	page ajouterBouton click.
	er2 := etude evenementsRedoutes second.
	self assert: er2 valeurMetier identicalTo: rd.
	self saisir: 'VM2 Fabriquer des vaccins' dans: 'Valeur métier' de: page liste pour: er2.
	self assert: er2 valeurMetier identicalTo: fab.
	self saisir: 'Interruption de la production pendant un pic d''épidémie' dans: 'Événement redouté' de: page liste pour: er2.
	self saisir: '4' dans: 'Gravité' de: page liste pour: er2.
	"An event linked to no business asset (EXI_M1_15)."
	page ajouterBouton click.
	er3 := etude evenementsRedoutes third.
	self assert: er3 valeurMetier isNil.
	self saisir: 'Inondation de la salle des serveurs' dans: 'Événement redouté' de: page liste pour: er3.
	self assert: page liste elements asArray equals: { er1. er2. er3 }.
	(page liste critereDe: (page liste colonnesVisibles detect: [ :each | each title = 'Impacts' ])) choisirLibelle: 'Impacts financiers'.
	self assert: page liste tableau items asArray equals: { er1 }.
	page liste effacerFiltres.
	html := principale exportation html contenu.
	self assert: (html includesSubstring:
			 '<td>ER1</td><td>VM1 R&amp;D</td><td>Fuite des informations d''études et recherches de l''entreprise</td><td>Impacts sur la gouvernance de l''organisme; Impacts financiers</td><td>G3 – Grave</td><td>Perte d''avance sur la concurrence</td>').
	self assert: (html includesSubstring: '<td>ER3</td><td>(aucune valeur métier)</td>').
	self assert: (html includesSubstring: 'Échelle de gravité').
	"Import, by name of the event."
	import := EbiosRMImport
		          donnees: (EbiosRMDonneesImport csv: 'Événement redouté;Valeur métier;Impacts;Gravité' , String lf
				           , 'Altération des informations d''études aboutissant à une formule de vaccin erronée;VM1;"santé; image; juridiques";3' , String lf
				           , 'Fuite du savoir-faire;VM7;Impacts financiers;2' , String lf)
		          modele: page modeleImport.
	import analyser.
	self assert: import importer equals: 1.
	self assert: etude evenementsRedoutes last impacts asArray
		equals: #( 'Impacts sur la sécurité ou la santé des personnes' 'Impacts sur l''image et la confiance' 'Impacts juridiques' ).
	self assert: page liste elements size equals: 4.
	self assert: page liste elements second identicalTo: etude evenementsRedoutes last.
	"An event that nothing refers to is deleted without a question."
	page retirer: { er2 }.
	self assert: (self fenetresDe: EbiosRMDemandeSuppression) isEmpty.
	self assert: etude evenementsRedoutes size equals: 3
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testSocle [
	"J28: the example of the guide (p. 28-29), entered on the page of activity 1d; check boxes, folding, filter, export and import (EXI_M1_17 to EXI_M1_23)."

	| page etude r r8 r37 colonne html import |
	principale nouvelle.
	etude := principale session etude.
	etude journal executer: 'Mention' pendant: [ etude mention: 'Diffusion restreinte' ].
	principale aller: '1d'.
	page := principale page.
	self deny: page ajouterExigenceBouton isEnabled.
	page ajouterReferentielBouton click.
	r := etude referentiels first.
	self assert: (page tableau estEnEdition: r colonne: (self colonne: 'Référentiel / exigence' de: page tableau)).
	self saisir: 'Guide d''hygiène informatique de l''ANSSI' dans: 'Référentiel / exigence' du: page tableau pour: r.
	self saisir: 'Règles d''hygiène informatique et bonnes pratiques' dans: 'Type' du: page tableau pour: r.
	self assert: page ajouterExigenceBouton isEnabled.
	page ajouterExigenceBouton click.
	r8 := r exigences first.
	self saisir: 'Règle 8 : identifier nommément chaque personne accédant au système' dans: 'Référentiel / exigence' du: page tableau pour: r8.
	self saisir: 'Compte admin non nominatif pour l''ERP' dans: 'Commentaire ou justification' du: page tableau pour: r8.
	page tableau selectItem: r.
	page ajouterExigenceBouton click.
	r37 := r exigences second.
	self saisir: 'Règle 37 : politique de sauvegarde' dans: 'Référentiel / exigence' du: page tableau pour: r37.
	self assert: page tableau items asArray equals: { r. r8. r37 }.
	self assert: (page tableau columns allSatisfy: [ :each | each sortFunction isNil ]).
	self assert: r etat equals: 'Non appliqué'.
	"The check boxes (EXI_M1_18)."
	colonne := self colonne: 'Appliqué' de: page tableau.
	colonne cliquer: r.
	self assert: r etat equals: 'Appliqué sans restriction'.
	colonne cliquer: r8.
	self assert: r etat equals: 'Appliqué avec restrictions'.
	self assert: etude journal libelleAnnuler equals: 'Décocher l''exigence'.
	colonne cliquer: r37.
	self assert: r etat equals: 'Non appliqué'.
	page tableau selectItems: { r37 }.
	self assert: page tableau cliquerSelection.
	self assert: r37 respectee.
	self assert: page resume label equals: '2 exigences · 1 écart'.
	"The colour of the state, and a chosen state (EXI_M1_20, EXI_M1_22)."
	colonne := self colonne: 'État d''application' de: page tableau.
	self assert: (colonne displayBackgroundColor value: r) equals: (EbiosRMReferentiel couleurDe: 'Appliqué avec restrictions').
	self saisir: 'non' dans: 'État d''application' du: page tableau pour: r.
	self assert: r etat equals: 'Non appliqué'.
	self assert: r estForce.
	self saisir: '' dans: 'État d''application' du: page tableau pour: r.
	self deny: r estForce.
	"Folding (EXI_M1_19) and the filter (EXI_M1_23)."
	(self colonne: '' de: page tableau) cliquer: r.
	self assert: page tableau items asArray equals: { r }.
	page deplierBouton click.
	self assert: page tableau items size equals: 3.
	page nonRespectees state: true.
	self assert: page tableau items asArray equals: { r. r8 }.
	html := principale exportation html contenu.
	self assert: (html includesSubstring:
			 '<td>Règles d''hygiène informatique et bonnes pratiques</td><td>Guide d''hygiène informatique de l''ANSSI</td><td>Appliqué avec restrictions</td><td>Règle 8 : identifier nommément chaque personne accédant au système</td><td>Compte admin non nominatif pour l''ERP</td>').
	self assert: (html includesSubstring: 'Exigences non respectées seulement').
	page nonRespectees state: false.
	"Import into the selected baseline (EXI_M1_17)."
	page tableau selectItems: #(  ).
	self assert: page modeleImport isNil.
	page tableau selectItems: { r37 }.
	import := EbiosRMImport
		          donnees: (EbiosRMDonneesImport csv: 'Référentiel;Exigence;Appliquée;Commentaire ou justification' , String lf
				           , 'Guide;Règle 1 : former les équipes opérationnelles;oui;' , String lf
				           , 'Guide;Règle 2 : sensibiliser les utilisateurs;non;Campagne prévue en 2027' , String lf
				           , 'Guide;Règle 3 : maîtriser les risques de l''infogérance;peut-être;' , String lf)
		          modele: page modeleImport.
	import analyser.
	self assert: import importer equals: 2.
	self assert: (r exigences collect: [ :each | each respectee ]) asArray equals: #( false true true false ).
	self assert: r exigences last referentiel identicalTo: r.
	self assert: page tableau items size equals: 5.
	"Deleting the baseline asks first."
	page retirer: { r }.
	self assert: (self fenetresDe: EbiosRMDemandeSuppression) size equals: 1.
	(self fenetresDe: EbiosRMDemandeSuppression) do: [ :each | each delete ].
	self assert: etude referentiels size equals: 1
]

{ #category : 'private' }
EbiosRMFenetrePrincipaleTest >> colonne: unTitre de: unTableau [

	^ unTableau columns detect: [ :each | each title = unTitre ]
]

{ #category : 'private' }
EbiosRMFenetrePrincipaleTest >> saisir: unTexte dans: unTitre du: unTableau pour: unElement [
	"Type unTexte in a cell of a table, then Enter."

	(self colonne: unTitre de: unTableau) accepter: unTexte pour: unElement dans: unTableau
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testPerimetre [
	"J26: the example of the guide (p. 22-23), entered on the page of activity 1b, filtered, exported and imported (EXI_M1_04 to EXI_M1_08)."

	| page etude m vm1 vm2 bs1 bs2 html import |
	principale nouvelle.
	etude := principale session etude.
	etude journal executer: 'Mention' pendant: [ etude mention: 'Diffusion restreinte' ].
	principale aller: '1b'.
	page := principale page.
	self assert: (page onglets pages collect: [ :each | each title ]) asArray equals: #( 'Missions' 'Valeurs métier' 'Biens supports' 'Vue d''ensemble' ).
	page ajouterMissionBouton click.
	m := etude missions first.
	self assert: page missions tableau selectedItem identicalTo: m.
	self saisir: 'Identifier et fabriquer des vaccins' dans: 'Mission' de: page missions pour: m.
	page ajouterValeurBouton click.
	vm1 := etude valeursMetier first.
	self saisir: 'Recherche & développement (R&D)' dans: 'Valeur métier' de: page valeurs pour: vm1.
	self saisir: 'processus' dans: 'Nature' de: page valeurs pour: vm1.
	self saisir: 'Pharmacien' dans: 'Propriétaire' de: page valeurs pour: vm1.
	self saisir: 'm9' dans: 'Missions' de: page valeurs pour: vm1.
	self assert: page valeurs tableau aDesRefus.
	self assert: page valeurs tableau premierRefus second equals: 'Référence inconnue : m9. Références possibles : M1.'.
	self saisir: 'm1' dans: 'Missions' de: page valeurs pour: vm1.
	self assert: vm1 nature equals: 'Processus'.
	self assert: vm1 missions asArray equals: { m }.
	page ajouterValeurBouton click.
	vm2 := etude valeursMetier second.
	self saisir: 'Traçabilité et contrôle' dans: 'Valeur métier' de: page valeurs pour: vm2.
	self saisir: 'Information' dans: 'Nature' de: page valeurs pour: vm2.
	self saisir: 'Responsable qualité' dans: 'Propriétaire' de: page valeurs pour: vm2.
	self saisir: 'M1' dans: 'Missions' de: page valeurs pour: vm2.
	page ajouterBienBouton click.
	bs1 := etude biensSupports first.
	self saisir: 'Serveurs bureautiques (internes)' dans: 'Bien support' de: page biens pour: bs1.
	self saisir: 'DSI' dans: 'Propriétaire' de: page biens pour: bs1.
	self saisir: 'vm1, VM2' dans: 'Valeurs métier' de: page biens pour: bs1.
	page ajouterBienBouton click.
	bs2 := etude biensSupports second.
	self saisir: 'Systèmes de production des antigènes' dans: 'Bien support' de: page biens pour: bs2.
	self saisir: 'Laboratoires' dans: 'Propriétaire' de: page biens pour: bs2.
	self saisir: 'VM1' dans: 'Valeurs métier' de: page biens pour: bs2.
	self assert: bs1 valeursMetier asArray equals: { vm1. vm2 }.
	self assert: etude journal libelleAnnuler equals: 'Changer les valeurs métier du bien support'.
	"The computed columns and the overview."
	self assert: ((page missions colonnesVisibles detect: [ :each | each title = 'Valeurs métier' ]) texteDe: m) equals: 'VM1, VM2'.
	self assert: ((page valeurs colonnesVisibles detect: [ :each | each title = 'Biens supports' ]) texteDe: vm1) equals: 'BS1, BS2'.
	self assert: page vueEnsemble items size equals: 3.
	"Only the supporting assets of a chosen business asset (EXI_M1_08)."
	(page biens critereDe: (page biens colonnesVisibles detect: [ :each | each title = 'Valeurs métier' ])) choisirLibelle: 'VM2 Traçabilité et contrôle'.
	self assert: page biens tableau items asArray equals: { bs1 }.
	page biens effacerFiltres.
	self assert: page biens tableau items size equals: 2.
	"A hidden column is kept in the preferences."
	page biens basculer: (page biens colonnesVisibles detect: [ :each | each title = 'Description' ]).
	self assert: (EbiosRMPreferences courantes colonnesMasqueesDe: 'perimetre.biensSupports') equals: #( 'Description' ).
	"Deleting a linked business asset asks first."
	page retirer: { vm1 }.
	self assert: (self fenetresDe: EbiosRMDemandeSuppression) size equals: 1.
	(self fenetresDe: EbiosRMDemandeSuppression) do: [ :each | each delete ].
	self assert: etude valeursMetier size equals: 2.
	html := principale exportation html contenu.
	self assert: (html includesSubstring: '<td>VM1</td><td>Recherche &amp; développement (R&amp;D)</td><td>Processus</td>').
	self assert: (html includesSubstring: '<td>BS1</td><td>Serveurs bureautiques (internes)</td><td></td><td>DSI</td><td>VM1, VM2</td>').
	self assert: (html includesSubstring:
			 '<td>Identifier et fabriquer des vaccins</td><td>VM2 Traçabilité et contrôle</td><td>Information</td><td>Responsable qualité</td><td>BS1 Serveurs bureautiques (internes)</td><td>DSI</td>').
	"Import into the list of the current tab."
	page onglets selectPageIndex: 4.
	self assert: page modeleImport isNil.
	page onglets selectPageIndex: 3.
	import := EbiosRMImport
		          donnees: (EbiosRMDonneesImport csv: 'Bien support;Propriétaire;Valeurs métier' , String lf , 'Systèmes de production;DSI + Fournisseurs de matériel;VM9' , String lf
				           , 'Serveurs bureautiques (externes);Laboratoires;VM1' , String lf)
		          modele: page modeleImport.
	import analyser.
	self assert: import importer equals: 1.
	self assert: etude biensSupports last libelle equals: 'Serveurs bureautiques (externes)'.
	self assert: etude biensSupports last valeursMetier asArray equals: { vm1 }.
	self assert: page biens elements size equals: 3
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testSaisieRefuseeAvantDeFermer [
	"Decision 1 of the review of phase 2: closing the study with a refused input asks first; « Revenir à la saisie » keeps it."

	| dialogue |
	principale nouvelle.
	principale page cycleStrategique champ text: '999'; valider.
	principale fermerEtude.
	self assert: principale session notNil.
	dialogue := (self fenetresDe: EbiosRMDemandeSaisieRefusee) first model.
	self assert: (dialogue buttons collect: [ :each | each label ]) asArray equals: #( 'Revenir à la saisie' 'Abandonner la saisie' ).
	self assert: (dialogue presenter refus includesSubstring: '« 999 » : La valeur doit être comprise entre 1 et 240.').
	(dialogue buttons detect: [ :each | each label = 'Revenir à la saisie' ]) click.
	self assert: principale session notNil.
	self assert: principale page cycleStrategique champ text asString equals: '999'.
	principale quitter.
	self deny: quitte.
	dialogue := (self fenetresDe: EbiosRMDemandeSaisieRefusee) first model.
	(dialogue buttons detect: [ :each | each label = 'Abandonner la saisie' ]) click.
	self assert: quitte
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testSaisieRefuseeGardeLaPage [
	"J20: leaving the page would lose a refused input (an empty name): the window says so and stays."

	principale nouvelle.
	principale page nom text: '   '.
	principale page nom valider.
	self assert: principale page nom erreur equals: 'Ce champ est obligatoire.'.
	self assert: principale session etude nom equals: 'Nouvelle étude'.
	self dansLInterface: [ principale arbre selectPath: (principale cheminDans: #( 2 '2a' )) ].
	self assert: principale activite equals: '1a'.
	self assert: principale arbre selectedItem equals: '1a'.
	self assert: principale page nom text asString equals: '   '.
	self assert: (self fenetresDe: EbiosRMMessage) size equals: 1.
	(self fenetresDe: EbiosRMMessage) do: [ :each | each delete ].
	self appuyer: $3 dans: principale page nom adapter widget textArea.
	self assert: principale activite equals: '1a'.
	self assert: (self fenetresDe: EbiosRMMessage) size equals: 1.
	"Once the input is cancelled (Ctrl+Z), the window goes where it is asked."
	self appuyer: $z dans: principale page nom adapter widget textArea.
	self assert: principale page nom text asString equals: 'Nouvelle étude'.
	self appuyer: $3 dans: principale page nom adapter widget textArea.
	self assert: principale activite equals: '3a'
]

{ #category : 'private' }
EbiosRMFenetrePrincipaleTest >> dansLInterface: aBlock [
	"Evaluate aBlock in the process of the user interface, then let it end its cycle: what aBlock defers is done when I return. Run from the test process, the deferred actions of the window would be done at any moment by the interface (J20)."

	| fini erreur |
	fini := Semaphore new.
	self currentWorld defer: [
		[ aBlock on: Error do: [ :e | erreur := e ] ] ensure: [ self currentWorld defer: [ fini signal ] ] ].
	self deny: (fini waitTimeoutMilliseconds: 10000).
	erreur ifNotNil: [ erreur signal ]
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testImporterDansLaPage [
	"The follow-up imports nothing: the command says why."

	principale nouvelle.
	principale aller: '5d'.
	principale importer.
	self assert: (self fenetresDe: EbiosRMDemandeImport) isEmpty.
	self assert: ((self presenterDe: EbiosRMMessage) texte text asString) equals: principale page raisonSansImport
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testExporterLaPage [
	"Ctrl+E exports the current page (J23); not before the marking is chosen (§3.2)."

	| demande choix fichier html |
	principale nouvelle.
	principale page nom text: 'Biotech'; valider.
	self appuyer: $e.
	self assert: (self fenetresDe: EbiosRMDemandeExport) isEmpty.
	self assert: ((self presenterDe: EbiosRMMessage) texte text asString includesSubstring: 'mention de protection').
	(self fenetresDe: EbiosRMMessage) do: [ :each | each delete ].
	principale page mention choisirLibelle: 'Diffusion restreinte'.
	self assert: (principale exportation contenus collect: [ :each | each titre ]) asArray equals: #( 'Cadre de l''étude' 'Objectifs de l''étude'
		   'Participants (R : réalise, A : approuve, C : est consulté, I : est informé)' 'Contraintes et hypothèses' 'Planning' 'Échelle de gravité'
		   'Échelle de vraisemblance' ).
	self appuyer: $e.
	demande := self presenterDe: EbiosRMDemandeExport.
	demande apresEcriture: [ :f | fichier := f ].
	demande exporter.
	choix := self presenterDe: EbiosRMChoixFichier.
	self assert: choix nom text asString equals: 'Biotech – Activité 1a – Définir le cadre de l''étude'.
	choix valider.
	self assert: fichier equals: dossier / 'études' / 'Biotech – Activité 1a – Définir le cadre de l''étude.html'.
	html := fichier contents.
	self assert: (html includesSubstring: 'Diffusion restreinte – version 1.0').
	self assert: (html includesSubstring: '<td>Significative</td>').
	principale aller: 'versions'.
	self assert: (principale exportation contenus collect: [ :each | each titre ]) asArray equals: #( 'Synthèse des versions' )
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testTabDansUnTableau [
	"J29: the field of a new row opens with its text selected; Tab and Shift+Tab edit the next or previous editable cell, text selected, then go to the next or previous row, and from the last row to the first (W3). The keys themselves are tried by outils/recette-atelier1.sh: the cells of a table are built when it is drawn, which a test without screen does not do."

	| page participant autre tableau colonnes |
	principale nouvelle.
	page := principale page.
	tableau := page participants.
	colonnes := tableau columns.
	page ajouterParticipantBouton click.
	participant := principale session etude participants first.
	self assert: (tableau estEnEdition: participant colonne: colonnes first).
	self assert: tableau toutSelectionner.
	"A single row: before its first cell, its last one."
	self assert: (tableau editerVoisine: participant colonne: colonnes first sens: -1).
	self assert: (tableau estEnEdition: participant colonne: colonnes last).
	tableau finirEdition.
	self deny: tableau toutSelectionner.
	tableau editer: participant colonne: colonnes second.
	self deny: tableau toutSelectionner.
	self assert: (tableau editerVoisine: participant colonne: colonnes second sens: 1).
	self assert: (tableau estEnEdition: participant colonne: (colonnes at: 3)).
	self assert: tableau toutSelectionner.
	self assert: (tableau editerVoisine: participant colonne: (colonnes at: 3) sens: -1).
	self assert: (tableau estEnEdition: participant colonne: colonnes second).
	page ajouterParticipantBouton click.
	autre := principale session etude participants second.
	self assert: (tableau editerVoisine: participant colonne: colonnes last sens: 1).
	self assert: (tableau estEnEdition: autre colonne: colonnes first).
	self assert: tableau selectedItems asArray equals: { autre }.
	self assert: (tableau editerVoisine: autre colonne: colonnes last sens: 1).
	self assert: (tableau estEnEdition: participant colonne: colonnes first).
	self assert: (tableau editerVoisine: participant colonne: colonnes first sens: -1).
	self assert: (tableau estEnEdition: autre colonne: colonnes last).
	"A row that is no longer shown: the edition ends."
	self deny: (tableau editerVoisine: Object new colonne: colonnes last sens: 1).
	self deny: tableau estEnSaisie
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testSources [
	"J30: the table of the guide (p. 37 of v1.5), entered on the page of activity 2a; the categories renamed, added, deleted, exported and merged with a file (EXI_M2_01 to EXI_M2_03)."

	| page etude sr1 sr2 sr3 html import n |
	principale nouvelle.
	etude := principale session etude.
	etude journal executer: 'Mention' pendant: [ etude mention: 'Diffusion restreinte' ].
	principale aller: '2a'.
	page := principale page.
	self assert: (page onglets pages collect: [ :each | each title ]) asArray equals: #( 'Sources de risque' 'Couples SR/OV' 'Catégories de sources'
		   'Catégories d''objectifs' ).
	self assert: page categoriesSources elements size equals: 7.
	self deny: page ajouterCoupleBouton isEnabled.
	page ajouterSourceBouton click.
	sr1 := etude sourcesRisque first.
	self saisir: 'Activiste' dans: 'Source de risque' de: page sources pour: sr1.
	self saisir: 'activ' dans: 'Catégorie' de: page sources pour: sr1.
	self assert: sr1 categorie libelle equals: 'Activiste'.
	page ajouterSourceBouton click.
	sr2 := etude sourcesRisque second.
	self saisir: 'Concurrent' dans: 'Source de risque' de: page sources pour: sr2.
	self saisir: 'concurrent' dans: 'Catégorie' de: page sources pour: sr2.
	page ajouterSourceBouton click.
	sr3 := etude sourcesRisque third.
	self saisir: 'Cybercriminel' dans: 'Source de risque' de: page sources pour: sr3.
	self saisir: 'ou' dans: 'Catégorie' de: page sources pour: sr3.
	self assert: page sources tableau aDesRefus.
	self assert: (page sources tableau premierRefus second includesSubstring: 'Groupe criminel').
	self saisir: 'criminel' dans: 'Catégorie' de: page sources pour: sr3.
	self assert: sr3 categorie libelle equals: 'Groupe criminel'.
	"The couples: added to the risk origin of the selected couple, or of the filter."
	self assert: page ajouterCoupleBouton isEnabled.
	page onglets selectPageIndex: 2.
	{
		(sr1 -> #( 'Saboter la prochaine campagne nationale de vaccination' 'perturb' )).
		(sr2 -> #( 'Voler des informations en espionnant les travaux de R&D' 'vol' )).
		(sr1 -> #( 'Divulguer des informations sur les tests animaliers' 'image' )).
		(sr3 -> #( 'Menace d''altération de la composition des vaccins à des fins d''extorsion d''une rançon' 'gain' )) } do: [ :paire |
		| couple |
		page ajouterCoupleBouton click.
		couple := etude couples last.
		self assert: page couples tableau selectedItem identicalTo: couple.
		self saisir: paire key reference dans: 'Source de risque' de: page couples pour: couple.
		self saisir: paire value first dans: 'Objectif visé' de: page couples pour: couple.
		self saisir: paire value second dans: 'Catégorie d''objectif' de: page couples pour: couple ].
	self assert: (etude couples collect: [ :each | each designationCourte ]) asArray equals: #( 'SR1 / OV1' 'SR2 / OV2' 'SR1 / OV3' 'SR3 / OV4' ).
	self assert: (etude couples collect: [ :each | each categorie libelle ]) asArray equals: #( 'Perturbation de l''activité' 'Vol d''informations' 'Atteinte à l''image' 'Gain financier' ).
	self assert: ((page sources colonnesVisibles detect: [ :each | each title = 'Objectifs visés' ]) texteDe: sr1) equals: 'OV1, OV3'.
	(page couples critereDe: (page couples colonnesVisibles detect: [ :each | each title = 'Source de risque' ])) choisirLibelle: 'SR2 Concurrent'.
	self assert: page couples tableau items asArray equals: { etude couples second }.
	page ajouterCoupleBouton click.
	self assert: etude couples last source identicalTo: sr2.
	etude journal annuler.
	page couples effacerFiltres.
	self assert: etude couples size equals: 4.
	"The categories: renamed, the elements follow; deleted, the elements stay without category."
	self saisir: 'Hacktiviste' dans: 'Catégorie de source de risque' de: page categoriesSources pour: sr1 categorie.
	self assert: ((page sources colonnesVisibles detect: [ :each | each title = 'Catégorie' ]) texteDe: sr1) equals: 'Hacktiviste'.
	self assert: ((page categoriesSources colonnesVisibles detect: [ :each | each title = 'Utilisée par' ]) texteDe: sr1 categorie) equals: 'SR1'.
	page onglets selectPageIndex: 3.
	page ajouterCategorieSource.
	self assert: etude categoriesSources size equals: 8.
	self saisir: 'Fournisseur malveillant' dans: 'Catégorie de source de risque' de: page categoriesSources pour: etude categoriesSources last.
	page retirer: { etude categoriesObjectifs first }.
	self assert: (self fenetresDe: EbiosRMDemandeSuppression) size equals: 1.
	(self fenetresDe: EbiosRMDemandeSuppression) do: [ :each | each delete ].
	"Export: the table of the guide first."
	html := principale exportation html contenu.
	self assert: (html includesSubstring:
			 '<td>SR2 Concurrent</td><td>Voler des informations en espionnant les travaux de R&amp;D</td><td>SR2 / OV2</td><td>Concurrent</td><td>Vol d''informations</td>').
	self assert: (html includesSubstring: '<td>Fournisseur malveillant</td>').
	"A knowledge base of categories, merged with those of the study (EXI_M2_03)."
	import := EbiosRMImport
		          donnees: (EbiosRMDonneesImport csv: 'Catégorie de source de risque;Description' , String lf , 'Concurrent;Concurrent déloyal du secteur' , String lf
				           , 'Prestataire;Prestataire ou sous-traitant' , String lf)
		          modele: page modeleImport.
	import politique: #mettreAJour; analyser.
	n := etude categoriesSources size.
	self assert: import importer equals: 2.
	self assert: etude categoriesSources size equals: n + 1.
	self assert: sr2 categorie description equals: 'Concurrent déloyal du secteur'.
	self assert: etude categoriesSources last libelle equals: 'Prestataire'.
	"The couples are imported with their risk origin."
	page onglets selectPageIndex: 2.
	import := EbiosRMImport
		          donnees: (EbiosRMDonneesImport csv: 'Source de risque;Objectif visé;Catégorie d''objectif' , String lf , 'SR2;Saboter la chaîne de production;perturb' , String lf)
		          modele: page modeleImport.
	import analyser.
	self assert: import importer equals: 1.
	self assert: etude couples last designationCourte equals: 'SR2 / OV5'.
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testEvaluation [
	"J31: the table of the guide (p. 39 of v1.5), entered on the page of activity 2b; the relevance computed or chosen, justified, filtered and exported (EXI_M2_04 to EXI_M2_07)."

	| page etude couples html colonne |
	principale nouvelle.
	etude := principale session etude.
	etude journal executer: 'Exemple' pendant: [
		etude mention: 'Diffusion restreinte'.
		EbiosRMExempleBiotech sourcesDans: etude ].
	couples := etude couples.
	principale aller: '2b'.
	page := principale page.
	self assert: page liste elements size equals: 4.
	{ #( 'sig' 'mod' 'mod' ). #( 'imp' 'sig' 'imp' ). #( 'mod' 'faible' 'faible' ). #( 'Modérée' 'Modérée' 'Faible' ) } with: couples do: [ :cotes :c |
		self saisir: cotes first dans: 'Motivation' de: page liste pour: c.
		self saisir: cotes second dans: 'Ressources' de: page liste pour: c.
		self saisir: cotes third dans: 'Activité' de: page liste pour: c ].
	self assert: (couples collect: [ :c | c pertinence ]) asArray equals: #( 'Moyenne' 'Élevée' 'Faible' 'Faible' ).
	self assert: etude journal libelleAnnuler equals: 'Coter l''activité'.
	"The same level again is no action."
	self saisir: 'Faible' dans: 'Activité' de: page liste pour: couples last.
	self assert: etude journal libelleAnnuler equals: 'Coter l''activité'.
	self saisir: 'Le dernier rapport annuel de l''ANSSI indique une augmentation des attaques par rançongiciel.' dans: 'Justification' de: page liste pour: couples last.
	"A chosen relevance, in bold; emptying the cell gives the computation back."
	colonne := page liste colonnesVisibles detect: [ :each | each title = 'Pertinence' ].
	self saisir: 'moy' dans: 'Pertinence' de: page liste pour: couples last.
	self assert: couples last pertinence equals: 'Moyenne'.
	self assert: couples last estForce.
	self assert: (colonne displayBold value: couples last).
	self saisir: '' dans: 'Pertinence' de: page liste pour: couples last.
	self deny: couples last estForce.
	self saisir: 'tres' dans: 'Motivation' de: page liste pour: couples last.
	self assert: page liste tableau aDesRefus.
	page liste tableau annulerEditionDe: couples last colonne: (page liste colonnesVisibles detect: [ :each | each title = 'Motivation' ]).
	"Sorted by rank, filtered by level."
	self assert: ((couples asSortedCollection: [ :a :b | (colonne comparer: a avec: b) <= 0 ]) collect: [ :c | c pertinence ]) asArray
		equals: #( 'Faible' 'Faible' 'Moyenne' 'Élevée' ).
	(page liste critereDe: colonne) choisirLibelle: 'Faible'.
	self assert: page liste tableau items size equals: 2.
	page liste effacerFiltres.
	html := principale exportation html contenu.
	self assert: (html includesSubstring: '<td>Importante</td><td>Significative</td><td>Importante</td><td>Élevée</td>').
	self assert: (html includesSubstring: 'rançongiciel').
	"The assessment is imported here since J67 (EbiosRMImportPagesTest)."
	self assert: page modeleImport titre equals: 'Importer l''évaluation des couples SR/OV'
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testSelection [
	"J31: the couples kept on the page of activity 2c (EXI_M2_08): the button puts high relevance in P1 and medium in P2; a priority typed in its cell, emptied to leave the couple out; the reason of the choice; the criterion and the export by priority."

	| page etude couples html colonne |
	principale nouvelle.
	etude := principale session etude.
	etude journal executer: 'Exemple' pendant: [
		etude mention: 'Diffusion restreinte'.
		EbiosRMExempleBiotech sourcesDans: etude.
		EbiosRMExempleBiotech evaluationDans: etude ].
	couples := etude couples.
	principale aller: '2c'.
	page := principale page.
	self assert: (page resume label beginsWith: '0 couple(s) retenu(s) sur 4').
	page retenirPertinentsBouton click.
	self assert: (couples collect: [ :c | c priorite ]) asArray equals: #( 'P2' 'P1' nil nil ).
	self assert: etude journal libelleAnnuler equals: 'Retenir les couples pertinents'.
	self deny: page retenirPertinentsBouton isEnabled.
	self saisir: '4' dans: 'Priorité' de: page liste pour: couples third.
	self assert: couples third priorite equals: 'P4'.
	self assert: (page resume label beginsWith: '3 couple(s) retenu(s) sur 4').
	self saisir: 'p5' dans: 'Priorité' de: page liste pour: couples fourth.
	self assert: page liste tableau aDesRefus.
	colonne := page liste colonnesVisibles detect: [ :each | each title = 'Priorité' ].
	page liste tableau annulerEditionDe: couples fourth colonne: colonne.
	self saisir: '' dans: 'Priorité' de: page liste pour: couples third.
	self deny: couples third retenu.
	self assert: etude journal libelleAnnuler equals: 'Ne plus retenir le couple SR/OV'.
	self saisir: 'Jamais dans un laboratoire : menace moins prégnante.' dans: 'Motif du choix' de: page liste pour: couples third.
	self assert: etude journal libelleAnnuler equals: 'Motiver le choix du couple SR/OV'.
	"Sorted by priority, the couples left out last; filtered."
	self assert: ((couples asSortedCollection: [ :a :b | (colonne comparer: a avec: b) <= 0 ]) first: 2) asArray equals: { couples second. couples first }.
	(page liste critereDe: colonne) choisirLibelle: 'Non retenu'.
	self assert: page liste tableau items asArray equals: (couples last: 2).
	page liste effacerFiltres.
	html := principale exportation html contenu.
	self assert: (html includesSubstring: 'Couples SR/OV retenus').
	self assert: (html includesSubstring: '<td>P1</td><td>SR2 / OV2</td><td>SR2 Concurrent</td>').
	self assert: (html indexOfSubCollection: '<td>SR2 / OV2') < (html indexOfSubCollection: '<td>SR1 / OV1').
	self assert: (html includesSubstring: '<td>Atteinte à l''image</td><td>Jamais dans un laboratoire : menace moins prégnante.</td>')
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testCartographieDesCouples [
	"J32: the tab « Cartographie » of the page 2c (EXI_M2_09): the radar follows the couples, the vision and the filters."

	| page etude |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier2 format: EbiosRMFormatEtude new fichier: nil).
	etude := principale session etude.
	principale aller: '2c'.
	page := principale page.
	page onglets selectPageIndex: 2.
	self assert: page radar dessin notNil.
	self assert: page radar dessin radar points size equals: 4.
	self assert: page filtreCategorie items asArray equals: #( 'Toutes les catégories' 'Groupe criminel' 'Concurrent' 'Activiste' ).
	page retenusSeulement state: true.
	self assert: page radar dessin radar points size equals: 2.
	self assert: page filtreCategorie items asArray equals: #( 'Toutes les catégories' 'Concurrent' 'Activiste' ).
	page filtreCategorie selectItem: 'Activiste'.
	self assert: (page radar dessin radar pointsVisibles collect: [ :p | p libelle ]) asArray equals: #( 'OV1' ).
	"A change of the study draws again; the category chosen stays."
	etude journal executer: 'Ne plus retenir' pendant: [ etude couples second priorite: nil ].
	self assert: page filtreCategorie selectedItem equals: 'Activiste'.
	self assert: page radar dessin radar points size equals: 1.
	page vision selectIndex: 2.
	self assert: page radar dessin radar titre equals: 'Couples SR/OV, vision par objectifs visés'.
	self assert: page filtreCategorie selectedIndex equals: 1.
	etude journal executer: 'Ne plus retenir' pendant: [ etude couples first priorite: nil ].
	self assert: page radar dessin isNil.
	self assert: (page noteRadar label beginsWith: 'Aucun couple SR/OV à placer')
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testRapprochement [
	"J32: the tab « Rapprochement » of the page 2c (EXI_M2_10): one column per couple kept, by priority; a click links or unlinks; the export."

	| page etude grille colonne interruption html |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier2 format: EbiosRMFormatEtude new fichier: nil).
	etude := principale session etude.
	principale aller: '2c'.
	page := principale page.
	page onglets selectPageIndex: 3.
	grille := page grille.
	self assert: (grille columns collect: [ :c | c title ]) asArray equals: #( 'Événement redouté' 'Gravité' 'P1 SR2 / OV2 (G3 pressentie)' 'P2 SR1 / OV1 (G4 pressentie)' ).
	self assert: page controleGrille text asString equals: 'Contrôle (guide, p. 40) : événement(s) redouté(s) sans couple retenu : ER1, ER2, ER4, ER7.'.
	self assert: grille items asArray equals: etude evenementsParValeurMetier.
	interruption := etude couples first evenements first.
	colonne := grille columns third.
	colonne cliquer: interruption.
	self assert: (etude couples second evenements identityIncludes: interruption).
	self assert: etude journal libelleAnnuler equals: 'Relier le couple SR/OV à l''événement redouté'.
	self assert: grille columns third title equals: 'P1 SR2 / OV2 (G4 pressentie)'.
	html := principale exportation html contenu.
	self assert: (html includesSubstring: 'Rapprochement a priori des événements redoutés et des couples SR/OV retenus').
	self assert: (html includesSubstring: 'Couples SR/OV, vision par sources de risque').
	self assert: (html includesSubstring: '<th>P1 SR2 / OV2 (G4 pressentie)</th>').
	self assert: (html includesSubstring: 'sans couple retenu : ER1, ER2, ER4, ER7').
	etude journal executer: 'Ne plus retenir' pendant: [ etude couples do: [ :c | c priorite: nil ] ].
	self assert: grille columns size equals: 2.
	self assert: (page noteGrille label beginsWith: 'Aucun couple SR/OV retenu')
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testEcosysteme [
	"J34: the stakeholders of the guide (p. 47 of v1.5) entered on the page of activity 3a, with the references of their category; the categories of the fiche méthode n° 5, their code and nature; export and import (EXI_M3_01 to EXI_M3_04)."

	| page etude prestataire html import clients |
	principale nouvelle.
	etude := principale session etude.
	principale aller: '3a'.
	page := principale page.
	self assert: (page onglets pages collect: [ :each | each title ]) asArray equals: #( 'Parties prenantes' 'Dangerosité' 'Cartographie' 'Catégories' 'Critères et seuils' ).
	self assert: page categories elements size equals: 6.
	page ajouterPartiePrenanteBouton click.
	prestataire := etude partiesPrenantes first.
	self assert: prestataire reference equals: 'PP1'.
	self saisir: 'Prestataire informatique' dans: 'Partie prenante' de: page partiesPrenantes pour: prestataire.
	self saisir: 'presta' dans: 'Catégorie' de: page partiesPrenantes pour: prestataire.
	self assert: prestataire categorie libelle equals: 'Prestataires'.
	self assert: prestataire reference equals: 'F1'.
	self assert: etude journal libelleAnnuler equals: 'Changer la catégorie de la partie prenante'.
	self assert: ((page partiesPrenantes colonnesVisibles detect: [ :each | each title = 'Nature' ]) texteDe: prestataire) equals: 'Externe'.
	"Added from the selected stakeholder: same category."
	page ajouterPartiePrenanteBouton click.
	self assert: etude partiesPrenantes last reference equals: 'F2'.
	self saisir: 'Fournisseurs de matériel de production' dans: 'Partie prenante' de: page partiesPrenantes pour: etude partiesPrenantes last.
	"The code of a category: its stakeholders follow."
	page onglets selectPageIndex: 4.
	self saisir: 'pr' dans: 'Code' de: page categories pour: prestataire categorie.
	self assert: prestataire reference equals: 'PR1'.
	self assert: ((page categories colonnesVisibles detect: [ :each | each title = 'Utilisée par' ]) texteDe: prestataire categorie) equals: 'PR1, PR2'.
	self saisir: 'P1' dans: 'Code' de: page categories pour: prestataire categorie.
	self assert: page categories tableau aDesRefus.
	page categories tableau annulerEditionDe: prestataire categorie colonne: (page categories colonnesVisibles detect: [ :each | each title = 'Code' ]).
	etude journal annuler.
	self assert: prestataire reference equals: 'F1'.
	html := principale exportation html contenu.
	self assert: (html includesSubstring: '<td>Prestataires</td><td>F1</td><td>Prestataire informatique</td><td>Externe</td>').
	self assert: (html includesSubstring: '<td>Entités du groupe</td><td>Interne</td><td>EG</td>').
	"A knowledge base of categories, merged by name (EXI_M3_03), then stakeholders imported with their category."
	import := EbiosRMImport
		          donnees: (EbiosRMDonneesImport csv: 'Catégorie de parties prenantes;Nature;Code;Description' , String lf , 'Clients;Externe;C;Établissements, pharmacies' , String lf
				           , 'Organismes publics;Externe;OP;Régulateurs, administrations' , String lf)
		          modele: page modeleImport.
	import politique: #mettreAJour; analyser.
	self assert: import importer equals: 2.
	self assert: etude categoriesPartiesPrenantes size equals: 7.
	clients := etude categoriesPartiesPrenantes first.
	self assert: clients description equals: 'Établissements, pharmacies'.
	page onglets selectPageIndex: 1.
	import := EbiosRMImport
		          donnees: (EbiosRMDonneesImport csv: 'Partie prenante;Catégorie' , String lf , 'Pharmacies;clients' , String lf , 'Régulateurs;organismes' , String lf)
		          modele: page modeleImport.
	import analyser.
	self assert: import importer equals: 2.
	self assert: (etude partiesPrenantes collect: [ :p | p reference ]) asArray equals: #( 'F1' 'F2' 'C1' 'OP1' ).
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testDangerosite [
	"J35: the grid of the fiche méthode n° 5 on the page of activity 3a: levels typed in the cells, the dangerousness computed, forced (in bold) and given back to the computation, the zone; the weights, the thresholds and the metrics (EXI_M3_06 to EXI_M3_12, EXI_M3_15)."

	| page etude f3 colonne html |
	principale nouvelle.
	etude := principale session etude.
	principale aller: '3a'.
	page := principale page.
	page ajouterPartiePrenanteBouton click.
	f3 := etude partiesPrenantes first.
	self saisir: 'Prestataire informatique' dans: 'Partie prenante' de: page partiesPrenantes pour: f3.
	page onglets selectPageIndex: 2.
	colonne := [ :titre | page dangerosite colonnesVisibles detect: [ :each | each title = titre ] ].
	self assert: ((colonne value: 'Dangerosité') texteDe: f3) equals: ''.
	#( 'Dépendance' '3' 'Pénétration' '4' 'Maturité cyber' '2' 'Confiance' '2' ) pairsDo: [ :titre :niveau |
		self saisir: niveau dans: titre de: page dangerosite pour: f3 ].
	self assert: (etude dangerositeDe: f3) equals: 3.
	self assert: ((colonne value: 'Zone') texteDe: f3) equals: 'Danger'.
	self assert: etude journal libelleAnnuler equals: 'Coter le critère « Confiance »'.
	"Forced, then given back to the computation."
	self saisir: '1,5' dans: 'Dangerosité' de: page dangerosite pour: f3.
	self assert: f3 estForcee.
	self assert: ((colonne value: 'Dangerosité') texteDe: f3) equals: '1,5'.
	self assert: ((colonne value: 'Zone') texteDe: f3) equals: 'Contrôle'.
	self saisir: '' dans: 'Dangerosité' de: page dangerosite pour: f3.
	self deny: f3 estForcee.
	self saisir: 'pas bon' dans: 'Dangerosité' de: page dangerosite pour: f3.
	self assert: page dangerosite tableau aDesRefus.
	page dangerosite tableau annulerEditionDe: f3 colonne: (colonne value: 'Dangerosité').
	self saisir: 'Accès administrateur aux annuaires' dans: 'Justification' de: page dangerosite pour: f3.
	"The weight of trust: 0 takes it out of the formula."
	page onglets selectPageIndex: 5.
	(page criteres columns detect: [ :each | each title = 'Poids' ]) accepter: '0' pour: (etude critereDangerosite: 'confiance') dans: page criteres.
	self assert: (etude dangerositeDe: f3) equals: 6.
	self assert: (page aideDangerosite label includesSubstring: '(Dépendance × Pénétration) / (Maturité cyber)').
	etude journal annuler.
	"The thresholds: watch < control < danger."
	(page seuils first) champ text: '3,5'; valider.
	self assert: etude seuilsDangerosite equals: #( 3.5 0.9 0.2 ).
	self assert: ((colonne value: 'Zone') texteDe: f3) equals: 'Contrôle'.
	(page seuils third) champ text: '5'; valider.
	self assert: (self fenetresDe: EbiosRMMessage) size equals: 1.
	(self fenetresDe: EbiosRMMessage) do: [ :each | each delete ].
	self assert: etude seuilsDangerosite equals: #( 3.5 0.9 0.2 ).
	html := principale exportation html contenu.
	self assert: (html includesSubstring: '<td>PP1</td><td>Prestataire informatique</td><td>3</td><td>4</td><td>2</td><td>2</td><td>3</td><td>Contrôle</td><td></td><td>Accès administrateur aux annuaires</td>').
	self assert: (html includesSubstring: '<td>Seuil de danger</td><td>3,5</td>').
	self assert: (html includesSubstring: 'Métrique du critère « Dépendance »').
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testCartographieDangerosite [
	"J36: the map of the example of the guide on the page of activity 3a; critical stakeholders retained by a click on the grid, on the radar, or by the zones; filters; export (EXI_M3_13, EXI_M3_14, EXI_M3_17)."

	| page etude p1 point html |
	etude := EbiosRMExempleBiotech atelier3a.
	principale adopter: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '3a'.
	page := principale page.
	page onglets selectPageIndex: 3.
	self assert: page radar dessin radar points size equals: 9.
	p1 := etude partiesPrenantes detect: [ :p | p reference = 'P1' ].
	"The grid: a click on the box."
	((page dangerosite colonnesVisibles detect: [ :each | each title = 'Critique' ]) cliquer: p1).
	self assert: p1 estCritique.
	self assert: etude journal libelleAnnuler equals: 'Retenir la partie prenante comme critique'.
	self assert: (page radar dessin radar points detect: [ :each | each objet == p1 ]) critique.
	"The radar: a click on a point."
	point := page radar dessin radar points detect: [ :each | each objet == p1 ].
	page radar dessin dessinerDans: RSCanvas new.
	(page radar dessin disqueDe: point) announce: (RSMouseClick new
			 shape: (page radar dessin disqueDe: point);
			 yourself).
	self deny: p1 estCritique.
	page retenirDangereusesBouton click.
	self assert: (etude partiesPrenantesCritiques collect: [ :p | p reference ]) asArray equals: #( 'P1' 'P3' 'F1' 'F2' 'F3' ).
	etude journal annuler.
	"Filters."
	page critiquesSeulement state: true.
	self assert: (page radar dessin radar points collect: [ :each | each libelle ]) asArray equals: #( 'P3' 'F2' 'F3' ).
	self assert: page filtreCategorie items asArray equals: #( 'Toutes les catégories' 'Partenaires' 'Prestataires' ).
	page filtreCategorie selectItem: 'Prestataires'.
	self assert: (page radar dessin radar secteursVisibles collect: [ :s | s libelle ]) asArray equals: #( 'Prestataires' ).
	page critiquesSeulement state: false.
	page filtreNature selectIndex: 3.
	self assert: page radar dessin isNil.
	self assert: (page noteRadar label includesSubstring: 'Aucune partie prenante').
	page filtreNature selectIndex: 1.
	html := principale exportation html contenu.
	self assert: (html includesSubstring: '<td>F3</td><td>Prestataire informatique</td><td>3</td><td>4</td><td>2</td><td>2</td><td>3</td><td>Danger</td><td>Oui</td>').
	self assert: (principale exportation contenus anySatisfy: [ :c | c titre = 'Cartographie de dangerosité initiale' ])
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testScenariosStrategiques [
	"J37: a scenario of the guide (p. 50) entered on the page of activity 3b: its couple, its paths and their events; a path moved to another scenario; the gaps with activity 2c; the export (EXI_M3_18, EXI_M3_19)."

	| page etude ss1 ss2 ca1 ca2 html colonneChemin |
	etude := EbiosRMExempleBiotech atelier3a.
	principale adopter: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '3b'.
	page := principale page.
	self assert: (page onglets pages collect: [ :each | each title ]) asArray equals: #( 'Scénarios' 'Chemins d''attaque' 'Graphe' ).
	page ajouterScenarioBouton click.
	ss1 := etude scenariosStrategiques first.
	self assert: ss1 reference equals: 'SS1'.
	self saisir: 'Vol des travaux de R&D par un concurrent' dans: 'Scénario stratégique' de: page scenarios pour: ss1.
	self saisir: 'OV3' dans: 'Couple SR/OV' de: page scenarios pour: ss1.
	self assert: page scenarios tableau aDesRefus.
	self assert: (page scenarios tableau premierRefus second includesSubstring: 'OV1, OV2').
	page scenarios tableau annulerEditionDe: ss1 colonne: (page scenarios colonnesVisibles detect: [ :each | each title = 'Couple SR/OV' ]).
	self saisir: 'SR2 / OV2' dans: 'Couple SR/OV' de: page scenarios pour: ss1.
	self assert: ss1 couple identicalTo: etude couples second.
	"The paths and their events."
	page onglets selectPageIndex: 2.
	page ajouterCheminBouton click.
	ca1 := ss1 chemins first.
	self assert: page chemins tableau selectedItem identicalTo: ca1.
	self saisir: 'Canal d''exfiltration par le laboratoire' dans: 'Chemin d''attaque' de: page chemins pour: ca1.
	page ajouterEvenementBouton click.
	colonneChemin := [ :titre | page evenements columns detect: [ :each | each title = titre ] ].
	(colonneChemin value: 'Événement') accepter: 'Canal d''exfiltration sur le SI du laboratoire' pour: ca1 evenements first dans: page evenements.
	(colonneChemin value: 'Partie prenante') accepter: 'p3' pour: ca1 evenements first dans: page evenements.
	page evenements selectItem: ca1 evenements first.
	page ajouterEvenementBouton click.
	(colonneChemin value: 'Événement redouté') accepter: 'ER3' pour: ca1 evenements last dans: page evenements.
	self assert: ca1 suite equals: 'P3 → ER3'.
	self assert: ((colonneChemin value: 'Valeur métier') texteDe: ca1 evenements last) equals: 'VM1'.
	"An event inserted after the selected one; moved."
	page evenements selectItem: ca1 evenements first.
	page ajouterEvenementBouton click.
	(colonneChemin value: 'Partie prenante') accepter: 'F3' pour: (ca1 evenements at: 2) dans: page evenements.
	self assert: ca1 suite equals: 'P3 → F3 → ER3'.
	page evenements selectItem: (ca1 evenements at: 2).
	page deplacerEvenement: -1.
	self assert: ca1 suite equals: 'F3 → P3 → ER3'.
	etude journal annuler; annuler; annuler.
	self assert: ca1 suite equals: 'P3 → ER3'.
	"The gaps with activity 2c: ER5 is linked a priori to SR2 / OV2."
	self assert: (page controle text asString includesSubstring: 'SR2 / OV2 : lié a priori à ER5').
	"A second scenario; the path moved to it by its cell."
	page onglets selectPageIndex: 1.
	page ajouterScenarioBouton click.
	ss2 := etude scenariosStrategiques second.
	page onglets selectPageIndex: 2.
	self saisir: 'SS2' dans: 'Scénario' de: page chemins pour: ca1.
	self assert: ss2 chemins asArray equals: { ca1 }.
	self assert: ss1 chemins isEmpty.
	self assert: (page controle text asString includesSubstring: 'SS2 : sans couple SR/OV').
	etude journal annuler.
	ca2 := page ajouterCheminBouton click; yourself.
	self assert: ss1 chemins size equals: 2.
	html := principale exportation html contenu.
	self assert: (html includesSubstring: '<td>SS1 Vol des travaux de R&amp;D par un concurrent</td><td>SR2 Concurrent</td>').
	self assert: (html includesSubstring: '<td>P3 Laboratoires</td><td></td>').
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testGraviteDesScenarios [
	"J38: the example of the guide (p. 52) on the page of activity 3b: severity and likelihood in the list, forced with a justification in the fields of the selected scenario; the graph; the export (EXI_M3_16, EXI_M3_21 to EXI_M3_23)."

	| page etude ss1 colonne html |
	etude := EbiosRMExempleBiotech atelier3b.
	principale adopter: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '3b'.
	page := principale page.
	ss1 := etude scenariosStrategiques first.
	colonne := [ :titre | page scenarios colonnesVisibles detect: [ :each | each title = titre ] ].
	self assert: ((colonne value: 'Gravité') texteDe: ss1) equals: 'G3'.
	self assert: ((colonne value: 'Gravité') texteDe: etude scenariosStrategiques second) equals: 'G4'.
	self assert: ((colonne value: 'Vraisemblance') texteDe: ss1) equals: 'V3'.
	"Forced in the field of the selected scenario."
	page scenarios tableau selectItems: { ss1 }.
	self assert: page gravite element identicalTo: ss1.
	page gravite choisir: ((etude echelleDe: 'gravite') niveau: 4).
	self assert: (ss1 evaluation: #gravite) estForcee.
	page gravite justification text: 'Données de santé'; valider.
	self assert: (ss1 evaluation: #gravite) justification equals: 'Données de santé'.
	self assert: ((colonne value: 'Gravité') texteDe: ss1) equals: 'G4 (forcée)'.
	"Filter on the severity."
	(page scenarios critereDe: (colonne value: 'Gravité')) choisirLibelle: 'G4'.
	self assert: page scenarios tableau items size equals: 2.
	page scenarios effacerFiltres.
	"The graph."
	page onglets selectPageIndex: 3.
	self assert: page choixGraphe choix identicalTo: ss1.
	self assert: page graphe dessin notNil.
	page choixGraphe choix: etude scenariosStrategiques second.
	self assert: (page noteGraphe label includesSubstring: 'G4 Critique').
	html := principale exportation html contenu.
	self assert: (html includesSubstring: '<td>G4 Critique (forcée : Données de santé)</td><td>V3 Très vraisemblable</td>').
	self assert: (principale exportation contenus anySatisfy: [ :c | c titre = 'Scénario stratégique SS2 Perturbation de la production ou de la distribution des vaccins' ]).
	etude journal annuler; annuler.
	self assert: ((colonne value: 'Gravité') texteDe: ss1) equals: 'G3'
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testMesuresEcosysteme [
	"J39: a measure of the guide (p. 54) entered on the page of activity 3c, its target level, the residual dangerousness and its map, with the same thresholds; the export (EXI_M3_24 to EXI_M3_28)."

	| page etude f2 mesure penetration colonne html |
	etude := EbiosRMExempleBiotech atelier3b.
	principale adopter: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '3c'.
	page := principale page.
	self assert: (page onglets pages collect: [ :each | each title ]) asArray equals: #( 'Mesures' 'Niveaux cibles' 'Cartographie' ).
	f2 := etude partiesPrenantes detect: [ :p | p reference = 'F2' ].
	page ajouterMesureBouton click.
	mesure := etude mesuresEcosysteme first.
	self assert: mesure reference equals: 'ME1'.
	self saisir: 'Réduire le risque de piégeage des équipements de maintenance' dans: 'Mesure de sécurité' de: page mesures pour: mesure.
	self saisir: 'f2' dans: 'Partie prenante' de: page mesures pour: mesure.
	self saisir: 'CA4' dans: 'Chemins d''attaque' de: page mesures pour: mesure.
	self assert: mesure partiePrenante identicalTo: f2.
	self assert: (mesure chemins collect: [ :c | c reference ]) asArray equals: #( 'CA4' ).
	"The target level: penetration 3 → 2."
	page onglets selectPageIndex: 2.
	penetration := etude critereDangerosite: 'penetration'.
	colonne := [ :titre | page cibles colonnesVisibles detect: [ :each | each title = titre ] ].
	self saisir: '2' dans: 'Pénétration' de: page cibles pour: f2.
	self assert: (f2 ciblePour: penetration) identicalTo: (penetration niveau: 2).
	self assert: ((colonne value: 'Pénétration') texteDe: f2) equals: '3 → 2'.
	self assert: ((colonne value: 'Résiduelle') texteDe: f2) equals: '1,33'.
	self assert: ((colonne value: 'Initiale') texteDe: f2) equals: '2'.
	self assert: ((colonne value: 'Mesures') texteDe: f2) equals: 'ME1'.
	self saisir: '3' dans: 'Pénétration' de: page cibles pour: f2.
	self deny: f2 aDesCibles.
	etude journal annuler.
	self assert: f2 aDesCibles.
	"The residual map: same thresholds; the initial one on demand."
	page onglets selectPageIndex: 3.
	self assert: page radar dessin radar titre equals: 'Cartographie de dangerosité résiduelle'.
	self assert: (page radar dessin radar points detect: [ :p | p objet == f2 ]) valeur equals: 4 / 3.
	page vue selectIndex: 2.
	self assert: page radar dessin radar titre equals: 'Cartographie de dangerosité initiale'.
	self assert: (page radar dessin radar points detect: [ :p | p objet == f2 ]) valeur equals: 2.
	self assert: page radar dessin radar echelle danger equals: 2.5.
	html := principale exportation html contenu.
	self assert: (html includesSubstring: '<td>F2 Fournisseurs de matériel de production</td><td>CA4 Arrêt de la production industrielle</td><td>ME1 Réduire le risque de piégeage des équipements de maintenance</td><td>Pénétration 3 → 2</td><td>2</td><td>1,33</td>').
	self assert: (principale exportation contenus anySatisfy: [ :c | c titre = 'Cartographie de dangerosité résiduelle' ]).
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testBaseActionsElementaires [
	"J41: the base of a new study, page 4a; an action added and its phase set; the CSV of the tab exported, changed, imported back without duplicates (EXI_M4_03, EXI_M4_04)."

	| page etude action colonne fichier import texte |
	principale nouvelle.
	principale aller: '4a'.
	page := principale page.
	etude := principale session etude.
	self assert: (page onglets pages collect: [ :each | each title ]) asArray equals: #( 'Scénarios' 'Actions des scénarios' 'Modes opératoires' 'Actions élémentaires' 'Catégories' 'Phases' ).
	self assert: page modeleImport isNil.
	page onglets selectPageIndex: 4.
	self assert: page actions elements size equals: 26.
	page ajouterActionBouton click.
	action := etude actionsElementaires last.
	self assert: action reference equals: 'AE27'.
	colonne := [ :titre | page actions colonnesVisibles detect: [ :each | each title = titre ] ].
	(colonne value: 'Action élémentaire') accepter: 'Vol d''un ordinateur portable' pour: action dans: page actions tableau.
	(colonne value: 'Catégorie') accepter: 'sur place' pour: action dans: page actions tableau.
	self assert: action phase libelle equals: 'Rentrer'.
	(colonne value: 'Phase') accepter: 'connaître' pour: action dans: page actions tableau.
	self assert: action phasePropre libelle equals: 'Connaître'.
	self assert: ((colonne value: 'Phase') displayBold value: action).
	"Export of the tab, one change, import back: merged by name."
	fichier := FileSystem memory root / 'actions.csv'.
	(EbiosRMExportation titre: 'Essai' mention: 'Diffusion restreinte' version: '1.0') ecrireCsv: (page actions contenuExport: 'Actions élémentaires') dans: fichier.
	texte := fichier contents copyReplaceAll: 'Vol d''un ordinateur portable;Intrusion sur place;Connaître;' with: 'Vol d''un ordinateur portable;Intrusion sur place;Rentrer;Exemple du guide'.
	import := EbiosRMImport donnees: (EbiosRMDonneesImport csv: texte) modele: page modeleImport.
	import politique: #mettreAJour.
	import analyser.
	self assert: import erreurs isEmpty.
	self assert: import lignesAImporter size equals: 1.
	import importer.
	self assert: etude actionsElementaires size equals: 27.
	self assert: action phasePropre isNil.
	self assert: action description equals: 'Exemple du guide'.
	etude journal annuler.
	self assert: action phasePropre libelle equals: 'Connaître'.
	"The base: nothing to add, then the action deleted comes back."
	page ajouterBaseBouton click.
	(self fenetresDe: EbiosRMMessage) do: [ :each | each delete ].
	self assert: etude actionsElementaires size equals: 27.
	(etude suppressionDe: { etude actionsElementaires first }) executer.
	page ajouterBaseBouton click.
	(self fenetresDe: EbiosRMMessage) do: [ :each | each delete ].
	self assert: etude actionsElementaires last libelle equals: 'Recherche dans les sources ouvertes'.
	"A phase after the one selected."
	page onglets selectPageIndex: 6.
	page phases tableau selectItems: { etude phasesAttaque second }.
	page ajouterPhaseBouton click.
	self assert: (etude phasesAttaque collect: [ :p | p libelle ]) asArray equals: #( 'Connaître' 'Rentrer' 'Nouvelle phase' 'Trouver' 'Exploiter' ).
	self assert: principale exportation contenus size equals: 6
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testScenariosOperationnels [
	"J42: the example of the guide (p. 63) on page 4a; an operational scenario added on CA2, an action chosen in the base, a cycle refused and kept in its cell, an operating mode; the control (EXI_M4_01, EXI_M4_05)."

	| page etude scenario colonne action deux mode |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier4a format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '4a'.
	page := principale page.
	etude := principale session etude.
	self assert: page scenarios elements size equals: 1.
	self assert: page scenarioChoisi identicalTo: etude scenariosOperationnels first.
	self assert: page etapes items size equals: 12.
	self assert: (page graphe dessin graphe noeuds size) equals: 13.
	self assert: page modes items size equals: 3.
	self assert: (page controle text asString includesSubstring: 'SO1 : actions 1, 2 sans bien support.').
	self assert: (page controle text asString includesSubstring: 'SS2 : aucun scénario opérationnel.').
	"A new scenario, on a path: its strategic scenario follows."
	page ajouterScenarioBouton click.
	scenario := etude scenariosOperationnels last.
	self assert: scenario reference equals: 'SO2'.
	self assert: page scenarioChoisi identicalTo: scenario.
	colonne := [ :liste :titre | liste colonnesVisibles detect: [ :each | each title = titre ] ].
	(colonne value: page scenarios value: 'Chemin d''attaque') accepter: 'ca4' pour: scenario dans: page scenarios tableau.
	self assert: scenario chemin reference equals: 'CA4'.
	self assert: scenario scenarioStrategique reference equals: 'SS2'.
	self assert: scenario objectif reference equals: 'OV1'.
	"Two actions; the elementary action gives the name and the phase."
	page onglets selectPageIndex: 2.
	self assert: page choixEtapes choix identicalTo: scenario.
	page ajouterEtapeBouton click.
	action := scenario actions first.
	colonne := [ :titre | page etapes columns detect: [ :each | each title = titre ] ].
	(colonne value: 'Action élémentaire') accepter: 'AE12' pour: action dans: page etapes.
	self assert: action libelle equals: 'Branchement d''un matériel sur le réseau'.
	self assert: action phase libelle equals: 'Rentrer'.
	(colonne value: 'Bien support') accepter: 'bs4' pour: action dans: page etapes.
	self assert: action bienSupport libelle equals: 'Systèmes de production'.
	page etapes selectItem: action.
	page ajouterEtapeBouton click.
	deux := scenario actions second.
	(colonne value: 'Action') accepter: 'Arrêt de la ligne de production' pour: deux dans: page etapes.
	(colonne value: 'Phase') accepter: 'exploiter' pour: deux dans: page etapes.
	(colonne value: 'Précédée de') accepter: '1' pour: deux dans: page etapes.
	self assert: deux predecesseurs equals: { action }.
	(colonne value: 'Vers l''objectif') accepter: 'oui' pour: deux dans: page etapes.
	self assert: scenario versObjectif equals: { deux }.
	self deny: ((colonne value: 'Opérateur') estModifiablePour: deux).
	self assert: (page graphe dessin graphe arcs size) equals: 2.
	"A cycle is refused; the text stays in its cell."
	self deny: ((colonne value: 'Précédée de') accepter: '2' pour: action dans: page etapes).
	self assert: action predecesseurs isEmpty.
	self assert: ((page etapes refusDe: action colonne: (colonne value: 'Précédée de')) second includesSubstring: 'boucle').
	self deny: ((colonne value: 'Précédée de') accepter: '7' pour: action dans: page etapes).
	"Down, then an operating mode."
	page etapes selectItem: action.
	page descendreBouton click.
	self assert: scenario actions equals: { deux. action }.
	self assert: deux predecesseurs equals: { action }.
	page onglets selectPageIndex: 3.
	page ajouterModeBouton click.
	mode := scenario modes first.
	(page modes columns detect: [ :each | each title = 'Actions' ]) accepter: '2, 1' pour: mode dans: page modes.
	self assert: mode actions equals: { deux. action }.
	self assert: (page controle text asString includesSubstring: 'SO2 : action 1 sans bien support.').
	self deny: (page controle text asString includesSubstring: 'SS2 : aucun').
	"Deleting an action takes it out of the links and of the mode."
	(etude suppressionDe: { action }) executer.
	self assert: deux predecesseurs isEmpty.
	self assert: mode actions equals: { deux }.
	self assert: principale exportation contenus size equals: 8.
	self assert: (principale exportation contenus second lignes collect: [ :l | l third ]) size equals: 13
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testCotation [
	"J44: page 4b with the example of the fiche méthode n° 8; the three methods show their own ratings and lose none; help for the selected action; grids and base changed, exported, imported back (EXI_M4_07 to EXI_M4_13, EXI_M4_15)."

	| page etude scenario un colonne choisir cotes importer import niveau element texte |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier4b format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '4b'.
	page := principale page.
	etude := principale session etude.
	scenario := etude scenariosOperationnels first.
	un := scenario actions first.
	colonne := [ :table :titre | table columns detect: [ :each | each title = titre ] ].
	choisir := [ :code | page choixMethode choisirLibelle: (EbiosRMEtude methodesVraisemblance detect: [ :paire | paire key = code ]) value ].
	self assert: page cotes items size equals: 12.
	self assert: (page controle label includesSubstring: 'Toutes les actions sont cotées').
	self assert: (page cotes columns noneSatisfy: [ :c | c title = 'Difficulté technique' ]).
	(colonne value: page cotes value: 'Probabilité de succès') accepter: 'quasi' pour: un dans: page cotes.
	self assert: un probabilite texte equals: 'Pr4'.
	self deny: ((colonne value: page cotes value: 'Probabilité de succès') accepter: '7' pour: un dans: page cotes).
	page cotes selectItem: (scenario actionNumero: 4).
	self assert: (page aide text asString includesSubstring: 'Filtrage des messages').
	self deny: (page aide text asString includesSubstring: 'Climat de travail').
	cotes := scenario actions collect: [ :a | { a probabilite. a difficulte } ].
	"Express, then advanced, then back."
	choisir value: 'expresse'.
	self assert: etude methodeVraisemblance equals: 'expresse'.
	self assert: page directes items size equals: 4.
	self assert: (page controle label includesSubstring: 'À coter : SO1').
	(colonne value: page directes value: 'Vraisemblance') accepter: 'v3' pour: scenario dans: page directes.
	(colonne value: page directes value: 'Vraisemblance') accepter: '2' pour: scenario modes first dans: page directes.
	self assert: principale exportation contenus second lignes first third equals: 'V3 Très vraisemblable'.
	choisir value: 'avancee'.
	self assert: ((colonne value: page cotes value: 'Difficulté technique') texteDe: un) equals: 'Diff1 Faible'.
	(colonne value: page cotes value: 'Difficulté technique') accepter: '' pour: un dans: page cotes.
	self assert: (page controle label includesSubstring: 'À coter : SO1, actions 1').
	etude journal annuler.
	choisir value: 'standard'.
	"Shown again, a table keeps its alternate colours."
	self assert: (page cotes adapter widget container instVarNamed: #rowColors) asSet size equals: 2.
	self assert: (scenario actions collect: [ :a | { a probabilite. a difficulte } ]) equals: cotes.
	self assert: scenario vraisemblanceDirecte texte equals: 'V3'.
	self assert: scenario modes first vraisemblanceDirecte texte equals: 'V2'.
	"A grid: threshold and title, then its CSV with a fifth level."
	self assert: page modeleImport titre equals: 'Importer dans l''activité 4b'.
	importer := [ :csv |
	            import := EbiosRMImport donnees: (EbiosRMDonneesImport csv: csv) modele: page modeleImport.
	            import politique: #mettreAJour.
	            import analyser ].
	page onglets selectPageIndex: 4.
	page grilles choixEchelle choisirLibelle: 'Probabilité de succès'.
	niveau := (etude grilleCotation: 'probabilite') niveau: 3.
	(colonne value: page grilles tableau value: 'Seuil (%)') accepter: '62,5' pour: niveau dans: page grilles tableau.
	self assert: niveau seuil equals: 62.5.
	texte := String lf join: #( 'Niveau;Intitulé;Description;Seuil (%)' 'Pr3;Élevée;Probabilité de succès élevée;60' 'Pr5;Certaine;Succès certain;99' ).
	importer value: texte.
	self assert: import erreurs isEmpty.
	self assert: import lignesAImporter size equals: 2.
	import importer.
	self assert: niveau libelle equals: 'Élevée'.
	self assert: (etude grilleCotation: 'probabilite') niveaux last texte equals: 'Pr5'.
	self assert: (page controle label includesSubstring: 'autant de niveaux').
	importer value: texte.
	self assert: import lignesAImporter isEmpty.
	importer value: 'Niveau;Intitulé' , String lf , 'Pr9;Trop haut'.
	self assert: import lignesAImporter isEmpty.
	self assert: (import messages first includesSubstring: 'Niveau attendu : Pr1 à Pr6').
	"The knowledge base: an element added, two categories, imported back without duplicate."
	page onglets selectPageIndex: 6.
	page ajouterElementBouton click.
	element := etude elementsCotation last.
	(page elements colonnesVisibles detect: [ :c | c title = 'Catégories d''actions' ]) accepter: 'exploration ; complicité' pour: element dans: page elements tableau.
	self assert: element categories size equals: 2.
	texte := 'Élément;Catégories d''actions;Description' , String lf , 'Nouvel élément;Exploration du système;Un exemple'.
	importer value: texte.
	import importer.
	self assert: etude elementsCotation last identicalTo: element.
	self assert: element categories size equals: 1.
	self assert: element description equals: 'Un exemple'.
	page ajouterBaseBouton click.
	(self fenetresDe: EbiosRMMessage) do: [ :each | each delete ].
	self assert: etude elementsCotation last identicalTo: element.
	"Without the grid of the difficulties nor the crossing, which the standard method does not read (J56)."
	self assert: principale exportation contenus size equals: 9
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testVraisemblance [
	"J45: the likelihood of the example of the fiche méthode n° 8 on page 4b, V3 then V2; the other computation, a cell of the grid changed and given back, a forced value, a missing rating (EXI_M4_14, EXI_M4_16); the indices on the graph of page 4a."

	| page etude scenario colonne cellule p3 noeuds |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier4b format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '4b'.
	page := principale page.
	etude := principale session etude.
	scenario := etude scenariosOperationnels first.
	colonne := [ :table :titre | table columns detect: [ :each | each title = titre ] ].
	page onglets selectPageIndex: 2.
	self assert: page scenarioResultat identicalTo: scenario.
	self assert: ((colonne value: page resultats value: 'Vraisemblance') texteDe: scenario) equals: 'V3'.
	self assert: ((colonne value: page resultats value: 'Difficulté technique') texteDe: scenario) equals: ''.
	self assert: page controleCalcul text asString equals: 'Contrôle : rien à signaler.'.
	etude changerMethodeVraisemblance: 'avancee'.
	self assert: ((colonne value: page resultats value: 'Vraisemblance') texteDe: scenario) equals: 'V2'.
	self assert: ((colonne value: page resultats value: 'Difficulté technique') texteDe: scenario) equals: 'Diff2 Moyenne'.
	self assert: (page voies items collect: [ :v | (colonne value: page voies value: 'Vraisemblance') texteDe: v ]) asArray equals: #( 'V2 Vraisemblable' 'V2 Vraisemblable' 'V2 Vraisemblable' ).
	page choixAlgorithme choisirLibelle: EbiosRMEtude algorithmesVraisemblance second value.
	self assert: scenario vraisemblance texte equals: 'V3'.
	etude journal annuler.
	"The critical points (J46, EXI_M4_17)."
	page onglets selectPageIndex: 3.
	self assert: (page textePoints text asString includesSubstring: 'Moindre effort : 3. Clé USB').
	self assert: (page textePoints text asString includesSubstring: 'Actions les plus critiques : 4, 5, 11').
	self assert: (page graphe dessin graphe arcs count: [ :a | page graphe dessin graphe surLeChemin: a ]) equals: 3.
	"The grid."
	page onglets selectPageIndex: 5.
	p3 := (etude grilleCotation: 'probabilite') niveau: 3.
	cellule := colonne value: page croisement value: 'Diff3 Élevée'.
	self assert: (cellule texteDe: p3) equals: 'V2 Vraisemblable'.
	cellule accepter: 'v4' pour: p3 dans: page croisement.
	self assert: (cellule displayBold value: p3).
	self assert: scenario vraisemblance texte equals: 'V4'.
	cellule accepter: '' pour: p3 dans: page croisement.
	self assert: scenario vraisemblance texte equals: 'V2'.
	(etude grilleCotation: 'difficulte') ajouterNiveau: 'Extrême'.
	self assert: page croisement columns size equals: 6.
	etude journal annuler.
	self assert: page croisement columns size equals: 5.
	"Forced, then back; a missing rating."
	page vraisemblance choisir: ((etude echelleDe: 'vraisemblance') niveau: 3).
	scenario justifier: #vraisemblance par: 'Source très déterminée'.
	self assert: (page controleCalcul text asString includesSubstring: 'forcée à V3 ; le calcul donne V2').
	self assert: principale exportation contenus third lignes first last equals: 'V3 Très vraisemblable (forcée : Source très déterminée)'.
	scenario revenirAuCalcul: #vraisemblance.
	self deny: page retirerNiveauBouton isEnabled.
	etude journal executer: 'Vider' pendant: [ (scenario actionNumero: 10) difficulte: nil ].
	self assert: scenario vraisemblance isNil.
	self assert: (page controleCalcul text asString includesSubstring: 'à coter, actions 10').
	etude journal annuler.
	"The graph of page 4a: ratings and indices, as the computation."
	principale aller: '4a'.
	noeuds := principale page graphe dessin graphe noeuds.
	self assert: noeuds last probabiliteCumulee equals: scenario calcul probabilite.
	self assert: noeuds last difficulteCumulee equals: scenario calcul difficulte.
	self assert: (principale page graphe dessin piedDe: (noeuds at: 12)) equals: 'Pr 3 (3) · Diff 3 (3)'.
	etude changerMethodeVraisemblance: 'standard'.
	self assert: (principale page graphe dessin piedDe: principale page graphe dessin graphe noeuds last) equals: 'Pr globale 3'.
	etude changerMethodeVraisemblance: 'expresse'.
	self assert: (principale page graphe dessin piedDe: principale page graphe dessin graphe noeuds last) isNil
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testSyntheseVraisemblance [
	"J47: the table of the guide (v1.5, p. 67), the threshold, the operating modes, and an export that follows and says so (EXI_M4_18)."

	| page etude colonne textes export |
	etude := EbiosRMExempleBiotech atelier4.
	principale adopter: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '4b'.
	page := principale page.
	page onglets selectPageIndex: 7.
	colonne := [ :titre | page synthese colonnesVisibles detect: [ :c | c title = titre ] ].
	textes := [ :titre | (page synthese tableau items collect: [ :x | (colonne value: titre) texteDe: x ]) asArray ].
	self assert: (textes value: 'Vraisemblance globale') equals: #( 'V3 Très vraisemblable' 'V2 Vraisemblable' 'V4 Quasi certain' 'V2 Vraisemblable' 'V1 Peu vraisemblable' ).
	self assert: (textes value: 'Chemin d''attaque stratégique') first equals: 'CA1 Canal d''exfiltration direct sur le SI de la R&D'.
	self assert: (textes value: 'Gravité') first equals: (etude scenariosStrategiques first gravite texte , ' ' , etude scenariosStrategiques first gravite libelle).
	export := [ principale exportation contenus first ].
	self assert: export value note isNil.
	self assert: export value lignes size equals: 5.
	"The threshold."
	page seuil choisirLibelle: 'V3 – Très vraisemblable'.
	self assert: (page synthese tableau items collect: [ :s | s reference ]) asArray equals: #( 'SO1' 'SO3' ).
	self assert: export value lignes size equals: 2.
	self assert: export value note equals: 'vraisemblance V3 ou plus : 2 sur 5 scénarios'.
	"With the operating modes, by the standard method; the other scenarios have no likelihood."
	page avecModes state: true.
	self assert: page synthese tableau items size equals: 5.
	etude changerMethodeVraisemblance: 'standard'.
	self assert: (textes value: 'Vraisemblance globale') equals: #( 'V3 Très vraisemblable' 'V3 Très vraisemblable' 'V1 Peu vraisemblable' 'V2 Vraisemblable' ).
	self assert: (textes value: 'Scénario opérationnel') third equals: 'SO1, mode 2 : Corruption d''un salarié de l''équipe R&D'.
	self assert: export value note equals: 'vraisemblance V3 ou plus : 1 sur 5 scénarios ; sans vraisemblance : 4'.
	"A forced value counts and is marked; the filters of the list add up."
	etude scenariosOperationnels last forcer: #vraisemblance a: ((etude echelleDe: 'vraisemblance') niveau: 4) justification: 'Essai'.
	self assert: (textes value: 'Vraisemblance globale') last equals: 'V4 Quasi certain (forcée)'.
	page avecModes state: false.
	page seuil choisirLibelle: ''.
	self assert: page synthese tableau items size equals: 5.
	(page synthese critereDe: (colonne value: 'Vraisemblance globale')) choisirLibelle: 'V4 Quasi certain'.
	self assert: (page synthese tableau items collect: [ :s | s reference ]) asArray equals: #( 'SO5' ).
	self assert: (export value note includesSubstring: '1 sur 5 lignes')
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testMethodeApresUnAutreOnglet [
	"J48: once another tab had been shown, « Cotation » came back with the layout of the former method, whatever the method chosen since (found by outils/recette-atelier4.sh)."

	| page etude visible |
	etude := EbiosRMExempleBiotech atelier4b.
	principale adopter: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '4b'.
	page := principale page.
	visible := [ :presenter | presenter adapter notNil and: [ presenter adapter widget world notNil ] ].
	self assert: (visible value: page cotes).
	page onglets selectPageIndex: 2.
	page onglets selectPageIndex: 1.
	#( 'expresse' 'avancee' 'expresse' ) do: [ :methode |
		etude changerMethodeVraisemblance: methode.
		self assert: (visible value: page directes) equals: methode = 'expresse'.
		self assert: (visible value: page cotes) equals: methode ~= 'expresse'.
		"Changed while the tab is hidden, by an undo for instance."
		page onglets selectPageIndex: 2.
		etude journal annuler.
		etude journal retablir.
		page onglets selectPageIndex: 1.
		self assert: (visible value: page directes) equals: methode = 'expresse' ]
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testNouvelleLigneHorsDeLaVue [
	"J48: a row added below the last one shown is scrolled to, and its field has the keyboard at once; what is typed while the table is drawn again goes on in the new field (found by outils/recette-atelier4.sh)."

	| page etude tableau colonne champ autre |
	etude := EbiosRMExempleBiotech atelier4b.
	principale adopter: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '4a'.
	page := principale page.
	page onglets selectPageIndex: 2.
	(principale window) ifNotNil: [ :w | w window ifNotNil: [ :morph | morph fullBounds ] ].
	tableau := page etapes.
	tableau selectItem: etude scenariosOperationnels first actions last.
	page ajouterEtapeBouton click.
	colonne := tableau columns detect: [ :c | c title = 'Action' ].
	self assert: (tableau estEnEdition: etude scenariosOperationnels first actions last colonne: colonne).
	champ := tableau champCourant.
	self assert: champ notNil.
	self assert: champ adapter widget world notNil.
	"Typed, then the table drawn again before the edition ends."
	champ text: 'Vol d''un'.
	champ cursorPositionIndex: 4.
	tableau adapter widget container updateAllRows.
	autre := tableau champCourant.
	self deny: autre identicalTo: champ.
	tableau activer: autre apres: champ.
	self assert: autre text asString equals: 'Vol d''un'.
	self assert: autre cursorPositionIndex equals: 4
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testGrapheApresDesChangements [
	"J48: the study changed before the tab of a graph was ever opened, and the graph was never drawn: the tab stayed empty (seen on a picture of outils/recette-atelier4.sh)."

	| page etude action canvas |
	etude := EbiosRMExempleBiotech atelier4b.
	principale adopter: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '4b'.
	page := principale page.
	action := etude scenariosOperationnels first actions first.
	#( 1 2 3 ) do: [ :rang |
		etude journal executer: 'Coter' pendant: [ action probabilite: ((etude grilleCotation: 'probabilite') niveau: rang) ] ].
	"Bringing an action into view must not spoil it either."
	page graphe rendreVisible: action.
	page onglets selectPageIndex: 3.
	self assert: page graphe dessin boites notNil.
	canvas := page graphe vue canvas.
	canvas extent: 800 @ 400.
	self assert: (canvas visibleRectangle intersects: (page graphe dessin boiteDe: action) encompassingRectangle)
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testForcerDansLeTableau [
	"W3: the likelihood of a scenario is forced in the cell of the table; an empty cell goes back to the computation; the value shown changes nothing."

	| page scenario colonne essayer |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier4b format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '4b'.
	page := principale page.
	scenario := principale session etude scenariosOperationnels first.
	page onglets selectPageIndex: 2.
	colonne := page resultats columns detect: [ :c | c title = 'Vraisemblance' ].
	essayer := [ :texte | colonne accepter: texte pour: scenario dans: page resultats ].
	self assert: (essayer value: 'V3').
	self deny: (scenario evaluation: #vraisemblance) estForcee.
	self assert: (essayer value: '4').
	self assert: (colonne texteDe: scenario) equals: 'V4 (forcée)'.
	scenario justifier: #vraisemblance par: 'Essai'.
	self assert: (essayer value: 'V4 (forcée)').
	self assert: (essayer value: 'v2').
	self assert: (scenario evaluation: #vraisemblance) justification equals: 'Essai'.
	self deny: (essayer value: '9').
	self assert: scenario vraisemblance texte equals: 'V2'.
	self assert: (essayer value: '').
	self deny: (scenario evaluation: #vraisemblance) estForcee.
	self assert: page vraisemblance etat label equals: 'Calculée'.
	principale session etude changerMethodeVraisemblance: 'expresse'.
	self assert: (page vraisemblance etat label beginsWith: 'Cotée directement')
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testMessageSousLaCellule [
	"W3: a refused input says why under its field, until the text changes or the edition ends; the proposals are closed with the field."

	| page tableau colonne action champ |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier4b format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '4a'.
	page := principale page.
	page onglets selectPageIndex: 2.
	tableau := page etapes.
	action := tableau items first.
	colonne := tableau columns detect: [ :c | c title = 'Précédée de' ].
	tableau editer: action colonne: colonne.
	champ := tableau champCourant.
	self assert: champ notNil.
	self deny: (colonne accepter: '3' pour: action dans: tableau).
	tableau afficherMessage: (tableau refusDe: action colonne: colonne) second.
	self assert: (tableau message texte includesSubstring: 'fermerait une boucle').
	self assert: tableau message world notNil.
	self assert: tableau message top >= champ adapter widget boundsInWorld bottom.
	tableau champCourant text: '3,'.
	self assert: tableau message isNil.
	tableau afficherMessage: 'Refusé'.
	tableau annulerEditionDe: action colonne: colonne.
	self assert: tableau message isNil.
	"The list of the phases, open when its field is left."
	colonne := tableau columns detect: [ :c | c title = 'Phase' ].
	tableau editer: action colonne: colonne.
	champ := tableau champCourant.
	champ entryCompletion openChooserWith: '' from: champ adapter widget.
	self assert: (champ entryCompletion instVarNamed: #chooser) world notNil.
	"The layout computed again, nothing having moved: the list stays (bugs-amont/020)."
	champ adapter widget manageLayout.
	self assert: (champ entryCompletion instVarNamed: #chooser) notNil.
	tableau editerVoisine: action colonne: colonne sens: 1.
	self assert: (champ entryCompletion instVarNamed: #chooser) isNil
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testArborescenceDansUnePetiteFenetre [
	"W3: the tree leaves room for the pages in a small window; it is never wider than 400 points."

	| volets arbre |
	arbre := principale arbre adapter widget.
	volets := arbre owner.
	[ volets layoutPolicy isKindOf: EbiosRMVoletsDisposition ] whileFalse: [
		arbre := volets.
		volets := volets owner ].
	#( #( 1024 320 ) #( 1280 400 ) #( 1920 400 ) ) do: [ :cas |
		self assert: (volets layoutPolicy widthPositionIn: cas first @ 600) equals: cas second ].
	volets layoutPolicy
		resetPosition;
		position: 0.5.
	self assert: (volets layoutPolicy widthPositionIn: 1920 @ 600) equals: 960
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testRisques [
	"J49: page 5a with the example of the guide (p. 72): list, filters that the map follows, non-intentional risk, coverage, export (EXI_M5_01 to EXI_M5_03)."

	| page etude colonne r6 export titres |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier4 format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '5a'.
	page := principale page.
	etude := principale session etude.
	colonne := [ :titre | page risques colonnesVisibles detect: [ :c | c title = titre ] ].
	self assert: page risques tableau items isEmpty.
	self assert: (page controle text asString includesSubstring: 'Sans risque : SS1, SS2').
	"One risk per strategic scenario (T62); the example of the guide details them."
	page ajouterManquantsBouton click.
	self assert: ((colonne value: 'Scénario ou événement') texteDe: etude risques first) equals: (EbiosRMPageScenarios texteDeLien: etude scenariosStrategiques first).
	self assert: etude risques size equals: 2.
	self assert: page matrice dessin matrice points size equals: 2.
	etude journal annuler.
	self deny: page parChemin state.
	page parChemin state: true.
	page ajouterManquantsBouton click.
	self assert: etude risques size equals: 5.
	self deny: page ajouterManquantsBouton isEnabled.
	self assert: page controle text asString equals: 'Contrôle : chaque scénario stratégique a son risque, placé sur la cartographie.'.
	self assert: ((colonne value: 'Vraisemblance') texteDe: etude risques first) equals: 'V3 Très vraisemblable'.
	self assert: ((colonne value: 'D''après') texteDe: etude risques first) equals: 'SO1'.
	self deny: ((colonne value: 'Gravité') estModifiablePour: etude risques first).
	self assert: ((colonne value: 'Gravité') displayBackgroundColor value: etude risques first) equals: etude risques first gravite couleur.
	"The map, with the filters."
	page onglets selectPageIndex: 2.
	self assert: page matrice dessin matrice points size equals: 5.
	self deny: page matrice dessin matrice montreStrategies.
	page seuil choisirLibelle: 'G4 – Critique'.
	self assert: (page matrice dessin matrice points collect: [ :p | p libelle ]) asArray equals: #( 'R4' 'R5' ).
	self assert: page noteCarte text asString lines first equals: 'Filtre : gravité G4 ou plus : 2 sur 5 risques.'.
	self assert: (page noteCarte text asString includesSubstring: 'Carte sans couleur').
	export := principale exportation contenus.
	self assert: export first lignes size equals: 2.
	self assert: export first note equals: 'gravité G4 ou plus : 2 sur 5 risques'.
	page seuil choisirLibelle: ''.
	(page risques critereDe: (colonne value: 'Source de risque')) choisirLibelle: (EbiosRMPageSources texteDeSource: etude risques first source).
	self assert: page matrice dessin matrice points size equals: 3.
	page risques effacerFiltres.
	self assert: page matrice dessin matrice points size equals: 5.
	page avecStrategies state: true.
	self assert: page matrice dessin matrice montreStrategies.
	self deny: (page noteCarte text asString includesSubstring: 'Carte sans couleur').
	page choisir: etude risques third.
	self assert: page listeCarte selectedItem identicalTo: etude risques third.
	"A non-intentional risk."
	page onglets selectPageIndex: 1.
	page ajouterRisqueBouton click.
	page risques tableau finirEdition.
	r6 := etude risques last.
	self assert: (page noteCarte text asString includesSubstring: 'R6 (gravité et vraisemblance à donner)').
	self assert: principale exportation contenus third titre equals: 'Cartographie du risque initial : risques absents'.
	self assert: ((colonne value: 'Gravité') accepter: '2' pour: r6 dans: page risques tableau).
	self assert: ((colonne value: 'Vraisemblance') accepter: 'V4' pour: r6 dans: page risques tableau).
	self assert: page matrice dessin matrice points size equals: 6.
	self assert: ((colonne value: 'Source de risque') texteDe: r6) equals: 'Non intentionnel'.
	self assert: ((colonne value: 'Scénario ou événement') accepter: 'er7' pour: r6 dans: page risques tableau).
	self assert: r6 gravite texte equals: 'G4'.
	"The coverage."
	page onglets selectPageIndex: 3.
	titres := (page couverture columns collect: [ :c | c title ]) asArray.
	self assert: titres equals: #( 'Valeur métier' 'Événement redouté' 'Gravité' 'R1' 'R2' 'R3' 'R4' 'R5' 'R6' 'Risques' ).
	self assert: (page couverture columns last texteDe: (etude evenementsRedoutes detect: [ :e | e reference = 'ER3' ])) equals: 'R1, R2, R3'.
	self assert: (page couverture columns last texteDe: (etude evenementsRedoutes detect: [ :e | e reference = 'ER1' ])) equals: 'Aucun'.
	self assert: (page controleCouverture text asString includesSubstring: 'Événements redoutés sans risque, les plus graves d''abord : ER').
	export := principale exportation contenus.
	self assert: (export collect: [ :c | c titre ]) asArray equals: #( 'Synthèse des scénarios de risque' 'Cartographie du risque initial' 'Couverture des événements redoutés par les risques' 'Contrôle de la couverture' )
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testStrategieDeTraitement [
	"J49: page 5b with the figure of the guide (p. 75); a click on a cell, a decision for one risk, back to the guide (EXI_M5_04)."

	| page etude r1 colonne points |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier5a format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '5b'.
	page := principale page.
	etude := principale session etude.
	r1 := etude risques first.
	points := [ page matrice dessin matrice points ].
	self assert: points value size equals: 5.
	self assert: (page matrice dessin matrice strategieEnGravite: 3 vraisemblance: 3) equals: #inacceptable.
	self assert: page note label equals: '2 sur 5 risques inacceptables.'.
	self deny: page revenirBouton isEnabled.
	"A click on the cell of R1: from the last class to the first."
	page changerCaseGravite: 3 vraisemblance: 3.
	self assert: r1 strategie equals: 'Acceptable en l''état'.
	self assert: (page matrice dessin matrice strategieEnGravite: 3 vraisemblance: 3) equals: #acceptable.
	self assert: etude journal annuler notNil.
	page changerCaseGravite: 3 vraisemblance: 3.
	page revenirBouton click.
	self assert: r1 strategie equals: 'Inacceptable'.
	"A decision for R1 alone."
	colonne := page risques columns detect: [ :c | c title = 'Stratégie' ].
	self assert: (colonne accepter: 'toler' pour: r1 dans: page risques).
	self assert: (colonne texteDe: r1) equals: 'Tolérable sous contrôle (forcée)'.
	self assert: points value first couleur notNil.
	self assert: points value second couleur isNil.
	self assert: (colonne accepter: 'Tolérable sous contrôle (forcée)' pour: r1 dans: page risques).
	self assert: (colonne accepter: 'inacc' pour: r1 dans: page risques).
	self deny: (r1 evaluation: #strategie) estForcee.
	self assert: principale exportation contenus size equals: 3.
	self assert: principale exportation contenus second lignes size equals: 5.
	self assert: page classes items size equals: 3
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testStrategiesParDefaut [
	"The model and the drawing give the same default strategy to every cell, whatever the scales."

	2 to: 6 do: [ :nG |
		2 to: 6 do: [ :nV |
			1 to: nG do: [ :g |
				1 to: nV do: [ :v |
					self
						assert: (EbiosRMCartographieRisques codeDe: (EbiosRMStrategie parDefautGravite: g sur: nG vraisemblance: v sur: nV))
						equals: (EbiosRMMatrice strategieParDefautGravite: g sur: nG vraisemblance: v sur: nV) ] ] ] ]
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testPlanDeTraitement [
	"J50: the treatment plan of the guide (p. 77) in page 5b: entry, filters, sort, control, export (EXI_M5_05 to EXI_M5_07)."

	| page etude colonne m saisir plan |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier5b format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '5b'.
	page := principale page.
	etude := principale session etude.
	page onglets selectPageIndex: 2.
	colonne := [ :titre | (page mesures colonnesVisibles , page mesures colonnesMasquees) detect: [ :c | c title = titre ] ].
	saisir := [ :titre :texte | (colonne value: titre) accepter: texte pour: m dans: page mesures tableau ].
	self assert: page mesures tableau items size equals: 12.
	self assert: (page controle text asString includesSubstring: 'Sans risque associé : MS10.').
	self assert: (page controle text asString includesSubstring: 'Mesures de l''activité 3c absentes du plan : ME1, ME2, ME3, ME4.').
	"A new measure, typed cell by cell."
	(page mesures critereDe: (colonne value: 'Catégorie')) choisirLibelle: 'Défense'.
	self assert: page mesures tableau items size equals: 1.
	page ajouterMesureBouton click.
	page mesures tableau finirEdition.
	m := etude mesures last.
	self assert: m reference equals: 'MS13'.
	self assert: m categorie equals: 'Défense'.
	self assert: page mesures tableau items size equals: 13.
	self assert: (saisir value: 'Catégorie' value: 'resil').
	self assert: (saisir value: 'Risques' value: 'r5, r4').
	self assert: (saisir value: 'Élément concerné' value: 'vm1 bs2 f3').
	self assert: (saisir value: 'Responsable' value: 'RSSI/DSI').
	self assert: (saisir value: 'Coût' value: '15 k€').
	self assert: (saisir value: 'Charge' value: '3').
	self assert: (saisir value: 'Échéance' value: '30/06/2027').
	self deny: (saisir value: 'Échéance' value: 'bientôt').
	self assert: (saisir value: 'Échéance' value: '30/06/2027').
	self assert: (saisir value: 'Priorité' value: 'p1').
	self assert: (saisir value: 'Statut' value: '40 %').
	self assert: m categorie equals: 'Résilience'.
	self assert: (m elements collect: [ :e | e reference ]) asArray equals: #( 'VM1' 'BS2' 'F3' ).
	self assert: m responsable equals: 'RSSI/DSI'.
	self assert: ((colonne value: 'Statut') texteDe: m) equals: m texteStatut.
	self assert: (saisir value: 'Statut' value: m texteStatut).
	self assert: m avancement equals: 40.
	self deny: (saisir value: 'Statut' value: 'demain').
	self assert: (saisir value: 'Statut' value: '40').
	self assert: ((colonne value: 'Charge') texteDe: m) equals: '3 j/h'.
	"Sort keys: a date after the months, an amount after the degrees."
	self assert: ((colonne value: 'Échéance') comparer: etude mesures third avec: m) equals: -1.
	self assert: ((colonne value: 'Coût') comparer: (etude mesures at: 7) avec: m) equals: -1.
	self assert: ((colonne value: 'Catégorie') comparer: (etude mesures at: 11) avec: m) equals: -1.
	"The owner « RSSI » is found in « RSSI/DSI »."
	(page mesures critereDe: (colonne value: 'Responsable')) choisirLibelle: 'DSI'.
	self assert: (page mesures tableau items collect: [ :x | x reference ]) asArray equals: #( 'MS7' 'MS9' 'MS11' 'MS13' ).
	"The export: what is shown, by category."
	plan := principale exportation contenus last.
	self assert: plan titre equals: 'Plan de traitement du risque'.
	self assert: plan lignes size equals: 4.
	self assert: (plan lignes collect: [ :l | l first ]) asArray equals: #( 'Protection' 'Protection' 'Défense' 'Résilience' ).
	self assert: (plan note includesSubstring: 'Responsable = DSI').
	self assert: plan remarque isNil.
	self assert: (plan entetes includes: 'Élément concerné').
	self deny: (plan entetes includes: 'Commentaires').
	page mesures basculer: (colonne value: 'Coût').
	plan := principale exportation contenus last.
	self deny: (plan entetes includes: 'Coût').
	self assert: (plan remarque endsWith: ': Élément concerné, Freins et difficultés, Coût.').
	page mesures basculer: (colonne value: 'Coût').
	page mesures effacerFiltres.
	self assert: principale exportation contenus last note isNil.
	page reprendreBouton click.
	self assert: etude mesures size equals: 17.
	self deny: page reprendreBouton isEnabled
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testCoherenceDesModes [
	"The operating modes on page 4a: actions ticked, incoherence shown at once in the check, the table and the graph, completed; no likelihood meanwhile on page 4b."

	| page etude scenario mode un graphe |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier4b format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '4a'.
	page := principale page.
	etude := principale session etude.
	etude changerMethodeVraisemblance: 'avancee'.
	scenario := etude scenariosOperationnels first.
	page onglets selectPageIndex: 3.
	self assert: page modeChoisi identicalTo: scenario modes first.
	self assert: page actionsMode items size equals: 12.
	self assert: (page controleMode text asString includesSubstring: 'cohérent, de sa première action').
	mode := scenario modes last.
	page modes selectItem: mode.
	graphe := page grapheMode dessin graphe.
	self assert: (graphe noeuds select: [ :n | n estEstompe ]) size equals: 9.
	self assert: graphe liensManquants isEmpty.
	"« 1, 6, 8 », typed then seen."
	self assert: ((page modes columns detect: [ :c | c title = 'Actions' ]) accepter: '1, 6, 8' pour: mode dans: page modes).
	self assert: page modeChoisi identicalTo: mode.
	self assert: (page controleMode text asString includesSubstring: 'l''action 8 doit être précédée de 7').
	self assert: (page controle text asString includesSubstring: 'SO1 : mode opératoire 3 incohérent').
	graphe := page grapheMode dessin graphe.
	self assert: graphe liensManquants size equals: 1.
	self assert: ((page graphe dessin graphe libelleMode: 3) includesSubstring: 'incohérent').
	self assert: (principale exportation contenus third lignes last fifth beginsWith: 'Non : ').
	"Ticked off and on."
	un := scenario actions first.
	page actionsMode columns first cliquer: un.
	self assert: (scenario texteNumeros: mode actions) equals: '6, 8'.
	page actionsMode columns first cliquer: (scenario actionNumero: 6).
	self assert: page completerModeBouton isEnabled.
	page completerModeBouton click.
	self assert: (scenario texteNumeros: mode actions) equals: '2, 7, 8'.
	self deny: page completerModeBouton isEnabled.
	self assert: scenario vraisemblance texte equals: 'V2'.
	page actionsMode columns first cliquer: (scenario actionNumero: 7).
	principale aller: '4b'.
	self assert: (principale page controleCalcul text asString includesSubstring: 'SO1 : pas de calcul : mode opératoire 3 incohérent').
	self assert: (principale page textePointsDe: scenario) notEmpty
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testRisquesResiduels [
	"J51: page 5c with the figures of the guide (p. 80); a risk moved on the map, a level typed in the table, forced levels, filters, export (EXI_M5_08 to EXI_M5_11)."

	| page etude r1 r3 colonne point export |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier5c format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '5c'.
	page := principale page.
	etude := principale session etude.
	r1 := etude risques first.
	r3 := etude risques third.
	colonne := [ :titre | page risques columns detect: [ :c | c title = titre ] ].
	point := [ :r | page matrice dessin matrice points detect: [ :p | p objet == r ] ].
	self assert: page matrice dessin matrice points size equals: 5.
	self assert: (point value: r1) vraisemblance equals: 2.
	self assert: (point value: r1) estDeplace.
	self assert: ((colonne value: 'Initial') texteDe: r1) equals: 'G3 V3'.
	self assert: ((colonne value: 'Vraisemblance résiduelle') texteDe: r1) equals: 'V2 Vraisemblable'.
	self assert: ((colonne value: 'Niveau') texteDe: r3) equals: 'Élevé'.
	self assert: (page controle text asString includesSubstring: 'Toujours inacceptables : R3').
	"The map changes the table…"
	page reevaluer: r3 gravite: 2 vraisemblance: 2.
	self assert: ((colonne value: 'Gravité résiduelle') texteDe: r3) equals: 'G2 Significative'.
	self assert: page risques selectedItem identicalTo: r3.
	self deny: (page controle text asString includesSubstring: 'Toujours inacceptables').
	"… and the table changes the map."
	self assert: ((colonne value: 'Vraisemblance résiduelle') accepter: '4' pour: r1 dans: page risques).
	self assert: (point value: r1) vraisemblance equals: 4.
	self assert: ((colonne value: 'Vraisemblance résiduelle') texteDe: r1) equals: 'V4 Quasi certain (forcée)'.
	self assert: ((colonne value: 'Vraisemblance résiduelle') accepter: 'V4 Quasi certain (forcée)' pour: r1 dans: page risques).
	self assert: (page controle text asString includesSubstring: 'à justifier : R1.').
	self assert: ((colonne value: 'Justification') accepter: 'Menace en hausse' pour: r1 dans: page risques).
	self deny: (page controle text asString includesSubstring: 'à justifier').
	page risques selectItem: r1.
	page revenirBouton click.
	self assert: r1 vraisemblanceResiduelle texte equals: 'V3'.
	"The filters."
	page seuil choisirLibelle: 'G4 – Critique'.
	self assert: (page risques items collect: [ :r | r reference ]) asArray equals: #( 'R4' 'R5' ).
	self assert: page matrice dessin matrice points size equals: 2.
	export := principale exportation contenus.
	self assert: export third lignes size equals: 2.
	self assert: export third note equals: 'gravité résiduelle G4 ou plus : 2 sur 5 risques'.
	page seuil choisirLibelle: ''.
	page impact choisirLibelle: r1 impacts first.
	self assert: (page risques items allSatisfy: [ :r | r impacts includes: r1 impacts first ]).
	page impact choisirLibelle: ''.
	export := principale exportation contenus.
	self assert: ((export collect: [ :c | c titre ]) asArray first: 3) equals: #( 'Cartographie du risque initial' 'Cartographie du risque résiduel' 'Synthèse des risques résiduels' )
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testEtapesDuPlan [
	"J77: the tab « Étapes » of page 5c: steps from the deadlines, a risk placed on the map or typed, the check, the export; without steps, nothing changes."

	| page etude r1 colonne point avant export titres evolution |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier5c format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '5c'.
	page := principale page.
	etude := principale session etude.
	r1 := etude risques first.
	colonne := [ :titre | page places columns detect: [ :c | c title = titre ] ].
	point := [ page matriceEtape dessin matrice points detect: [ :p | p objet == r1 ] ].
	titres := [ (principale exportation contenus collect: [ :c | c titre ]) asArray ].
	avant := titres value.
	page onglets selectPageIndex: 3.
	self assert: page etapeChoisie isNil.
	self deny: page retirerEtapeBouton isEnabled.
	self deny: ((colonne value: 'Gravité') estModifiablePour: r1).
	page placer: r1 gravite: 1 vraisemblance: 1.
	self assert: point value vraisemblance equals: 3.
	"Without a step, nothing can be dragged, and the map does not say it can (W6)."
	self deny: (page matriceEtape dessin consigne includesSubstring: 'Glissez').
	self assert: page texteLegendeEtapes equals: 'Aucune étape : la carte montre le risque initial.'.
	self assert: page legendeEtapes layout children size equals: 1.
	page reprendreEcheancesBouton click.
	self assert: (page etapes items collect: [ :e | e nom ]) asArray equals: #( 'T0+3 mois' 'T0+6 mois' 'T0+9 mois' 'T0+12 mois' 'T0+18 mois' ).
	self assert: page etapeChoisie mois equals: 3.
	self assert: (page matriceEtape dessin consigne includesSubstring: 'Glissez').
	self assert: page texteLegendeEtapes equals: 'ou glissez un risque vers une autre case : ce sera son niveau à T0+3 mois.'.
	self assert: page legendeEtapes layout children size equals: 2.
	self assert: ((colonne value: 'Gravité') displayBackgroundColor value: r1) notNil.
	self assert: ((colonne value: 'Avant') aide beginsWith: 'Avant : ').
	self assert: ((colonne value: 'Mesures échues') texteDe: r1) isEmpty not.
	page etapes selectItem: page etapes items third.
	page placer: r1 gravite: 3 vraisemblance: 2.
	self assert: point value vraisemblance equals: 2.
	self assert: point value estDeplace.
	self assert: ((colonne value: 'Vraisemblance') texteDe: r1) equals: 'V2 Vraisemblable'.
	self assert: ((colonne value: 'Avant') texteDe: r1) equals: 'G3 V3'.
	self assert: r1 vraisemblanceResiduelle texte equals: 'V2'.
	page etapes selectItem: page etapes items last.
	self assert: ((colonne value: 'Vraisemblance') accepter: '1' pour: r1 dans: page places).
	self assert: (page controleEtapes text asString includesSubstring: 'T0+18 mois, déjà plus bas que le risque résiduel : R1.').
	principale session etude journal annuler.
	self assert: ((page etapes columns first) accepter: 'T0+24 mois' pour: page etapes items last dans: page etapes).
	self assert: page etapeChoisie mois equals: 24.
	export := principale exportation contenus.
	self assert: (titres value first: 2) equals: #( 'Cartographie du risque initial' 'Cartographie du risque à T0+3 mois' ).
	evolution := export detect: [ :c | c titre = 'Évolution des risques' ].
	self assert: evolution lignes first allButFirst allButFirst asArray equals: #( 'G3 V3 (Élevé)' 'G3 V3 (Élevé)' 'G3 V3 (Élevé)' 'G3 V2 (Moyen)' 'G3 V2 (Moyen)' 'G3 V2 (Moyen)' 'G3 V2 (Moyen)' ).
	"A feared event left out takes its severity from the risks: they leave the map, and the check says so (J78)."
	self deny: (page controleEtapes text asString includesSubstring: 'Sans place').
	etude journal executer: 'Essai' pendant: [ r1 evenementsRedoutes do: [ :e | e retenu: false ] ].
	self assert: r1 gravite isNil.
	self assert: (page controleEtapes text asString includesSubstring: 'Sans place sur la carte : R1').
	"Page 5a names the event left out (W6)."
	principale aller: '5a'.
	self assert: (principale page controle text asString includesSubstring: 'gravité à donner, par les événements redoutés de son scénario stratégique (atelier 3) ; ER3 n''est pas retenu en 1c.').
	principale aller: '5c'.
	[ etude etapesPlan isEmpty ] whileFalse: [ etude journal annuler ].
	self assert: principale page legendeEtapes layout children size equals: 1.
	self assert: titres value equals: avant
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testFichesDesRisquesResiduels [
	"J52: the sheets of page 5c after the model of the guide (p. 78): typed row by row, filtered, exported (EXI_M5_12)."

	| page etude r3 contenu rubrique export fiches |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier5c format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '5c'.
	page := principale page.
	etude := principale session etude.
	page onglets selectPageIndex: 2.
	self assert: page risqueDeLaFiche identicalTo: etude risques first.
	self assert: page fiche items size equals: 11.
	contenu := page fiche columns second.
	rubrique := [ :titre | page fiche items detect: [ :r | r titre = titre ] ].
	"What is typed there comes first, on a yellow background (W6)."
	self assert: ((page fiche items select: [ :r | r estPartie ]) collect: [ :r | r titre ]) asArray equals: #( 'À remplir ici' 'Repris de l''étude' ).
	page fiche items do: [ :r | self assert: (contenu displayBackgroundColor value: r) notNil equals: r estModifiable ].
	self assert: (contenu accepter: 'Vol encore possible' pour: (rubrique value: 'Description sommaire') dans: page fiche).
	self assert: etude risques first descriptionResiduelle equals: 'Vol encore possible'.
	self deny: (contenu estModifiablePour: (rubrique value: 'Mesures de traitement (5b)')).
	self assert: ((contenu texteDe: (rubrique value: 'Mesures de traitement (5b)')) includesSubstring: 'MS1 Sensibilisation').
	r3 := etude risques third.
	page listeFiches selectItem: r3.
	self assert: ((contenu texteDe: (rubrique value: 'Gestion du risque résiduel')) beginsWith: 'Entrer dans le capital').
	self assert: ((contenu texteDe: (rubrique value: 'Risque résiduel (onglet Réévaluation)')) endsWith: 'Niveau de risque élevé').
	page seuil choisirLibelle: 'G4 – Critique'.
	export := principale exportation contenus.
	fiches := export select: [ :c | c isKindOf: EbiosRMContenuFiche ].
	self assert: (fiches collect: [ :c | c titre first: 3 ]) asArray equals: #( 'RR4' 'RR5' ).
	page seuil choisirLibelle: ''.
	export := principale exportation contenus.
	self assert: (export at: 4) titre equals: 'Liste des risques résiduels'.
	self assert: (export at: 4) lignes size equals: 5.
	fiches := export select: [ :c | c isKindOf: EbiosRMContenuFiche ].
	self assert: fiches size equals: 5.
	self assert: fiches third sections last value size equals: 2
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testCadreDeSuivi [
	"J53: page 5d, the indicators computed from the example and the text of the follow-up (guide, p. 81). Every activity has its page."

	| page etude valeur texte |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier5c format: EbiosRMFormatEtude new fichier: nil).
	EbiosRMProcessus activites keysDo: [ :code |
		principale aller: code.
		self assert: principale page code equals: code.
		self assert: principale page class activite equals: code ].
	principale aller: '5d'.
	page := principale page.
	etude := principale session etude.
	valeur := [ :nom | (page indicateurs items detect: [ :ligne | ligne first beginsWith: nom ]) second ].
	self assert: (valeur value: 'Mesures lancées') equals: '6 sur 12 (50 %)'.
	self assert: (valeur value: 'Mesures terminées') equals: '2 sur 12 (17 %)'.
	self assert: (valeur value: 'Charge estimée') equals: '15 j/h'.
	self assert: (valeur value: 'Risques résiduels de niveau élevé') equals: '1 sur 5 (20 %)'.
	page onglets selectPageIndex: 2.
	page insererBouton click.
	texte := etude cadreSuivi.
	self assert: (texte includesSubstring: 'Comité de pilotage').
	self assert: page cadre valeur equals: texte.
	self deny: page insererBouton isEnabled.
	self assert: (principale exportation contenus collect: [ :c | c titre ]) asArray equals: #( 'Indicateurs de suivi' 'Cadre de suivi des risques' )
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testControlesDeCoherence [
	"J55: each page shows the inconsistencies of its activity (EbiosRMCoherenceEtude), at once."

	| etude partie page |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier5 format: EbiosRMFormatEtude new fichier: nil).
	etude := principale session etude.
	etude journal executer: 'Essai' pendant: [
		etude cycleOperationnel: 48.
		etude scenariosStrategiques first ajouter: (EbiosRMCheminAttaque libelle: 'Vide') dans: #chemins ].
	principale aller: '3b'.
	self assert: (principale page controle text asString includesSubstring: 'CA6 : aucun événement.').
	principale aller: '3c'.
	page := principale page.
	self assert: page controleMesures text asString equals: 'Contrôle : rien à signaler.'.
	partie := etude partiesPrenantes detect: [ :p | p aDesCibles ].
	etude journal executer: 'Essai' pendant: [ (etude mesuresDe: partie) asArray do: [ :m | etude retirer: m de: #mesuresEcosysteme ] ].
	self assert: (page controleCibles text asString includesSubstring: partie reference , ' : un niveau cible, mais aucune mesure').
	principale aller: '5b'.
	etude
		donner: EbiosRMStrategie acceptable
		aLaCaseGravite: ((etude echelleDe: 'gravite') niveau: 4)
		vraisemblance: ((etude echelleDe: 'vraisemblance') niveau: 4).
	self assert: (principale page note label includesSubstring: 'La case G4 × V4 est mieux acceptée')
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testEtudeDExemple [
	"J55: the example opens as a study never saved; its file does not change; a missing file is told."

	| fichier avant |
	fichier := dossier / 'exemple.ebiosrm'.
	EbiosRMExempleBiotech ecrireAtelier5Dans: fichier.
	avant := fichier contents.
	principale ouvrirExemple: fichier.
	self assert: principale session fichier isNil.
	self deny: principale session estModifiee.
	self assert: principale etat label equals: 'Étude jamais enregistrée – pas de copie de secours'.
	self assert: principale session etude risques size equals: 5.
	principale session etude journal executer: 'Essai' pendant: [ principale session etude nom: 'Mon essai' ].
	self assert: fichier contents equals: avant.
	principale session etude journal marquerEnregistree.
	principale ouvrirExemple: dossier / 'absent.ebiosrm'.
	self assert: principale session etude nom equals: 'Mon essai'
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testAjouterAuClavier [
	"J56: Ctrl+Shift+N for the first « Ajouter un… » of the tab shown, Ctrl+Shift+D for the second."

	| etude avant |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier5 format: EbiosRMFormatEtude new fichier: nil).
	etude := principale session etude.
	principale aller: '1b'.
	principale page onglets selectPageIndex: 2.
	self currentWorld doOneCycleNow.
	self assert: (principale page boutonsAjouter collect: [ :b | b label ]) size equals: 1.
	avant := etude valeursMetier size + etude biensSupports size + etude missions size.
	principale ajouterElement: 1.
	self assert: etude valeursMetier size + etude biensSupports size + etude missions size equals: avant + 1.
	principale ajouterElement: 2.
	principale aller: '1d'.
	self currentWorld doOneCycleNow.
	self assert: (principale page boutonsAjouter collect: [ :b | b label ]) equals: #( 'Ajouter un référentiel' 'Ajouter une exigence' ).
	principale ajouterElement: 1.
	self assert: etude referentiels size equals: 4.
	principale fermerEtude.
	principale ajouterElement: 1
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testGrillesSelonLaMethode [
	"Annexe A 9: only the grids of the current method."

	| etude grilles |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier4b format: EbiosRMFormatEtude new fichier: nil).
	etude := principale session etude.
	principale aller: '4b'.
	grilles := principale page grilles.
	#( #( 'expresse' 1 ) #( 'standard' 2 ) #( 'avancee' 3 ) ) do: [ :cas |
		etude changerMethodeVraisemblance: cas first.
		self assert: grilles echelles size equals: cas second.
		self assert: (principale page contenusExport anySatisfy: [ :c | c titre beginsWith: 'Croisement' ]) equals: cas second = 3 ]
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testCouvertureApresUneSuppression [
	"Review after J56: a new risk takes the reference of a deleted one, not its column. And a risk below the threshold shows once added."

	| etude page croix |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier5a format: EbiosRMFormatEtude new fichier: nil).
	etude := principale session etude.
	principale aller: '5a'.
	page := principale page.
	croix := [ :reference | (page couverture columns detect: [ :c | c title = 'R5' ]) texteDe: (etude evenementsRedoutes detect: [ :e | e reference = reference ]) ].
	self assert: (croix value: 'ER6') equals: 'X'.
	(etude suppressionDe: { etude risques last }) executer.
	etude journal executer: 'Essai' pendant: [
		(etude ajouter: (EbiosRMRisque libelle: 'Autre') dans: #risques) evenement: (etude evenementsRedoutes detect: [ :e | e reference = 'ER1' ]) ].
	self assert: etude risques last reference equals: 'R5'.
	self assert: (croix value: 'ER6') equals: ''.
	self assert: (croix value: 'ER1') equals: 'X'.
	(etude suppressionDe: { etude risques first }) executer.
	page seuil choisirLibelle: 'G4 – Critique'.
	page ajouterManquantsBouton click.
	self assert: page seuil choix isNil.
	self assert: page risques tableau items size equals: etude risques size
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testPlanAvecUneCategorieInconnue [
	"Review after J56: the exported plan has every measure, whatever its category."

	| etude plan |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier5 format: EbiosRMFormatEtude new fichier: nil).
	etude := principale session etude.
	etude journal executer: 'Essai' pendant: [
		etude mesures first categorie: 'Defense'.
		etude mesures second categorie: nil ].
	principale aller: '5b'.
	plan := principale exportation contenus detect: [ :c | c titre = 'Plan de traitement du risque' ].
	self assert: plan lignes size equals: 12.
	self assert: (plan lignes select: [ :l | l first = 'Sans catégorie' ]) size equals: 2
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testTramePendantLaSaisie [
	"Review after J56: the outline follows the text being typed."

	| etude page |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier5 format: EbiosRMFormatEtude new fichier: nil).
	etude := principale session etude.
	principale aller: '5d'.
	page := principale page.
	page cadre saisie text: 'Mon texte'.
	page insererBouton click.
	self assert: (etude cadreSuivi beginsWith: 'Mon texte').
	self assert: (etude cadreSuivi endsWith: EbiosRMPageSuivi trame)
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testGuide [
	"J57: without the file, as in the development image, a message; the address of a file can stand between quotes."

	principale ouvrirGuide.
	self assert: (self fenetresDe: EbiosRMMessage) size equals: 1.
	(self fenetresDe: EbiosRMMessage) do: [ :each | each delete ].
	self assert: (EbiosRMProduit adresseDe: '/tmp/l''été/guide.html' asFileReference) equals: 'file:///tmp/l%27%C3%A9t%C3%A9/guide.html'
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testCroixDeLaFenetre [
	"J57: the close button of the window, in a Pharo image: a question when something is not saved; else the study is closed too."

	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier5a format: EbiosRMFormatEtude new fichier: nil).
	principale session etude journal executer: 'Essai' pendant: [ principale session etude nom: 'Changée' ].
	fenetre close.
	self currentWorld doOneCycleNow.
	self assert: fenetre isOpen.
	self assert: (self fenetresDe: EbiosRMDemandeEnregistrement) size equals: 1.
	(self fenetresDe: EbiosRMDemandeEnregistrement) do: [ :each | each delete ].
	principale session etude journal marquerEnregistree.
	fenetre close.
	self deny: fenetre isOpen.
	self assert: principale session isNil.
	self assert: EbiosRMReprise toutes isEmpty
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testOptions [
	"J58: the options of the study go to its file and can be undone; those of the computer go to the preferences."

	| page etude f choix autre |
	principale nouvelle.
	principale page nom text: 'Biotech'; valider.
	self assert: (principale etat label endsWith: 'pas de copie de secours').
	principale arbre selectPath: (principale cheminDans: #( 'options' )).
	page := principale page.
	self assert: page titre equals: 'Options'.
	self deny: page dossierEtude isEnabled.
	self assert: (page noteCopie text asString beginsWith: 'Enregistrez').
	f := dossier / 'études' / 'biotech.ebiosrm'.
	principale session enregistrerSous: f.
	principale rafraichirEtude.
	self assert: page dossier label equals: f parent fullName.
	etude := principale session etude.
	page decoupage choisirLibelle: 'Un risque par chemin d''attaque'.
	self assert: etude decoupageRisques equals: 'chemin'.
	self deny: page algorithme champ isEnabled.
	page methode choisirLibelle: 'avanc'.
	self assert: etude methodeVraisemblance equals: 'avancee'.
	self assert: page algorithme champ isEnabled.
	etude journal annuler.
	self assert: page methode choix key equals: 'standard'.
	principale aller: '5a'.
	self assert: principale page parChemin state.
	principale session enregistrer.
	self assert: (EbiosRMSession lire: f format: EbiosRMFormatEtude new) decoupageRisques equals: 'chemin'.
	principale aller: 'options'.
	page := principale page.
	page intervalle choisirLibelle: '30 secondes'.
	self assert: EbiosRMPreferences courantes sauvegardeAuto equals: 30.
	principale affichageRapide: true.
	self assert: page affichage choix key.
	autre := (dossier / 'coffre') ensureCreateDirectory; yourself.
	page choisirDossier.
	choix := self presenterDe: EbiosRMChoixFichier.
	choix aller: dossier.
	choix liste selectItem: (choix liste items detect: [ :each | each basename = 'coffre' ]).
	choix valider.
	self assert: principale session dossierCopie equals: autre.
	self assert: page dossier label equals: autre fullName.
	self assert: EbiosRMPreferences courantes dernierDossier equals: dossier / 'études'.
	"The folder disappears: said in the state, and nothing is written elsewhere."
	autre ensureDeleteAll.
	principale aller: '1a'.
	principale page nom text: 'Changée'; valider.
	principale session sauvegarderAutomatiquement.
	self assert: (principale etat label beginsWith: 'PAS DE COPIE DE SECOURS : écriture impossible dans « ').
	self assert: (dossier allChildrenMatching: '*.secours-*') isEmpty.
	principale aller: 'options'.
	principale page changerDossier: nil.
	self assert: (principale etat label includesSubstring: 'copie de secours à ')
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testBaseDeConnaissances [
	"J58: a base added to the study, as one action; another chosen for the new studies; its file absent, the application says so and starts with its own."

	| page etude f choix |
	f := dossier / 'études' / 'metier.json'.
	f writeStreamDo: [ :flux |
		flux nextPutAll: '{"format":"base-ebios-rm","version":1,"nom":"Base du secteur","categoriesSources":[{"libelle":"Saboteur"},{"libelle":"concurrent"}]}' ].
	principale nouvelle.
	principale aller: 'options'.
	page := principale page.
	etude := principale session etude.
	self assert: page base label equals: 'Fournie avec l''application'.
	page ajouterBase.
	choix := self presenterDe: EbiosRMChoixFichier.
	choix liste selectItem: (choix liste items detect: [ :each | each basename = 'metier.json' ]).
	choix valider.
	self assert: ((self presenterDe: EbiosRMMessage) texte text asString includesSubstring: '1 élément ajouté ou complété depuis « Base du secteur »').
	(self fenetresDe: EbiosRMMessage) do: [ :each | each delete ].
	self assert: etude categoriesSources last libelle equals: 'Saboteur'.
	self assert: etude journal libelleAnnuler equals: 'Ajouter la base « Base du secteur »'.
	page choisirBase.
	choix := self presenterDe: EbiosRMChoixFichier.
	choix liste selectItem: (choix liste items detect: [ :each | each basename = 'metier.json' ]).
	choix valider.
	self assert: page base label equals: f fullName.
	principale session etude journal marquerEnregistree.
	principale nouvelle.
	self assert: (principale session etude categoriesSources collect: [ :c | c libelle ]) asArray equals: #( 'Saboteur' 'concurrent' ).
	self assert: principale session etude actionsElementaires size equals: 26.
	f ensureDelete.
	principale nouvelle.
	self assert: ((self presenterDe: EbiosRMMessage) texte text asString includesSubstring: 'introuvable').
	self assert: principale session etude categoriesSources size equals: 7.
	principale aller: '4a'.
	principale page ajouterBase.
	self assert: principale session etude journal peutAnnuler not
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testExportProposeLOnglet [
	"W4: from the tab « Actions élémentaires », the export proposed the scenarios first."

	| propose |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier5 format: EbiosRMFormatEtude new fichier: nil).
	propose := [ :code :titre :format |
	           principale aller: code.
	           principale page onglets selectPageIndex: (principale page onglets pages findFirst: [ :p | p title = titre ]).
	           (principale exportation proposeAuFormat: format) titre ].
	self assert: (propose value: '4a' value: 'Actions élémentaires' value: #csv) equals: 'Actions élémentaires'.
	self assert: (propose value: '4a' value: 'Scénarios' value: #csv) equals: 'Scénarios opérationnels'.
	self assert: (propose value: '3a' value: 'Critères et seuils' value: #csv) equals: 'Seuils et critères'.
	self assert: (propose value: '3c' value: 'Mesures' value: #csv) equals: 'Mesures de sécurité sur l''écosystème'.
	self assert: (propose value: '1a' value: 'Échelles' value: #csv) equals: 'Échelle de gravité'.
	self assert: (propose value: '5b' value: 'Plan de traitement' value: #csv) equals: 'Plan de traitement du risque'.
	"A tab without table of its own, a page without tabs: the first piece."
	self assert: (propose value: '1a' value: 'Objectifs' value: #csv) equals: 'Cadre de l''étude'.
	principale aller: '1c'.
	self assert: (principale exportation proposeAuFormat: #csv) titre equals: 'Événements redoutés'.
	principale aller: '4a'.
	principale page onglets selectPageIndex: 4.
	self assert: [
		| demande |
		demande := EbiosRMDemandeExport on: principale exportation.
		demande format: #csv.
		demande contenu choix titre = 'Actions élémentaires' ]
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testParCheminApresParScenario [
	"W4: with a risk for each scenario, the box « Un risque par chemin d'attaque » adds nothing; the check says why."

	| page etude phrase |
	phrase := 'R1, R2 couvrent déjà des scénarios entiers'.
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier4 format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '5a'.
	page := principale page.
	etude := principale session etude.
	page ajouterManquantsBouton click.
	self deny: (page controle text asString includesSubstring: phrase).
	page parChemin state: true.
	self deny: page ajouterManquantsBouton isEnabled.
	self assert: (page controle text asString includesSubstring: phrase).
	etude executer: 'Retirer' pendant: [ etude risques copy do: [ :r | etude retirer: r de: #risques ] ].
	self deny: (page controle text asString includesSubstring: phrase).
	page ajouterManquantsBouton click.
	self assert: etude risques size equals: 5.
	self deny: (page controle text asString includesSubstring: phrase)
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testNomDeLEtudeSelectionne [
	"W4: after « Nouvelle étude », what is typed replaces the name proposed."

	| champ |
	principale nouvelle.
	5 timesRepeat: [ self currentWorld doOneCycle ].
	champ := principale page champNom champ.
	self assert: champ text asString equals: principale session etude nom.
	self assert: (champ selectionInterval first = 1 and: [ champ selectionInterval last = champ text size ])
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testExigenceSansObjet [
	"J78: the button acts on the selected requirements; the export says it, and the import reads it back."

	| page r annexe import |
	principale adopter: (EbiosRMSession etude: EbiosRMExempleBiotech atelier1 format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '1d'.
	page := principale page.
	r := principale session etude referentiels first.
	page tableau selectItems: { r }.
	self deny: page sansObjetBouton isEnabled.
	page tableau selectItems: r nonRespectees.
	page sansObjetBouton click.
	self assert: r etat equals: 'Appliqué sans restriction'.
	self assert: (page resume label endsWith: ' · 2 sans objet').
	self assert: ((self colonne: 'État d''application' de: page tableau) texteDe: r exigences second) equals: 'Sans objet'.
	self assert: (page iconeCaseDe: r exigences second) isNil.
	(self colonne: 'Appliqué' de: page tableau) cliquer: r exigences second.
	self deny: r exigences second respectee.
	annexe := principale exportation contenus detect: [ :c | c titre = 'Exigences des référentiels' ].
	self assert: annexe lignes second third equals: 'sans objet'.
	principale session etude journal annuler.
	self assert: r nonRespectees size equals: 2.
	import := EbiosRMImport
		          donnees: (EbiosRMDonneesImport csv: 'Exigence;Appliquée;Commentaire ou justification' , String lf , r exigences second libelle , ';Sans objet;Aucun compte partagé')
		          modele: page modeleImport.
	import politique: #mettreAJour; analyser; importer.
	self assert: r exigences second sansObjet.
	self assert: r exigences second justification equals: 'Aucun compte partagé'
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testReferentielFourni [
	"J75: from the page 1d, one question, one action; the text of a requirement under the table, in the export and in the import."

	| etude page demande r html import csv |
	principale nouvelle.
	etude := principale session etude.
	etude journal executer: 'Mention' pendant: [ etude mention: 'Diffusion restreinte' ].
	principale aller: '1d'.
	page := principale page.
	demande := EbiosRMDemandeReferentielFourni on: etude.
	self assert: demande choisi libelle equals: EbiosRMReferentielFourni guideHygiene libelle.
	demande whenChoisiDo: [ :f | r := page ajouterReferentielFourni: f ].
	demande choix last state: true.
	self assert: (demande texte text asString includesSubstring: 'CC BY 4.0').
	demande valider.
	self assert: etude referentiels asArray equals: { r }.
	self assert: page tableau items size equals: 23.
	self assert: page tableau selectedItems asArray equals: { r }.
	self assert: (page detail text asString includesSubstring: 'Journal officiel').
	page tableau selectItems: { r exigences first }.
	self assert: page detail text asString equals: r exigences first detail.
	html := principale exportation html contenu.
	self assert: (html includesSubstring: '<th>Texte</th>').
	self assert: (html includesSubstring: 'RS1 – Source : règlement (UE) 2024/2847').
	"The other one is still to give, then nothing."
	self assert: page fourniBouton isEnabled.
	demande := EbiosRMDemandeReferentielFourni on: etude.
	self deny: demande choix last isEnabled.
	self assert: demande choisi libelle equals: EbiosRMReferentielFourni guideHygiene libelle.
	page ajouterReferentielFourni: demande choisi.
	self deny: page fourniBouton isEnabled.
	"The user's own baseline, with its texts (ReCyF…)."
	r := page ajouterReferentiel.
	page tableau selectItems: { r }.
	csv := 'Exigence;Texte' , String lf , 'Objectif 1;Recenser les systèmes' , String lf.
	import := EbiosRMImport donnees: (EbiosRMDonneesImport csv: csv) modele: page modeleImport.
	import analyser.
	self assert: import importer equals: 1.
	self assert: r exigences first detail equals: 'Recenser les systèmes'
]

{ #category : 'tests' }
EbiosRMFenetrePrincipaleTest >> testTechniquesAttack [
	"J76: search, filter by phase, check, validate; the cell; the export read back."

	| etude page a fenetre html import |
	principale nouvelle.
	etude := principale session etude.
	etude journal executer: 'Mention' pendant: [ etude mention: 'Diffusion restreinte' ].
	principale aller: '4a'.
	page := principale page.
	self deny: page choisirTechniquesBouton isEnabled.
	a := etude actionsElementaires fifth.
	page actions tableau selectItems: { a }.
	self assert: page choisirTechniquesBouton isEnabled.
	fenetre := EbiosRMFenetreTechniques on: a -> etude.
	self assert: (fenetre liste choixDuCritere: 'Phase') equals: 'Rentrer'.
	self assert: (fenetre liste tableau items allSatisfy: [ :t | t phases includes: 'Rentrer' ]).
	fenetre liste effacerFiltres.
	self assert: fenetre liste tableau items size equals: EbiosRMAttack techniques size.
	fenetre liste recherche text: 'spearphish attach'.
	fenetre liste appliquer.
	self assert: (fenetre liste tableau items collect: [ :t | t numero ]) asArray equals: #( 'T1566.001' 'T1598.002' ).
	fenetre basculer: (EbiosRMAttack technique: 'T1566.001').
	fenetre basculer: (EbiosRMAttack technique: 'T1566').
	self assert: a techniques equals: #( 'T1566' 'T1204' ).
	self assert: (fenetre resume text asString includesSubstring: 'T1204 User Execution; T1566.001 Phishing: Spearphishing Attachment').
	fenetre valider.
	self assert: a techniques equals: #( 'T1204' 'T1566.001' ).
	etude journal annuler.
	self assert: a techniques equals: #( 'T1566' 'T1204' ).
	self saisir: 'T1189; user execution' dans: 'Techniques ATT&CK' du: page actions tableau pour: a.
	self assert: a techniques equals: #( 'T1189' 'T1204' ).
	html := principale exportation html contenu.
	self assert: (html includesSubstring: 'T1189 Drive-by Compromise; T1204 User Execution').
	self assert: (html includesSubstring: 'The MITRE Corporation').
	self deny: (html includesSubstring: 'Filtre : MITRE').
	page onglets selectPageIndex: 4.
	import := EbiosRMImport
		          donnees: (EbiosRMDonneesImport csv: 'Action élémentaire;Techniques ATT&CK' , String lf , 'Usurpation;"T1684 Social Engineering; T1585"' , String lf)
		          modele: page modeleImport.
	import analyser.
	self assert: import importer equals: 1.
	self assert: etude actionsElementaires last techniques equals: #( 'T1684' 'T1585' )
]
