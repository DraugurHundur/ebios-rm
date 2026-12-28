"
I test undo and redo on a small study.
"
Class {
	#name : 'EbiosRMJournalTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude',
		'journal'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'helpers' }
EbiosRMJournalTest >> actionAuHasard: hasard [
	"Do one action chosen by hasard, as a user could."

	| evenement |
	evenement := etude evenements ifEmpty: [ nil ] ifNotEmpty: [ :all | all atRandom: hasard ].
	(evenement isNil or: [ etude valeurs isEmpty ]) ifTrue: [ ^ self ajouter: hasard ].
	(hasard nextInteger: 8) caseOf: {
			([ 1 ] -> [ self ajouter: hasard ]).
			([ 2 ] -> [ journal executer: 'Supprimer un événement' pendant: [ etude supprimer: evenement ] ]).
			([ 3 ] -> [ journal executer: 'Supprimer une valeur' pendant: [ etude supprimer: (etude valeurs atRandom: hasard) ] ]).
			([ 4 ]
			 -> [ journal executer: 'Renommer' pendant: [ evenement intitule: 'Nom ' , (hasard nextInteger: 1000000) asString ] ]).
			([ 5 ] -> [ journal executer: 'Coter' pendant: [ evenement gravite: evenement gravite \\ 4 + 1 ] ]).
			([ 6 ] -> [ journal executer: 'Relier' pendant: [ evenement valeur: (etude valeurs atRandom: hasard) ] ]).
			([ 7 ]
			 -> [ journal executer: 'Enchaîner' pendant: [ evenement consequences: evenement consequences , { (etude evenements atRandom: hasard) } ] ]).
			([ 8 ] -> [ journal executer: 'Réordonner' pendant: [ etude evenements: (etude evenements copy shuffleBy: hasard) ] ]) }
]

{ #category : 'helpers' }
EbiosRMJournalTest >> ajouter: hasard [

	journal executer: 'Ajouter' pendant: [
		| valeur |
		valeur := EbiosRMEssaiValeur nom: 'Nouvelle'.
		etude valeurs: etude valeurs , { valeur }.
		etude evenements: etude evenements , { (EbiosRMEssaiEvenement new
				 intitule: 'Nouveau';
				 gravite: 1;
				 valeur: valeur;
				 yourself) } ]
]

{ #category : 'helpers' }
EbiosRMJournalTest >> etat [
	"The whole content, and the identity of each element."

	| empreinte |
	empreinte := EbiosRMEmpreinte de: etude.
	^ {
		  empreinte texte.
		  (empreinte elements collect: [ :each | each identityHash ]) }
]

{ #category : 'running' }
EbiosRMJournalTest >> setUp [

	super setUp.
	etude := EbiosRMEssaiEtude avecValeurs: 5 evenements: 20.
	journal := EbiosRMJournal sur: etude
]

{ #category : 'tests' }
EbiosRMJournalTest >> testActionImbriquee [

	| avant |
	avant := self etat.
	journal executer: 'Tout' pendant: [
		etude valeurs first nom: 'A'.
		journal executer: 'Partie' pendant: [ etude valeurs second nom: 'B' ] ].
	self assert: journal libelleAnnuler equals: 'Tout'.
	journal annuler.
	self assert: self etat equals: avant.
	self deny: journal peutAnnuler
]

{ #category : 'tests' }
EbiosRMJournalTest >> testActionSansEffetNonEnregistree [

	journal executer: 'Rien' pendant: [ etude valeurs first nom: 'Valeur 1' ].
	self deny: journal peutAnnuler
]

{ #category : 'tests' }
EbiosRMJournalTest >> testChaineDeCaracteresProtegee [
	"A string given to the model, then changed by the caller, must not change the study."

	| texte |
	texte := 'abc' copy.
	journal executer: 'Renommer' pendant: [ etude valeurs first nom: texte ].
	texte at: 1 put: $z.
	self assert: etude valeurs first nom equals: 'abc'
]

{ #category : 'tests' }
EbiosRMJournalTest >> testCinquanteAnnulationsPuisCinquanteRetablissements [
	"Annexe A, item 10, and criterion of J04: exactly the same model, links included, at each step. 20 different sequences."

	1 to: 20 do: [ :graine |
		| hasard etats |
		self setUp.
		hasard := Random seed: graine.
		etats := OrderedCollection with: self etat.
		[ etats size <= 50 ] whileTrue: [
			self actionAuHasard: hasard.
			self etat = etats last ifFalse: [ etats add: self etat ] ].
		50 to: 1 by: -1 do: [ :i |
			journal annuler.
			self assert: self etat equals: (etats at: i) ].
		self deny: journal peutAnnuler.
		2 to: 51 do: [ :i |
			journal retablir.
			self assert: self etat equals: (etats at: i) ].
		self deny: journal peutRetablir ]
]

{ #category : 'tests' }
EbiosRMJournalTest >> testEchecRestaureTout [

	| avant |
	avant := self etat.
	self
		should: [
			journal executer: 'Échouer' pendant: [
				etude supprimer: etude valeurs first.
				self error: 'panne' ] ]
		raise: Error.
	self assert: self etat equals: avant.
	self deny: journal peutAnnuler
]

{ #category : 'tests' }
EbiosRMJournalTest >> testEchecInterieurRattrape [
	"The inner action fails and is cancelled; the outer one goes on."

	journal executer: 'Tout' pendant: [
		etude valeurs first nom: 'A'.
		[
		journal executer: 'Partie' pendant: [
			etude valeurs second nom: 'B'.
			self error: 'panne' ] ]
			on: Error
			do: [ :e | e return: nil ] ].
	self assert: etude valeurs first nom equals: 'A'.
	self assert: etude valeurs second nom equals: 'Valeur 2'.
	journal annuler.
	self assert: etude valeurs first nom equals: 'Valeur 1'
]

{ #category : 'tests' }
EbiosRMJournalTest >> testEcritureHorsActionRefusee [

	self should: [ etude valeurs first nom: 'X' ] raise: EbiosRMHorsAction.
	self assert: etude valeurs first nom equals: 'Valeur 1'
]

{ #category : 'tests' }
EbiosRMJournalTest >> testElementAjouteEstSuivi [

	| evenement |
	evenement := EbiosRMEssaiEvenement new
		             intitule: 'Libre';
		             valeur: (EbiosRMEssaiValeur nom: 'Cachée');
		             yourself.
	journal executer: 'Ajouter' pendant: [ etude evenements: etude evenements , { evenement } ].
	self should: [ evenement intitule: 'X' ] raise: EbiosRMHorsAction.
	self should: [ evenement valeur nom: 'X' ] raise: EbiosRMHorsAction
]

{ #category : 'tests' }
EbiosRMJournalTest >> testElementDUneAutreEtudeRefuse [

	| autre |
	autre := EbiosRMEssaiEtude avecValeurs: 1 evenements: 0.
	EbiosRMJournal sur: autre.
	self should: [ journal executer: 'Mélanger' pendant: [ etude valeurs: etude valeurs , autre valeurs ] ] raise: Error.
	self assert: etude valeurs size equals: 5
]

{ #category : 'tests' }
EbiosRMJournalTest >> testEtudeModifieeDepuisEnregistrement [

	self deny: journal estModifiee.
	journal executer: 'Renommer' pendant: [ etude valeurs first nom: 'A' ].
	self assert: journal estModifiee.
	journal marquerEnregistree.
	self deny: journal estModifiee.
	journal annuler.
	self assert: journal estModifiee.
	journal retablir.
	self deny: journal estModifiee
]

{ #category : 'tests' }
EbiosRMJournalTest >> testLimiteEtEnregistrement [
	"Once the oldest actions are forgotten, undoing everything does not bring back the saved state."

	journal limite: 2.
	#( 'A' 'B' 'C' ) do: [ :each | journal executer: each pendant: [ etude valeurs first nom: each ] ].
	journal
		annuler;
		annuler;
		annuler.
	self assert: etude valeurs first nom equals: 'A'.
	self assert: journal estModifiee
]

{ #category : 'tests' }
EbiosRMJournalTest >> testListeProtegee [

	self should: [ etude valeurs at: 1 put: nil ] raise: ModificationForbidden
]

{ #category : 'tests' }
EbiosRMJournalTest >> testNouvelleActionEffaceLeRetablissement [

	journal executer: 'A' pendant: [ etude valeurs first nom: 'A' ].
	journal annuler.
	journal executer: 'B' pendant: [ etude valeurs first nom: 'B' ].
	self deny: journal peutRetablir
]

{ #category : 'tests' }
EbiosRMJournalTest >> testObservateurPrevenu [

	| recues |
	recues := OrderedCollection new.
	journal whenModifieeDo: [ :annonce | recues add: annonce action libelle ] for: self.
	journal executer: 'Renommer' pendant: [ etude valeurs first nom: 'A' ].
	journal
		annuler;
		retablir.
	self assert: recues asArray equals: #( 'Renommer' 'Renommer' 'Renommer' )
]

{ #category : 'tests' }
EbiosRMJournalTest >> testRegroupementDeSaisie [

	#( 'a' 'ab' 'abc' ) do: [ :each |
		journal executer: 'Saisir' regroupement: 1 pendant: [ etude valeurs first nom: each ] ].
	journal executer: 'Saisir' regroupement: 2 pendant: [ etude valeurs second nom: 'z' ].
	journal
		annuler;
		annuler.
	self assert: etude valeurs first nom equals: 'Valeur 1'.
	self deny: journal peutAnnuler
]

{ #category : 'tests' }
EbiosRMJournalTest >> testSuppressionRetireLesLiens [

	| valeur |
	valeur := etude valeurs first.
	journal executer: 'Supprimer' pendant: [ etude supprimer: valeur ].
	self assert: (etude evenements noneSatisfy: [ :each | each valeur == valeur ]).
	journal annuler.
	self assert: etude evenements fifth valeur identicalTo: (etude valeurs at: 5).
	self assert: (etude evenements at: 6) valeur identicalTo: valeur
]

{ #category : 'tests' }
EbiosRMJournalTest >> testMemoire [
	"J56: a value is computed once, then again after any change, an undo, a redo and an action that fails; outside a study, each time."

	| compte valeur seul |
	compte := 0.
	valeur := [ etude memoriser: #essai par: [ compte := compte + 1. nil ] ].
	valeur value.
	valeur value.
	self assert: compte equals: 1.
	journal executer: 'Renommer' pendant: [
		etude evenements first intitule: 'Avant'.
		valeur value.
		valeur value.
		etude evenements first intitule: 'Après'.
		valeur value ].
	self assert: compte equals: 3.
	valeur value.
	self assert: compte equals: 3.
	journal annuler.
	valeur value.
	self assert: compte equals: 4.
	journal retablir.
	valeur value.
	self assert: compte equals: 5.
	[ journal executer: 'Échouer' pendant: [ etude evenements first intitule: 'Perdu'. valeur value. self error: 'essai' ] ] on: Error do: [ :e | ].
	valeur value.
	self assert: compte equals: 7.
	seul := etude class new.
	2 timesRepeat: [ seul memoriser: #essai par: [ compte := compte + 1 ] ].
	self assert: compte equals: 9
]
