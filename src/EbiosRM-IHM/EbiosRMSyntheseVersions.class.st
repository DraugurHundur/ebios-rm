"
I show the synthesis of the versions of a study (cahier des charges §3.4): for each version, its date, its cycle, the major changes and workshops declared, and the activities that really changed, by workshop and activity. I follow the changes of the study.
"
Class {
	#name : 'EbiosRMSyntheseVersions',
	#superclass : 'SpPresenter',
	#instVars : [
		'etude',
		'tableau'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'layout' }
EbiosRMSyntheseVersions >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: tableau;
		  yourself
]

{ #category : 'initialization' }
EbiosRMSyntheseVersions >> initializePresenters [

	"The long texts wrap: the last column was cut at the default size (W5b)."
	tableau := self instantiate: EbiosRMTableau.
	tableau
		addColumn: ((EbiosRMColonne title: 'Version' evaluated: [ :each | each key version ]) width: 60);
		addColumn: ((EbiosRMColonne title: 'Date' evaluated: [ :each | each key date ifNil: [ '' ] ifNotNil: [ :d | d ddmmyyyy ] ]) width: 90; triPar: [ :each | each key date ifNotNil: [ :d | d asDate julianDayNumber ] ]);
		addColumn: ((EbiosRMColonne title: 'Cycle' evaluated: [ :each | each key libelleCycle ]) width: 130);
		addColumn: (EbiosRMColonne title: 'Modifications majeures' evaluated: [ :each | each key modifications ]);
		addColumn: ((EbiosRMColonne title: 'Ateliers déclarés' evaluated: [ :each | ', ' join: (each key ateliers collect: [ :n | n printString ]) ]) width: 110);
		addColumn: (EbiosRMColonne title: 'Activités modifiées' evaluated: [ :each | self resume: each value ]).
	self rafraichir.
	etude journal ifNotNil: [ :journal | journal whenModifieeDo: [ :annonce | self rafraichir ] for: self ]
]

{ #category : 'actions' }
EbiosRMSyntheseVersions >> lignes [
	"Answer the rows: version -> activities."

	^ etude synthese
]

{ #category : 'actions' }
EbiosRMSyntheseVersions >> rafraichir [

	tableau items: self lignes reversed
]

{ #category : 'private' }
EbiosRMSyntheseVersions >> resume: desActivites [

	desActivites ifEmpty: [ ^ 'aucune' ].
	^ ' ; ' join: (desActivites collect: [ :each | EbiosRMProcessus resume: each ])
]

{ #category : 'accessing - model' }
EbiosRMSyntheseVersions >> setModelBeforeInitialization: uneEtude [

	etude := uneEtude
]

{ #category : 'accessing' }
EbiosRMSyntheseVersions >> tableau [

	^ tableau
]
