"
I tell the user something, in a small window that is not modal (lesson of J12): a file that cannot be read, a study already open… Enter or « OK » closes me.

	EbiosRMMessage afficher: 'Le fichier est endommagé.' titre: 'Ouvrir une étude'
"
Class {
	#name : 'EbiosRMMessage',
	#superclass : 'SpPresenter',
	#instVars : [
		'texte',
		'titre',
		'ok'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMMessage class >> afficher: unTexte titre: unTitre [
	"Answer the window."

	^ (self on: unTitre -> unTexte) open
]

{ #category : 'layout' }
EbiosRMMessage >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  add: texte;
		  add: (SpBoxLayout newLeftToRight addLast: ok expand: false; yourself) expand: false;
		  yourself
]

{ #category : 'initialization' }
EbiosRMMessage >> initializePresenters [

	texte := self newText
		         beNotEditable;
		         beWrapWord;
		         yourself.
	EbiosRMMenuChamp installerSur: texte.
	ok := self newButton
		      label: 'OK';
		      action: [ self withWindowDo: [ :w | w close ] ];
		      yourself
]

{ #category : 'initialization' }
EbiosRMMessage >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: titre key;
		initialExtent: 560 @ 220.
	aWindowPresenter whenOpenedDo: [ ok takeKeyboardFocus ]
]

{ #category : 'accessing - model' }
EbiosRMMessage >> setModelBeforeInitialization: unePaire [

	titre := unePaire
]

{ #category : 'initialization' }
EbiosRMMessage >> connectPresenters [

	texte text: titre value
]

{ #category : 'accessing' }
EbiosRMMessage >> texte [

	^ texte
]
