"
I am an operating mode of an operational scenario (EbiosRMScenarioOperationnel, activity 4a, EXI_M4_01, J42): a way for the attacker to reach the targeted objective, with a name (#libelle), a #description and the #actions of the scenario that I go through.

The guide (v1.5, p. 64) describes three of them for its example: « L'attaquant corrompt un salarié de l'équipe R&D… ».

I have no reference: my scenario numbers its operating modes (1, 2…) in their order.
"
Class {
	#name : 'EbiosRMModeOperatoire',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#libelle => EbiosRMAttribut',
		'#description => EbiosRMAttribut',
		'#actions => EbiosRMAttribut',
		'#vraisemblanceDirecte => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMModeOperatoire class >> activite [

	^ '4a'
]

{ #category : 'instance creation' }
EbiosRMModeOperatoire class >> libelle: unNom [

	^ self new
		  libelle: unNom;
		  yourself
]

{ #category : 'model' }
EbiosRMModeOperatoire class >> nomType [

	^ 'mode opératoire'
]

{ #category : 'accessing' }
EbiosRMModeOperatoire >> actions [
	"Answer my actions (EbiosRMActionScenario), in the order of the scenario."

	^ actions ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMModeOperatoire >> actions: desActions [

	actions := desActions asArray
]

{ #category : 'accessing' }
EbiosRMModeOperatoire >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMModeOperatoire >> description: aString [

	description := aString
]

{ #category : 'accessing' }
EbiosRMModeOperatoire >> designation [
	"« le mode opératoire « Corruption d'un salarié de la R&D » »."

	^ self class leType , ' « ' , (libelle ifNil: [ '' ]) , ' »'
]

{ #category : 'accessing' }
EbiosRMModeOperatoire >> libelle [

	^ libelle
]

{ #category : 'accessing' }
EbiosRMModeOperatoire >> libelle: aString [

	libelle := aString
]

{ #category : 'versions' }
EbiosRMModeOperatoire class >> activiteDe: nomAttribut [
	"The ratings are entered in activity 4b."

	(#( #vraisemblanceDirecte ) includes: nomAttribut) ifTrue: [ ^ '4b' ].
	^ super activiteDe: nomAttribut
]

{ #category : 'rating' }
EbiosRMModeOperatoire >> vraisemblanceDirecte [
	"Answer the likelihood given directly by the user (a level of the scale of the study), or nil: the express method (EXI_M4_09, J44). It is kept when the study uses another method."

	^ vraisemblanceDirecte
]

{ #category : 'rating' }
EbiosRMModeOperatoire >> vraisemblanceDirecte: unNiveau [

	vraisemblanceDirecte := unNiveau
]
