"
I am a risk scenario of the trial study EbiosRMEssaiTraitement: a reference (R1), a title, initial severity and likelihood, and the residual ones once reassessed (nil before).
"
Class {
	#name : 'EbiosRMEssaiRisque',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#reference => EbiosRMAttribut',
		'#intitule => EbiosRMAttribut',
		'#graviteInitiale => EbiosRMAttribut',
		'#vraisemblanceInitiale => EbiosRMAttribut',
		'#graviteResiduelle => EbiosRMAttribut',
		'#vraisemblanceResiduelle => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'instance creation' }
EbiosRMEssaiRisque class >> reference: aString intitule: unIntitule gravite: g vraisemblance: v [

	^ self new
		  reference: aString;
		  intitule: unIntitule;
		  graviteInitiale: g;
		  vraisemblanceInitiale: v;
		  yourself
]

{ #category : 'accessing' }
EbiosRMEssaiRisque >> graviteFinale [
	"The residual severity, or the initial one before reassessment."

	^ graviteResiduelle ifNil: [ graviteInitiale ]
]

{ #category : 'accessing' }
EbiosRMEssaiRisque >> graviteInitiale [

	^ graviteInitiale
]

{ #category : 'accessing' }
EbiosRMEssaiRisque >> graviteInitiale: anInteger [

	graviteInitiale := anInteger
]

{ #category : 'accessing' }
EbiosRMEssaiRisque >> graviteResiduelle [

	^ graviteResiduelle
]

{ #category : 'accessing' }
EbiosRMEssaiRisque >> intitule [

	^ intitule
]

{ #category : 'accessing' }
EbiosRMEssaiRisque >> intitule: aString [

	intitule := aString
]

{ #category : 'actions' }
EbiosRMEssaiRisque >> reevaluerGravite: g vraisemblance: v [
	"Set both residual levels: a reassessment always gives the pair."

	graviteResiduelle := g.
	vraisemblanceResiduelle := v
]

{ #category : 'accessing' }
EbiosRMEssaiRisque >> reference [

	^ reference
]

{ #category : 'accessing' }
EbiosRMEssaiRisque >> reference: aString [

	reference := aString
]

{ #category : 'accessing' }
EbiosRMEssaiRisque >> vraisemblanceFinale [

	^ vraisemblanceResiduelle ifNil: [ vraisemblanceInitiale ]
]

{ #category : 'accessing' }
EbiosRMEssaiRisque >> vraisemblanceInitiale [

	^ vraisemblanceInitiale
]

{ #category : 'accessing' }
EbiosRMEssaiRisque >> vraisemblanceInitiale: anInteger [

	vraisemblanceInitiale := anInteger
]

{ #category : 'accessing' }
EbiosRMEssaiRisque >> vraisemblanceResiduelle [

	^ vraisemblanceResiduelle
]
