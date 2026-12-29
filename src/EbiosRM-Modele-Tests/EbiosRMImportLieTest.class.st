"
I test the files of linked tables (J66): the example of the guide written then read back, one file per workshop; the links; the errors, which import nothing.
"
Class {
	#name : 'EbiosRMImportLieTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMImportLieTest >> lire: unTexte dans: uneEtude [

	^ (EbiosRMImportLie texte: unTexte etude: uneEtude)
		  analyser;
		  yourself
]

{ #category : 'private' }
EbiosRMImportLieTest >> ateliers [

	^ #( #( #participants #planning #missions #valeursMetier #biensSupports #evenementsRedoutes #referentiels ) #( #sourcesRisque #couples )
	     #( #partiesPrenantes #scenariosStrategiques #mesuresEcosysteme ) #( #biensSupports #scenariosOperationnels ) #( #risques #mesures ) )
]

{ #category : 'tests' }
EbiosRMImportLieTest >> testExempleUnFichierParAtelier [
	"The criterion of J66: the example of the guide, imported in one file per workshop in an empty study."

	| modele etude cadre |
	modele := EbiosRMExempleBiotech atelier5.
	etude := EbiosRMEtude nouvelle.
	cadre := (EbiosRMExportLie de: modele) document at: 'cadre'.
	self ateliers doWithIndex: [ :sections :i |
		| document import |
		document := (EbiosRMExportLie de: modele) sections: sections; document.
		i = 1 ifTrue: [ document at: 'cadre' put: cadre ].
		import := self lire: (STONJSON toStringPretty: document) dans: etude.
		self assert: import erreurs asArray equals: #(  ).
		self assert: import avertissements asArray equals: #(  ).
		import importer ].
	self assert: (EbiosRMExportLie de: etude) texte equals: (EbiosRMExportLie de: modele) texte.
	self assert: (etude evenementsRedoutes collect: [ :e | e reference ]) equals: (modele evenementsRedoutes collect: [ :e | e reference ]).
	self assert: (etude cheminsAttaque collect: [ :c | c reference -> c suite ]) equals: (modele cheminsAttaque collect: [ :c | c reference -> c suite ]).
	self assert: (etude risques collect: [ :r | { r reference. r gravite texte. r vraisemblance texte. r graviteResiduelle texte. r vraisemblanceResiduelle texte } ]) equals: (modele risques collect: [ :r | { r reference. r gravite texte. r vraisemblance texte. r graviteResiduelle texte. r vraisemblanceResiduelle texte } ]).
	5 timesRepeat: [ etude journal annuler ].
	self assertEmpty: etude missions , etude risques , etude couples.
	self assert: etude objectifs equals: ''
]

{ #category : 'tests' }
EbiosRMImportLieTest >> testDeuxFoisLeMemeFichier [
	"What the study already has stays as it is, and is not doubled."

	| etude texte import avant |
	etude := EbiosRMExempleBiotech atelier3c.
	texte := (EbiosRMExportLie de: etude) texte.
	avant := etude objets size.
	import := self lire: texte dans: etude.
	self assert: import erreurs asArray equals: #(  ).
	self deny: import peutImporter.
	self assert: (import lignes allSatisfy: [ :l | l statut = #identique ]).
	import := self lire: '{"valeursMetier":[{"libelle":"FABRIQUER des vaccins","description":"autre"},{"libelle":"Vendre"}],
"evenementsRedoutes":[{"libelle":"Vente impossible","valeurMetier":"vendre"},{"libelle":"Autre","valeurMetier":"VM2 – Fabriquer"}]}' dans: etude.
	self assert: import bilan equals: '4 éléments lus : 3 ajouté(s), 1 déjà présent(s), gardé(s) tel(s) quel(s).'.
	self assert: import importer equals: 3.
	self assert: etude objets size equals: avant + 3.
	self deny: etude valeursMetier second description = 'autre'.
	self assert: (etude evenementsRedoutes last: 2) first valeurMetier reference equals: 'VM4'.
	self assert: etude evenementsRedoutes last valeurMetier reference equals: 'VM2'
]

{ #category : 'tests' }
EbiosRMImportLieTest >> testErreurs [
	"Each error tells its line and its place; nothing is imported."

	| etude import avant |
	etude := EbiosRMExempleBiotech atelier3a.
	avant := etude objets size.
	import := self lire: '{
 "missions": [ {"libelle":"Une mission de plus"} ],
 "evenementsRedoutes": [
  {"libelle":"Un","valeurMetier":"VM9","gravite":"G7"},
  {"description":"sans nom"} ],
 "scenariosStrategiques": [
  {"libelle":"Vol","couple":"OV2","chemins":[
   {"libelle":"Par un tiers","evenements":[{"libelle":"a","partiePrenante":"F9"}]}]}]
}' dans: etude.
	self assert: import erreurs asArray equals: {
			'Ligne 4, evenementsRedoutes 1 (« Un »), valeurMetier : aucun élément ne s''appelle « VM9 ».'.
			('Ligne 4, evenementsRedoutes 1 (« Un »), gravite : Niveau attendu parmi : ' , (', ' join: ((etude echelleDe: 'gravite') niveaux collect: [ :n | n texte , ' ' , n libelle ])) , '.').
			'Ligne 5, evenementsRedoutes 2, libelle : Ce champ est obligatoire.'.
			'Ligne 7, scenariosStrategiques 1 (« Vol »), chemins 1, evenements 1, partiePrenante : aucun élément ne s''appelle « F9 ».' }.
	self assert: import avertissements asArray equals: #( '« description » n''est pas un champ de « evenementsRedoutes » : il n''est pas importé.' ).
	self deny: import peutImporter.
	self should: [ import importer ] raise: Error.
	self assert: etude objets size equals: avant
]

{ #category : 'tests' }
EbiosRMImportLieTest >> testFichiersRefuses [

	| etude |
	etude := EbiosRMEtude nouvelle.
	self should: [ self lire: '{"missions":[' dans: etude ] raise: EbiosRMFichierIllisible.
	#( '[]' '{}' '{"format":"autre","missions":[]}' '{"version":2,"missions":[]}' '{"inconnu":[]}' '{"missions":{}}' '{"missions":["a"]}' '{"cadre":3}'
	   '{"missions":[{"libelle":"a"},{"libelle":"A"}]}' '{"cadre":{"cycleStrategique":"mille"}}' '{"participants":[{"nom":"a","roles":["R"]}]}' ) do: [ :texte |
		| import |
		import := self lire: texte dans: etude.
		self assert: import erreurs size equals: 1.
		self deny: import peutImporter ]
]

{ #category : 'tests' }
EbiosRMImportLieTest >> testCheminsDeMemeNom [
	"Two scenarios with a path of the same name, as a robot wrote in J62."

	| etude import texte |
	etude := EbiosRMExempleBiotech atelier3a.
	texte := '{"scenariosStrategiques":[
 {"libelle":"Vol","couple":"OV2","chemins":[{"libelle":"Par le prestataire","evenements":[{"libelle":"a","partiePrenante":"F3"},{"libelle":"b","evenementRedoute":"ER3"}]}]},
 {"libelle":"Sabotage","couple":"OV1","chemins":[{"libelle":"Par le prestataire","evenements":[{"libelle":"c","evenementRedoute":"ER6"}]}]}],
"mesuresEcosysteme":[{"libelle":"Contrat","partiePrenante":"F3","chemins":["CHEMIN"]}],
"risques":[{"libelle":"R","scenario":"Sabotage","chemin":"Par le prestataire"}]}'.
	import := self lire: (texte copyReplaceAll: 'CHEMIN' with: 'Par le prestataire') dans: etude.
	self assert: import erreurs asArray equals: #( 'Ligne 4, mesuresEcosysteme 1 (« Contrat »), chemins : plusieurs éléments s''appellent « Par le prestataire » ; écrivez « scénario > chemin ».' ).
	import := self lire: (texte copyReplaceAll: 'CHEMIN' with: 'Sabotage > Par le prestataire') dans: etude.
	self assert: import erreurs asArray equals: #(  ).
	import importer.
	self assert: etude mesuresEcosysteme first chemins first equals: etude cheminsAttaque second.
	self assert: etude risques first chemin equals: etude cheminsAttaque second.
	self assert: etude risques first scenario equals: nil.
	self assert: (((EbiosRMExportLie de: etude) document at: 'mesuresEcosysteme') first at: 'chemins') equals: #( 'Sabotage > Par le prestataire' )
]

{ #category : 'tests' }
EbiosRMImportLieTest >> testActionsParRang [
	"Predecessors and operating modes by rank or by name; a loop is refused."

	| etude texte import scenario |
	etude := EbiosRMExempleBiotech atelier3c.
	texte := '{"scenariosOperationnels":[{"libelle":"SO","chemin":"CA1","actions":[
 {"libelle":"a","actionElementaire":"AE1","predecesseurs":[PREMIER]},{"libelle":"b"},{"libelle":"c","predecesseurs":[1,"b"],"operateur":"et"}],
 "versObjectif":["c"],"modes":[{"libelle":"m","actions":[1,3]}]}]}'.
	import := self lire: (texte copyReplaceAll: 'PREMIER' with: '3') dans: etude.
	self assert: import erreurs size equals: 1.
	self assert: (import erreurs first includesSubstring: 'fermerait une boucle').
	import := self lire: (texte copyReplaceAll: 'PREMIER' with: '') dans: etude.
	self assert: import erreurs asArray equals: #(  ).
	import importer.
	scenario := etude scenariosOperationnels first.
	self assert: scenario scenarioStrategique equals: etude scenariosStrategiques first.
	self assert: (scenario actions third predecesseurs collect: [ :a | a libelle ]) equals: #( 'a' 'b' ).
	self assert: scenario actions third operateur equals: #et.
	self assert: scenario versObjectif asArray equals: { scenario actions third }.
	self assert: scenario modes first actions size equals: 2
]
