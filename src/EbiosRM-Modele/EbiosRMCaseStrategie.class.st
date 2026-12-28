"
I am a cell of the risk map whose treatment strategy was changed by the user (activity 5b, EXI_M5_04, J49): the #strategie (a text of EbiosRMStrategie) of a #gravite and a #vraisemblance, levels of the scales of the study. The other cells follow the figure of the guide; a cell that lost one of its levels does not count any more.
"
Class {
	#name : 'EbiosRMCaseStrategie',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#gravite => EbiosRMAttribut',
		'#vraisemblance => EbiosRMAttribut',
		'#strategie => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMCaseStrategie class >> activite [

	^ '5b'
]

{ #category : 'instance creation' }
EbiosRMCaseStrategie class >> gravite: unNiveau vraisemblance: unAutre strategie: unTexte [

	^ self new
		  setGravite: unNiveau vraisemblance: unAutre strategie: unTexte;
		  yourself
]

{ #category : 'model' }
EbiosRMCaseStrategie class >> estFeminin [

	^ true
]

{ #category : 'model' }
EbiosRMCaseStrategie class >> nomType [

	^ 'case de la stratégie de traitement'
]

{ #category : 'accessing' }
EbiosRMCaseStrategie >> designation [

	| texte |
	texte := [ :n | n ifNil: [ '?' ] ifNotNil: [ n texte ] ].
	^ 'la stratégie de la case ' , (texte value: gravite) , ' × ' , (texte value: vraisemblance)
]

{ #category : 'accessing' }
EbiosRMCaseStrategie >> gravite [

	^ gravite
]

{ #category : 'initialization' }
EbiosRMCaseStrategie >> setGravite: unNiveau vraisemblance: unAutre strategie: unTexte [

	gravite := unNiveau.
	vraisemblance := unAutre.
	strategie := unTexte
]

{ #category : 'accessing' }
EbiosRMCaseStrategie >> strategie [

	^ strategie
]

{ #category : 'accessing' }
EbiosRMCaseStrategie >> vraisemblance [

	^ vraisemblance
]

{ #category : 'model' }
EbiosRMCaseStrategie class >> suppressionAvecCible [
	"I am a cell named by these two levels: without one of them I am the cell of nothing."

	^ #( #gravite #vraisemblance )
]
