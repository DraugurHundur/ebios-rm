"
I test the imports of the pages added in J67 (1a, 2b, 2c, 3b, 3c, 5a, 5b) and J70 (4b, 5c), with the example of the guide: what a page exports as CSV is read back without change nor duplicate, and rebuilds a study where it was erased.
"
Class {
	#name : 'EbiosRMImportPagesTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'session',
		'etude'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'accessing' }
EbiosRMImportPagesTest class >> defaultTimeLimit [

	^ 60 seconds
]

{ #category : 'private' }
EbiosRMImportPagesTest >> csv: unTitre de: unCode [
	"What the page exports: the text of the CSV file of the table unTitre."

	| contenu |
	contenu := (self page: unCode) contenusExport detect: [ :c | (c isKindOf: EbiosRMContenuTableau) and: [ c titre beginsWith: unTitre ] ].
	^ EbiosRMExportCsv contenu: contenu lignesCsv
]

{ #category : 'private' }
EbiosRMImportPagesTest >> importer: unTexte dans: unCode [

	| import |
	import := self lire: unTexte dans: unCode.
	import politique: #mettreAJour; analyser.
	self assert: import messages equals: #(  ).
	import importer.
	^ import
]

{ #category : 'private' }
EbiosRMImportPagesTest >> lire: unTexte dans: unCode [

	^ (EbiosRMImport donnees: (EbiosRMDonneesImport csv: unTexte) modele: (self page: unCode) modeleImport)
		  analyser;
		  yourself
]

{ #category : 'private' }
EbiosRMImportPagesTest >> page: unCode [

	^ EbiosRMPage pour: unCode session: session
]

{ #category : 'running' }
EbiosRMImportPagesTest >> setUp [

	super setUp.
	EbiosRMPreferences oublier.
	etude := EbiosRMExempleBiotech atelier5.
	session := EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil
]

{ #category : 'private' }
EbiosRMImportPagesTest >> tableaux [
	"Activity -> start of the title of a table that it exports and imports."

	^ {
		  ('1a' -> 'Participants').
		  ('1a' -> 'Planning').
		  ('1c' -> 'Événements').
		  ('2b' -> 'Évaluation').
		  ('2c' -> 'Couples SR/OV retenus').
		  ('2c' -> 'Couples SR/OV non retenus').
		  ('2c' -> 'Rapprochement').
		  ('3b' -> 'Scénarios').
		  ('3b' -> 'Chemins').
		  ('3c' -> 'Mesures').
		  ('3c' -> 'Détail').
		  ('4b' -> 'Cotation').
		  ('5a' -> 'Synthèse').
		  ('5b' -> 'Stratégie').
		  ('5b' -> 'Plan').
		  ('5c' -> 'Synthèse').
		  ('5c' -> 'Liste') }
]

{ #category : 'private' }
EbiosRMImportPagesTest >> completer [
	"What the example does not have: a forced level, a chosen relevance, a strategy, measures with every field."

	etude scenariosStrategiques first forcer: #gravite a: (etude echelleDe: 'gravite') niveaux last justification: 'pic d''épidémie (hiver) : pire cas'.
	etude executer: 'Compléter' pendant: [
		etude scenariosStrategiques first description: 'Ligne 1' , String lf , '=2 ; « suite »'.
		etude couples first choisirPertinence: (EbiosRMCouple pertinences detect: [ :p | p ~= etude couples first pertinence ]).
		etude scenariosStrategiques last ajouter: (EbiosRMCheminAttaque libelle: 'Chemin encore vide') dans: #chemins.
		etude mesuresEcosysteme first in: [ :m |
			etude ajouter: (EbiosRMMesureEcosysteme libelle: m libelle partiePrenante: (etude partiesPrenantes detect: [ :p | p ~~ m partiePrenante ])) dans: #mesuresEcosysteme ].
		etude mesures first
			avancement: 40;
			charge: 2.5;
			priorite: EbiosRMMesure priorites first;
			elements: { etude valeursMetier first. etude biensSupports first };
			commentaires: 'À revoir'.
		etude mesures second
			categorie: nil;
			statut: 'Terminé';
			echeance: (Date year: 2027 month: 6 day: 30).
		etude ajouter: (EbiosRMRisque evenement: etude evenementsRedoutes first) dans: #risques.
		etude ajouter: ((EbiosRMRisque libelle: 'Incendie')
				 graviteDirecte: (etude echelleDe: 'gravite') niveaux second;
				 vraisemblanceDirecte: (etude echelleDe: 'vraisemblance') niveaux first;
				 yourself) dans: #risques ].
	etude risques first forcer: #strategie a: (EbiosRMStrategie toutes detect: [ :s | s ~= etude risques first strategie ]) justification: 'Décision du comité'
]

{ #category : 'tests' }
EbiosRMImportPagesTest >> testReimporterSansDoublon [
	"The success criterion of J67."

	self completer.
	self tableaux do: [ :paire |
		| import |
		import := self lire: (self csv: paire value de: paire key) dans: paire key.
		self assert: paire value -> import messages equals: paire value -> #(  ).
		self assert: import lignes notEmpty.
		self
			assert: paire value -> (import lignes reject: [ :l | l statut = #identique ] thenCollect: [ :l | l numero -> l remarque ])
			equals: paire value -> #(  ).
		self deny: import peutImporter ]
]

{ #category : 'tests' }
EbiosRMImportPagesTest >> testReconstruire [
	"A study that stops at the ecosystem gets the rest from the files, in the order of the workshops: read again, they change nothing. Each import is undone at once."

	| fichiers nombre |
	self completer.
	"The feared events are already there. The operational scenarios are not in a file of a page: their ratings neither, nor the levels that come from them."
	fichiers := (self tableaux reject: [ :paire | #( '1c' '4b' '5c' ) includes: paire key ]) collect: [ :paire | paire -> (self csv: paire value de: paire key) ].
	etude := EbiosRMExempleBiotech atelier3a.
	session := EbiosRMSession etude: etude format: EbiosRMFormatEtude new fichier: nil.
	etude executer: 'Effacer' pendant: [
		#( #participants #planning ) do: [ :nom | (etude perform: nom) copy do: [ :x | etude retirer: x de: nom ] ].
		etude couples do: [ :c |
			c
				motivation: nil;
				ressources: nil;
				activite: nil;
				justification: '';
				priorite: nil;
				motifChoix: '';
				evenements: #(  );
				choisirPertinence: nil ] ].
	fichiers do: [ :f | f value lines size > 1 ifTrue: [ self importer: f value dans: f key key ] ].
	fichiers do: [ :f |
		| import |
		import := self lire: f value dans: f key key.
		self
			assert: f key value -> (import lignes reject: [ :l | l statut = #identique ] thenCollect: [ :l | l numero -> l remarque ])
			equals: f key value -> #(  ) ].
	nombre := etude mesures size.
	self assert: nombre > 5.
	etude journal annuler.
	etude journal annuler.
	self assert: etude mesures isEmpty.
	self assert: etude risques notEmpty
]

{ #category : 'tests' }
EbiosRMImportPagesTest >> testElementsDUneAutreEtude [
	"A reference may be that of something else in another study: the names are checked, and a missing element is not created halfway."

	| import couple risque |
	couple := etude couples first.
	import := self lire: 'Couple;Objectif visé;Motivation' , String lf , couple designationCourte , ';Tout autre chose;Faible' , String lf , 'SR9 / OV99;Inconnu;Faible' dans: '2b'.
	self assert: import messages size equals: 2.
	self assert: (import messages first includesSubstring: 'Ce n''est pas le même élément').
	self assert: (import messages second includesSubstring: 'activité 2a').
	self deny: import peutImporter.
	import := self lire: 'Scénario;Chemin d''attaque;N°;Événement' , String lf , 'SS1 Inconnu;CA1 Chemin;1;Intrusion' dans: '3b'.
	self assert: (import messages first includesSubstring: '« SS1 Inconnu » n''est pas dans l''étude').
	"One risk for a path."
	risque := etude risques first.
	import := self lire: 'Risque;Scénario ou événement' , String lf , 'Un autre nom;' , risque origine reference dans: '5a'.
	self assert: (import messages first includesSubstring: 'a déjà un risque')
]

{ #category : 'tests' }
EbiosRMImportPagesTest >> testFichierDUnTableur [
	"A plan kept in a spreadsheet: free order of the columns, no reference, some columns only."

	| import mesure nombre |
	nombre := etude mesures size.
	import := self importer: 'Statut;Échéance;Mesure de sécurité;Risques;Charge' , String lf , '40 %;6 mois;Tester les sauvegardes;R1, r2;2,5' , String lf , ';;Former les équipes;;' dans: '5b'.
	self assert: import modele titre equals: 'Importer des mesures de sécurité'.
	self assert: etude mesures size equals: nombre + 2.
	mesure := etude mesures at: nombre + 1.
	self assert: mesure avancement equals: 40.
	self assert: mesure risques asArray equals: (etude risques first: 2) asArray.
	self assert: mesure charge equals: 2.5.
	self assert: etude mesures last statut equals: 'À lancer'.
	etude journal annuler.
	self assert: etude mesures size equals: nombre
]

{ #category : 'tests' }
EbiosRMImportPagesTest >> testTableauNonImportable [
	"A computed table is refused, with the tables that the page imports."

	self should: [ self lire: (self csv: 'Classes' de: '5b') dans: '5b' ] raise: EbiosRMFichierIllisible whoseDescriptionIncludes: 'Importer des mesures de sécurité' description: 'tableaux attendus'.
	self should: [ self lire: (self csv: 'Cadre' de: '1a') dans: '1a' ] raise: EbiosRMFichierIllisible whoseDescriptionIncludes: 'Importer le planning' description: 'tableaux attendus'
]

{ #category : 'tests' }
EbiosRMImportPagesTest >> testNiveauCibleIllisible [

	| partie import |
	partie := etude partiesPrenantes first.
	import := self lire: 'Partie prenante;Niveaux cibles' , String lf , partie reference , ' ' , partie libelle , ';Beauté 1 → 2' dans: '3c'.
	self assert: (import messages first includesSubstring: 'illisible : « Beauté 1 → 2 »')
]

{ #category : 'tests' }
EbiosRMImportPagesTest >> testCotesEtNiveauxResiduels [
	"As a robot answers: ratings of actions, residual levels (J70)."

	| scenario risque import |
	scenario := etude scenariosOperationnels first.
	import := self importer: 'Scénario;N°;Probabilité de succès;Difficulté technique' , String lf , 'SO1;1;Pr1;Diff4' dans: '4b'.
	self assert: scenario actions first probabilite texte equals: 'Pr1'.
	self assert: scenario actions first difficulte texte equals: 'Diff4'.
	import := self lire: 'Scénario;N°;Action;Probabilité de succès' , String lf , 'SO1;99;;Pr1' , String lf , 'SO1;1;Tout autre chose;Pr2' dans: '4b'.
	self assert: import messages size equals: 2.
	risque := etude risques fifth.
	import := self importer: 'Réf.;Gravité résiduelle;Vraisemblance résiduelle;Justification' , String lf , 'R5;G1;V1;Grâce aux mesures' dans: '5c'.
	self assert: import modele titre equals: 'Importer les niveaux résiduels des risques'.
	self assert: risque graviteResiduelle texte equals: 'G1'.
	self assert: risque vraisemblanceResiduelle texte equals: 'V1'.
	self assert: risque justificationResiduelle equals: 'Grâce aux mesures'
]

{ #category : 'tests' }
EbiosRMImportPagesTest >> testReimporterChaqueOnglet [
	"The pages with tabs: the table of each tab that imports is read back without change (W5)."

	| principale nombre |
	principale := EbiosRMFenetrePrincipale new.
	principale open.
	[
	principale adopter: session.
	nombre := 0.
	#( '1b' '2a' '3a' '4a' ) do: [ :code |
		principale aller: code.
		principale page onglets pages do: [ :onglet |
			| modele |
			principale page onglets selectPage: onglet.
			modele := principale page modeleImport.
			modele ifNotNil: [
				| exportes lus |
				exportes := principale page contenusExport select: [ :c | c isKindOf: EbiosRMContenuTableau ].
				lus := exportes collect: [ :c |
					       (EbiosRMImport donnees: (EbiosRMDonneesImport csv: (EbiosRMExportCsv contenu: c lignesCsv)) modele: principale page modeleImport)
						       analyser;
						       yourself ].
				nombre := nombre + 1.
				self assert: code -> onglet title -> (lus anySatisfy: [ :i | i lignes notEmpty and: [ i lignes allSatisfy: [ :l | l statut = #identique ] ] ]) equals: code -> onglet title -> true ] ] ].
	self assert: nombre > 8 ] ensure: [ principale withWindowDo: [ :w | w close ] ]
]

{ #category : 'tests' }
EbiosRMImportPagesTest >> testEvenementNonRetenu [
	"J74: the box of activity 1c, its reason, its check; the exported table brings it back; the grid and the coverage leave the event out."

	| principale page er colonne import |
	principale := EbiosRMFenetrePrincipale new.
	principale open.
	[
	principale adopter: session.
	principale aller: '1c'.
	page := principale page.
	er := session etude evenementsRedoutes first.
	colonne := page liste tableau columns detect: [ :c | c title = 'Motif si non retenu' ].
	self assert: (page controle text asString beginsWith: 'Tous les événements').
	page basculerRetenu: er.
	self deny: er retenu.
	self assert: (page controle text asString includesSubstring: er reference , ' : non retenu, sans motif').
	session etude executer: 'Motif' pendant: [ er motifNonRetenu: 'Hors périmètre' ].
	import := EbiosRMImport
		          donnees: (EbiosRMDonneesImport csv: (EbiosRMExportCsv contenu: page contenusExport first lignesCsv))
		          modele: page modeleImport.
	import analyser.
	self assert: (import lignes allSatisfy: [ :l | l statut = #identique ]).
	session etude executer: 'Retenir' pendant: [ er retenu: true ].
	import := EbiosRMImport
		          donnees: (EbiosRMDonneesImport csv: 'Événement redouté;Retenu;Motif si non retenu' , String lf , er libelle , ';Non;Hors périmètre')
		          modele: page modeleImport.
	import analyser.
	import politique: #mettreAJour.
	import importer.
	self deny: er retenu.
	self assert: er motifNonRetenu equals: 'Hors périmètre'.
	principale aller: '2c'.
	self deny: (principale page grille items includes: er).
	principale aller: '5a'.
	self deny: (principale page contenuCouverture lignes anySatisfy: [ :l | l second beginsWith: er reference , ' ' ]) ] ensure: [ principale withWindowDo: [ :w | w close ] ]
]
