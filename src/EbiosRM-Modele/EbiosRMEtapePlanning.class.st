"
I am a step of the planning of a study (EXI_M1_01): a title, a date, the workshop it concerns if any, and a comment (a constraint of the project, a place…).
"
Class {
	#name : 'EbiosRMEtapePlanning',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#intitule => EbiosRMAttribut',
		'#date => EbiosRMAttribut',
		'#atelier => EbiosRMAttribut',
		'#commentaire => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMEtapePlanning class >> activite [

	^ '1a'
]

{ #category : 'model' }
EbiosRMEtapePlanning class >> estFeminin [

	^ true
]

{ #category : 'instance creation' }
EbiosRMEtapePlanning class >> intitule: aString date: aDate atelier: anInteger [

	^ self new
		  intitule: aString;
		  date: aDate;
		  atelier: anInteger;
		  yourself
]

{ #category : 'model' }
EbiosRMEtapePlanning class >> nomType [

	^ 'étape du planning'
]

{ #category : 'accessing' }
EbiosRMEtapePlanning >> atelier [
	"Answer the number of the workshop, or nil."

	^ atelier
]

{ #category : 'accessing' }
EbiosRMEtapePlanning >> atelier: anInteger [

	atelier := anInteger
]

{ #category : 'accessing' }
EbiosRMEtapePlanning >> commentaire [

	^ commentaire ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMEtapePlanning >> commentaire: aString [

	commentaire := aString
]

{ #category : 'accessing' }
EbiosRMEtapePlanning >> date [
	"Answer a Date, or nil."

	^ date
]

{ #category : 'accessing' }
EbiosRMEtapePlanning >> date: aDate [

	date := aDate
]

{ #category : 'accessing' }
EbiosRMEtapePlanning >> designation [

	^ 'l''étape « ' , self intitule , ' » du planning'
]

{ #category : 'accessing' }
EbiosRMEtapePlanning >> intitule [

	^ intitule ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMEtapePlanning >> intitule: aString [

	intitule := aString
]
