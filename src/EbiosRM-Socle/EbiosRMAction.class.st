"
I am what the user sees as one action, for instance « Supprimer l'événement redouté ». I hold all the changes that it made, in order.
"
Class {
	#name : 'EbiosRMAction',
	#superclass : 'Object',
	#instVars : [
		'libelle',
		'regroupement',
		'modifications'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMAction class >> libelle: aString regroupement: aKey [

	^ self new setLibelle: aString regroupement: aKey
]

{ #category : 'actions' }
EbiosRMAction >> absorber: uneAction [
	"Add the changes of an action that continues me."

	modifications addAll: uneAction modifications
]

{ #category : 'adding' }
EbiosRMAction >> ajouter: uneModification [

	modifications add: uneModification
]

{ #category : 'actions' }
EbiosRMAction >> annuler [

	self revenirA: 0 enGardant: true
]

{ #category : 'accessing' }
EbiosRMAction >> elements [
	"Answer the elements that I changed."

	^ (modifications collect: [ :each | each element ]) asIdentitySet
]

{ #category : 'testing' }
EbiosRMAction >> estVide [

	^ modifications isEmpty
]

{ #category : 'accessing' }
EbiosRMAction >> libelle [

	^ libelle
]

{ #category : 'accessing' }
EbiosRMAction >> modifications [

	^ modifications
]

{ #category : 'accessing' }
EbiosRMAction >> regroupement [

	^ regroupement
]

{ #category : 'actions' }
EbiosRMAction >> retablir [

	modifications do: [ :each | each retablir ]
]

{ #category : 'private' }
EbiosRMAction >> revenirA: anInteger enGardant: aBoolean [
	"Undo my changes, from the last one, until anInteger of them remain."

	modifications size to: anInteger + 1 by: -1 do: [ :i | (modifications at: i) annuler ].
	aBoolean ifFalse: [ modifications removeLast: modifications size - anInteger ]
]

{ #category : 'initialization' }
EbiosRMAction >> setLibelle: aString regroupement: aKey [

	libelle := aString.
	regroupement := aKey.
	modifications := OrderedCollection new
]
