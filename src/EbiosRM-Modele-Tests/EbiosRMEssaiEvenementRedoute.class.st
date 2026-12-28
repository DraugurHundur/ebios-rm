"
I am a feared event of EbiosRMEssaiModeleEtude: I refer to a business asset and to supporting assets, without owning them, and to a level of the severity scale (J22).
"
Class {
	#name : 'EbiosRMEssaiEvenementRedoute',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#valeur => EbiosRMAttribut',
		'#biens => EbiosRMAttribut',
		'#gravite => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'model' }
EbiosRMEssaiEvenementRedoute class >> composants [

	^ #(  )
]

{ #category : 'model' }
EbiosRMEssaiEvenementRedoute class >> prefixe [

	^ 'ER'
]

{ #category : 'model' }
EbiosRMEssaiEvenementRedoute class >> nomType [

	^ 'événement redouté'
]

{ #category : 'accessing' }
EbiosRMEssaiEvenementRedoute >> valeur [

	^ valeur
]

{ #category : 'accessing' }
EbiosRMEssaiEvenementRedoute >> valeur: aValue [

	valeur := aValue
]

{ #category : 'accessing' }
EbiosRMEssaiEvenementRedoute >> biens [

	^ biens
]

{ #category : 'accessing' }
EbiosRMEssaiEvenementRedoute >> biens: aValue [

	biens := aValue
]

{ #category : 'versions' }
EbiosRMEssaiEvenementRedoute class >> activite [

	^ '1c'
]

{ #category : 'accessing' }
EbiosRMEssaiEvenementRedoute >> gravite [

	^ gravite
]

{ #category : 'accessing' }
EbiosRMEssaiEvenementRedoute >> gravite: unNiveau [

	gravite := unNiveau
]
