"
I simulate a system which refuses to replace an existing file, and a computer that stops after some renamings.
"
Class {
	#name : 'EbiosRMEssaiFichier',
	#superclass : 'EbiosRMFichier',
	#instVars : [
		'refuseDeRemplacer',
		'etapesPermises'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'accessing' }
EbiosRMEssaiFichier >> etapesPermises: anInteger [

	etapesPermises := anInteger
]

{ #category : 'initialization' }
EbiosRMEssaiFichier >> initialize [

	super initialize.
	refuseDeRemplacer := false.
	etapesPermises := 100
]

{ #category : 'accessing' }
EbiosRMEssaiFichier >> refuserDeRemplacer [

	refuseDeRemplacer := true
]

{ #category : 'private' }
EbiosRMEssaiFichier >> renommer: source en: cible [

	(refuseDeRemplacer and: [ cible exists ]) ifTrue: [ ^ false ].
	etapesPermises = 0 ifTrue: [ ^ EbiosRMArretBrutal signal ].
	"A renaming that the system refuses is not a step: Windows always refuses to replace an existing file."
	^ (super renommer: source en: cible)
		  ifTrue: [
			  etapesPermises := etapesPermises - 1.
			  true ]
		  ifFalse: [ false ]
]
