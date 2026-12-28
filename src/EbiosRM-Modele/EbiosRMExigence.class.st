"
I am a requirement of a security baseline (EbiosRMReferentiel), which owns me: « Règle 8 : identifier nommément chaque personne accédant au système ».

- #respectee: whether it is met (EXI_M1_18), false until the user ticks it;
- #justification: comments, or the justification of the gap when it is not met (EXI_M1_21): « Existence d'un compte admin non nominatif pour l'administration de l'ERP ». In the table of the guide (p. 28-29), the requirements not met are the « écarts ».
"
Class {
	#name : 'EbiosRMExigence',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#referentiel => EbiosRMAttribut',
		'#libelle => EbiosRMAttribut',
		'#respectee => EbiosRMAttribut',
		'#justification => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMExigence class >> activite [

	^ '1d'
]

{ #category : 'model' }
EbiosRMExigence class >> estFeminin [

	^ true
]

{ #category : 'instance creation' }
EbiosRMExigence class >> libelle: aString [

	^ self new
		  libelle: aString;
		  yourself
]

{ #category : 'model' }
EbiosRMExigence class >> nomType [

	^ 'exigence'
]

{ #category : 'accessing' }
EbiosRMExigence >> designation [
	"« l'exigence « Règle 8… » du référentiel RS1 »."

	^ String streamContents: [ :flux |
		  flux nextPutAll: self class leType.
		  flux nextPutAll: ' « '; nextPutAll: self libelle; nextPutAll: ' »'.
		  referentiel ifNotNil: [ flux nextPutAll: ' du référentiel '; nextPutAll: (referentiel reference ifNil: [ referentiel libelle ]) ] ]
]

{ #category : 'accessing' }
EbiosRMExigence >> justification [

	^ justification ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMExigence >> justification: aString [

	justification := aString
]

{ #category : 'accessing' }
EbiosRMExigence >> libelle [

	^ libelle ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMExigence >> libelle: aString [

	libelle := aString
]

{ #category : 'accessing' }
EbiosRMExigence >> referentiel [

	^ referentiel
]

{ #category : 'accessing' }
EbiosRMExigence >> respectee [

	^ respectee ifNil: [ false ]
]

{ #category : 'accessing' }
EbiosRMExigence >> respectee: aBoolean [

	respectee := aBoolean
]

{ #category : 'actions' }
EbiosRMExigence >> basculer [
	"Tick or untick, as one action."

	^ self executer: (self respectee
			   ifTrue: [ 'Décocher l''exigence' ]
			   ifFalse: [ 'Cocher l''exigence' ])
		  pendant: [ respectee := self respectee not ]
]

{ #category : 'private' }
EbiosRMExigence >> setReferentiel: unReferentiel [

	referentiel := unReferentiel
]
