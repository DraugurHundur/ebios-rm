"
I am a pair risk source / target objective of EbiosRMEssaiModeleEtude: I make no sense without my source, so I am deleted with it.
"
Class {
	#name : 'EbiosRMEssaiCouple',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#source => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'model' }
EbiosRMEssaiCouple class >> composants [

	^ #(  )
]

{ #category : 'model' }
EbiosRMEssaiCouple class >> prefixe [

	^ 'CO'
]

{ #category : 'model' }
EbiosRMEssaiCouple class >> nomType [

	^ 'couple SR/OV'
]

{ #category : 'model' }
EbiosRMEssaiCouple class >> suppressionAvecCible [

	^ #( #source )
]

{ #category : 'accessing' }
EbiosRMEssaiCouple >> source [

	^ source
]

{ #category : 'accessing' }
EbiosRMEssaiCouple >> source: aValue [

	source := aValue
]

{ #category : 'versions' }
EbiosRMEssaiCouple class >> activite [

	^ '2a'
]

{ #category : 'versions' }
EbiosRMEssaiCouple class >> activiteDe: nomAttribut [
	"The pair is evaluated (its title here) in activity 2b."

	nomAttribut = #libelle ifTrue: [ ^ '2b' ].
	^ super activiteDe: nomAttribut
]
