"
I am a step of the risk treatment plan (activity 5c, J77): « à chaque grand jalon du plan d'amélioration de la sécurité (T0+3 mois, T0+6 mois, etc.) une cartographie des risques résiduels » (guide v1.5, p. 79). I am #mois months after the start of the plan (EbiosRMEtude>>#debutPlan, if it is known), with a title if the user wants one (#intitule).

The analyst says where each risk stands then (#placer:gravite:vraisemblance:); nothing is computed, as for the residual risk (T59). A risk that I do not place stays where the step before left it, the first step following the initial risk. The residual risk is not a step: it is the risk once the whole plan is done.

#mesuresEchues are the measures of the plan done or due by then: they explain the levels, they do not change them.
"
Class {
	#name : 'EbiosRMEtapePlan',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#mois => EbiosRMAttribut',
		'#intitule => EbiosRMAttribut',
		'#positions => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMEtapePlan class >> activite [

	^ '5c'
]

{ #category : 'model' }
EbiosRMEtapePlan class >> composants [

	^ #( #positions )
]

{ #category : 'model' }
EbiosRMEtapePlan class >> estFeminin [

	^ true
]

{ #category : 'instance creation' }
EbiosRMEtapePlan class >> mois: unNombre [

	^ self new
		  mois: unNombre;
		  yourself
]

{ #category : 'model' }
EbiosRMEtapePlan class >> nomType [

	^ 'étape du plan de traitement'
]

{ #category : 'accessing' }
EbiosRMEtapePlan >> date [
	"Answer the date of the step, or nil while the start of the plan is not given."

	^ self racine ifNotNil: [ :etude | etude debutPlan ifNotNil: [ :debut | debut addMonths: self mois ] ]
]

{ #category : 'accessing' }
EbiosRMEtapePlan >> designation [

	^ 'l''étape ' , self nom , ' du plan de traitement'
]

{ #category : 'risks' }
EbiosRMEtapePlan >> estDeplace: unRisque [
	"Whether unRisque leaves here the place that the step before gave it."

	^ (self graviteDe: unRisque) ~~ (self graviteAvant: unRisque) or: [ (self vraisemblanceDe: unRisque) ~~ (self vraisemblanceAvant: unRisque) ]
]

{ #category : 'risks' }
EbiosRMEtapePlan >> graviteAvant: unRisque [

	^ self precedente ifNil: [ unRisque gravite ] ifNotNil: [ :etape | etape graviteDe: unRisque ]
]

{ #category : 'risks' }
EbiosRMEtapePlan >> graviteDe: unRisque [

	^ ((self positionDe: unRisque) ifNotNil: [ :p | p gravite ]) ifNil: [ self graviteAvant: unRisque ]
]

{ #category : 'accessing' }
EbiosRMEtapePlan >> intitule [

	^ intitule ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMEtapePlan >> intitule: unTexte [

	intitule := unTexte
]

{ #category : 'plan' }
EbiosRMEtapePlan >> mesuresEchues [
	"The measures of the plan done, or due by then. One whose deadline cannot be compared with mine is not among them (EbiosRMEtude>>#mesuresHorsEtapes)."

	^ self racine ifNil: [ #(  ) ] ifNotNil: [ :etude | etude mesures select: [ :m | m statut = 'Terminé' or: [ self estEchue: m echeance ] ] ]
]

{ #category : 'plan' }
EbiosRMEtapePlan >> mesuresEchuesPour: unRisque [

	^ self mesuresEchues select: [ :m | m risques identityIncludes: unRisque ]
]

{ #category : 'plan' }
EbiosRMEtapePlan >> estEchue: uneEcheance [
	"A number of months, a Date, or nil."

	uneEcheance ifNil: [ ^ false ].
	uneEcheance isInteger ifTrue: [ ^ uneEcheance <= self mois ].
	^ self date notNil and: [ uneEcheance <= self date ]
]

{ #category : 'accessing' }
EbiosRMEtapePlan >> mois [

	^ mois
]

{ #category : 'accessing' }
EbiosRMEtapePlan >> mois: unNombre [

	mois := unNombre
]

{ #category : 'risks' }
EbiosRMEtapePlan >> niveauDe: unRisque [
	"« Faible », « Moyen », « Élevé », or an empty text."

	^ EbiosRMStrategie niveauDeRisque: (self strategieDe: unRisque)
]

{ #category : 'accessing' }
EbiosRMEtapePlan >> nom [
	"« T0+6 mois », as in the guide."

	^ 'T0+' , self mois printString , ' mois'
]

{ #category : 'risks' }
EbiosRMEtapePlan >> placer: unRisque gravite: unNiveau vraisemblance: unAutre [
	"Say where unRisque stands at this step, as one action; nil or the level of the step before follows it."

	| g v position |
	g := unNiveau == (self graviteAvant: unRisque) ifTrue: [ nil ] ifFalse: [ unNiveau ].
	v := unAutre == (self vraisemblanceAvant: unRisque) ifTrue: [ nil ] ifFalse: [ unAutre ].
	self executer: 'Placer le risque ' , unRisque reference , ' à ' , self nom pendant: [
		position := self positionDe: unRisque.
		(g isNil and: [ v isNil ])
			ifTrue: [ position ifNotNil: [ self retirer: position de: #positions ] ]
			ifFalse: [
				position ifNil: [ position := self ajouter: (EbiosRMPositionRisque risque: unRisque) dans: #positions ].
				position gravite: g vraisemblance: v ] ]
]

{ #category : 'risks' }
EbiosRMEtapePlan >> positionDe: unRisque [

	^ self positions detect: [ :p | p risque == unRisque ] ifNone: [ nil ]
]

{ #category : 'accessing' }
EbiosRMEtapePlan >> positions [

	^ positions ifNil: [ #(  ) ]
]

{ #category : 'plan' }
EbiosRMEtapePlan >> precedente [
	"Answer the step before me, or nil: before the first one there is the initial risk."

	| etapes rang |
	etapes := self racine ifNil: [ ^ nil ] ifNotNil: [ :etude | etude etapesDuPlan ].
	rang := etapes identityIndexOf: self.
	^ rang > 1 ifTrue: [ etapes at: rang - 1 ] ifFalse: [ nil ]
]

{ #category : 'risks' }
EbiosRMEtapePlan >> strategieDe: unRisque [
	"That of the cell of the map; for a risk still at its initial place, its own strategy."

	| g v |
	g := self graviteDe: unRisque.
	v := self vraisemblanceDe: unRisque.
	(g == unRisque gravite and: [ v == unRisque vraisemblance ]) ifTrue: [ ^ unRisque strategie ].
	(g isNil or: [ v isNil ]) ifTrue: [ ^ nil ].
	^ self racine ifNotNil: [ :etude | etude strategieGravite: g vraisemblance: v ]
]

{ #category : 'accessing' }
EbiosRMEtapePlan >> titre [
	"« T0+6 mois (30/06/2027) – Commission d'homologation »."

	^ String streamContents: [ :flux |
		  flux nextPutAll: self nom.
		  self date ifNotNil: [ :d | flux nextPutAll: ' ('; nextPutAll: (EbiosRMRegleSaisie texteDeDate: d); nextPut: $) ].
		  self intitule ifNotEmpty: [ :texte | flux nextPutAll: ' – '; nextPutAll: texte ] ]
]

{ #category : 'risks' }
EbiosRMEtapePlan >> vraisemblanceAvant: unRisque [

	^ self precedente ifNil: [ unRisque vraisemblance ] ifNotNil: [ :etape | etape vraisemblanceDe: unRisque ]
]

{ #category : 'risks' }
EbiosRMEtapePlan >> vraisemblanceDe: unRisque [

	^ ((self positionDe: unRisque) ifNotNil: [ :p | p vraisemblance ]) ifNil: [ self vraisemblanceAvant: unRisque ]
]
