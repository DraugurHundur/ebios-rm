"
I am a strategic scenario of EbiosRMEssaiModeleEtude, to test the computed or forced values (J22): my severity is the highest severity of my feared events (EXI_M3_21), and it can be forced (EXI_M3_22).
"
Class {
	#name : 'EbiosRMEssaiScenarioStrategique',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#evenements => EbiosRMAttribut',
		'#graviteForcee => EbiosRMAttribut',
		'#graviteJustification => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'model' }
EbiosRMEssaiScenarioStrategique class >> libelleEvaluation: unNom [

	^ 'la gravité'
]

{ #category : 'model' }
EbiosRMEssaiScenarioStrategique class >> nomType [

	^ 'scénario stratégique'
]

{ #category : 'model' }
EbiosRMEssaiScenarioStrategique class >> prefixe [

	^ 'SS'
]

{ #category : 'versions' }
EbiosRMEssaiScenarioStrategique class >> activite [

	^ '3b'
]

{ #category : 'accessing' }
EbiosRMEssaiScenarioStrategique >> evenements [

	^ evenements ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMEssaiScenarioStrategique >> evenements: desEvenements [

	evenements := desEvenements
]

{ #category : 'evaluations' }
EbiosRMEssaiScenarioStrategique >> gravite [

	^ (self evaluation: #gravite) valeur
]

{ #category : 'evaluations' }
EbiosRMEssaiScenarioStrategique >> graviteCalculee [

	| niveaux |
	niveaux := self evenements collect: [ :each | each gravite ].
	niveaux := niveaux reject: [ :each | each isNil ].
	niveaux ifEmpty: [ ^ nil ].
	^ niveaux first echelle plusHaut: niveaux
]
