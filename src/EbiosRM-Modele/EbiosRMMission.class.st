"
I am a mission of the object of the study (activity 1b, EXI_M1_04): what it is for. My #libelle is my name; my #description says more. The business assets that serve me refer to me (EbiosRMValeurMetier>>#missions).
"
Class {
	#name : 'EbiosRMMission',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#description => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMMission class >> activite [

	^ '1b'
]

{ #category : 'model' }
EbiosRMMission class >> estFeminin [

	^ true
]

{ #category : 'instance creation' }
EbiosRMMission class >> libelle: unNom description: uneDescription [

	^ self new
		  libelle: unNom;
		  description: uneDescription;
		  yourself
]

{ #category : 'model' }
EbiosRMMission class >> nomType [

	^ 'mission'
]

{ #category : 'model' }
EbiosRMMission class >> prefixe [

	^ 'M'
]

{ #category : 'accessing' }
EbiosRMMission >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMMission >> description: aString [

	description := aString
]
