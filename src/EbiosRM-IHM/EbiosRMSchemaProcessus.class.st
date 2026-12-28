"
I show the process of the method, always (annexe A, items 7 and 8): the five workshops in a row, the current one highlighted. A click leads to the workshop.
"
Class {
	#name : 'EbiosRMSchemaProcessus',
	#superclass : 'SpPresenter',
	#instVars : [
		'boutons',
		'courant',
		'actionChoix'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMSchemaProcessus class >> couleurCourante [

	^ Color r: 0.68 g: 0.82 b: 0.98
]

{ #category : 'accessing' }
EbiosRMSchemaProcessus >> boutons [

	^ boutons
]

{ #category : 'accessing' }
EbiosRMSchemaProcessus >> courant [

	^ courant
]

{ #category : 'accessing' }
EbiosRMSchemaProcessus >> courant: unNumero [
	"Highlight the workshop unNumero (nil: none)."

	courant := unNumero.
	boutons doWithIndex: [ :bouton :i |
		bouton color: (i = courant ifTrue: [ self class couleurCourante ] ifFalse: [ nil ]) ]
]

{ #category : 'layout' }
EbiosRMSchemaProcessus >> defaultLayout [

	| rangee |
	rangee := SpBoxLayout newLeftToRight spacing: 4.
	boutons doWithIndex: [ :each :i |
		i > 1 ifTrue: [ rangee add: (self newLabel label: '›'; yourself) width: 12 ].
		rangee add: each ].
	^ rangee
]

{ #category : 'initialization' }
EbiosRMSchemaProcessus >> initialize [

	actionChoix := [ :n |  ].
	super initialize
]

{ #category : 'initialization' }
EbiosRMSchemaProcessus >> initializePresenters [

	boutons := EbiosRMProcessus ateliers associations collect: [ :each |
		           self newButton
			           label: each key printString , '. ' , each value;
			           help: 'Atelier ' , each key printString , ' (Ctrl+' , each key printString , ')';
			           action: [ actionChoix value: each key ];
			           yourself ]
]

{ #category : 'events' }
EbiosRMSchemaProcessus >> whenAtelierChoisiDo: aBlock [
	"aBlock receives the number of the workshop."

	actionChoix := aBlock
]
