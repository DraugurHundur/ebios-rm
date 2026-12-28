"
I am a criterion of the dangerousness of the stakeholders (activity 3a, EXI_M3_06 to EXI_M3_09, J35): a scale whose levels go from 1 to 4. A new study takes the four criteria of the guide (v1.5, p. 45) from its knowledge base (EbiosRMBaseConnaissances): dependence and penetration (exposure), cyber maturity and trust (cyber reliability).

My #poids weights me in the formula (EbiosRMEtude>>#dangerositeDe:): the exponent of my level, 1 by default; 0 takes me out of the formula, as the fiche allows for trust. The levels are edited as those of any scale (EbiosRMEditeurEchelles).
"
Class {
	#name : 'EbiosRMCritere',
	#superclass : 'EbiosRMEchelle',
	#instVars : [
		'#poids => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMCritere class >> activite [

	^ '3a'
]

{ #category : 'accessing' }
EbiosRMCritere class >> codes [
	"The codes of the four criteria, which are also the names of the attributes of a stakeholder."

	^ #( 'dependance' 'penetration' 'maturite' 'confiance' )
]

{ #category : 'model' }
EbiosRMCritere class >> estFeminin [

	^ false
]

{ #category : 'model' }
EbiosRMCritere class >> nomType [

	^ 'critère'
]

{ #category : 'accessing' }
EbiosRMCritere >> estExposition [
	"Dependence and penetration raise the threat; cyber maturity and trust lower it (fiche méthode n° 5)."

	^ #( 'dependance' 'penetration' ) includes: self code
]

{ #category : 'accessing' }
EbiosRMCritere >> poids [
	"Answer the exponent of my level in the formula: 1 by default, 0 when I am taken out."

	^ poids ifNil: [ 1 ]
]

{ #category : 'accessing' }
EbiosRMCritere >> poids: unNombre [

	poids := unNombre
]
