"
I test the assessment of the couples SR/OV (J31, EXI_M2_04 to EXI_M2_08): the criteria, the relevance computed or chosen, its justification, and the couples kept, on the example of the guide v1.5 (p. 39-40); and the link of the couples kept to the feared events (J32, EXI_M2_10).
"
Class {
	#name : 'EbiosRMPertinenceTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'running' }
EbiosRMPertinenceTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier2
]

{ #category : 'tests' }
EbiosRMPertinenceTest >> testChoisirLaPertinence [
	"EXI_M2_05: the user may choose the relevance; choosing the computed one, or nothing, gives the computation back."

	| couple |
	couple := etude couples first.
	self assert: couple pertinence equals: 'Moyenne'.
	self deny: couple estForce.
	etude journal executer: 'Choisir' pendant: [ couple choisirPertinence: 'Élevée' ].
	self assert: couple pertinence equals: 'Élevée'.
	self assert: couple pertinenceCalculee equals: 'Moyenne'.
	self assert: couple estForce.
	etude journal executer: 'Choisir' pendant: [ couple choisirPertinence: 'Moyenne' ].
	self deny: couple estForce.
	etude journal executer: 'Choisir' pendant: [ couple choisirPertinence: 'Faible' ].
	etude journal executer: 'Choisir' pendant: [ couple choisirPertinence: nil ].
	self assert: couple pertinence equals: 'Moyenne'.
	"Without motivation or resources, nothing is computed."
	etude journal executer: 'Effacer' pendant: [ couple motivation: nil ].
	self assert: couple pertinence isNil.
	self assert: couple rangPertinence equals: 0
]

{ #category : 'tests' }
EbiosRMPertinenceTest >> testExempleDuGuide [
	"The table of p. 39 of the guide v1.5: the grid of the fiche méthode n° 4 gives the four relevances."

	self assert: (etude couples collect: [ :each | { each motivation. each ressources. each activite. each pertinence } ]) asArray equals: #(
			   #( 'Significative' 'Modérée' 'Modérée' 'Moyenne' ) #( 'Importante' 'Significative' 'Importante' 'Élevée' )
			   #( 'Modérée' 'Faible' 'Faible' 'Faible' ) #( 'Modérée' 'Modérée' 'Faible' 'Faible' ) ).
	self deny: (etude couples anySatisfy: [ :each | each estForce ]).
	self assert: (etude couples first justification includesSubstring: 'anti-vaccins')
]

{ #category : 'tests' }
EbiosRMPertinenceTest >> testFichier [

	| format relue |
	format := EbiosRMFormatEtude new.
	etude journal executer: 'Choisir' pendant: [ etude couples third choisirPertinence: 'Moyenne' ].
	relue := format etudeDepuis: (format texteDe: etude).
	self assert: (relue couples collect: [ :each | each pertinence ]) asArray equals: #( 'Moyenne' 'Élevée' 'Moyenne' 'Faible' ).
	self assert: relue couples third estForce.
	self assert: (relue couples collect: [ :each | each priorite ]) asArray equals: #( 'P2' 'P1' nil nil ).
	self assert: relue couples second justification equals: etude couples second justification.
	self assert: (relue couples last motifChoix includesSubstring: 'moins prégnante').
	self assert: relue couples first motifChoix equals: ''.
	self assert: (relue couples second evenements collect: [ :each | each libelle ]) equals: (etude couples second evenements collect: [ :each | each libelle ])
]

{ #category : 'tests' }
EbiosRMPertinenceTest >> testGrille [
	"The metric of the fiche méthode n° 4: the relevance grows with motivation and resources."

	self assert: (EbiosRMCouple pertinencePour: 'Faible' ressources: 'Faible') equals: 'Faible'.
	self assert: (EbiosRMCouple pertinencePour: 'Faible' ressources: 'Importante') equals: 'Moyenne'.
	self assert: (EbiosRMCouple pertinencePour: 'Importante' ressources: 'Faible') equals: 'Moyenne'.
	self assert: (EbiosRMCouple pertinencePour: 'Importante' ressources: 'Modérée') equals: 'Élevée'.
	self assert: (EbiosRMCouple pertinencePour: 'Importante' ressources: nil) isNil.
	EbiosRMCouple niveaux doWithIndex: [ :m :i |
		EbiosRMCouple niveaux doWithIndex: [ :r :j |
			| p |
			p := EbiosRMCouple pertinences indexOf: (EbiosRMCouple pertinencePour: m ressources: r).
			i > 1 ifTrue: [ self assert: p >= (EbiosRMCouple pertinences indexOf: (EbiosRMCouple pertinencePour: (EbiosRMCouple niveaux at: i - 1) ressources: r)) ].
			j > 1 ifTrue: [ self assert: p >= (EbiosRMCouple pertinences indexOf: (EbiosRMCouple pertinencePour: m ressources: (EbiosRMCouple niveaux at: j - 1))) ] ] ]
]

{ #category : 'tests' }
EbiosRMPertinenceTest >> testRetenir [
	"EXI_M2_08: the guide keeps the couples of high and medium relevance (p. 40); a couple is kept when it has a priority, from P1 to P4."

	| couple |
	self assert: (etude couples select: [ :each | each retenu ]) asArray equals: (etude couples first: 2).
	self assert: (etude couples collect: [ :each | each rangPriorite ]) asArray equals: #( 2 1 5 5 ).
	couple := etude couples last.
	etude journal executer: 'Prioriser' pendant: [ couple priorite: 'P4' ].
	self assert: couple retenu.
	etude journal annuler.
	self deny: couple retenu
]

{ #category : 'tests' }
EbiosRMPertinenceTest >> testVersions [
	"The criteria count as changes of activity 2b, the choice as a change of 2c."

	self assert: (EbiosRMCouple activiteDe: #motivation) equals: '2b'.
	self assert: (EbiosRMCouple activiteDe: #justification) equals: '2b'.
	self assert: (EbiosRMCouple activiteDe: #priorite) equals: '2c'.
	self assert: (EbiosRMCouple activiteDe: #motifChoix) equals: '2c'.
	self assert: (EbiosRMCouple activiteDe: #libelle) equals: '2a'
]

{ #category : 'tests' }
EbiosRMPertinenceTest >> testRapprochement [
	"EXI_M2_10: a couple is linked to the feared events it would cause, and inherits the highest of their severities (guide, p. 40)."

	| sabotage vol interruption |
	sabotage := etude couples first.
	vol := etude couples second.
	interruption := sabotage evenements first.
	self assert: (interruption libelle beginsWith: 'Interruption de la production').
	self assert: sabotage gravitePressentie texte equals: 'G4'.
	self assert: vol evenements size equals: 2.
	self assert: vol gravitePressentie texte equals: 'G3'.
	self assert: etude couples third gravitePressentie isNil.
	"The check of the guide (p. 40): feared events without couple, couples kept without feared event."
	self assert: (etude evenementsSansCouple collect: [ :e | e reference ]) asArray equals: #( 'ER1' 'ER2' 'ER4' 'ER7' ).
	self assert: etude couplesRetenusSansEvenement isEmpty.
	vol basculerEvenement: interruption.
	self assert: vol gravitePressentie texte equals: 'G4'.
	self assert: etude journal libelleAnnuler equals: 'Relier le couple SR/OV à l''événement redouté'.
	vol basculerEvenement: interruption.
	self assert: vol evenements size equals: 2.
	self assert: etude journal libelleAnnuler equals: 'Délier le couple SR/OV de l''événement redouté'.
	etude journal annuler.
	self assert: (vol evenements identityIncludes: interruption).
	"Deleting the event removes the links, not the couples."
	(etude suppressionDe: { interruption }) executer.
	self assert: sabotage evenements isEmpty.
	self deny: (vol evenements identityIncludes: interruption).
	self assert: (etude couples includes: sabotage).
	self assert: sabotage gravitePressentie isNil.
	self assert: etude couplesRetenusSansEvenement asArray equals: { sabotage }.
	self assert: (EbiosRMCouple activiteDe: #evenements) equals: '2c'
]
