"
I build the risk map of a study (EXI_M5_01, J49): the matrix of EbiosRM-Cartographies, with the scales of the study, the strategy of each cell (EbiosRMEtude>>#strategieGravite:vraisemblance:) and the risks (EbiosRMRisque) at their initial severity and likelihood.

With #avecStrategies: false, the cells have no colour (guide v1.5, p. 72); else those of the strategy (p. 75), and a risk whose strategy was decided otherwise has its own colour.

With #residuelle: true (EXI_M5_10, J51), the same matrix with the residual levels; a risk that moved shows where it came from. With #etape: (J77), the same matrix at a step of the treatment plan; a risk that moved shows where the step before had left it.

#nonPlaces answers the risks without severity or likelihood: they have no place on the map, and the page says so.
"
Class {
	#name : 'EbiosRMCartographieRisques',
	#superclass : 'Object',
	#instVars : [
		'etude',
		'risques',
		'avecStrategies',
		'residuelle',
		'etape'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMCartographieRisques class >> etude: uneEtude risques: desRisques [

	^ self new
		  setEtude: uneEtude risques: desRisques;
		  yourself
]

{ #category : 'strategies' }
EbiosRMCartographieRisques class >> codeDe: uneStrategie [
	"The code of EbiosRMMatrice for a text of EbiosRMStrategie."

	^ EbiosRMMatrice strategies at: (EbiosRMStrategie toutes indexOf: uneStrategie)
]

{ #category : 'strategies' }
EbiosRMCartographieRisques class >> couleurDe: uneStrategie [
	"The colour of a cell of the map, for the tables too; nil for no strategy."

	^ uneStrategie ifNotNil: [ Color white mixed: 0.45 with: (EbiosRMMatrice couleurDe: (self codeDe: uneStrategie)) ]
]

{ #category : 'accessing' }
EbiosRMCartographieRisques >> avecStrategies: aBoolean [

	avecStrategies := aBoolean
]

{ #category : 'private' }
EbiosRMCartographieRisques >> infobulleDe: unRisque [

	^ String streamContents: [ :flux |
		  flux
			  nextPutAll: (EbiosRMPageScenarios texteDeLien: unRisque);
			  cr;
			  nextPutAll: 'Gravité ' , (self texteNiveau: (self graviteAvant: unRisque) puis: (self graviteDe: unRisque));
			  cr;
			  nextPutAll: 'Vraisemblance ' , (self texteNiveau: (self vraisemblanceAvant: unRisque) puis: (self vraisemblanceDe: unRisque)).
		  avecStrategies ifTrue: [
			  flux
				  cr;
				  nextPutAll: (etape
						   ifNotNil: [ (etape strategieDe: unRisque) ifNil: [ '' ] ]
						   ifNil: [ residuelle ifTrue: [ unRisque strategieResiduelle ifNil: [ '' ] ] ifFalse: [ (unRisque evaluation: #strategie) texte ] ]) ] ]
]

{ #category : 'accessing' }
EbiosRMCartographieRisques >> matrice [
	"Answer the matrix, or nil when a scale of the study is missing."

	| gravites vraisemblances matrice |
	gravites := (etude echelleDe: 'gravite') ifNil: [ ^ nil ] ifNotNil: [ :e | e niveaux ].
	vraisemblances := (etude echelleDe: 'vraisemblance') ifNil: [ ^ nil ] ifNotNil: [ :e | e niveaux ].
	(gravites isEmpty or: [ vraisemblances isEmpty ]) ifTrue: [ ^ nil ].
	matrice := EbiosRMMatrice
		           titre: self titre
		           gravites: (gravites collect: [ :n | n libelle ])
		           vraisemblances: (vraisemblances collect: [ :n | n libelle ]).
	avecStrategies ifFalse: [ matrice sansStrategies ].
	gravites do: [ :g |
		vraisemblances do: [ :v |
			matrice
				definirStrategie: (self class codeDe: (etude strategieGravite: g vraisemblance: v))
				gravite: g valeur
				vraisemblance: v valeur ] ].
	self places do: [ :r |
		| point |
		point := EbiosRMMatricePoint libelle: r reference gravite: (self graviteDe: r) valeur vraisemblance: (self vraisemblanceDe: r) valeur.
		(self montreLeDepart and: [ (self graviteAvant: r) notNil and: [ (self vraisemblanceAvant: r) notNil ] ]) ifTrue: [
			point depuisGravite: (self graviteAvant: r) valeur vraisemblance: (self vraisemblanceAvant: r) valeur ].
		matrice ajouterPoint: (point
				 objet: r;
				 infobulle: (self infobulleDe: r);
				 couleur: ((avecStrategies and: [ r strategie ~= r strategieCalculee and: [ (self graviteDe: r) == r gravite and: [ (self vraisemblanceDe: r) == r vraisemblance ] ] ])
						  ifTrue: [ Color white mixed: 0.25 with: (EbiosRMMatrice couleurDe: (self class codeDe: r strategie)) ]
						  ifFalse: [ nil ]);
				 yourself) ].
	^ matrice
]

{ #category : 'accessing' }
EbiosRMCartographieRisques >> nonPlaces [

	^ risques reject: [ :r | self place: r ]
]

{ #category : 'private' }
EbiosRMCartographieRisques >> place: unRisque [

	^ (self graviteDe: unRisque) notNil and: [ (self vraisemblanceDe: unRisque) notNil ]
]

{ #category : 'accessing' }
EbiosRMCartographieRisques >> places [

	^ risques select: [ :r | self place: r ]
]

{ #category : 'initialization' }
EbiosRMCartographieRisques >> setEtude: uneEtude risques: desRisques [

	etude := uneEtude.
	risques := desRisques asArray.
	avecStrategies := true.
	residuelle := false
]

{ #category : 'accessing' }
EbiosRMCartographieRisques >> texteNonPlaces [
	"« Sans place sur la carte : R6 (vraisemblance à donner) », or an empty text."

	self nonPlaces ifEmpty: [ ^ '' ].
	^ 'Sans place sur la carte : ' , (', ' join: (self nonPlaces collect: [ :r |
			    r reference , ' (' , (r gravite
				     ifNil: [ r vraisemblance ifNil: [ 'gravité et vraisemblance' ] ifNotNil: [ 'gravité' ] ]
				     ifNotNil: [ 'vraisemblance' ]) , ' à donner)' ])) , '.'
]

{ #category : 'accessing' }
EbiosRMCartographieRisques >> texteCourtNonPlaces [
	"« Sans place sur la carte : R6, R7 (voir 5a). », five references at most, or an empty text."

	| absents |
	absents := self nonPlaces.
	absents ifEmpty: [ ^ '' ].
	^ ' Sans place sur la carte : ' , (', ' join: ((absents first: (absents size min: 5)) collect: [ :r | r reference ]))
	  , (absents size > 5 ifTrue: [ '… (' , absents size printString , ')' ] ifFalse: [ '' ]) , ' (voir 5a).'
]

{ #category : 'exporting' }
EbiosRMCartographieRisques >> contenusExport: unTitre [
	"The map, and the risks that it cannot show: an exported map must not look complete when it is not."

	| matrice contenus |
	matrice := self matrice ifNil: [ ^ #(  ) ].
	contenus := { (EbiosRMContenuDessin titre: unTitre dessin: (EbiosRMMatriceDessin matrice: matrice) largeur: 800) }.
	self nonPlaces ifEmpty: [ ^ contenus ].
	^ contenus , { (EbiosRMContenuTexte titre: unTitre , ' : risques absents' source: self texteNonPlaces) }
]

{ #category : 'private' }
EbiosRMCartographieRisques >> graviteDe: unRisque [

	etape ifNotNil: [ ^ etape graviteDe: unRisque ].
	^ residuelle ifTrue: [ unRisque graviteResiduelle ] ifFalse: [ unRisque gravite ]
]

{ #category : 'accessing' }
EbiosRMCartographieRisques >> etape: uneEtape [
	"A step of the treatment plan (EbiosRMEtapePlan), or nil."

	etape := uneEtape
]

{ #category : 'private' }
EbiosRMCartographieRisques >> graviteAvant: unRisque [
	"Where the risk came from: the step before, else the initial risk."

	^ etape ifNil: [ unRisque gravite ] ifNotNil: [ etape graviteAvant: unRisque ]
]

{ #category : 'private' }
EbiosRMCartographieRisques >> montreLeDepart [

	^ residuelle or: [ etape notNil ]
]

{ #category : 'accessing' }
EbiosRMCartographieRisques >> titre [

	etape ifNotNil: [ ^ 'Cartographie du risque à ' , etape titre ].
	^ residuelle ifTrue: [ 'Cartographie du risque résiduel' ] ifFalse: [ 'Cartographie du risque initial' ]
]

{ #category : 'private' }
EbiosRMCartographieRisques >> vraisemblanceAvant: unRisque [

	^ etape ifNil: [ unRisque vraisemblance ] ifNotNil: [ etape vraisemblanceAvant: unRisque ]
]

{ #category : 'accessing' }
EbiosRMCartographieRisques >> residuelle: aBoolean [

	residuelle := aBoolean
]

{ #category : 'private' }
EbiosRMCartographieRisques >> texteNiveau: unNiveau puis: unAutre [
	"« V3 – Très vraisemblable », or on the residual map « V3 – Très vraisemblable → V2 – Vraisemblable »."

	(self montreLeDepart and: [ unAutre ~~ unNiveau ]) ifFalse: [ ^ unNiveau titre ].
	^ (unNiveau ifNil: [ '?' ] ifNotNil: [ unNiveau titre ]) , ' → ' , unAutre titre
]

{ #category : 'private' }
EbiosRMCartographieRisques >> vraisemblanceDe: unRisque [

	etape ifNotNil: [ ^ etape vraisemblanceDe: unRisque ].
	^ residuelle ifTrue: [ unRisque vraisemblanceResiduelle ] ifFalse: [ unRisque vraisemblance ]
]
