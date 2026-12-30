"
I let the user choose the techniques of MITRE ATT&CK of an elementary action (activity 4a, J76): search by name or number, filter by phase of the attack sequence or by tactic, check boxes. I open on the phase of the action. « Valider » is one action of the study; nothing changes before.

	EbiosRMFenetreTechniques ouvrirPour: uneAction dans: etude
"
Class {
	#name : 'EbiosRMFenetreTechniques',
	#superclass : 'SpPresenter',
	#instVars : [
		'action',
		'etude',
		'choisies',
		'liste',
		'resume',
		'valider',
		'annuler'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMFenetreTechniques class >> ouvrirPour: uneAction dans: uneEtude [

	^ (self on: uneAction -> uneEtude) open
]

{ #category : 'actions' }
EbiosRMFenetreTechniques >> basculer: uneTechnique [

	(choisies includes: uneTechnique numero)
		ifTrue: [ choisies remove: uneTechnique numero ]
		ifFalse: [ choisies add: uneTechnique numero ].
	liste rafraichir.
	self rafraichirResume
]

{ #category : 'accessing' }
EbiosRMFenetreTechniques >> choisies [
	"The numbers, in the order of the choice."

	^ choisies asArray
]

{ #category : 'layout' }
EbiosRMFenetreTechniques >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 8;
		  add: resume height: 64;
		  add: liste;
		  add: (self newLabel label: EbiosRMAttack mention; yourself) expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   addLast: valider expand: false;
				   addLast: annuler expand: false;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'actions' }
EbiosRMFenetreTechniques >> fermer [

	self withWindowDo: [ :w | w close ]
]

{ #category : 'initialization' }
EbiosRMFenetreTechniques >> initializePresenters [

	choisies := action techniques asOrderedCollection.
	resume := self newText
		          beNotEditable;
		          yourself.
	EbiosRMMenuChamp installerSur: resume.
	liste := self instantiate: EbiosRMListe.
	liste
		ajouterColonne: ((EbiosRMColonne title: 'Choisie' evaluated: [ :t | (choisies includes: t numero) ifTrue: [ 'Oui' ] ifFalse: [ 'Non' ] ])
				 width: 80;
				 icone: [ :t | EbiosRMPageSocle iconeCase: (choisies includes: t numero) ];
				 auClic: [ :t | self basculer: t ];
				 aussiParEspace;
				 yourself)
		filtrable: true;
		ajouterColonne: ((EbiosRMColonne title: 'Numéro' evaluated: [ :t | t numero ]) width: 85; yourself);
		ajouterColonne: (EbiosRMColonne title: 'Technique' evaluated: [ :t | t nom ]);
		ajouterColonne: ((EbiosRMColonne title: 'Phase' evaluated: [ :t | '; ' join: t phases ]) width: 150; valeursFiltre: [ :t | t phases ]; yourself) filtrable: true;
		ajouterColonne: ((EbiosRMColonne title: 'Tactique' evaluated: [ :t | '; ' join: t tactiques ]) width: 230; valeursFiltre: [ :t | t tactiques ]; yourself) filtrable: true;
		elements: EbiosRMAttack techniques.
	action phase ifNotNil: [ :phase | liste choisir: phase libelle auCritere: 'Phase' ].
	valider := self newButton label: 'Valider'; action: [ self valider ]; yourself.
	annuler := self newButton label: 'Annuler'; action: [ self fermer ]; yourself.
	self rafraichirResume
]

{ #category : 'initialization' }
EbiosRMFenetreTechniques >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Techniques ATT&CK de « ' , (action libelle ifNil: [ '' ]) , ' »';
		initialExtent: 900 @ 600.
	aWindowPresenter addShortcutWith: [ :raccourci |
		raccourci
			shortcutKey: Character escape asKeyCombination;
			action: [ self fermer ] ].
	aWindowPresenter whenOpenedDo: [
		aWindowPresenter centered.
		liste recherche takeKeyboardFocus ]
]

{ #category : 'accessing' }
EbiosRMFenetreTechniques >> liste [

	^ liste
]

{ #category : 'private' }
EbiosRMFenetreTechniques >> rafraichirResume [

	resume text: (choisies
			 ifEmpty: [ 'Aucune technique choisie. Cherchez en anglais, par nom ou numéro, puis cochez.' ]
			 ifNotEmpty: [ 'Choisies : ' , (EbiosRMAttack texteDe: choisies) , '.' ])
]

{ #category : 'accessing' }
EbiosRMFenetreTechniques >> resume [

	^ resume
]

{ #category : 'accessing - model' }
EbiosRMFenetreTechniques >> setModelBeforeInitialization: uneAssociation [

	action := uneAssociation key.
	etude := uneAssociation value
]

{ #category : 'actions' }
EbiosRMFenetreTechniques >> valider [
	"Nothing if the choice is the same, or if the action left the study meanwhile."

	((etude actionsElementaires identityIncludes: action) and: [ self choisies ~= action techniques ]) ifTrue: [
		etude executer: 'Changer les techniques de l''action élémentaire' pendant: [ action techniques: self choisies ] ].
	self fermer
]

{ #category : 'accessing' }
EbiosRMFenetreTechniques >> validerBouton [

	^ valider
]
