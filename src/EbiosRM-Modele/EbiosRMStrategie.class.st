"
I know the three classes of acceptance of a risk that the guide advises (v1.5, p. 74, EXI_M5_04): « Acceptable en l'état », « Tolérable sous contrôle », « Inacceptable », with the level of risk and the decision that go with each one. The study keeps their text.

#parDefautGravite:sur:vraisemblance:sur: gives the class of a cell of the risk map while the user has not changed it (EbiosRMCaseStrategie): the figure of the guide (p. 75).
"
Class {
	#name : 'EbiosRMStrategie',
	#superclass : 'Object',
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'accessing' }
EbiosRMStrategie class >> acceptable [

	^ 'Acceptable en l''état'
]

{ #category : 'accessing' }
EbiosRMStrategie class >> tolerable [

	^ 'Tolérable sous contrôle'
]

{ #category : 'accessing' }
EbiosRMStrategie class >> inacceptable [

	^ 'Inacceptable'
]

{ #category : 'accessing' }
EbiosRMStrategie class >> toutes [
	"From the lowest risk to the highest."

	^ {
		  self acceptable.
		  self tolerable.
		  self inacceptable }
]

{ #category : 'accessing' }
EbiosRMStrategie class >> niveauDeRisque: uneStrategie [
	"« Faible », « Moyen » or « Élevé » (guide, p. 74); an empty text for nil."

	^ #( 'Faible' 'Moyen' 'Élevé' ) at: (self toutes indexOf: uneStrategie) ifAbsent: [ '' ]
]

{ #category : 'accessing' }
EbiosRMStrategie class >> decisionPour: uneStrategie [
	"The decisions and actions of the guide (p. 74)."

	^ #( 'Aucune action n''est à entreprendre.'
	     'Un suivi en termes de gestion du risque est à mener et des actions sont à mettre en place dans le cadre d''une amélioration continue sur le moyen et long terme.'
	     'Des mesures de réduction du risque doivent impérativement être prises à court terme. Dans le cas contraire, tout ou partie de l''activité sera refusé.' )
		  at: (self toutes indexOf: uneStrategie)
		  ifAbsent: [ '' ]
]

{ #category : 'accessing' }
EbiosRMStrategie class >> suivante: uneStrategie [
	"The class after uneStrategie; after the last one, the first."

	^ self toutes at: (self toutes indexOf: uneStrategie) \\ 3 + 1
]

{ #category : 'accessing' }
EbiosRMStrategie class >> parDefautGravite: g sur: nG vraisemblance: v sur: nV [
	"With four levels on each axis, the figure of the guide (p. 75). Otherwise, a rule on the sum of the relative levels, which never goes down when a level goes up. The same rule as EbiosRMMatrice, which does not know the model (a test checks that they agree)."

	| somme rang |
	(nG = 4 and: [ nV = 4 ])
		ifTrue: [ rang := (#( #( 1 1 2 2 ) #( 1 1 2 3 ) #( 1 2 3 3 ) #( 2 2 3 3 ) ) at: g) at: v ]
		ifFalse: [
			somme := (g - 1 / (nG - 1 max: 1)) + (v - 1 / (nV - 1 max: 1)).
			rang := somme < (3 / 4)
				        ifTrue: [ 1 ]
				        ifFalse: [ somme >= (5 / 4) ifTrue: [ 3 ] ifFalse: [ 2 ] ] ].
	^ self toutes at: rang
]
