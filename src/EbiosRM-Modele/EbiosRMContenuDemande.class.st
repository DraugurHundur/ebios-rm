"
I am a piece of the study that the user may put in a request to a conversational robot (EbiosRMDemandeRobot, J68): a #cle, a #titre, the elements, and the reason why the robot needs them (#utilite). I am not ticked at first: nothing of the study leaves without a choice of the user (D14).
"
Class {
	#name : 'EbiosRMContenuDemande',
	#superclass : 'Object',
	#instVars : [
		'cle',
		'titre',
		'elements',
		'utilite',
		'coche',
		'texte'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMContenuDemande class >> cle: unSymbole titre: aString elements: desElements utilite: unePhrase [
	"unePhrase tells what the answer lacks without me."

	^ self new
		  setCle: unSymbole titre: aString elements: desElements utilite: unePhrase;
		  yourself
]

{ #category : 'accessing' }
EbiosRMContenuDemande >> cle [

	^ cle
]

{ #category : 'accessing' }
EbiosRMContenuDemande >> coche: aBoolean [
	"An empty piece stays out."

	coche := aBoolean and: [ elements notEmpty ]
]

{ #category : 'writing' }
EbiosRMContenuDemande >> ecrireSur: s avecDescriptions: aBoolean [

	s nextPutAll: titre; nextPutAll: ' :'; lf.
	elements do: [ :e |
		s nextPutAll: '- '; nextPutAll: (self texteDe: e).
		aBoolean ifTrue: [ (self descriptionDe: e) ifNotEmpty: [ :d | s nextPutAll: ' : '; nextPutAll: d ] ].
		s lf ].
	s lf
]

{ #category : 'private' }
EbiosRMContenuDemande >> descriptionDe: unElement [
	"On one line: a line of the request is an element."

	^ (unElement respondsTo: #description)
		  ifTrue: [ self uneLigne: unElement description ]
		  ifFalse: [ '' ]
]

{ #category : 'accessing' }
EbiosRMContenuDemande >> elements [

	^ elements
]

{ #category : 'testing' }
EbiosRMContenuDemande >> estCoche [

	^ coche
]

{ #category : 'initialization' }
EbiosRMContenuDemande >> setCle: unSymbole titre: aString elements: desElements utilite: unePhrase [

	cle := unSymbole.
	titre := aString.
	elements := desElements asArray.
	utilite := unePhrase.
	coche := false
]

{ #category : 'private' }
EbiosRMContenuDemande >> texteDe: unElement [

	texte ifNotNil: [ ^ self uneLigne: (texte value: unElement) ].
	^ self texteHabituelDe: unElement
]

{ #category : 'private' }
EbiosRMContenuDemande >> texteHabituelDe: unElement [
	"The reference and the name: the answer designates the element by its reference."

	(unElement isKindOf: EbiosRMNiveau) ifTrue: [ ^ unElement texte , ' ' , unElement libelle ].
	(unElement isKindOf: EbiosRMCouple) ifTrue: [
		^ unElement reference , ' ' , (unElement source ifNil: [ '' ] ifNotNil: [ :s | (self uneLigne: s libelle) , ' / ' ]) , (self uneLigne: unElement libelle) ].
	^ (((unElement respondsTo: #reference) ifTrue: [ unElement reference ]) ifNil: [ '' ] ifNotNil: [ :r | r , ' ' ]) , (self uneLigne: unElement libelle)
	  , ((unElement isKindOf: EbiosRMEvenementRedoute)
			   ifTrue: [ unElement valeurMetier ifNil: [ '' ] ifNotNil: [ :v | ' (' , v reference , ')' ] ]
			   ifFalse: [ '' ])
]

{ #category : 'initialization' }
EbiosRMContenuDemande >> texte: unBloc [
	"How an element is written, when its reference and its name are not what the robot needs."

	texte := unBloc
]

{ #category : 'accessing' }
EbiosRMContenuDemande >> titre [

	^ titre
]

{ #category : 'accessing' }
EbiosRMContenuDemande >> titreCompte [
	"« Valeurs métier (3) »."

	^ titre , ' (' , elements size printString , ')'
]

{ #category : 'private' }
EbiosRMContenuDemande >> uneLigne: unTexte [

	^ ' ' join: ((unTexte ifNil: [ '' ]) asString lines collect: [ :l | l trimBoth ])
]

{ #category : 'accessing' }
EbiosRMContenuDemande >> utilite [

	^ utilite
]
