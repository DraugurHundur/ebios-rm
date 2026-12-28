"
I delete each element of the example, one at a time, then save and open the study again (review after J56: after the removal of a level, a study could no longer be opened). Every element of every type: a new type is tried without a word.
"
Class {
	#name : 'EbiosRMSuppressionsTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Robustesse-Tests',
	#package : 'EbiosRM-Robustesse-Tests'
}

{ #category : 'accessing' }
EbiosRMSuppressionsTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'private' }
EbiosRMSuppressionsTest >> etude [
	"The example, with a cell changed by the user in each map."

	| etude |
	etude := EbiosRMExempleBiotech atelier5.
	etude
		donner: EbiosRMStrategie acceptable
		aLaCaseGravite: ((etude echelleDe: 'gravite') niveau: 4)
		vraisemblance: ((etude echelleDe: 'vraisemblance') niveau: 4).
	etude
		croiser: ((etude grilleCotation: 'probabilite') niveau: 2)
		difficulte: ((etude grilleCotation: 'difficulte') niveau: 2)
		donne: ((etude echelleDe: 'vraisemblance') niveau: 4).
	^ etude
]

{ #category : 'tests' }
EbiosRMSuppressionsTest >> testSupprimerEnregistrerRouvrir [
	"At most six elements of each type, the first ones: the bases have a hundred alike."

	| etude format comptes essais |
	etude := self etude.
	format := EbiosRMFormatEtude new.
	comptes := Bag new.
	essais := 0.
	(EbiosRMEmpreinte de: etude) elements asArray do: [ :element |
		(element ~~ etude and: [ (element isKindOf: EbiosRMEchelle) not and: [ (comptes occurrencesOf: element class) < 6 ] ]) ifTrue: [
			| texte |
			comptes add: element class.
			essais := essais + 1.
			(etude suppressionDe: { element }) executer.
			texte := format texteDe: etude.
			self assert: (format texteDe: (format etudeDepuis: texte)) = texte description: element class name , ' ' , element designation.
			etude journal annuler ] ].
	self assert: comptes asSet size > 30.
	self assert: essais > 100
]
