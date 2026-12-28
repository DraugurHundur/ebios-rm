"
I check the criterion of J04 on the common model (J16): 50 undos then 50 redos give back exactly each state of the study, links included, for random sequences of actions.
"
Class {
	#name : 'EbiosRMAnnulationModeleTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude',
		'generateur'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMAnnulationModeleTest >> actionAuHasard [

	| choix objets |
	objets := etude objets.
	choix := generateur nextInteger: 7.
	(choix = 1 or: [ objets isEmpty ]) ifTrue: [ ^ etude ajouter: (EbiosRMEssaiValeurMetier libelle: 'V') dans: #valeurs ].
	choix = 2 ifTrue: [
		^ etude valeurs ifNotEmpty: [ :v | (v atRandom: generateur) ajouter: EbiosRMEssaiBienSupport new dans: #biens ] ].
	choix = 3 ifTrue: [ ^ etude ajouter: (EbiosRMEssaiEvenementRedoute libelle: 'E') dans: #evenements ].
	choix = 4 ifTrue: [ ^ (etude suppressionDe: { objets atRandom: generateur }) executer ].
	choix = 5 ifTrue: [
		^ etude journal executer: 'Renommer' pendant: [ (objets atRandom: generateur) libelle: 'L' , (generateur nextInteger: 1000) printString ] ].
	choix = 6 ifTrue: [ ^ self lierAuHasard: objets ].
	^ etude journal executer: 'Réordonner' pendant: [ etude valeurs: (etude valeurs copy shuffleBy: generateur) ]
]

{ #category : 'private' }
EbiosRMAnnulationModeleTest >> lierAuHasard: objets [

	| evenements valeurs biens |
	evenements := objets select: [ :each | each isKindOf: EbiosRMEssaiEvenementRedoute ].
	valeurs := objets select: [ :each | each isKindOf: EbiosRMEssaiValeurMetier ].
	biens := objets select: [ :each | each isKindOf: EbiosRMEssaiBienSupport ].
	evenements ifEmpty: [ ^ self ].
	etude journal executer: 'Lier' pendant: [
		| evenement |
		evenement := evenements atRandom: generateur.
		valeurs ifNotEmpty: [ evenement valeur: (valeurs atRandom: generateur) ].
		biens ifNotEmpty: [ evenement biens: ((biens asArray shuffleBy: generateur) first: (generateur nextInteger: biens size)) ] ]
]

{ #category : 'tests' }
EbiosRMAnnulationModeleTest >> testCinquanteAnnulationsEtRetablissements [

	generateur := Random seed: 16.
	20 timesRepeat: [
		| etats |
		etude := EbiosRMEssaiModeleEtude nouvelle.
		etats := OrderedCollection with: (EbiosRMEmpreinte de: etude) texte.
		[ etats size <= 50 ] whileTrue: [
			self actionAuHasard.
			self assert: (EbiosRMControleLiens de: etude) estCorrect.
			(EbiosRMEmpreinte de: etude) texte = etats last ifFalse: [ etats add: (EbiosRMEmpreinte de: etude) texte ] ].
		etats size - 1 to: 1 by: -1 do: [ :i |
			etude journal annuler.
			self assert: (EbiosRMEmpreinte de: etude) texte equals: (etats at: i) ].
		self deny: etude journal peutAnnuler.
		2 to: etats size do: [ :i |
			etude journal retablir.
			self assert: (EbiosRMEmpreinte de: etude) texte equals: (etats at: i) ].
		self deny: etude journal peutRetablir ]
]

{ #category : 'running' }
EbiosRMAnnulationModeleTest >> defaultTimeLimit [
	"The random actions digest the whole study at each step: 7 to 9 s on the 2-core server, too near the 10 s of SUnit."

	^ 30 seconds
]
