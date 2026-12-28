"
I test the import engine (J24): reading CSV and JSON files, errors located by line, duplicates, an import undone in one step.
"
Class {
	#name : 'EbiosRMImportTest',
	#superclass : 'TestCase',
	#instVars : [
		'base',
		'dossier'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'running' }
EbiosRMImportTest >> csvExporte [
	"The table of the actions of phase « Rentrer », as written by the trial screen of J23."

	| export |
	export := EbiosRMExportation titre: 'Étude d''essai' mention: 'Diffusion restreinte' version: '1.0'.
	export date: (Date newDay: 16 month: 12 year: 2026).
	export ecrireCsv: ((EbiosRMContenuTableau
			  titre: '2. Actions élémentaires du scénario opérationnel'
			  entetes: #( 'Action élémentaire' 'Phase' 'Pr' 'Diff' 'Pr cumulée' 'Diff cumulée' )
			  lignes: #( #( 'Intrusion via un canal d''accès préexistant' 'Rentrer' 2 1 2 1 ) #( 'Intrusion via mail de hameçonnage sur service RH' 'Rentrer' 4 1 3 1 )
				     #( 'Intrusion via le site du CE (point d''eau)' 'Rentrer' 4 1 3 1 ) #( 'Corruption d''un personnel de l''équipe R&D' 'Rentrer' 1 2 1 2 )
				     #( 'Corruption d''un prestataire d''entretien des locaux' 'Rentrer' 3 2 2 2 ) #( 'Clé USB piégée connectée sur un poste R&D' 'Rentrer' 3 1 2 1 ) ))
			  note: 'Phase = Rentrer – 6 sur 12 lignes';
			  yourself)
		dans: dossier / 'actions.csv'.
	^ dossier / 'actions.csv'
]

{ #category : 'running' }
EbiosRMImportTest >> importDe: desDonnees [

	^ (EbiosRMImport donnees: desDonnees modele: base modeleImport)
		  analyser;
		  yourself
]

{ #category : 'running' }
EbiosRMImportTest >> setUp [

	super setUp.
	dossier := FileSystem memory / 'imports'.
	dossier ensureCreateDirectory.
	base := EbiosRMEssaiBaseActions exemple
]

{ #category : 'tests' }
EbiosRMImportTest >> testAnalyseDesDoublons [

	| import |
	import := self importDe: (EbiosRMDonneesImport lireFichier: self csvExporte).
	self assert: import erreurs isEmpty.
	self assert: (import lignes collect: [ :each | each statut ]) asArray equals: #( #doublon #identique #nouvelle #nouvelle #nouvelle #nouvelle ).
	self assert: import lignes first remarque equals: 'Pr : 3 → 2'.
	self assert: import lignes second element identicalTo: base actions third.
	self assert: (import actionDe: import lignes first) equals: 'Gardée telle quelle'.
	self assert: import avertissements asArray equals: #( 'Colonne « Pr cumulée » calculée par l''application : elle n''est pas importée.'
		   'Colonne « Diff cumulée » calculée par l''application : elle n''est pas importée.' ).
	self assert: import bilan equals: '6 lignes lues : 4 ajoutée(s), 1 déjà dans l''étude, gardée(s) telle(s) quelle(s), 1 déjà présente(s), identique(s).'.
	import politique: #mettreAJour.
	self assert: (import actionDe: import lignes first) equals: 'Mise à jour'.
	self assert: import lignesAImporter size equals: 5
]

{ #category : 'tests' }
EbiosRMImportTest >> testColonneManquante [

	| import |
	import := self importDe: (EbiosRMDonneesImport csv: 'Action;Probabilité' , String crlf , 'Intrusion;2').
	self assert: import erreurs asArray equals: #( 'La colonne « Action élémentaire » manque : elle est obligatoire. Colonnes du fichier : Action, Probabilité.'
		   'La colonne « Phase » manque : elle est obligatoire. Colonnes du fichier : Action, Probabilité.' ).
	self deny: import peutImporter.
	self assert: (import actionDe: import lignes first) equals: 'Non importée'.
	self should: [ import importer ] raise: Error
]

{ #category : 'tests' }
EbiosRMImportTest >> testCsvDUnTableur [
	"Commas, a quoted field over two lines, trailing empty fields, Windows-1252, the apostrophe of a formula."

	| donnees octets |
	"'é' asByteArray is the byte E9: Windows-1252, not UTF-8."
	octets := #[ 16r4E 16r6F 16r6D 16r2C 16r50 16r72 16r2C 16r2C 16r0D 16r0A ] , ('"Clé, ""USB""' , String cr , 'piégée",3,,' , String crlf , '''=1+1,2' , String crlf) asByteArray.
	donnees := EbiosRMDonneesImport csv: (EbiosRMLecteurCsv decoder: octets).
	self assert: donnees colonnes equals: #( 'Nom' 'Pr' ).
	self assert: (donnees lignes collect: [ :each | each numero ]) asArray equals: #( 2 4 ).
	self assert: (donnees lignes first valeurs at: 'Nom') equals: 'Clé, "USB"' , String lf , 'piégée'.
	self assert: (donnees lignes second valeurs at: 'Nom') equals: '=1+1'.
	self assert: (donnees lignes allSatisfy: [ :each | each erreurs isEmpty ])
]

{ #category : 'tests' }
EbiosRMImportTest >> testCsvExporte [
	"The lines that the export writes before the table are skipped, and kept."

	| donnees |
	donnees := EbiosRMDonneesImport lireFichier: self csvExporte.
	self assert: donnees nomFichier equals: 'actions.csv'.
	self assert: (donnees provenance at: 'Filtre') equals: 'Phase = Rentrer – 6 sur 12 lignes'.
	self assert: (donnees provenance at: 'Étude') equals: 'Étude d''essai'.
	self assert: donnees colonnes equals: #( 'Action élémentaire' 'Phase' 'Pr' 'Diff' 'Pr cumulée' 'Diff cumulée' ).
	self assert: donnees lignes size equals: 6.
	self assert: donnees lignes first numero equals: 9.
	self assert: (donnees lignes last valeurs at: 'Action élémentaire') equals: 'Clé USB piégée connectée sur un poste R&D'
]

{ #category : 'tests' }
EbiosRMImportTest >> testDecodage [

	self assert: (EbiosRMLecteurCsv decoder: #[ 16rEF 16rBB 16rBF 16rC3 16rA9 ]) equals: 'é'.
	self assert: (EbiosRMLecteurCsv decoder: #[ 16rC3 16rA9 ]) equals: 'é'.
	self assert: (EbiosRMLecteurCsv decoder: #[ 16r80 16rE9 16r9C ]) equals: '€éœ'
]

{ #category : 'tests' }
EbiosRMImportTest >> testErreursLocaliseesParLigne [

	| texte import |
	texte := String crlf join: #( 'Action élémentaire;Phase;Pr;Diff' 'Intrusion;Rentrer;7;1' ';Trouver;2;2' 'Exfiltration;Exfiltrer;2;2' 'Latéralisation;trouver;3;3;;' 'Collecte;Exploiter;2;2;oups'
		         'LATÉRALISATION;Trouver;1;1' ).
	import := self importDe: (EbiosRMDonneesImport csv: texte).
	self assert: import messages asArray equals: #( 'Ligne 2 : Pr : La valeur doit être comprise entre 1 et 4.' 'Ligne 3 : Action élémentaire : Ce champ est obligatoire.'
		   'Ligne 4 : Phase : Valeur attendue parmi : Connaître, Rentrer, Trouver, Exploiter.'
		   'Ligne 6 : 5 valeurs pour 4 colonnes : vérifiez les séparateurs et les guillemets.' ).
	self assert: (import lignes collect: [ :each | each statut ]) asArray equals: #( #erreur #erreur #erreur #nouvelle #erreur #repetee ).
	self assert: (import lignes at: 4) lues values asArray equals: #( 'Latéralisation' 'Trouver' 3 3 ).
	self assert: (import lignes at: 6) remarque equals: 'Même Action élémentaire que la ligne 5'.
	self assert: import bilan equals: '6 lignes lues : 1 ajoutée(s), 1 répétée(s) dans le fichier, ignorée(s), 4 en erreur, non importée(s).'.
	import importer.
	self assert: base actions size equals: 4.
	self assert: base actions last intitule equals: 'Latéralisation'.
	self assert: base actions last phase equals: 3
]

{ #category : 'tests' }
EbiosRMImportTest >> testFichierIllisible [

	#( #( 'Nom;Pr' 'a;"b' ) 'Ligne 2 : un guillemet ouvert n''est jamais fermé.'
	   #( 'Nom;Pr;Nom' 'a;b;c' ) 'Ligne 1 : la colonne « Nom » apparaît deux fois.'
	   #( 'Mention de protection;X' 'Nom;Pr' ) 'L''en-tête d''export de ce fichier n''est pas suivi d''une ligne vide : le début du tableau est introuvable.'
	   #( '' ';;' ) 'Ce fichier ne contient aucun tableau.' ) pairsDo: [ :lignes :message |
		self
			should: [ EbiosRMDonneesImport csv: (String crlf join: lignes) ]
			raise: EbiosRMFichierIllisible
			withExceptionDo: [ :e | self assert: e messageText equals: message ] ].
	self
		should: [ EbiosRMDonneesImport json: '[' , String lf , '{ "a": 1 },' , String lf , '{ "a": 2 ' , String lf , ']' ]
		raise: EbiosRMFichierIllisible
		withExceptionDo: [ :e | self assert: (e messageText beginsWith: 'Ligne 4 : ') ].
	self should: [ EbiosRMDonneesImport json: '{ "a": 1 }' ] raise: EbiosRMFichierIllisible
]

{ #category : 'tests' }
EbiosRMImportTest >> testImportAnnulableDUnBloc [

	| import journal |
	journal := base journal.
	import := self importDe: (EbiosRMDonneesImport lireFichier: self csvExporte).
	import politique: #mettreAJour.
	self assert: import importer equals: 5.
	self assert: base actions size equals: 7.
	self assert: (base actions collect: [ :each | each intitule ]) asArray equals: #( 'Reconnaissance externe sources ouvertes' 'Intrusion via un canal d''accès préexistant'
		   'intrusion via mail de hameçonnage sur service RH' 'Intrusion via le site du CE (point d''eau)' 'Corruption d''un personnel de l''équipe R&D'
		   'Corruption d''un prestataire d''entretien des locaux' 'Clé USB piégée connectée sur un poste R&D' ).
	self assert: base actions second probabilite equals: 2.
	self assert: (base actions at: 5) difficulte equals: 2.
	self assert: journal libelleAnnuler equals: 'Importer des actions élémentaires (actions.csv)'.
	journal annuler.
	self assert: base actions size equals: 3.
	self assert: base actions second probabilite equals: 3.
	self deny: journal peutAnnuler.
	journal retablir.
	self assert: base actions size equals: 7.
	self assert: base actions second probabilite equals: 2
]

{ #category : 'tests' }
EbiosRMImportTest >> testImportEchoueSansTrace [
	"An error in the middle of the import takes back what was already done."

	| import modele |
	modele := base modeleImport.
	modele existants: [ base actions ] creer: [ EbiosRMEssaiAction new ] ajouter: [ :a |
		a intitule = 'C' ifTrue: [ self error: 'panne' ].
		base ajouter: a dans: #actions ].
	import := EbiosRMImport donnees: (EbiosRMDonneesImport csv: 'Action élémentaire;Phase' , String crlf , 'B;Rentrer' , String crlf , 'C;Trouver') modele: modele.
	import analyser.
	self should: [ import importer ] raise: Error.
	self assert: base actions size equals: 3.
	self deny: base journal peutAnnuler
]

{ #category : 'tests' }
EbiosRMImportTest >> testJson [

	| texte donnees import |
	texte := '[' , String lf , '  { "Action élémentaire": "Intrusion via le site du CE (point d''eau)", "Phase": "Rentrer", "Probabilité": 4, "Diff": 1 },' , String lf
	         , '  { "Action élémentaire": "Collecte", "Phase": "Exploiter", "Probabilité": 9 },' , String lf , '  "texte seul",' , String lf
	         , '  { "Action élémentaire": "Exfiltration", "Phase": ["Exploiter"] }' , String lf , ']'.
	donnees := EbiosRMDonneesImport json: texte.
	self assert: donnees colonnes equals: #( 'Action élémentaire' 'Phase' 'Probabilité' 'Diff' ).
	self assert: (donnees lignes collect: [ :each | each numero ]) asArray equals: #( 2 3 4 5 ).
	import := self importDe: donnees.
	self assert: import messages asArray equals: #( 'Ligne 3 : Probabilité : La valeur doit être comprise entre 1 et 4.' 'Ligne 4 : Un objet entre accolades est attendu ici.'
		   'Ligne 5 : Phase : un texte ou un nombre est attendu, pas une liste ni un objet.' ).
	self assert: import lignes first statut equals: #nouvelle.
	self assert: (import lignes first lues values) asArray equals: #( 'Intrusion via le site du CE (point d''eau)' 'Rentrer' 4 1 )
]

{ #category : 'tests' }
EbiosRMImportTest >> testRienAImporter [

	| import |
	import := self importDe: (EbiosRMDonneesImport csv: 'Action élémentaire;Phase;Pr' , String crlf , 'Intrusion via un canal d''accès préexistant;Rentrer;3').
	self assert: import lignes first statut equals: #identique.
	self deny: import peutImporter.
	self assert: import bilan equals: '1 ligne lue : 1 déjà présente(s), identique(s).'
]
