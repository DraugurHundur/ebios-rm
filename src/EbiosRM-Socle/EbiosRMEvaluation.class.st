"
I am a value that the tool computes and that the user may force (EXI_M3_11, M3_22, M4_16, M5_09): the severity of a strategic scenario, the likelihood of an operational scenario, a dangerousness level…

I am not stored: an element answers me from its attributes (EbiosRMElement>>#evaluation:). For a value named x, the element has:
- a method xCalculee, the computed value (nil if it cannot be computed yet);
- an attribute xForcee, the value chosen by the user, or nil to follow the computation;
- an attribute xJustification, why it was forced.

	(scenario evaluation: #gravite) valeur.      ""the forced value, else the computed one""
	(scenario evaluation: #gravite) estForcee.
	scenario forcer: #gravite a: niveau justification: 'Pic d''épidémie'.
	scenario revenirAuCalcul: #gravite.

A value is a number or an element (a level of a scale, EbiosRMNiveau), or nil. Its text comes from #texte (a level answers its code, such as G3) or #printString.
"
Class {
	#name : 'EbiosRMEvaluation',
	#superclass : 'Object',
	#instVars : [
		'calculee',
		'forcee',
		'justification'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMEvaluation class >> calculee: uneValeur forcee: uneAutre justification: unTexte [

	^ self new
		  setCalculee: uneValeur forcee: uneAutre justification: unTexte;
		  yourself
]

{ #category : 'accessing' }
EbiosRMEvaluation class >> texteDe: uneValeur [
	"The short text of a value: G3 for a level, 0.25 for a number, an empty text for nil."

	uneValeur ifNil: [ ^ '' ].
	uneValeur isString ifTrue: [ ^ uneValeur ].
	(uneValeur respondsTo: #texte) ifTrue: [ ^ uneValeur texte ].
	uneValeur isFloat ifTrue: [ ^ (uneValeur roundTo: 0.01) printString ].
	^ uneValeur printString
]

{ #category : 'accessing' }
EbiosRMEvaluation >> calculee [
	"Answer the computed value, nil if it cannot be computed."

	^ calculee
]

{ #category : 'testing' }
EbiosRMEvaluation >> differeDuCalcul [
	"Answer whether the forced value is not the computed one: the user should know that the computation now says something else."

	^ self estForcee and: [ forcee ~= calculee ]
]

{ #category : 'testing' }
EbiosRMEvaluation >> estForcee [

	^ forcee notNil
]

{ #category : 'accessing' }
EbiosRMEvaluation >> explication [
	"Answer the sentence for a help balloon."

	self estForcee ifFalse: [
		calculee ifNil: [ ^ 'Valeur calculée : pas encore de calcul possible.' ].
		^ 'Valeur calculée.' ].
	^ String streamContents: [ :flux |
		  flux
			  nextPutAll: 'Valeur forcée ; le calcul donne ';
			  nextPutAll: (calculee ifNil: [ 'aucune valeur' ] ifNotNil: [ self class texteDe: calculee ]);
			  nextPut: $..
		  (justification isNil or: [ justification trimBoth isEmpty ]) ifFalse: [
			  flux
				  cr;
				  nextPutAll: 'Justification : ';
				  nextPutAll: justification ] ]
]

{ #category : 'accessing' }
EbiosRMEvaluation >> forcee [
	"Answer the value chosen by the user, or nil."

	^ forcee
]

{ #category : 'accessing' }
EbiosRMEvaluation >> justification [

	^ justification
]

{ #category : 'initialization' }
EbiosRMEvaluation >> setCalculee: uneValeur forcee: uneAutre justification: unTexte [

	calculee := uneValeur.
	forcee := uneAutre.
	justification := unTexte
]

{ #category : 'accessing' }
EbiosRMEvaluation >> texte [
	"The text of a cell or a field: « G4 (forcée) » marks a forced value, also in an export or a printed page where colours are lost."

	| texte |
	texte := self class texteDe: self valeur.
	self estForcee ifFalse: [ ^ texte ].
	^ texte , ' (forcée)'
]

{ #category : 'accessing' }
EbiosRMEvaluation >> valeur [
	"Answer the value to use: the forced one, else the computed one."

	^ forcee ifNil: [ calculee ]
]
