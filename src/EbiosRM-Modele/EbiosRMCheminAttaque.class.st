"
I am an attack path of a strategic scenario (EbiosRMScenarioStrategique, EXI_M3_18, J37): a name (#libelle), a #description, and the sequence of my #evenements (EbiosRMEvenementStrategique), in their order: intermediate events on stakeholders of the ecosystem, then feared events on the business assets of the object of the study.

The guide (v1.5, p. 50): « en créant un canal d'exfiltration de données passant par le prestataire informatique (partie prenante critique F3) ».
"
Class {
	#name : 'EbiosRMCheminAttaque',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#description => EbiosRMAttribut',
		'#evenements => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMCheminAttaque class >> activite [

	^ '3b'
]

{ #category : 'model' }
EbiosRMCheminAttaque class >> composants [

	^ #( #evenements )
]

{ #category : 'model' }
EbiosRMCheminAttaque class >> nomType [

	^ 'chemin d''attaque'
]

{ #category : 'model' }
EbiosRMCheminAttaque class >> prefixe [

	^ 'CA'
]

{ #category : 'accessing' }
EbiosRMCheminAttaque >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMCheminAttaque >> description: aString [

	description := aString
]

{ #category : 'actions' }
EbiosRMCheminAttaque >> deplacer: unEvenement de: unDecalage [
	"Move unEvenement by unDecalage places in the sequence (-1: earlier), as one action; answer whether it moved."

	| liste index cible |
	liste := self evenements asOrderedCollection.
	index := liste identityIndexOf: unEvenement.
	cible := index + unDecalage.
	(index > 0 and: [ cible between: 1 and: liste size ]) ifFalse: [ ^ false ].
	self executer: 'Déplacer l''événement' pendant: [
		liste swap: index with: cible.
		evenements := liste asArray ].
	^ true
]

{ #category : 'accessing' }
EbiosRMCheminAttaque >> evenements [

	^ evenements ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMCheminAttaque >> evenementsRetenus [
	"My feared events that the study keeps (J74): those that count."

	^ self evenementsRedoutes select: [ :e | e retenu ]
]

{ #category : 'accessing' }
EbiosRMCheminAttaque >> evenementsRedoutes [

	^ (self evenements select: [ :e | e evenementRedoute notNil ] thenCollect: [ :e | e evenementRedoute ]) asOrderedCollection removeDuplicates asArray
]

{ #category : 'accessing' }
EbiosRMCheminAttaque >> partiesPrenantes [

	^ (self evenements select: [ :e | e partiePrenante notNil ] thenCollect: [ :e | e partiePrenante ]) asOrderedCollection removeDuplicates asArray
]

{ #category : 'accessing' }
EbiosRMCheminAttaque >> suite [
	"Answer the sequence as a short text: « F3 → ER3 », an event without link by its name."

	^ ' → ' join: (self evenements collect: [ :e | e texteCourt ])
]

{ #category : 'accessing' }
EbiosRMCheminAttaque >> evenements: desEvenements [
	"Set the order of my events (the same events)."

	evenements := desEvenements asArray
]

