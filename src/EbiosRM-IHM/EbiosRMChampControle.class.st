"
I am a one-line field with a rule (EbiosRMRegleSaisie) and, below it, the message telling why an input is refused (annexe A 4). The text refused stays in the field: the user corrects it, or cancels it with Ctrl+Z.

	champ := EbiosRMChampControle new regle: EbiosRMRegleSaisie date; yourself.
	champ whenValideDo: [ :uneDate | ... ].
	champ valeur: Date today.

The line of the message is always there, empty when the input is right: the form does not move when it appears.
"
Class {
	#name : 'EbiosRMChampControle',
	#superclass : 'SpPresenter',
	#instVars : [
		'champ',
		'message'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMChampControle >> champ [

	^ champ
]

{ #category : 'layout' }
EbiosRMChampControle >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: champ expand: false;
		  add: message expand: false;
		  yourself
]

{ #category : 'accessing' }
EbiosRMChampControle >> erreur [
	"Answer why the input is refused, or nil."

	^ champ erreur
]

{ #category : 'initialization' }
EbiosRMChampControle >> initializePresenters [

	champ := self instantiate: EbiosRMChampTexte.
	message := self newLabel.
	message displayColor: [ :x | EbiosRMChampTexte couleurErreur ].
	message label: ''.
	champ whenErreurDo: [ :texte | message label: (texte ifNil: [ '' ]) ]
]

{ #category : 'accessing' }
EbiosRMChampControle >> message [

	^ message
]

{ #category : 'accessing' }
EbiosRMChampControle >> regle: uneRegle [

	champ regle: uneRegle
]

{ #category : 'accessing' }
EbiosRMChampControle >> valeur: anObject [

	champ valeur: anObject
]

{ #category : 'events' }
EbiosRMChampControle >> whenValideDo: aBlock [
	"aBlock receives the value given by the rule."

	champ whenValideDo: aBlock
]
