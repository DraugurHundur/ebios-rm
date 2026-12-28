"
I am an elementary action of the trial operational scenario EbiosRMEssaiScenario, or its targeted objective (#estObjectif). I know the actions that come just before me; my operator tells whether one of them is enough (#ou) or whether all are needed (#et), as in EXI_M4_06.
"
Class {
	#name : 'EbiosRMEssaiAction',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#intitule => EbiosRMAttribut',
		'#phase => EbiosRMAttribut',
		'#probabilite => EbiosRMAttribut',
		'#difficulte => EbiosRMAttribut',
		'#operateur => EbiosRMAttribut',
		'#precedents => EbiosRMAttribut',
		'#objectif => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'instance creation' }
EbiosRMEssaiAction class >> intitule: aString phase: anInteger [

	^ self new
		  intitule: aString;
		  phase: anInteger;
		  yourself
]

{ #category : 'instance creation' }
EbiosRMEssaiAction class >> objectif: aString [

	^ self new
		  intitule: aString;
		  objectif: true;
		  yourself
]

{ #category : 'accessing' }
EbiosRMEssaiAction >> difficulte [

	^ difficulte
]

{ #category : 'accessing' }
EbiosRMEssaiAction >> difficulte: anInteger [

	difficulte := anInteger
]

{ #category : 'testing' }
EbiosRMEssaiAction >> estEt [

	^ self operateur = #et
]

{ #category : 'testing' }
EbiosRMEssaiAction >> estObjectif [

	^ objectif = true
]

{ #category : 'accessing' }
EbiosRMEssaiAction >> intitule [

	^ intitule
]

{ #category : 'accessing' }
EbiosRMEssaiAction >> intitule: aString [

	intitule := aString
]

{ #category : 'accessing' }
EbiosRMEssaiAction >> objectif: aBoolean [

	objectif := aBoolean
]

{ #category : 'accessing' }
EbiosRMEssaiAction >> operateur [

	^ operateur ifNil: [ #ou ]
]

{ #category : 'accessing' }
EbiosRMEssaiAction >> operateur: aSymbol [

	operateur := aSymbol
]

{ #category : 'accessing' }
EbiosRMEssaiAction >> phase [

	^ phase
]

{ #category : 'accessing' }
EbiosRMEssaiAction >> phase: anInteger [

	phase := anInteger
]

{ #category : 'accessing' }
EbiosRMEssaiAction >> precedents [

	^ precedents ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMEssaiAction >> precedents: desActions [

	precedents := desActions
]

{ #category : 'printing' }
EbiosRMEssaiAction >> printOn: aStream [

	aStream nextPutAll: intitule asString
]

{ #category : 'accessing' }
EbiosRMEssaiAction >> probabilite [

	^ probabilite
]

{ #category : 'accessing' }
EbiosRMEssaiAction >> probabilite: anInteger [

	probabilite := anInteger
]
