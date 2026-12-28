"
I am the question asked when a study is opened (cahier des charges §3.4): go on with the current version, or start an operational update (x.y+1) or a strategic one (x+1.0), with its major changes and the workshops concerned.

	(EbiosRMDemandeVersion on: etude) whenTermineDo: [ ... ]; open

Starting a version is an action of the journal: it can be undone.
"
Class {
	#name : 'EbiosRMDemandeVersion',
	#superclass : 'SpPresenter',
	#instVars : [
		'etude',
		'poursuivre',
		'operationnel',
		'strategique',
		'modifications',
		'ateliers',
		'valider',
		'actionTermine'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMDemandeVersion >> ateliers [

	^ ateliers
]

{ #category : 'accessing' }
EbiosRMDemandeVersion >> cycleChoisi [
	"Answer nil, 'operationnel' or 'strategique'."

	operationnel state ifTrue: [ ^ 'operationnel' ].
	strategique state ifTrue: [ ^ 'strategique' ].
	^ nil
]

{ #category : 'layout' }
EbiosRMDemandeVersion >> defaultLayout [

	| cases |
	cases := SpBoxLayout newTopToBottom spacing: 2.
	ateliers do: [ :each | cases add: each expand: false ].
	^ SpBoxLayout newTopToBottom
		  spacing: 6;
		  add: poursuivre expand: false;
		  add: operationnel expand: false;
		  add: strategique expand: false;
		  add: 'Modifications majeures apportées par cette mise à jour :' expand: false;
		  add: modifications;
		  add: 'Ateliers concernés :' expand: false;
		  add: cases expand: false;
		  add: (SpBoxLayout newLeftToRight addLast: valider expand: false; yourself) expand: false;
		  yourself
]

{ #category : 'initialization' }
EbiosRMDemandeVersion >> initialize [

	actionTermine := [  ].
	super initialize
]

{ #category : 'initialization' }
EbiosRMDemandeVersion >> initializePresenters [

	| x y |
	x := etude versionMajeure.
	y := etude versionMineure.
	poursuivre := self newRadioButton label: 'Consulter ou poursuivre la version ' , etude version.
	operationnel := self newRadioButton label: 'Mise à jour dans le cadre d''un cycle opérationnel : version ' , x printString , '.' , (y + 1) printString.
	strategique := self newRadioButton label: 'Mise à jour dans le cadre d''un cycle stratégique : version ' , (x + 1) printString , '.0'.
	poursuivre associatedRadioButtons: { operationnel. strategique }.
	poursuivre state: true.
	modifications := self newText.
	EbiosRMMenuChamp installerSur: modifications.
	modifications placeholder: 'Par exemple : nouvelle source de risque, revue des mesures de sécurité…'.
	ateliers := EbiosRMProcessus ateliers associations collect: [ :each |
		            self newCheckBox
			            label: (EbiosRMProcessus libelleAtelier: each key);
			            yourself ].
	valider := self newButton
		           label: 'Valider';
		           action: [ self valider ];
		           yourself.
	{ poursuivre. operationnel. strategique } do: [ :each | each whenChangedDo: [ self rafraichir ] ].
	self rafraichir
]

{ #category : 'initialization' }
EbiosRMDemandeVersion >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Ouverture de l''étude « ' , (etude nom ifNil: [ '' ]) , ' » – version ' , etude version;
		initialExtent: 720 @ 460
]

{ #category : 'accessing' }
EbiosRMDemandeVersion >> modifications [

	^ modifications
]

{ #category : 'accessing' }
EbiosRMDemandeVersion >> operationnel [

	^ operationnel
]

{ #category : 'private' }
EbiosRMDemandeVersion >> rafraichir [

	| miseAJour |
	miseAJour := self cycleChoisi notNil.
	modifications enabled: miseAJour.
	ateliers do: [ :each | each enabled: miseAJour ]
]

{ #category : 'accessing - model' }
EbiosRMDemandeVersion >> setModelBeforeInitialization: uneEtude [

	etude := uneEtude
]

{ #category : 'accessing' }
EbiosRMDemandeVersion >> strategique [

	^ strategique
]

{ #category : 'actions' }
EbiosRMDemandeVersion >> valider [

	self cycleChoisi ifNotNil: [ :cycle |
		etude
			commencerMiseAJour: cycle
			modifications: modifications text asString withUnixLineEndings trimBoth
			ateliers: ((1 to: ateliers size) select: [ :i | (ateliers at: i) state ]) asArray ].
	self withWindowDo: [ :w | w close ].
	actionTermine value
]

{ #category : 'accessing' }
EbiosRMDemandeVersion >> boutonValider [

	^ valider
]

{ #category : 'events' }
EbiosRMDemandeVersion >> whenTermineDo: aBlock [

	actionTermine := aBlock
]
