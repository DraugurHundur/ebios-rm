"
I mark an #element proposed or completed by a conversational robot in an #activite (J71, decision D15): the user has not validated it yet. Validating removes me; I go away with my element, and undoing the import takes me back too.

I am kept beside the elements and not in them: any of them may be marked, for one activity or for several (a couple proposed in 2a, then evaluated in 2b).
"
Class {
	#name : 'EbiosRMProposition',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#element => EbiosRMAttribut',
		'#activite => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMProposition class >> element: unElement activite: unCode [

	^ self new
		  setElement: unElement activite: unCode;
		  yourself
]

{ #category : 'model' }
EbiosRMProposition class >> estFeminin [

	^ true
]

{ #category : 'model' }
EbiosRMProposition class >> nomType [

	^ 'marque « à valider »'
]

{ #category : 'model' }
EbiosRMProposition class >> suppressionAvecCible [

	^ #( #element )
]

{ #category : 'accessing' }
EbiosRMProposition >> activite [

	^ activite
]

{ #category : 'accessing' }
EbiosRMProposition >> element [

	^ element
]

{ #category : 'initialization' }
EbiosRMProposition >> setElement: unElement activite: unCode [

	element := unElement.
	activite := unCode
]
