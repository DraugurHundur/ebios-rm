"
I am where a risk (#risque) stands at a step of the treatment plan (EbiosRMEtapePlan, J77): the severity and the likelihood that the analyst gives it there. A level that is nil follows the step before. I am deleted with my risk.
"
Class {
	#name : 'EbiosRMPositionRisque',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#risque => EbiosRMAttribut',
		'#gravite => EbiosRMAttribut',
		'#vraisemblance => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMPositionRisque class >> activite [

	^ '5c'
]

{ #category : 'model' }
EbiosRMPositionRisque class >> estFeminin [

	^ true
]

{ #category : 'model' }
EbiosRMPositionRisque class >> nomType [

	^ 'place d''un risque à une étape du plan'
]

{ #category : 'instance creation' }
EbiosRMPositionRisque class >> risque: unRisque [

	^ self new
		  setRisque: unRisque;
		  yourself
]

{ #category : 'model' }
EbiosRMPositionRisque class >> suppressionAvecCible [

	^ #( #risque )
]

{ #category : 'accessing' }
EbiosRMPositionRisque >> designation [

	^ 'la place du risque ' , (risque ifNil: [ '?' ] ifNotNil: [ risque reference ifNil: [ '' ] ]) , ' à une étape du plan'
]

{ #category : 'accessing' }
EbiosRMPositionRisque >> gravite [

	^ gravite
]

{ #category : 'accessing' }
EbiosRMPositionRisque >> gravite: unNiveau vraisemblance: unAutre [

	gravite := unNiveau.
	vraisemblance := unAutre
]

{ #category : 'accessing' }
EbiosRMPositionRisque >> risque [

	^ risque
]

{ #category : 'initialization' }
EbiosRMPositionRisque >> setRisque: unRisque [

	risque := unRisque
]

{ #category : 'accessing' }
EbiosRMPositionRisque >> vraisemblance [

	^ vraisemblance
]
