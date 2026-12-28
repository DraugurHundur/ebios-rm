"
I offer the studies left open by an application that stopped abruptly (EbiosRMReprise class>>#abandonnees): resume one, delete its backup, or decide later (the backups stay).

	EbiosRMDemandeReprise ouvrirSiNecessaire: [ :session | ""show the study"" ]

Deleting a backup cannot be undone: the button asks a second click. The window is not modal (lesson of J12).
"
Class {
	#name : 'EbiosRMDemandeReprise',
	#superclass : 'SpPresenter',
	#instVars : [
		'liste',
		'message',
		'reprendre',
		'supprimer',
		'plusTard',
		'actionReprise',
		'format',
		'suppressionDemandee'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMDemandeReprise class >> ouvrirSiNecessaire: aBlock [
	"Open the question if a study can be resumed, and answer its window, or nil. aBlock receives the resumed EbiosRMSession."

	^ self ouvrirSiNecessaire: aBlock format: EbiosRMFormatEtude new
]

{ #category : 'instance creation' }
EbiosRMDemandeReprise class >> ouvrirSiNecessaire: aBlock format: unFormat [

	EbiosRMReprise abandonnees ifEmpty: [ ^ nil ].
	^ self new
		  format: unFormat;
		  whenRepriseDo: aBlock;
		  rafraichir;
		  open
]

{ #category : 'accessing' }
EbiosRMDemandeReprise >> boutons [

	^ { reprendre. supprimer. plusTard }
]

{ #category : 'layout' }
EbiosRMDemandeReprise >> defaultLayout [

	"Widths given: at their natural width the buttons were cut (« Supprimer la sauv… », W2). The second one also says « Cliquer encore pour supprimer définitivement »."

	^ SpBoxLayout newTopToBottom
		  spacing: 6;
		  add: 'L''application s''est arrêtée sans que ces études soient enregistrées. Leur dernière copie de secours peut être reprise.' expand: false;
		  add: liste;
		  add: message expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 6;
				   add: reprendre width: 110;
				   add: supprimer width: 380;
				   addLast: plusTard withConstraints: [ :c | c width: 110 ];
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'actions' }
EbiosRMDemandeReprise >> fermer [

	self withWindowDo: [ :w | w close ]
]

{ #category : 'accessing' }
EbiosRMDemandeReprise >> format: unFormat [

	format := unFormat
]

{ #category : 'initialization' }
EbiosRMDemandeReprise >> initialize [

	format := EbiosRMFormatEtude new.
	actionReprise := [ :session |  ].
	super initialize
]

{ #category : 'initialization' }
EbiosRMDemandeReprise >> initializePresenters [

	liste := self newList.
	liste display: [ :each | each libelle ].
	liste whenSelectionChangedDo: [ self oublierDemande ].
	message := self newLabel.
	reprendre := self newButton
		             label: 'Reprendre';
		             action: [ self reprendre ];
		             yourself.
	supprimer := self newButton
		             label: 'Supprimer la copie';
		             action: [ self supprimer ];
		             yourself.
	plusTard := self newButton
		            label: 'Plus tard';
		            help: 'Les copies restent : elles seront proposées au prochain démarrage';
		            action: [ self fermer ];
		            yourself
]

{ #category : 'initialization' }
EbiosRMDemandeReprise >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Reprendre une étude';
		initialExtent: 760 @ 320
]

{ #category : 'accessing' }
EbiosRMDemandeReprise >> liste [

	^ liste
]

{ #category : 'accessing' }
EbiosRMDemandeReprise >> message [

	^ message
]

{ #category : 'private' }
EbiosRMDemandeReprise >> oublierDemande [

	suppressionDemandee := false.
	supprimer label: 'Supprimer la copie'
]

{ #category : 'actions' }
EbiosRMDemandeReprise >> rafraichir [

	| reprises |
	reprises := EbiosRMReprise abandonnees.
	reprises ifEmpty: [ ^ self fermer ].
	liste items: reprises.
	liste selectIndex: 1.
	self oublierDemande
]

{ #category : 'actions' }
EbiosRMDemandeReprise >> reprendre [

	| session |
	liste selectedItem ifNil: [ ^ self ].
	session := [ liste selectedItem reprendreAvec: format ]
		           on: EbiosRMFichierIllisible , EbiosRMDejaOuverte
		           do: [ :e |
			           message label: e messageText.
			           ^ self ].
	message label: ''.
	actionReprise value: session.
	self rafraichir
]

{ #category : 'actions' }
EbiosRMDemandeReprise >> supprimer [
	"The first click asks, the second deletes."

	liste selectedItem ifNil: [ ^ self ].
	suppressionDemandee ifFalse: [
		suppressionDemandee := true.
		^ supprimer label: 'Cliquer encore pour supprimer définitivement' ].
	liste selectedItem supprimer ifFalse: [
		self oublierDemande.
		^ message label: 'La copie ne peut pas être supprimée : un autre programme l''utilise peut-être.' ].
	self rafraichir
]

{ #category : 'events' }
EbiosRMDemandeReprise >> whenRepriseDo: aBlock [
	"aBlock receives the resumed EbiosRMSession."

	actionReprise := aBlock
]
