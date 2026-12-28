"
I am a small study, used to test the undo mechanism before the real model exists.
"
Class {
	#name : 'EbiosRMEssaiEtude',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#valeurs => EbiosRMAttribut',
		'#evenements => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'instance creation' }
EbiosRMEssaiEtude class >> avecValeurs: n evenements: m [

	| etude |
	etude := self new.
	etude valeurs: ((1 to: n) collect: [ :i | EbiosRMEssaiValeur nom: 'Valeur ' , i asString ]).
	etude evenements: ((1 to: m) collect: [ :i |
			 EbiosRMEssaiEvenement new
				 intitule: 'Événement ' , i asString;
				 gravite: i \\ 4 + 1;
				 valeur: (etude valeurs atWrap: i);
				 yourself ]).
	etude evenements doWithIndex: [ :each :i | i > 2 ifTrue: [ each consequences: { (etude evenements at: i - 1). (etude evenements at: i - 2) } ] ].
	^ etude
]

{ #category : 'accessing' }
EbiosRMEssaiEtude >> evenements [

	^ evenements ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMEssaiEtude >> evenements: aCollection [

	evenements := aCollection
]

{ #category : 'actions' }
EbiosRMEssaiEtude >> supprimer: unElement [
	"Remove unElement from my lists, and every reference to it."

	{ self } , self valeurs , self evenements do: [ :each | each oublier: unElement ]
]

{ #category : 'accessing' }
EbiosRMEssaiEtude >> valeurs [

	^ valeurs ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMEssaiEtude >> valeurs: aCollection [

	valeurs := aCollection
]
