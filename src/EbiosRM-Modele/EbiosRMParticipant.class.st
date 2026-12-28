"
I am a participant in a study (EXI_M1_01): a name, a function, and a role in each of the five workshops, as in a RACI matrix: R (réalise), A (approuve), C (consulté), I (informé), or none.

	participant := EbiosRMParticipant nom: 'Directeur général' fonction: 'Direction'.
	participant role: 1 est: 'A'.
	participant role: 1 >>> 'A'
"
Class {
	#name : 'EbiosRMParticipant',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#nom => EbiosRMAttribut',
		'#fonction => EbiosRMAttribut',
		'#roles => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMParticipant class >> activite [

	^ '1a'
]

{ #category : 'instance creation' }
EbiosRMParticipant class >> nom: unNom fonction: uneFonction [

	^ self new
		  nom: unNom;
		  fonction: uneFonction;
		  yourself
]

{ #category : 'model' }
EbiosRMParticipant class >> nomType [

	^ 'participant'
]

{ #category : 'accessing' }
EbiosRMParticipant class >> roles [
	"The letters of a RACI matrix, and what they mean."

	^ OrderedDictionary newFromPairs: #( 'R' 'réalise' 'A' 'approuve' 'C' 'est consulté' 'I' 'est informé' )
]

{ #category : 'accessing' }
EbiosRMParticipant >> designation [

	^ 'le participant « ' , self nom , ' »'
]

{ #category : 'accessing' }
EbiosRMParticipant >> fonction [

	^ fonction ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMParticipant >> fonction: aString [

	fonction := aString
]

{ #category : 'accessing' }
EbiosRMParticipant >> nom [

	^ nom ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMParticipant >> nom: aString [

	nom := aString
]

{ #category : 'accessing' }
EbiosRMParticipant >> role: unAtelier [
	"Answer R, A, C, I, or nil."

	^ roles ifNotNil: [ roles at: unAtelier ]
]

{ #category : 'accessing' }
EbiosRMParticipant >> role: unAtelier est: uneLettre [
	"uneLettre: R, A, C, I, or nil. The list is replaced, not changed: the journal sees the change."

	| nouveaux |
	nouveaux := (roles ifNil: [ Array new: 5 ]) copy.
	nouveaux at: unAtelier put: uneLettre.
	roles := nouveaux
]

{ #category : 'accessing' }
EbiosRMParticipant >> roles [
	"Answer the five roles, one per workshop."

	^ roles ifNil: [ Array new: 5 ]
]
