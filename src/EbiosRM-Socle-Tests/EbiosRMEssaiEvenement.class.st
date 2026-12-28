"
I am a feared event of the trial study EbiosRMEssaiEtude. I refer to a business asset and to other events.
"
Class {
	#name : 'EbiosRMEssaiEvenement',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#intitule => EbiosRMAttribut',
		'#gravite => EbiosRMAttribut',
		'#valeur => EbiosRMAttribut',
		'#consequences => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'accessing' }
EbiosRMEssaiEvenement >> consequences [

	^ consequences ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMEssaiEvenement >> consequences: aCollection [

	consequences := aCollection
]

{ #category : 'accessing' }
EbiosRMEssaiEvenement >> gravite [

	^ gravite
]

{ #category : 'accessing' }
EbiosRMEssaiEvenement >> gravite: anInteger [

	gravite := anInteger
]

{ #category : 'accessing' }
EbiosRMEssaiEvenement >> intitule [

	^ intitule
]

{ #category : 'accessing' }
EbiosRMEssaiEvenement >> intitule: aString [

	intitule := aString
]

{ #category : 'accessing' }
EbiosRMEssaiEvenement >> valeur [

	^ valeur
]

{ #category : 'accessing' }
EbiosRMEssaiEvenement >> valeur: uneValeur [

	valeur := uneValeur
]
