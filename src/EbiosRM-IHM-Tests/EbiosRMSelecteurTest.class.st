"
I test the predictive input list.
"
Class {
	#name : 'EbiosRMSelecteurTest',
	#superclass : 'TestCase',
	#instVars : [
		'selecteur',
		'recu'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'running' }
EbiosRMSelecteurTest >> setUp [

	super setUp.
	selecteur := EbiosRMSelecteur new.
	selecteur
		valeurs: #( 'Traçabilité et contrôle' 'Études cliniques' 'Contrôle qualité' 'Contrôle' );
		whenChoixDo: [ :each | recu := each ]
]

{ #category : 'tests' }
EbiosRMSelecteurTest >> testChoixParProgrammeNeNotifiePas [

	selecteur choix: 'Études cliniques'.
	self assert: selecteur champ text asString equals: 'Études cliniques'.
	self assert: recu isNil
]

{ #category : 'tests' }
EbiosRMSelecteurTest >> testLibelleExactPrefereAuPartiel [

	selecteur choisirLibelle: 'controle'.
	self assert: recu equals: 'Contrôle'
]

{ #category : 'tests' }
EbiosRMSelecteurTest >> testPropositionsSansAccents [

	self assert: (selecteur champ entryCompletion filteredValuesWith: 'CONTROLE') asArray equals: #( 'Contrôle' 'Contrôle qualité' 'Traçabilité et contrôle' )
]

{ #category : 'tests' }
EbiosRMSelecteurTest >> testSaisieAmbigueRefusee [

	selecteur choix: 'Études cliniques'.
	selecteur champ text: 'contr'.
	selecteur choisirLibelle: 'contr'.
	self assert: recu isNil.
	self assert: selecteur champ text asString equals: 'Études cliniques'
]

{ #category : 'tests' }
EbiosRMSelecteurTest >> testSaisieInconnueRefusee [

	selecteur choisirLibelle: 'zzz'.
	self assert: recu isNil.
	self assert: selecteur champ text asString isEmpty
]

{ #category : 'tests' }
EbiosRMSelecteurTest >> testSaisiePartielleUniqueAcceptee [

	selecteur choisirLibelle: 'etud'.
	self assert: recu equals: 'Études cliniques'.
	self assert: selecteur champ text asString equals: 'Études cliniques'
]

{ #category : 'tests' }
EbiosRMSelecteurTest >> testValeurRetireeDeLaListe [

	selecteur choix: 'Contrôle'.
	selecteur valeurs: #( 'Études cliniques' ).
	self assert: selecteur choix isNil
]
