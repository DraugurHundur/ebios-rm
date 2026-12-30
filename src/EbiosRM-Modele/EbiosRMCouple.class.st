"
I am a couple risk origin / target objective (activity 2a, EXI_M2_01): what a #source (EbiosRMSourceRisque) seeks by attacking. My #libelle is the target objective, in words (« Voler des informations en espionnant les travaux de R&D… »); my #categorie is a category of target objectives (EbiosRMCategorieObjectif), or nil.

My reference starts with OV: « SR1 / OV2 » is how the user names me (#designationCourte). I am deleted with my risk origin.

My assessment (activity 2b, EXI_M2_04 to EXI_M2_06, J31):
- #motivation, #ressources, #activite: one of #niveaux each (« Faible » to « Importante », the words of the example of the guide v1.5, p. 39), or nil;
- #pertinence: computed from motivation and resources with the grid of the fiche méthode n° 4 (#pertinenceCalculee), unless the user chose one (#pertinenceForcee); one of #pertinences;
- #justification: the reasons of the assessment (EXI_M2_06), as in the example of the guide (p. 40).
#priorite says whether I am kept for the rest of the study, and how urgently (activity 2c, EXI_M2_08): « P1 » to « P4 » (#priorites; the fiche méthode n° 4 has P1 and P2), or nil when I am left out; I am #retenu when I have one. #motifChoix says why, if the user says it (not required by the cahier des charges).

#evenements are the feared events of workshop 1 that I may cause, as presumed at the end of workshop 2 (EXI_M2_10, J32; guide v1.5, p. 40): links, removed when an event is deleted. #gravitePressentie is the highest of their severities. This is an a priori link: the strategic scenarios of workshop 3 establish it, and the severity of a scenario derives from its own feared events (guide, p. 49-50, J37-J38).
"
Class {
	#name : 'EbiosRMCouple',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#source => EbiosRMAttribut',
		'#categorie => EbiosRMAttribut',
		'#motivation => EbiosRMAttribut',
		'#ressources => EbiosRMAttribut',
		'#activite => EbiosRMAttribut',
		'#pertinenceForcee => EbiosRMAttribut',
		'#justification => EbiosRMAttribut',
		'#priorite => EbiosRMAttribut',
		'#motifChoix => EbiosRMAttribut',
		'#evenements => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMCouple class >> activite [

	^ '2a'
]

{ #category : 'versions' }
EbiosRMCouple class >> activiteDe: nomAttribut [
	"The assessment is entered in activity 2b, the choice in 2c."

	(#( #motivation #ressources #activite #pertinenceForcee #justification ) includes: nomAttribut) ifTrue: [ ^ '2b' ].
	(#( #priorite #motifChoix #evenements ) includes: nomAttribut) ifTrue: [ ^ '2c' ].
	^ super activiteDe: nomAttribut
]

{ #category : 'instance creation' }
EbiosRMCouple class >> source: uneSource objectif: unTexte categorie: uneCategorie [

	^ self new
		  source: uneSource;
		  libelle: unTexte;
		  categorie: uneCategorie;
		  yourself
]

{ #category : 'model' }
EbiosRMCouple class >> nomType [

	^ 'couple SR/OV'
]

{ #category : 'model' }
EbiosRMCouple class >> prefixe [

	^ 'OV'
]

{ #category : 'model' }
EbiosRMCouple class >> suppressionAvecCible [

	^ #( #source )
]

{ #category : 'accessing' }
EbiosRMCouple >> categorie [
	"Answer my category (EbiosRMCategorieObjectif), or nil."

	^ categorie
]

{ #category : 'accessing' }
EbiosRMCouple >> categorie: uneCategorie [

	categorie := uneCategorie
]

{ #category : 'accessing' }
EbiosRMCouple >> designationCourte [
	"« SR1 / OV2 »."

	^ (source ifNil: [ '?' ] ifNotNil: [ :s | s reference ifNil: [ '?' ] ]) , ' / ' , (self reference ifNil: [ '?' ])
]

{ #category : 'accessing' }
EbiosRMCouple >> source [
	"Answer my risk origin (EbiosRMSourceRisque)."

	^ source
]

{ #category : 'accessing' }
EbiosRMCouple >> source: uneSource [

	source := uneSource
]

{ #category : 'assessment' }
EbiosRMCouple class >> grille [
	"The relevance for each motivation (column) and resources (row), from « Faible » to « Importante »: the metric of the fiche méthode n° 4 (« Faible, Significative, Importante, Maximale » there). It gives the relevance of the four couples of the example of the guide v1.5 (p. 39)."

	^ #( #( 'Faible' 'Faible' 'Moyenne' 'Moyenne' )
	     #( 'Faible' 'Faible' 'Moyenne' 'Élevée' )
	     #( 'Faible' 'Moyenne' 'Élevée' 'Élevée' )
	     #( 'Moyenne' 'Moyenne' 'Élevée' 'Élevée' ) )
]

{ #category : 'assessment' }
EbiosRMCouple class >> niveaux [
	"The levels of the motivation, the resources and the activity, from the lowest."

	^ #( 'Faible' 'Modérée' 'Significative' 'Importante' )
]

{ #category : 'assessment' }
EbiosRMCouple class >> pertinences [
	"The levels of relevance, from the lowest."

	^ #( 'Faible' 'Moyenne' 'Élevée' )
]

{ #category : 'assessment' }
EbiosRMCouple class >> pertinencePour: uneMotivation ressources: desRessources [
	"Answer the relevance that the grid gives, or nil when a criterion is missing."

	| m r |
	m := self niveaux indexOf: uneMotivation.
	r := self niveaux indexOf: desRessources.
	(m = 0 or: [ r = 0 ]) ifTrue: [ ^ nil ].
	^ (self grille at: r) at: m
]

{ #category : 'accessing' }
EbiosRMCouple >> activite [

	^ activite
]

{ #category : 'accessing' }
EbiosRMCouple >> activite: unNiveau [

	activite := unNiveau
]

{ #category : 'assessment' }
EbiosRMCouple >> choisirPertinence: unNiveau [
	"The relevance chosen by the user; nil, or the computed one, gives the computation back."

	pertinenceForcee := unNiveau = self pertinenceCalculee
		                    ifTrue: [ nil ]
		                    ifFalse: [ unNiveau ]
]

{ #category : 'assessment' }
EbiosRMCouple >> estForce [
	"Answer whether the user chose my relevance."

	^ pertinenceForcee notNil
]

{ #category : 'accessing' }
EbiosRMCouple >> justification [

	^ justification ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMCouple >> justification: aString [

	justification := aString
]

{ #category : 'accessing' }
EbiosRMCouple >> motivation [

	^ motivation
]

{ #category : 'accessing' }
EbiosRMCouple >> motivation: unNiveau [

	motivation := unNiveau
]

{ #category : 'assessment' }
EbiosRMCouple >> pertinence [
	"Answer my relevance (one of #pertinences), or nil when it is neither chosen nor computable."

	^ pertinenceForcee ifNil: [ self pertinenceCalculee ]
]

{ #category : 'assessment' }
EbiosRMCouple >> pertinenceCalculee [

	^ self class pertinencePour: motivation ressources: ressources
]

{ #category : 'assessment' }
EbiosRMCouple >> pertinenceForcee [

	^ pertinenceForcee
]

{ #category : 'assessment' }
EbiosRMCouple >> pertinenceForcee: unNiveau [

	pertinenceForcee := unNiveau
]

{ #category : 'assessment' }
EbiosRMCouple >> rangPertinence [
	"0 without relevance, else 1 to 3."

	^ self class pertinences indexOf: self pertinence
]

{ #category : 'accessing' }
EbiosRMCouple >> ressources [

	^ ressources
]

{ #category : 'accessing' }
EbiosRMCouple >> ressources: unNiveau [

	ressources := unNiveau
]

{ #category : 'accessing' }
EbiosRMCouple >> motifChoix [
	"Answer why I am kept or left out."

	^ motifChoix ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMCouple >> motifChoix: aString [

	motifChoix := aString
]

{ #category : 'choice' }
EbiosRMCouple class >> priorites [
	"The priorities of the couples kept, from the highest."

	^ #( 'P1' 'P2' 'P3' 'P4' )
]

{ #category : 'choice' }
EbiosRMCouple >> priorite [
	"Answer my priority (one of #priorites), or nil when I am left out."

	^ priorite
]

{ #category : 'choice' }
EbiosRMCouple >> priorite: unePriorite [

	priorite := unePriorite
]

{ #category : 'choice' }
EbiosRMCouple >> rangPriorite [
	"1 for P1 to 4 for P4; 5 when I am left out, so that the couples kept come first."

	^ priorite
		  ifNil: [ 5 ]
		  ifNotNil: [ self class priorites indexOf: priorite ]
]

{ #category : 'choice' }
EbiosRMCouple >> retenu [
	"Answer whether I am kept for the rest of the study (EXI_M2_08)."

	^ priorite notNil
]

{ #category : 'feared events' }
EbiosRMCouple >> basculerEvenement: unEvenement [
	"Link me to unEvenement, or unlink me, as one action (EXI_M2_10)."

	^ self executer: ((self evenements identityIncludes: unEvenement)
			   ifTrue: [ 'Délier le couple SR/OV de l''événement redouté' ]
			   ifFalse: [ 'Relier le couple SR/OV à l''événement redouté' ])
		  pendant: [
			  evenements := (self evenements identityIncludes: unEvenement)
				                 ifTrue: [ self evenements reject: [ :each | each == unEvenement ] ]
				                 ifFalse: [ self evenements , { unEvenement } ] ]
]

{ #category : 'feared events' }
EbiosRMCouple >> evenements [
	"Answer the feared events that I would cause."

	^ evenements ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMCouple >> evenementsRetenus [

	^ self evenements select: [ :e | e retenu ]
]

{ #category : 'feared events' }
EbiosRMCouple >> evenements: desEvenements [

	evenements := desEvenements asArray
]

{ #category : 'feared events' }
EbiosRMCouple >> gravitePressentie [
	"Answer the highest severity (EbiosRMNiveau) of the feared events I may cause, or nil: presumed, until the strategic scenarios (workshop 3)."

	| graves |
	graves := (self evenementsRetenus collect: [ :each | each gravite ]) reject: [ :each | each isNil ].
	^ graves ifEmpty: [ nil ] ifNotEmpty: [ graves detectMax: [ :each | each valeur ] ]
]
