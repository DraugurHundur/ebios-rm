"
I am the scale of the dangerousness maps (workshop 3, fiche méthode 5): three thresholds, danger, control and watch, cut the radar into equal bands. Inside a band the distance follows the logarithm of the value, because dangerousness is a ratio (from 1/16 to 16 with the default criteria).

A value at or above the danger threshold is in the danger zone (EXI_M3_12). The same scale is shared by the initial and residual maps (EXI_M3_27). The bounds maximum and minimum set where the centre and the edge are; a value beyond them is drawn at the centre or on the edge.
"
Class {
	#name : 'EbiosRMEchelleSeuils',
	#superclass : 'EbiosRMEchelleRadiale',
	#instVars : [
		'danger',
		'controle',
		'veille',
		'maximum',
		'minimum'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'colours' }
EbiosRMEchelleSeuils class >> couleurControle [

	^ Color r: 0.96 g: 0.58 b: 0.0
]

{ #category : 'colours' }
EbiosRMEchelleSeuils class >> couleurDanger [

	^ Color r: 0.9 g: 0.1 b: 0.15
]

{ #category : 'colours' }
EbiosRMEchelleSeuils class >> couleurVeille [

	^ Color r: 0.42 g: 0.72 b: 0.24
]

{ #category : 'instance creation' }
EbiosRMEchelleSeuils class >> danger: unDanger controle: unControle veille: uneVeille [

	^ self new
		  setDanger: unDanger controle: unControle veille: uneVeille;
		  yourself
]

{ #category : 'accessing' }
EbiosRMEchelleSeuils >> bornes [
	"From the centre to the edge."

	^ { maximum. danger. controle. veille. minimum }
]

{ #category : 'accessing' }
EbiosRMEchelleSeuils >> cercles [

	^ {
		  EbiosRMRadarCercle de: 0 a: 0.25 libelle: 'Seuil de danger : ' , (self class texte: danger) couleur: self class couleurDanger.
		  EbiosRMRadarCercle de: 0.25 a: 0.5 libelle: 'Seuil de contrôle : ' , (self class texte: controle) couleur: self class couleurControle.
		  EbiosRMRadarCercle de: 0.5 a: 0.75 libelle: 'Seuil de veille : ' , (self class texte: veille) couleur: self class couleurVeille.
		  EbiosRMRadarCercle de: 0.75 a: 1 libelle: nil couleur: Color gray }
]

{ #category : 'accessing' }
EbiosRMEchelleSeuils >> controle [

	^ controle
]

{ #category : 'accessing' }
EbiosRMEchelleSeuils >> danger [

	^ danger
]

{ #category : 'converting' }
EbiosRMEchelleSeuils >> fractionDe: aValue [

	| bornes |
	aValue ifNil: [ ^ nil ].
	aValue >= maximum ifTrue: [ ^ 0 ].
	aValue <= minimum ifTrue: [ ^ 1 ].
	bornes := self bornes.
	1 to: 4 do: [ :i |
		| haut bas |
		haut := bornes at: i.
		bas := bornes at: i + 1.
		aValue > bas ifTrue: [ ^ i - 1 + ((haut ln - aValue asFloat ln) / (haut ln - bas ln)) / 4 ] ].
	^ 1
]

{ #category : 'accessing' }
EbiosRMEchelleSeuils >> maximum [

	^ maximum
]

{ #category : 'accessing' }
EbiosRMEchelleSeuils >> maximum: aNumber [

	aNumber > danger ifFalse: [ EbiosRMRadarInvalide signal: 'Le maximum doit dépasser le seuil de danger.' ].
	maximum := aNumber
]

{ #category : 'accessing' }
EbiosRMEchelleSeuils >> minimum [

	^ minimum
]

{ #category : 'accessing' }
EbiosRMEchelleSeuils >> minimum: aNumber [

	(aNumber > 0 and: [ aNumber < veille ]) ifFalse: [
		EbiosRMRadarInvalide signal: 'Le minimum doit être positif et inférieur au seuil de veille.' ].
	minimum := aNumber
]

{ #category : 'initialization' }
EbiosRMEchelleSeuils >> setDanger: unDanger controle: unControle veille: uneVeille [

	(unDanger > unControle and: [ unControle > uneVeille and: [ uneVeille > 0 ] ]) ifFalse: [
		EbiosRMRadarInvalide signal:
			'Les seuils doivent décroître : danger plus grand que contrôle, contrôle plus grand que veille, veille plus grande que zéro.' ].
	danger := unDanger.
	controle := unControle.
	veille := uneVeille.
	maximum := danger * 4.
	minimum := veille / 4
]

{ #category : 'accessing' }
EbiosRMEchelleSeuils >> veille [

	^ veille
]

{ #category : 'converting' }
EbiosRMEchelleSeuils >> zoneDe: aValue [
	"One of #danger #controle #veille #horsPerimetre (fiche méthode 5)."

	aValue >= danger ifTrue: [ ^ #danger ].
	aValue >= controle ifTrue: [ ^ #controle ].
	aValue >= veille ifTrue: [ ^ #veille ].
	^ #horsPerimetre
]

{ #category : 'accessing' }
EbiosRMEchelleSeuils >> zones [

	^ {
		  EbiosRMRadarCercle de: 0 a: 0.25 libelle: 'Zone de danger' couleur: self class couleurDanger.
		  EbiosRMRadarCercle de: 0.25 a: 0.5 libelle: 'Zone de contrôle' couleur: self class couleurControle.
		  EbiosRMRadarCercle de: 0.5 a: 0.75 libelle: 'Zone de veille' couleur: self class couleurVeille }
]
