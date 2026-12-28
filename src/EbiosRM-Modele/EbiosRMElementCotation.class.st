"
I am an element of the knowledge base that helps to rate the elementary actions (activity 4b, EXI_M4_15, J44): something to look at in the organisation, such as « Filtrage des messages et des sites », whose #description says how it changes the probability of success or the technical difficulty. My #categories (EbiosRMCategorieAction) tell for which actions I am shown; without any, I stay in the base and I am shown for none. My #theme groups me with others: « Services exposés ».

A new study takes those of its knowledge base (EbiosRMBaseConnaissances).
"
Class {
	#name : 'EbiosRMElementCotation',
	#superclass : 'EbiosRMCategorie',
	#instVars : [
		'#theme => EbiosRMAttribut',
		'#categories => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMElementCotation class >> activite [

	^ '4b'
]

{ #category : 'model' }
EbiosRMElementCotation class >> estFeminin [

	^ false
]

{ #category : 'model' }
EbiosRMElementCotation class >> nomType [

	^ 'élément d''aide à la cotation'
]

{ #category : 'accessing' }
EbiosRMElementCotation >> categories [

	^ categories ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMElementCotation >> categories: desCategories [

	categories := desCategories asArray
]

{ #category : 'accessing' }
EbiosRMElementCotation >> theme [

	^ theme ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMElementCotation >> theme: aString [

	theme := aString
]
