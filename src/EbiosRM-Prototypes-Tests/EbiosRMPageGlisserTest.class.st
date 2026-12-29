"
I test the prototype of J63 with a simulated mouse, without a screen; outils/scenarios/glisser.sh does the same with a real one.
"
Class {
	#name : 'EbiosRMPageGlisserTest',
	#superclass : 'TestCase',
	#instVars : [
		'page'
	],
	#category : 'EbiosRM-Prototypes-Tests',
	#package : 'EbiosRM-Prototypes-Tests'
}

{ #category : 'private' }
EbiosRMPageGlisserTest >> action: n [

	^ self scenario actionNumero: n
]

{ #category : 'private' }
EbiosRMPageGlisserTest >> centreDe: unObjet [

	^ (page graphe dessin boiteDe: unObjet) position
]

{ #category : 'private' }
EbiosRMPageGlisserTest >> bande: k [
	"A point of the band of the phase k."

	| bande |
	bande := page graphe dessin disposition bandes at: k.
	^ (bande first + bande last / 2) @ 20
]

{ #category : 'private' }
EbiosRMPageGlisserTest >> deposer: unElement phase: k [

	page graphe vue deposer: { unElement } en: (self bande: k).
	self dessiner.
	^ self scenario actions last
]

{ #category : 'private' }
EbiosRMPageGlisserTest >> dessiner [
	"Draw without a screen."

	| canvas |
	canvas := RSCanvas new.
	page graphe dessin dessinerDans: canvas.
	page graphe completer: canvas
]

{ #category : 'private' }
EbiosRMPageGlisserTest >> glisser: uneForme a: unPoint [
	"As the mouse would: the last position is that of the last move."

	uneForme announce: (EbiosRMSourisSimulee evenement: RSMouseDragStart sur: uneForme).
	{ uneForme position + unPoint / 2. unPoint } do: [ :p |
		uneForme announce: ((EbiosRMSourisSimulee evenement: RSMouseDragging sur: uneForme)
				 position: p;
				 yourself) ].
	uneForme announce: (EbiosRMSourisSimulee evenement: RSMouseDragEnd sur: uneForme)
]

{ #category : 'private' }
EbiosRMPageGlisserTest >> relier: uneAction a: unObjet [

	self glisser: (page graphe poigneeDe: uneAction) a: (self centreDe: unObjet).
	self dessiner
]

{ #category : 'private' }
EbiosRMPageGlisserTest >> scenario [

	^ page etude scenariosOperationnels first
]

{ #category : 'private' }
EbiosRMPageGlisserTest >> sur: uneEtude [

	page := EbiosRMPageGlisser on: '4a' -> (EbiosRMSession etude: uneEtude format: EbiosRMFormatEtude new fichier: nil).
	page choisirScenario: self scenario.
	self dessiner
]

{ #category : 'running' }
EbiosRMPageGlisserTest >> setUp [

	super setUp.
	self sur: EbiosRMPageGlisser etudeSansActions
]

{ #category : 'tests' }
EbiosRMPageGlisserTest >> testAnnuler [
	"Each gesture is one action of the journal."

	| a b |
	a := self deposer: 'Nouvelle action' phase: 1.
	b := self deposer: 'Nouvelle action' phase: 2.
	self relier: a a: b.
	self assert: b predecesseurs asArray equals: { a }.
	page etude journal annuler.
	self assert: b predecesseurs isEmpty.
	page etude journal annuler.
	self assert: self scenario actions size equals: 1.
	page etude journal retablir; retablir.
	self assert: self scenario actions last predecesseurs size equals: 1
]

{ #category : 'tests' }
EbiosRMPageGlisserTest >> testBoucleRefusee [

	| a b |
	a := self deposer: 'Nouvelle action' phase: 1.
	b := self deposer: 'Nouvelle action' phase: 2.
	self relier: a a: b.
	self relier: b a: a.
	self assert: a predecesseurs isEmpty.
	self assert: (page aide label includesSubstring: 'boucle').
	self relier: a a: b.
	self assert: b predecesseurs size equals: 1.
	self assert: (page aide label includesSubstring: 'déjà')
]

{ #category : 'tests' }
EbiosRMPageGlisserTest >> testChangerDePhase [

	| a place boite |
	a := self deposer: 'Nouvelle action' phase: 1.
	self glisser: (page graphe dessin boiteDe: a) a: (self bande: 3).
	self assert: a phase equals: (page etude phasesAttaque at: 3).
	self dessiner.
	"In its own band, it comes back to its place, and nothing is recorded."
	boite := page graphe dessin boiteDe: a.
	place := boite position.
	self glisser: boite a: place + (5 @ 60).
	self assert: boite position equals: place.
	self assert: page etude journal libelleAnnuler equals: 'Changer la phase de l''action'
]

{ #category : 'tests' }
EbiosRMPageGlisserTest >> testExempleBiotech [
	"The criterion of J63: the actions, phases and links of the biotech example, built with the mouse only, give the same graph and leave the table right."

	| modele attendu |
	modele := EbiosRMExempleBiotech atelier4a scenariosOperationnels first.
	modele actions do: [ :m |
		self
			deposer: (page palette items detect: [ :e | e isString not and: [ e reference = m actionElementaire reference ] ])
			phase: ((page etude phasesAttaque collect: [ :p | p libelle ]) indexOf: m phase libelle) ].
	modele actions do: [ :m | m predecesseurs do: [ :p | self relier: (self action: (modele numeroDe: p)) a: (self action: (modele numeroDe: m)) ] ].
	modele versObjectif do: [ :m | self relier: (self action: (modele numeroDe: m)) a: self scenario ].
	attendu := modele actions collect: [ :m | { m phase libelle. modele texteNumeros: m predecesseurs. m actionElementaire reference. modele versObjectif includes: m } ].
	self assert: (self scenario actions collect: [ :a | { a phase libelle. self scenario texteNumeros: a predecesseurs. a actionElementaire reference. self scenario versObjectif includes: a } ]) equals: attendu.
	self assert: page etapes items size equals: 12.
	self assert: self scenario actionsSansIssue isEmpty
]

{ #category : 'tests' }
EbiosRMPageGlisserTest >> testLacherDansLeVide [

	| a |
	a := self deposer: 'Nouvelle action' phase: 1.
	self glisser: (page graphe poigneeDe: a) a: (self bande: 4) + (0 @ 900).
	self assert: self scenario versObjectif isEmpty.
	self assert: page etude journal libelleAnnuler equals: 'Déposer une action'
]

{ #category : 'tests' }
EbiosRMPageGlisserTest >> testPoigneesAbsentesDesExports [

	| canvas |
	self sur: EbiosRMExempleBiotech atelier4a.
	canvas := RSCanvas new.
	page graphe dessin dessinerDans: canvas.
	self deny: (canvas shapes anySatisfy: [ :s | s class = RSEllipse and: [ s color = EbiosRMGrapheDessin couleurSelection ] ])
]

{ #category : 'tests' }
EbiosRMPageGlisserTest >> testRetirerUnLien [

	| arc points |
	self sur: EbiosRMExempleBiotech atelier4a.
	arc := page graphe dessin graphe arcs detect: [ :each | each value objet == (self action: 8) ].
	points := page graphe dessin disposition trajetDe: arc.
	page graphe choisirLienEn: points first + points second / 2 + (0 @ 4).
	self assert: page graphe arcChoisi identicalTo: arc.
	self assert: (page aide label includesSubstring: '7 → 8').
	page delier: arc key objet de: arc value objet.
	self assert: (self action: 8) predecesseurs isEmpty.
	page graphe choisirLienEn: 0 @ -5000.
	self assert: page graphe arcChoisi isNil
]
