"
I test what is taken back from the answers of conversational robots (J62, J71): their shapes, the propositions taken or left, the marks « à valider ».
"
Class {
	#name : 'EbiosRMReponseRobotTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMReponseRobotTest >> lire: unTexte dans: uneEtude [

	^ (EbiosRMReponseRobot texte: unTexte etude: uneEtude) import
]

{ #category : 'private' }
EbiosRMReponseRobotTest >> scenario: unCouple partie: unePartie redoute: unRedoute [

	^ '{"scenariosStrategiques":[{"libelle":"Vol des études","couple":"' , unCouple
	  , '","description":"d","chemins":[{"libelle":"Par un tiers","evenements":[{"libelle":"a","partiePrenante":"' , unePartie
	  , '"},{"libelle":"b","evenementRedoute":"' , unRedoute , '"}]}]}]}'
]

{ #category : 'tests' }
EbiosRMReponseRobotTest >> testCiteSansChemin [
	"The text announces ER7, no path leads there: a remark, not a refusal."

	| import |
	import := self
		          lire: ((self scenario: 'OV2' partie: 'F3' redoute: 'ER3') copyReplaceAll: '"description":"d"' with: '"description":"Vise ER3 par F3, et (ER7)."')
		          dans: EbiosRMExempleBiotech atelier3a.
	self assert: import peutImporter.
	self assert: (import lignes first remarque endsWith: 'À relire : le texte cite ER7, mais aucun chemin n''y passe')
]

{ #category : 'tests' }
EbiosRMReponseRobotTest >> testEcarterUneProposition [
	"What is linked to a proposition left out cannot be imported; a duplicate of it can."

	| etude import |
	etude := EbiosRMExempleBiotech atelier1.
	import := self lire: '{"valeursMetier":[{"libelle":"Paie"}],"biensSupports":[{"libelle":"Logiciel de paie","valeursMetier":["Paie"]},{"libelle":"Badgeuse"}]}' dans: etude.
	self assert: (import lignes collect: [ :l | import choixDe: l ]) asArray equals: #( true true true ).
	import basculer: import lignes first.
	self assert: (import lignes collect: [ :l | l statut ]) asArray equals: #( ecartee erreur nouvelle ).
	self assert: (import choixDe: import lignes second) isNil.
	import basculer: import lignes third.
	self deny: import peutImporter.
	import basculer: import lignes first.
	self assert: (import lignes collect: [ :l | l statut ]) asArray equals: #( nouvelle nouvelle ecartee ).
	self assert: import importer equals: 2.
	self assert: etude biensSupports last libelle equals: 'Logiciel de paie'.
	self assert: (etude propositions collect: [ :p | p element libelle ]) equals: #( 'Paie' 'Logiciel de paie' )
]

{ #category : 'tests' }
EbiosRMReponseRobotTest >> testEvenementsRedoutes [
	"Sentences around the JSON, a fence, a comma too many, a severity and a link written in several ways."

	| etude import avant |
	etude := EbiosRMExempleBiotech atelier1.
	avant := etude evenementsRedoutes size.
	import := self lire: 'Voici mes propositions [à relire] :
```json
{"evenementsRedoutes":[
 {"libelle":"Un","valeurMetier":"VM1","impacts":["Impacts financiers"],"gravite":"G3","justification":"j, ]"},
 {"libelle":"Deux","valeurMetier":"VM2 – Fabriquer","impacts":"Impacts juridiques","gravite":2,},
]}
```
Voulez-vous que je continue ?' dans: etude.
	self assert: (import lignes collect: [ :l | l statut -> l remarque ]) asArray equals: { (#nouvelle -> ''). (#nouvelle -> '') }.
	self assert: ((import detailDe: import lignes first) includesSubstring: 'justification : j, ]').
	self assert: import importer equals: 2.
	self assert: etude evenementsRedoutes size equals: avant + 2.
	self assert: (etude evenementsRedoutes at: avant + 1) justification equals: 'j, ]'.
	self assert: (etude evenementsRedoutes at: avant + 1) gravite texte equals: 'G3'.
	self assert: etude evenementsRedoutes last valeurMetier reference equals: 'VM2'.
	self assert: (etude propositionsDe: '1c') size equals: 2.
	self assert: (etude estAValider: etude evenementsRedoutes last).
	self deny: (etude estAValider: etude evenementsRedoutes first).
	"One undo takes all back, marks included."
	etude journal annuler.
	self assert: etude evenementsRedoutes size equals: avant.
	self assertEmpty: etude propositions
]

{ #category : 'tests' }
EbiosRMReponseRobotTest >> testLienInconnu [
	"One proposition in error does not stop the others."

	| etude import |
	etude := EbiosRMExempleBiotech atelier3a.
	import := self lire: (self scenario: 'OV2' partie: 'F9' redoute: 'ER3') dans: etude.
	self deny: import peutImporter.
	self assert: import lignes first remarque equals: 'chemins 1, evenements 1, partiePrenante : aucun élément ne s''appelle « F9 »'.
	import := self lire: '{"evenementsRedoutes":[{"libelle":"Un","valeurMetier":"VM99"},{"libelle":"Deux"}]}' dans: etude.
	self assert: import importer equals: 1.
	self assert: etude evenementsRedoutes last libelle equals: 'Deux'
]

{ #category : 'tests' }
EbiosRMReponseRobotTest >> testMarques [
	"They are saved, go with their element, and are validated in one action."

	| etude relue er |
	etude := EbiosRMExempleBiotech atelier1.
	(self lire: '{"evenementsRedoutes":[{"libelle":"Un"},{"libelle":"Deux"},{"libelle":"Trois"}]}' dans: etude) importer.
	relue := EbiosRMFormatEtude new etudeDepuis: (EbiosRMFormatEtude new texteDe: etude).
	self assert: (relue propositions collect: [ :p | p activite -> p element libelle ]) equals: { ('1c' -> 'Un'). ('1c' -> 'Deux'). ('1c' -> 'Trois') }.
	er := etude evenementsRedoutes last.
	(etude suppressionDe: { er }) executer.
	self assert: etude propositions size equals: 2.
	etude journal annuler.
	self assert: (etude estAValider: er).
	etude valider: { etude propositions first }.
	self assert: etude propositions size equals: 2.
	etude valider: etude propositions.
	self assertEmpty: etude propositions.
	etude journal annuler.
	self assert: etude propositions size equals: 2.
	"Marked once for an activity."
	etude executer: 'Essai' pendant: [ etude proposer: { er. er } activite: '1c' ].
	self assert: etude propositions size equals: 2
]

{ #category : 'tests' }
EbiosRMReponseRobotTest >> testReponseInutilisable [

	| etude |
	etude := EbiosRMExempleBiotech atelier1.
	#( 'Je ne peux pas répondre.' '' '{ "evenementsRedoutes": [ { "libelle": ' '{ "evenementsRedoutes": [ { "libelle": "Un" } ]' '{ pas du JSON }' ) do: [ :t |
		self should: [ self lire: t dans: etude ] raise: EbiosRMFichierIllisible ].
	self assert: (self lire: '{ "autre": [] }' dans: etude) erreurs size equals: 1.
	"The request pasted by mistake, then a whole conversation."
	(EbiosRMDemandeRobot toutesPour: etude) do: [ :d |
		d contenus do: [ :c | c coche: true ].
		self should: [ (EbiosRMReponseRobot texte: d texte etude: etude) json ] raise: EbiosRMFichierIllisible ].
	self assert: ((EbiosRMReponseRobot texte: (EbiosRMDemandeRobot pour: '1b' etude: etude) texte , '```json
{ "missions": [ { "libelle": "Une mission assez longue", "description": "' , (String new: 900 withAll: $a) , '" } ] }
```' etude: etude) json includesSubstring: 'assez longue')
]

{ #category : 'tests' }
EbiosRMReponseRobotTest >> testScenarioComplet [

	| etude import s |
	etude := EbiosRMExempleBiotech atelier3a.
	import := self lire: (self scenario: 'SR1 / OV2' partie: 'F3' redoute: 'ER3') dans: etude.
	import := import peutImporter ifTrue: [ import ] ifFalse: [ self lire: (self scenario: 'OV2' partie: 'F3' redoute: 'ER3') dans: etude ].
	import importer.
	s := etude scenariosStrategiques last.
	self assert: s couple reference equals: 'OV2'.
	self assert: s chemins first suite equals: 'F3 → ER3'.
	self assert: s chemins first reference notNil.
	self assert: s chemins first evenements last reference notNil.
	etude journal annuler.
	self assertEmpty: etude scenariosStrategiques
]

{ #category : 'tests' }
EbiosRMReponseRobotTest >> testEspacesAutour [
	"Seen in a real answer (J70). A level left as in the example is refused, not guessed."

	| etude import |
	etude := EbiosRMExempleBiotech atelier1.
	(self lire: '{"evenementsRedoutes":[{"libelle":" Un ","justification":"deux lignes\n"}]}' dans: etude) importer.
	self assert: etude evenementsRedoutes last libelle equals: 'Un'.
	self assert: etude evenementsRedoutes last justification equals: 'deux lignes'.
	import := self lire: '{"evenementsRedoutes":[{"libelle":"Trois","gravite":"G…"}]}' dans: etude.
	self deny: import peutImporter
]
