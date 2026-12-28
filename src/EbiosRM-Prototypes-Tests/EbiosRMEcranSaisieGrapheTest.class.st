"
I test the J09 prototype without opening it: the input of the example of fiche méthode 8 from an empty scenario, the refusals (loops, unknown numbers, values out of the scales), undo and redo, removal, shared selection.
"
Class {
	#name : 'EbiosRMEcranSaisieGrapheTest',
	#superclass : 'TestCase',
	#instVars : [
		'ecran'
	],
	#category : 'EbiosRM-Prototypes-Tests',
	#package : 'EbiosRM-Prototypes-Tests'
}

{ #category : 'private' }
EbiosRMEcranSaisieGrapheTest >> action: n [

	^ ecran scenario actions at: n
]

{ #category : 'private' }
EbiosRMEcranSaisieGrapheTest >> saisirFiche8 [
	"Type the example of fiche méthode 8 as a user would, row by row; answer the number of inputs."

	| lignes saisies |
	saisies := 0.
	lignes := #( #( 'Reconnaissance externe sources ouvertes' 'C' '' '3' '1' ) #( 'Reconnaissance externe avancée' '1' '' '2' '2' )
	             #( 'Intrusion via un canal d''accès préexistant' 'R' '1' '2' '1' ) #( 'Intrusion via mail de hameçonnage sur service RH' '2' '1' '4' '1' )
	             #( 'Intrusion via le site du CE (point d''eau)' '2' '1' '4' '1' ) #( 'Corruption d''un personnel de l''équipe R&D' '2' '1' '1' '2' )
	             #( 'Corruption d''un prestataire d''entretien des locaux' '2' '2' '3' '2' ) #( 'Clé USB piégée connectée sur un poste R&D' '2' '7' '3' '1' )
	             #( 'Reconnaissance interne réseaux bureautique & IT site de Paris' 'trouver' '3, 4, 5' '3' '2' )
	             #( 'Latéralisation vers réseaux LAN et R&D' '3' '9' '4' '3' ) #( 'Exploitation maliciel de collecte et d''exfiltration' 'E' '10' '4' '1' )
	             #( 'Création et maintien d''un canal d''exfiltration via un poste internet' '4' '11' '3' '3' ) ).
	lignes do: [ :ligne |
		| action |
		ecran ajouterAction.
		action := ecran tableau selectedItem.
		ecran saisir: ligne first intitulePour: action.
		ecran saisir: ligne second phasePour: action.
		ligne third ifNotEmpty: [
			ecran saisir: ligne third precedentsPour: action.
			saisies := saisies + 1 ].
		ecran saisir: (ligne at: 4) probabilitePour: action.
		ecran saisir: (ligne at: 5) difficultePour: action.
		saisies := saisies + 5 ].
	ecran saisir: 'Vol et exploitation de données R&D' intitulePour: ecran scenario objectif.
	ecran saisir: '12, 6, 8' precedentsPour: ecran scenario objectif.
	^ saisies + 2
]

{ #category : 'running' }
EbiosRMEcranSaisieGrapheTest >> setUp [

	super setUp.
	ecran := EbiosRMEcranSaisieGraphe new
]

{ #category : 'tests' }
EbiosRMEcranSaisieGrapheTest >> testAnnulerRetablir [

	ecran := EbiosRMEcranSaisieGraphe sur: EbiosRMEssaiScenario fiche8.
	ecran saisir: '3, 4' precedentsPour: (self action: 9).
	self assert: (self action: 9) precedents size equals: 2.
	ecran journal annuler.
	self assert: (self action: 9) precedents size equals: 3.
	ecran journal retablir.
	self assert: (self action: 9) precedents size equals: 2
]

{ #category : 'tests' }
EbiosRMEcranSaisieGrapheTest >> testBoucleRefusee [
	"Action 12 comes after action 1 through the chain: making 1 follow 12 would close a loop."

	ecran := EbiosRMEcranSaisieGraphe sur: EbiosRMEssaiScenario fiche8.
	ecran saisir: '12' precedentsPour: (self action: 1).
	self assert: (self action: 1) precedents isEmpty.
	self assert: (ecran message label includesSubstring: 'boucle').
	self deny: ecran journal peutAnnuler.
	ecran saisir: '1' precedentsPour: (self action: 1).
	self assert: (ecran message label includesSubstring: 'elle-même').
	ecran saisir: '9' precedentsPour: (self action: 10).
	self assert: ecran message label isEmpty
]

{ #category : 'tests' }
EbiosRMEcranSaisieGrapheTest >> testGrapheEnDirect [
	"Each input draws the graph again: a new link shows at once."

	ecran := EbiosRMEcranSaisieGraphe sur: EbiosRMEssaiScenario fiche8.
	self assert: ecran vue dessin notNil.
	ecran saisir: '1, 2' precedentsPour: (self action: 7).
	self assert: ((ecran graphe arcs select: [ :arc | arc value objet == (self action: 7) ]) size) equals: 2
]

{ #category : 'tests' }
EbiosRMEcranSaisieGrapheTest >> testOperateur [

	ecran := EbiosRMEcranSaisieGraphe sur: EbiosRMEssaiScenario fiche8.
	ecran saisir: 'et' operateurPour: (self action: 9).
	self assert: (self action: 9) estEt.
	ecran saisir: 'ET' operateurPour: (self action: 10).
	self deny: (self action: 10) estEt.
	self assert: (ecran message label includesSubstring: 'plusieurs')
]

{ #category : 'tests' }
EbiosRMEcranSaisieGrapheTest >> testPhaseParNom [

	ecran := EbiosRMEcranSaisieGraphe sur: EbiosRMEssaiScenario fiche8.
	ecran saisir: 'tr' phasePour: (self action: 1).
	self assert: (self action: 1) phase equals: 3.
	ecran saisir: 'connai' phasePour: (self action: 1).
	self assert: (self action: 1) phase equals: 1.
	ecran saisir: 'Exploiter' phasePour: (self action: 1).
	self assert: (self action: 1) phase equals: 4
]

{ #category : 'tests' }
EbiosRMEcranSaisieGrapheTest >> testSaisieDeLaFiche8 [
	"From an empty scenario, the 12 actions of fiche méthode 8 give the graph drawn in J08: same links, same cumulated indices."

	| saisies obtenu attendu |
	saisies := self saisirFiche8.
	self assert: ecran message label isEmpty.
	self assert: saisies equals: 72.
	obtenu := ecran graphe.
	attendu := EbiosRMExemplesGraphe fiche8.
	attendu cumuler.
	self assert: obtenu arcs size equals: attendu arcs size.
	attendu noeuds do: [ :n |
		| m |
		m := obtenu noeuds detect: [ :each | each objet intitule = n libelle ].
		self assert: { m probabiliteCumulee. m difficulteCumulee } equals: { n probabiliteCumulee. n difficulteCumulee } ].
	self assert: (obtenu modesOperatoires collect: [ :n | n objet intitule ]) equals: (attendu modesOperatoires collect: #libelle).
	ecran vue dessin dessinerDans: RSCanvas new.
	self assert: ecran vue dessin disposition croisements equals: 0
]

{ #category : 'tests' }
EbiosRMEcranSaisieGrapheTest >> testSaisiesRefusees [

	| avant |
	ecran := EbiosRMEcranSaisieGraphe sur: EbiosRMEssaiScenario fiche8.
	avant := (self action: 3) phase.
	#( #( 'x' #phasePour: ) #( '5' #phasePour: ) #( '5' #probabilitePour: ) #( '0' #probabilitePour: ) #( '7' #difficultePour: )
	   #( 'trois' #precedentsPour: ) #( '13' #precedentsPour: ) #( 'peut-être' #operateurPour: ) #( '  ' #intitulePour: ) ) do: [ :cas |
		ecran perform: ('saisir:' , cas second) asSymbol with: cas first with: (self action: 3).
		self deny: ecran message label isEmpty ].
	self assert: (self action: 3) phase equals: avant.
	self assert: (self action: 3) probabilite equals: 2.
	self deny: ecran journal peutAnnuler.
	ecran saisir: '1' phasePour: ecran scenario objectif.
	self assert: (ecran message label includesSubstring: 'dernière phase')
]

{ #category : 'tests' }
EbiosRMEcranSaisieGrapheTest >> testSelectionPartagee [

	ecran := EbiosRMEcranSaisieGraphe sur: EbiosRMEssaiScenario fiche8.
	ecran vue dessin dessinerDans: RSCanvas new.
	ecran montrer: (self action: 4).
	self assert: ecran tableau selectedItem equals: (self action: 4)
]

{ #category : 'tests' }
EbiosRMEcranSaisieGrapheTest >> testSupprimer [
	"Removing Reconnaissance interne cuts the path of mode 1; undo brings it back."

	| reconnaissance |
	ecran := EbiosRMEcranSaisieGraphe sur: EbiosRMEssaiScenario fiche8.
	reconnaissance := self action: 9.
	ecran supprimer: reconnaissance.
	self assert: ecran scenario actions size equals: 11.
	self assert: (self action: 9) precedents isEmpty.
	self assert: (ecran avertissement label includesSubstring: '3, 4, 5').
	ecran journal annuler.
	self assert: (self action: 9) == reconnaissance.
	self assert: (self action: 10) precedents equals: { reconnaissance }.
	self assert: ecran avertissement label isEmpty
]
