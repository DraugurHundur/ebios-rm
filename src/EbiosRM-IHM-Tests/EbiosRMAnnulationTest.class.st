"
I test the undo buttons and the text field which makes undoable actions.
"
Class {
	#name : 'EbiosRMAnnulationTest',
	#superclass : 'TestCase',
	#instVars : [
		'valeur',
		'journal',
		'annulation',
		'champ'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'running' }
EbiosRMAnnulationTest >> setUp [

	super setUp.
	valeur := EbiosRMEssaiValeur nom: 'Recette'.
	journal := EbiosRMJournal sur: valeur.
	annulation := EbiosRMAnnulation new.
	annulation journal: journal.
	champ := EbiosRMChampTexte new.
	champ valeur: valeur nom.
	champ whenValideDo: [ :texte | journal executer: 'Renommer' pendant: [ valeur nom: texte ] ].
	journal whenModifieeDo: [ :annonce | champ valeur: valeur nom ] for: self
]

{ #category : 'tests' }
EbiosRMAnnulationTest >> testAnnulerLaSaisiePuisLAction [
	"Annexe A, item 10."

	champ text: 'Formule'.
	champ valider.
	champ text: 'Formule secr'.
	annulation annulerDepuis: champ.
	self assert: champ text equals: 'Formule'.
	self assert: valeur nom equals: 'Formule'.
	annulation annulerDepuis: champ.
	self assert: champ text equals: 'Recette'.
	self assert: valeur nom equals: 'Recette'
]

{ #category : 'tests' }
EbiosRMAnnulationTest >> testLibellesDesBoutons [

	| boutons |
	boutons := annulation layout children.
	self assert: (boutons collect: [ :each | each label ]) asArray equals: #( 'Annuler' 'Rétablir' ).
	self assert: (boutons noneSatisfy: [ :each | each isEnabled ]).
	journal executer: 'Renommer' pendant: [ valeur nom: 'Formule' ].
	self assert: boutons first label equals: 'Annuler : Renommer'.
	self assert: boutons first isEnabled.
	boutons first performAction.
	self assert: valeur nom equals: 'Recette'.
	self assert: boutons second label equals: 'Rétablir : Renommer'
]

{ #category : 'tests' }
EbiosRMAnnulationTest >> testValiderSansChangementNeFaitRien [

	champ valider.
	self deny: journal peutAnnuler
]
