"
I test the request to a conversational robot (J68): nothing of the study leaves without a choice, what is copied is what is shown, and the example given to the robot is read by the import.
"
Class {
	#name : 'EbiosRMFenetreRobotTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'etude',
		'fenetre',
		'pressePapiers'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'private' }
EbiosRMFenetreRobotTest >> ouvrir: unCode [

	| w |
	w := EbiosRMFenetreRobot ouvrirPour: etude activite: unCode.
	fenetre := w presenter
]

{ #category : 'private' }
EbiosRMFenetreRobotTest >> modelePour: unCode [
	"The import of the page; that of the baseline needs one."

	| page |
	page := EbiosRMPage pour: unCode session: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	unCode = '1d' ifTrue: [ page tableau selectItems: { etude referentiels first } ].
	^ page modeleImport
]

{ #category : 'running' }
EbiosRMFenetreRobotTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier3b.
	pressePapiers := Clipboard clipboardText
]

{ #category : 'running' }
EbiosRMFenetreRobotTest >> tearDown [

	Clipboard clipboardText: pressePapiers.
	fenetre ifNotNil: [ fenetre fermer ].
	super tearDown
]

{ #category : 'tests' }
EbiosRMFenetreRobotTest >> testRienDeLEtudeAuDepart [
	"D14: no name, no description, no marking, in any request; only the boxes add them."

	(EbiosRMDemandeRobot toutesPour: etude) do: [ :d |
		| texte |
		texte := d texte.
		self deny: d avecContenu.
		self deny: (texte includesSubstring: etude nom).
		self deny: (texte includesSubstring: etude mention).
		etude missions , etude valeursMetier , etude evenementsRedoutes , etude couples , etude partiesPrenantes , etude scenariosStrategiques do: [ :e |
			self deny: (texte includesSubstring: e libelle) ].
		self assert: (texte includesSubstring: '[Décrivez ici') ]
]

{ #category : 'tests' }
EbiosRMFenetreRobotTest >> testContenuChoisi [
	"Only the piece ticked, with its marking; the fields of the answer follow; the descriptions on request."

	| demande vm |
	demande := EbiosRMDemandeRobot pour: '1c' etude: etude.
	vm := etude valeursMetier first.
	etude executer: 'Décrire' pendant: [ vm description: 'Une première ligne' , String lf , 'et sa suite' ].
	self deny: (demande texte includesSubstring: '"valeurMetier"').
	self deny: (demande texte includesSubstring: '"gravite"').
	demande contenu: #valeursMetier coche: true.
	self assert: (demande texte beginsWith: 'Mention de protection : ' , etude mention).
	self assert: (demande texte includesSubstring: '- VM1 ' , vm libelle , String lf).
	self assert: (demande texte includesSubstring: '"valeurMetier"').
	self deny: (demande texte includesSubstring: '"gravite"').
	self deny: (demande texte includesSubstring: etude missions first libelle).
	demande avecDescriptions: true.
	self assert: (demande texte includesSubstring: ' : Une première ligne et sa suite' , String lf).
	demande contexte: 'Une société fictive.'.
	self assert: (demande texte includesSubstring: 'Une société fictive.')
]

{ #category : 'tests' }
EbiosRMFenetreRobotTest >> testModeleLuParLImport [
	"The example of the answer is in the format of the import (J66), all fields asked: its references are those of the study."

	etude := EbiosRMExempleBiotech atelier5.
	self verifierModeles.
	etude changerMethodeVraisemblance: 'expresse'.
	self verifierModeles.
	etude changerMethodeVraisemblance: 'avancee'.
	self verifierModeles
]

{ #category : 'private' }
EbiosRMFenetreRobotTest >> verifierModeles [

	(EbiosRMDemandeRobot toutesPour: etude) do: [ :d |
		| texte import |
		d contenus do: [ :c | c coche: true ].
		texte := d texte copyFrom: (d texte findString: '```json') + 7 to: d texte size.
		texte := texte copyFrom: 1 to: (texte findString: '```') - 1.
		"No level is given as an example, a robot could keep it (J70): put one in place of each."
		{ ('"G…"' -> '"G2"'). ('"V…"' -> '"V2"'). ('"Pr…"' -> '"Pr2"'). ('"Diff…"' -> '"Diff2"'). ('"un nombre"' -> '2'). ('"un niveau de l''échelle"' -> '"Modérée"') } do: [ :paire |
			texte := texte copyReplaceAll: paire key with: paire value ].
		import := d destination = #tableaux
			          ifTrue: [ EbiosRMImportLie texte: texte etude: etude ]
			          ifFalse: [ EbiosRMImport donnees: (EbiosRMDonneesImport json: texte) modele: (self modelePour: d code) ].
		import analyser.
		self assert: import lignes notEmpty.
		self assert: d code -> (import lignes select: [ :l | l statut = #erreur ] thenCollect: [ :l | l remarque ]) asArray equals: d code -> #(  ).
		self assert: d code -> import erreurs asArray equals: d code -> #(  ) ]
]

{ #category : 'tests' }
EbiosRMFenetreRobotTest >> testFenetre [
	"What is copied is what is shown."

	self ouvrir: '3b'.
	self assert: fenetre demande code equals: '3b'.
	self assert: (fenetre mention label includesSubstring: 'Rien de l''étude').
	self assert: (fenetre manques text asString includesSubstring: 'Couples').
	(fenetre caseDe: #couples) click.
	self assert: (fenetre mention label includesSubstring: etude mention).
	self deny: (fenetre manques text asString includesSubstring: 'Couples').
	fenetre contexte text: 'Une société fictive.'.
	self assert: (fenetre apercu text asString includesSubstring: 'Une société fictive.').
	fenetre copier click.
	self assert: Clipboard clipboardText asString withUnixLineEndings equals: fenetre apercu text asString withUnixLineEndings.
	self assert: (fenetre bilan label beginsWith: 'Texte copié').
	"What the user wrote follows to another request; the ticks do not."
	fenetre choisir: '1c'.
	self assert: (fenetre apercu text asString includesSubstring: 'Une société fictive.').
	self deny: fenetre demande avecContenu
]

{ #category : 'tests' }
EbiosRMFenetreRobotTest >> testSansMention [
	"Without marking, nothing of the study can be copied, as for an export; the text alone can."

	etude executer: 'Oublier' pendant: [ etude mention: nil ].
	self ouvrir: '1c'.
	self assert: fenetre copier isEnabled.
	(fenetre caseDe: #valeursMetier) click.
	self deny: fenetre copier isEnabled.
	self assert: (fenetre mention label includesSubstring: 'activité 1a').
	(fenetre caseDe: #valeursMetier) click.
	self assert: fenetre copier isEnabled
]

{ #category : 'tests' }
EbiosRMFenetreRobotTest >> testReprendreUneListe [
	"An answer that completes a page: ratings, for the method of the study. The marks are those of 4b, on the actions."

	| principale fenetre apercu |
	etude := EbiosRMExempleBiotech atelier4a.
	principale := EbiosRMFenetrePrincipale new.
	principale adopter: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '1c'.
	fenetre := principale reprendreReponse presenter.
	fenetre texte text: '[{"Scénario":"SO1","N°":1,"Probabilité de succès":"Pr3"},{"Scénario":"SO1","N°":2,"Probabilité de succès":"Pr9"}]'.
	fenetre lireLaReponse.
	self assert: (fenetre message text asString includesSubstring: 'simple liste').
	fenetre choisir: '4b'.
	apercu := fenetre lireLaReponse.
	self assert: principale activite equals: '4b'.
	self assert: (apercu import lignes collect: [ :l | apercu import choixDe: l ]) asArray equals: #( true nil ).
	apercu importer.
	self assert: etude scenariosOperationnels first actions first probabilite texte equals: 'Pr3'.
	self assert: (etude propositions collect: [ :p | p activite ]) equals: #( '4b' ).
	self assert: (etude estAValider: etude scenariosOperationnels first actions first)
]

{ #category : 'tests' }
EbiosRMFenetreRobotTest >> testReprendreUneReponse [
	"Paste, read, leave one proposition out, import, see the marks, export, validate."

	| principale fenetre apercu tableau html csv |
	principale := EbiosRMFenetrePrincipale new.
	principale adopter: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	self deny: (principale bandeau label includesSubstring: 'à valider').
	principale aller: '1c'.
	fenetre := principale reprendreReponse presenter.
	self deny: fenetre lire isEnabled.
	Clipboard clipboardText: 'Bonjour'.
	fenetre coller.
	fenetre lireLaReponse.
	self assert: (fenetre message text asString includesSubstring: 'aucun JSON').
	Clipboard clipboardText: 'Voici : {"evenementsRedoutes":[{"libelle":"Un","valeurMetier":"VM1"},{"libelle":"Deux"}]}'.
	fenetre coller.
	apercu := fenetre lireLaReponse.
	self assert: apercu import lignes size equals: 2.
	apercu basculer: apercu import lignes second.
	self assert: (apercu import lignes collect: [ :l | apercu import choixDe: l ]) asArray equals: #( true false ).
	self assert: (apercu detail text asString includesSubstring: 'Deux').
	apercu importer.
	self assert: etude evenementsRedoutes last libelle equals: 'Un'.
	self assert: (principale bandeau label includesSubstring: '1 proposition de robot à valider').
	tableau := principale exportation contenus detect: [ :c | (c isKindOf: EbiosRMContenuTableau) and: [ c referencesAValider notEmpty ] ].
	self assert: tableau referencesAValider equals: { etude evenementsRedoutes last reference }.
	html := principale exportation html contenu.
	self assert: (html includesSubstring: etude evenementsRedoutes last reference , '*').
	self assert: (html includesSubstring: 'Propositions à valider (1c)').
	csv := FileSystem memory root / 'e.csv'.
	principale exportation ecrireCsv: tableau dans: csv.
	self assert: (csv contents includesSubstring: 'Proposé par un robot, à valider;' , etude evenementsRedoutes last reference).
	self deny: (csv contents includesSubstring: '*').
	self assert: ((EbiosRMRapport session: principale session) html contenu includesSubstring: 'Proposé par un robot, pas encore validé : 1 élément(s)').
	principale montrerPropositions presenter toutValider click.
	self assertEmpty: etude propositions.
	self deny: (principale bandeau label includesSubstring: 'à valider')
]

{ #category : 'tests' }
EbiosRMFenetreRobotTest >> testCompleterLaBase [
	"The answer completes the lists of the study, and the base is written only once it is validated (J72)."

	| demande import page fichier avant |
	demande := (EbiosRMDemandeRobot toutesPour: etude) detect: [ :d | d titre = 'Compléter les actions élémentaires de la base' ].
	self assert: (demande texte includesSubstring: 'ne recopie ni les fiches méthode de l''ANSSI').
	demande contenu: #categoriesActions coche: true.
	self assert: (demande texte includesSubstring: 'par leur nom exact').
	avant := etude actionsElementaires size.
	import := (EbiosRMReponseRobot texte: '{"categoriesActions":[{"libelle":"Sabotage industriel","phase":"Exploiter"}],
"actionsElementaires":[{"libelle":"Dérèglement d''un automate","categorie":"Sabotage industriel"},{"libelle":"Perdue","categorie":"Absente"}]}' etude: etude) import.
	import importer.
	self assert: etude actionsElementaires size equals: avant + 1.
	self assert: etude actionsElementaires last phase libelle equals: 'Exploiter'.
	self assert: etude propositionsDeBase size equals: 2.
	page := EbiosRMPage pour: 'options' session: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	page ecrireBase close.
	etude valider: etude propositions.
	fichier := (FileLocator temp / ('ebiosrm-base-' , UUID new asString36 , '.json')) asFileReference.
	[
	(page ecrireBaseDans: fichier) close.
	self assert: ((EbiosRMBaseConnaissances lire: fichier) section: 'actions') last keys size > 1 ] ensure: [ fichier ensureDelete ]
]

{ #category : 'tests' }
EbiosRMFenetreRobotTest >> testAttaquantDesChemins [
	"The robot must know who follows a path (J70); nothing of it without the box."

	| demande scenario |
	scenario := etude scenariosStrategiques first.
	demande := EbiosRMDemandeRobot pour: '4a' etude: etude.
	self deny: (demande texte includesSubstring: scenario couple libelle).
	demande contenu: #chemins coche: true.
	self assert: (demande texte includesSubstring: 'Attaquant : ' , scenario couple source libelle , ' ; objectif visé : ' , scenario couple libelle)
]

{ #category : 'tests' }
EbiosRMFenetreRobotTest >> testVoirUneProposition [
	"« Voir » shows the row, in its tab; the menu does not open the list twice (W5)."

	| principale propositions bien |
	principale := EbiosRMFenetrePrincipale new.
	principale open.
	[
	principale adopter: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	bien := etude biensSupports last.
	etude executer: 'Proposer' pendant: [ etude proposer: { etude evenementsRedoutes last } activite: '1c'. etude proposer: { bien } activite: '1b' ].
	propositions := principale montrerPropositions.
	self assert: principale montrerPropositions identicalTo: propositions.
	propositions presenter liste tableau choisirLigne: (etude propositions detect: [ :p | p activite = '1c' ]).
	propositions presenter voirSelection.
	self assert: principale activite equals: '1c'.
	self assert: principale page liste tableau selectedItems asArray equals: { etude evenementsRedoutes last }.
	propositions presenter liste tableau choisirLigne: (etude propositions detect: [ :p | p activite = '1b' ]).
	propositions presenter voirSelection.
	self assert: principale activite equals: '1b'.
	self assert: principale page onglets selectedPage title equals: 'Biens supports'.
	self assert: propositions isOpen.
	principale adopter: (EbiosRMSession etude: EbiosRMEtude nouvelle format: EbiosRMFormatEtude new fichier: nil).
	self deny: propositions isOpen ] ensure: [ principale withWindowDo: [ :w | w close ] ]
]

{ #category : 'tests' }
EbiosRMFenetreRobotTest >> testRaccourciPendantLaSaisie [
	"Ctrl+S in a cell takes the text first (W5); Ctrl+W of Pharo is not on the main window."

	| principale fenetrePrincipale tableau er |
	principale := EbiosRMFenetrePrincipale new.
	fenetrePrincipale := principale open.
	[
	principale adopter: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '1c'.
	tableau := principale page liste tableau.
	er := etude evenementsRedoutes first.
	tableau editer: er colonne: (tableau columns detect: [ :c | c title = 'Événement redouté' ]).
	(tableau instVarNamed: #champCourant) text: 'Un autre nom'.
	principale terminerSaisie.
	self assert: er libelle equals: 'Un autre nom'.
	self deny: tableau estEnSaisie.
	self deny: (fenetrePrincipale adapter widget kmDispatcher targets anySatisfy: [ :each | each category name = #WindowShortcuts ]).
	self
		assert: (fenetrePrincipale adapter widget kmDispatcher directKeymaps allEntries keymaps count: [ :each | each shortcut printString asLowercase endsWith: '+ w' ])
		equals: 1 ] ensure: [ principale withWindowDo: [ :w | w close ] ]
]

{ #category : 'tests' }
EbiosRMFenetreRobotTest >> testAnnulerDepuisUnTexteDeControle [
	"Ctrl+Z in the text of a check goes to the study (J74): the editor of Pharo kept it."

	| principale zone raccourcis er |
	principale := EbiosRMFenetrePrincipale new.
	principale open.
	[
	principale adopter: (EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil).
	principale aller: '1c'.
	er := etude evenementsRedoutes first.
	principale page basculerRetenu: er.
	self deny: er retenu.
	zone := principale page controle adapter widget textArea.
	raccourcis := zone kmDispatcher directKeymaps allEntries keymaps select: [ :each | each shortcut = $z ctrl ].
	self assert: raccourcis size equals: 1.
	raccourcis anyOne action value.
	self assert: er retenu ] ensure: [ principale withWindowDo: [ :w | w close ] ]
]
