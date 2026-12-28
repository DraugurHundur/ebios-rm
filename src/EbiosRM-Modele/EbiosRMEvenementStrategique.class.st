"
I am an event of an attack path (EbiosRMCheminAttaque, EXI_M3_19, J37): a #libelle, and either a #partiePrenante (EbiosRMPartiePrenante: an intermediate event, on the ecosystem) or an #evenementRedoute (EbiosRMEvenementRedoute: a feared event, on a business asset of the object of the study). Setting one forgets the other. Without either, I am an event still to be placed.

Examples of the guide (v1.5, p. 48): « création d'un canal d'exfiltration depuis l'infrastructure du prestataire » (intermediate), « suppression ou altération d'une base de données » (feared).
"
Class {
	#name : 'EbiosRMEvenementStrategique',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#partiePrenante => EbiosRMAttribut',
		'#evenementRedoute => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMEvenementStrategique class >> activite [

	^ '3b'
]

{ #category : 'instance creation' }
EbiosRMEvenementStrategique class >> libelle: unLibelle evenementRedoute: unEvenement [

	^ self new
		  libelle: unLibelle;
		  evenementRedoute: unEvenement;
		  yourself
]

{ #category : 'instance creation' }
EbiosRMEvenementStrategique class >> libelle: unLibelle partiePrenante: unePartie [

	^ self new
		  libelle: unLibelle;
		  partiePrenante: unePartie;
		  yourself
]

{ #category : 'model' }
EbiosRMEvenementStrategique class >> nomType [

	^ 'événement du chemin d''attaque'
]

{ #category : 'model' }
EbiosRMEvenementStrategique class >> prefixe [

	^ 'EV'
]

{ #category : 'accessing' }
EbiosRMEvenementStrategique >> estIntermediaire [

	^ partiePrenante notNil
]

{ #category : 'accessing' }
EbiosRMEvenementStrategique >> estRedoute [

	^ evenementRedoute notNil
]

{ #category : 'accessing' }
EbiosRMEvenementStrategique >> evenementRedoute [

	^ evenementRedoute
]

{ #category : 'accessing' }
EbiosRMEvenementStrategique >> evenementRedoute: unEvenement [
	"A feared event; it forgets the stakeholder."

	evenementRedoute := unEvenement.
	(unEvenement notNil and: [ partiePrenante notNil ]) ifTrue: [ partiePrenante := nil ]
]

{ #category : 'accessing' }
EbiosRMEvenementStrategique >> nature [
	"Answer « Intermédiaire », « Redouté » or ''."

	partiePrenante ifNotNil: [ ^ 'Intermédiaire' ].
	evenementRedoute ifNotNil: [ ^ 'Redouté' ].
	^ ''
]

{ #category : 'accessing' }
EbiosRMEvenementStrategique >> partiePrenante [

	^ partiePrenante
]

{ #category : 'accessing' }
EbiosRMEvenementStrategique >> partiePrenante: unePartie [
	"An intermediate event; it forgets the feared event."

	partiePrenante := unePartie.
	(unePartie notNil and: [ evenementRedoute notNil ]) ifTrue: [ evenementRedoute := nil ]
]

{ #category : 'accessing' }
EbiosRMEvenementStrategique >> texteCourt [
	"The reference of what I am on, else my name: « F3 », « ER3 »."

	partiePrenante ifNotNil: [ :p | p reference ifNotNil: [ :r | ^ r ] ].
	evenementRedoute ifNotNil: [ :e | e reference ifNotNil: [ :r | ^ r ] ].
	^ self libelle ifNil: [ '?' ]
]

{ #category : 'accessing' }
EbiosRMEvenementStrategique >> valeurMetier [
	"Answer the business asset of my feared event, or nil."

	^ evenementRedoute ifNotNil: [ :e | e valeurMetier ]
]
