"
I am a trial operational scenario, to test the input of attack graphs before the real model exists: a title, the elementary actions in the order of the list, and the targeted objective, always last.

The links are held by the actions (EbiosRMEssaiAction>>#precedents). I refuse a link that would close a loop (#peutPreceder:par:).

#fiche8 gives the example of fiche méthode 8 of ANSSI, as EbiosRMExemplesGraphe>>#fiche8 draws it.
"
Class {
	#name : 'EbiosRMEssaiScenario',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#titre => EbiosRMAttribut',
		'#actions => EbiosRMAttribut',
		'#objectif => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'examples' }
EbiosRMEssaiScenario class >> fiche8 [
	"Fiche méthode 8, biotechnology company: same actions, ratings and links as EbiosRMExemplesGraphe>>#fiche8."

	| scenario |
	scenario := self titre: 'Vol de données de R&D' objectif: 'Vol et exploitation de données R&D'.
	self ajouter: 'Reconnaissance externe sources ouvertes' phase: 1 pr: 3 diff: 1 apres: #(  ) dans: scenario.
	self ajouter: 'Reconnaissance externe avancée' phase: 1 pr: 2 diff: 2 apres: #(  ) dans: scenario.
	self ajouter: 'Intrusion via un canal d''accès préexistant' phase: 2 pr: 2 diff: 1 apres: #( 1 ) dans: scenario.
	self ajouter: 'Intrusion via mail de hameçonnage sur service RH' phase: 2 pr: 4 diff: 1 apres: #( 1 ) dans: scenario.
	self ajouter: 'Intrusion via le site du CE (point d''eau)' phase: 2 pr: 4 diff: 1 apres: #( 1 ) dans: scenario.
	self ajouter: 'Corruption d''un personnel de l''équipe R&D' phase: 2 pr: 1 diff: 2 apres: #( 1 ) dans: scenario.
	self ajouter: 'Corruption d''un prestataire d''entretien des locaux' phase: 2 pr: 3 diff: 2 apres: #( 2 ) dans: scenario.
	self ajouter: 'Clé USB piégée connectée sur un poste R&D' phase: 2 pr: 3 diff: 1 apres: #( 7 ) dans: scenario.
	self ajouter: 'Reconnaissance interne réseaux bureautique & IT site de Paris' phase: 3 pr: 3 diff: 2 apres: #( 3 4 5 ) dans: scenario.
	self ajouter: 'Latéralisation vers réseaux LAN et R&D' phase: 3 pr: 4 diff: 3 apres: #( 9 ) dans: scenario.
	self ajouter: 'Exploitation maliciel de collecte et d''exfiltration' phase: 4 pr: 4 diff: 1 apres: #( 10 ) dans: scenario.
	self ajouter: 'Création et maintien d''un canal d''exfiltration via un poste internet' phase: 4 pr: 3 diff: 3 apres: #( 11 ) dans: scenario.
	scenario objectif precedents: { scenario actions at: 12. scenario actions at: 6. scenario actions at: 8 }.
	^ scenario
]

{ #category : 'private' }
EbiosRMEssaiScenario class >> ajouter: aString phase: anInteger pr: p diff: d apres: desNumeros dans: unScenario [

	unScenario actions: unScenario actions , { ((EbiosRMEssaiAction intitule: aString phase: anInteger)
			   probabilite: p;
			   difficulte: d;
			   precedents: (desNumeros collect: [ :i | unScenario actions at: i ]);
			   yourself) }
]

{ #category : 'instance creation' }
EbiosRMEssaiScenario class >> titre: aString objectif: unIntitule [

	^ self new
		  titre: aString;
		  objectif: (EbiosRMEssaiAction objectif: unIntitule);
		  yourself
]

{ #category : 'accessing' }
EbiosRMEssaiScenario >> actions [

	^ actions ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMEssaiScenario >> actions: desActions [

	actions := desActions
]

{ #category : 'accessing' }
EbiosRMEssaiScenario >> ancetresDe: uneAction [
	"The actions from which a path leads to uneAction."

	| vus aVoir |
	vus := IdentitySet new.
	aVoir := OrderedCollection withAll: uneAction precedents.
	[ aVoir isEmpty ] whileFalse: [
		| courante |
		courante := aVoir removeFirst.
		(vus includes: courante) ifFalse: [
			vus add: courante.
			aVoir addAll: courante precedents ] ].
	^ vus
]

{ #category : 'accessing' }
EbiosRMEssaiScenario >> lignes [
	"The actions, then the objective: the rows of the input table."

	^ self actions , { self objectif }
]

{ #category : 'accessing' }
EbiosRMEssaiScenario >> numeroDe: uneAction [

	^ self lignes indexOf: uneAction
]

{ #category : 'accessing' }
EbiosRMEssaiScenario >> objectif [

	^ objectif
]

{ #category : 'accessing' }
EbiosRMEssaiScenario >> objectif: uneAction [

	objectif := uneAction
]

{ #category : 'testing' }
EbiosRMEssaiScenario >> peutPreceder: uneAction par: unePrecedente [
	"Whether unePrecedente may come just before uneAction: not itself, not the objective, and no loop."

	unePrecedente == uneAction ifTrue: [ ^ false ].
	unePrecedente estObjectif ifTrue: [ ^ false ].
	^ ((self ancetresDe: unePrecedente) includes: uneAction) not
]

{ #category : 'actions' }
EbiosRMEssaiScenario >> supprimer: uneAction [
	"Remove uneAction from the list and from the predecessors of the others."

	self actions: (self actions reject: [ :each | each == uneAction ]).
	self lignes do: [ :each | each oublier: uneAction ]
]

{ #category : 'accessing' }
EbiosRMEssaiScenario >> titre [

	^ titre
]

{ #category : 'accessing' }
EbiosRMEssaiScenario >> titre: aString [

	titre := aString
]
