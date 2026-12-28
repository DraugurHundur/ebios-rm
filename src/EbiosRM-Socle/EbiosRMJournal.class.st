"
I record every change made to a study, to undo and redo them.

	journal := EbiosRMJournal sur: etude.
	journal executer: 'Renommer la valeur métier' pendant: [ valeur nom: 'R&D' ].
	journal annuler.
	journal retablir

- An action that fails is entirely cancelled, then the error goes on.
- An action made inside another one becomes a part of it.
- Successive actions with the same #regroupement: key make only one (continuous input).
- I also know whether the study changed since it was saved.
- I keep values computed from the study until its next change (#memoire, J56): a page asks for the likelihood of the same scenario dozens of times. Every write of an attribute, undone or not, forgets them all: nothing to declare, nothing to keep in step.

Cahier des charges, annexe A, item 10.
"
Class {
	#name : 'EbiosRMJournal',
	#superclass : 'Object',
	#instVars : [
		'annulables',
		'retablissables',
		'enCours',
		'limite',
		'base',
		'positionEnregistree',
		'annonceur',
		'racine',
		'memoire'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMJournal class >> sur: unElement [

	| journal |
	journal := self new.
	journal setRacine: unElement.
	unElement rattacherA: journal.
	^ journal
]

{ #category : 'actions' }
EbiosRMJournal >> annuler [

	| action |
	self verifierAucuneActionEnCours.
	annulables ifEmpty: [ ^ self ].
	action := annulables removeLast.
	action annuler.
	self oublierMemoire.
	retablissables addLast: action.
	self annoncer: action
]

{ #category : 'private' }
EbiosRMJournal >> annoncer: uneAction [

	annonceur announce: (EbiosRMEtudeModifiee action: uneAction)
]

{ #category : 'private' }
EbiosRMJournal >> conclure: uneAction [

	uneAction estVide ifTrue: [ ^ self ].
	(self prolonge: uneAction)
		ifTrue: [ annulables last absorber: uneAction ]
		ifFalse: [
			annulables addLast: uneAction.
			annulables size > limite ifTrue: [ base := annulables removeFirst ] ].
	retablissables removeAll.
	self annoncer: uneAction
]

{ #category : 'testing' }
EbiosRMJournal >> estModifiee [
	"Answer whether the study differs from its last saved state."

	^ self position ~~ positionEnregistree
]

{ #category : 'actions' }
EbiosRMJournal >> executer: aString pendant: aBlock [

	^ self executer: aString regroupement: nil pendant: aBlock
]

{ #category : 'actions' }
EbiosRMJournal >> executer: aString regroupement: aKey pendant: aBlock [
	"Do aBlock as one action named aString, and answer its value. If it does not end normally, everything it changed is restored."

	| englobante action debut reussi resultat |
	englobante := enCours.
	action := englobante ifNil: [ EbiosRMAction libelle: aString regroupement: aKey ].
	debut := action modifications size.
	reussi := false.
	[
	enCours := action.
	resultat := aBlock value.
	reussi := true ] ensure: [
		reussi ifFalse: [
			action revenirA: debut enGardant: false.
			self oublierMemoire ].
		enCours := englobante ].
	enCours ifNil: [ self conclure: action ].
	^ resultat
]

{ #category : 'initialization' }
EbiosRMJournal >> initialize [

	super initialize.
	annulables := OrderedCollection new.
	retablissables := OrderedCollection new.
	limite := 1000.
	annonceur := Announcer new.
	self oublierMemoire
]

{ #category : 'accessing' }
EbiosRMJournal >> libelleAnnuler [
	"Answer the name of the action that #annuler would undo, or nil."

	^ annulables ifEmpty: [ nil ] ifNotEmpty: [ annulables last libelle ]
]

{ #category : 'accessing' }
EbiosRMJournal >> libelleRetablir [

	^ retablissables ifEmpty: [ nil ] ifNotEmpty: [ retablissables last libelle ]
]

{ #category : 'accessing' }
EbiosRMJournal >> limite: anInteger [
	"Number of actions that can be undone."

	limite := anInteger
]

{ #category : 'actions' }
EbiosRMJournal >> marquerNonEnregistree [
	"The study differs from any saved file, for instance when recovered from an automatic backup."

	positionEnregistree := Object new
]

{ #category : 'actions' }
EbiosRMJournal >> marquerEnregistree [

	positionEnregistree := self position
]

{ #category : 'recording' }
EbiosRMJournal >> noter: unElement attribut: index ancienne: a nouvelle: b [

	enCours ifNil: [ ^ EbiosRMHorsAction signal: 'Modification hors action : ' , unElement class name ].
	(b isKindOf: EbiosRMElement) ifTrue: [ b rattacherA: self ].
	b isArray ifTrue: [ b do: [ :each | (each isKindOf: EbiosRMElement) ifTrue: [ each rattacherA: self ] ] ].
	self oublierMemoire.
	enCours ajouter: (EbiosRMModification element: unElement index: index ancienne: a nouvelle: b)
]

{ #category : 'testing' }
EbiosRMJournal >> peutAnnuler [

	^ annulables notEmpty
]

{ #category : 'testing' }
EbiosRMJournal >> peutRetablir [

	^ retablissables notEmpty
]

{ #category : 'accessing' }
EbiosRMJournal >> position [
	"Answer an object identifying the current state: the last action done. Compare it with ==."

	^ annulables ifEmpty: [ base ] ifNotEmpty: [ annulables last ]
]

{ #category : 'private' }
EbiosRMJournal >> prolonge: uneAction [
	"An action never continues a saved state: we could not come back to it."

	^ uneAction regroupement isNotNil and: [
		  annulables notEmpty and: [
			  retablissables isEmpty and: [
				  annulables last regroupement = uneAction regroupement and: [ annulables last ~~ positionEnregistree ] ] ] ]
]

{ #category : 'actions' }
EbiosRMJournal >> retablir [

	| action |
	self verifierAucuneActionEnCours.
	retablissables ifEmpty: [ ^ self ].
	action := retablissables removeLast.
	action retablir.
	self oublierMemoire.
	annulables addLast: action.
	self annoncer: action
]

{ #category : 'private' }
EbiosRMJournal >> verifierAucuneActionEnCours [

	enCours ifNotNil: [ self error: 'Annulation demandée pendant une action' ]
]

{ #category : 'events' }
EbiosRMJournal >> whenModifieeDo: aBlock for: anObserver [
	"aBlock receives an EbiosRMEtudeModifiee."

	annonceur when: EbiosRMEtudeModifiee do: aBlock for: anObserver
]

{ #category : 'accessing' }
EbiosRMJournal >> racine [
	"Answer the element that I was created on: the study."

	^ racine
]

{ #category : 'initialization' }
EbiosRMJournal >> setRacine: unElement [

	racine := unElement
]

{ #category : 'events' }
EbiosRMJournal >> oublierObservateur: anObserver [
	"anObserver no longer receives the changes: a screen that closes must call me, or it stays in memory."

	annonceur unsubscribe: anObserver
]

{ #category : 'memory' }
EbiosRMJournal >> memoriser: uneCle pour: unElement par: aBlock [
	"Answer the value of aBlock, computed once until the next change of the study. A value that the caller could change (a collection) must not be changed."

	| valeurs |
	valeurs := memoire at: unElement ifAbsent: [ memoire at: unElement put: Dictionary new ].
	^ valeurs at: uneCle ifAbsent: [
		  | valeur |
		  valeur := aBlock value.
		  "aBlock may itself have kept other values."
		  valeurs at: uneCle put: valeur.
		  valeur ]
]

{ #category : 'memory' }
EbiosRMJournal >> oublierMemoire [

	(memoire isNil or: [ memoire notEmpty ]) ifTrue: [ memoire := IdentityDictionary new ]
]
