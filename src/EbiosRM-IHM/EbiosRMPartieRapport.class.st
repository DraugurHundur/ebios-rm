"
I am a node of the report of a study (EbiosRMRapport, J54): a workshop, an activity, the annexes, or a single piece (#contenu, an EbiosRMContenuExport), a leaf. A leaf is in the report or not (#choisie); a node above is ticked, unticked or #partiel after its leaves, and a click on it changes them all.
"
Class {
	#name : 'EbiosRMPartieRapport',
	#superclass : 'Object',
	#instVars : [
		'titre',
		'niveau',
		'enfants',
		'contenu',
		'choisie'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMPartieRapport class >> contenu: unContenu [
	"A leaf; what is empty is left out at first."

	^ (self titre: unContenu titre enfants: #(  ))
		  setContenu: unContenu;
		  yourself
]

{ #category : 'instance creation' }
EbiosRMPartieRapport class >> titre: unTitre enfants: desParties [

	^ self new setTitre: unTitre enfants: desParties
]

{ #category : 'actions' }
EbiosRMPartieRapport >> basculer [
	"Tick me, or untick me when I am ticked."

	self choisir: self etat ~~ true
]

{ #category : 'actions' }
EbiosRMPartieRapport >> choisir: aBoolean [

	self feuilles do: [ :f | f setChoisie: aBoolean ]
]

{ #category : 'accessing' }
EbiosRMPartieRapport >> choisies [
	"My leaves that are in the report."

	^ self feuilles select: [ :f | f etat ]
]

{ #category : 'accessing' }
EbiosRMPartieRapport >> contenu [
	"Answer the piece of a leaf, or nil."

	^ contenu
]

{ #category : 'accessing' }
EbiosRMPartieRapport >> enfants [

	^ enfants
]

{ #category : 'testing' }
EbiosRMPartieRapport >> estVide [

	^ self feuilles allSatisfy: [ :f | f contenu estVide ]
]

{ #category : 'accessing' }
EbiosRMPartieRapport >> etat [
	"true, false or #partiel."

	| nombre |
	contenu ifNotNil: [ ^ choisie ].
	nombre := self choisies size.
	nombre = 0 ifTrue: [ ^ false ].
	^ nombre = self feuilles size or: [ #partiel ]
]

{ #category : 'accessing' }
EbiosRMPartieRapport >> feuilles [

	contenu ifNotNil: [ ^ { self } ].
	^ enfants flatCollect: [ :e | e feuilles ]
]

{ #category : 'accessing' }
EbiosRMPartieRapport >> niveau [
	"1 for a workshop, 2 below, 3 for a piece of an activity."

	^ niveau
]

{ #category : 'initialization' }
EbiosRMPartieRapport >> niveau: unNombre [

	niveau := unNombre.
	enfants do: [ :e | e niveau: unNombre + 1 ]
]

{ #category : 'accessing' }
EbiosRMPartieRapport >> parties [
	"Me and all that is below me, in the order of the report."

	^ { self } , (enfants flatCollect: [ :e | e parties ])
]

{ #category : 'initialization' }
EbiosRMPartieRapport >> setChoisie: aBoolean [

	choisie := aBoolean
]

{ #category : 'initialization' }
EbiosRMPartieRapport >> setContenu: unContenu [

	contenu := unContenu.
	choisie := unContenu estVide not
]

{ #category : 'initialization' }
EbiosRMPartieRapport >> setTitre: unTitre enfants: desParties [

	titre := unTitre.
	enfants := desParties asArray.
	self niveau: 1
]

{ #category : 'accessing' }
EbiosRMPartieRapport >> texteContenu [
	"What a leaf holds, for the user: « 7 lignes », « image », « vide »; an empty text for a node."

	contenu ifNil: [ ^ '' ].
	contenu estVide ifTrue: [ ^ 'vide' ].
	(contenu isKindOf: EbiosRMContenuTableau) ifTrue: [ ^ EbiosRMPageSocle nombre: contenu lignes size de: 'ligne' ].
	^ contenu nomType
]

{ #category : 'accessing' }
EbiosRMPartieRapport >> titre [

	^ titre
]
