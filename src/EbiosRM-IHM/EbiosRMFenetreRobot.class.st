"
I prepare a request to a conversational robot (EbiosRMDemandeRobot, J68): the activity, the pieces of the study to give, none at first, what the user adds in their own words, and the exact text that « Copier » puts on the clipboard. The user pastes it where they want: the application sends nothing (D13).
The protection marking is recalled; a study without marking gives nothing of itself, as for any export (§3.2).

	EbiosRMFenetreRobot ouvrirPour: etude activite: '1c'
"
Class {
	#name : 'EbiosRMFenetreRobot',
	#superclass : 'SpPresenter',
	#instVars : [
		'etude',
		'demandes',
		'choix',
		'cases',
		'descriptions',
		'contexte',
		'mention',
		'manques',
		'apercu',
		'copier',
		'bilan',
		'zoneCases'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMFenetreRobot class >> ouvrirPour: uneEtude activite: unCode [
	"Answer the window, on the request of the activity unCode if it has one."

	| fenetre |
	fenetre := self on: uneEtude.
	fenetre choisir: unCode.
	^ fenetre open
]

{ #category : 'accessing' }
EbiosRMFenetreRobot >> apercu [

	^ apercu
]

{ #category : 'accessing' }
EbiosRMFenetreRobot >> bilan [

	^ bilan
]

{ #category : 'accessing' }
EbiosRMFenetreRobot >> caseDe: unSymbole [

	^ cases at: unSymbole
]

{ #category : 'accessing' }
EbiosRMFenetreRobot >> choix [

	^ choix
]

{ #category : 'actions' }
EbiosRMFenetreRobot >> choisir: unCode [

	demandes detect: [ :d | d code = unCode ] ifFound: [ :d | choix choix: d. self changerDeDemande ]
]

{ #category : 'actions' }
EbiosRMFenetreRobot >> changerDeDemande [
	"Boxes of the pieces of this request; what the user wrote stays."

	| boite |
	cases := Dictionary new.
	boite := SpBoxLayout newTopToBottom spacing: 4.
	self demande contenus do: [ :c |
		| coche |
		coche := self newCheckBox label: c titreCompte; state: c estCoche; enabled: c elements notEmpty; yourself.
		coche whenChangedDo: [ :actif |
			c coche: actif.
			self rafraichir ].
		cases at: c cle put: coche.
		boite add: coche expand: false ].
	boite add: descriptions expand: false.
	zoneCases layout: boite.
	self demande avecDescriptions: descriptions state.
	self rafraichir
]

{ #category : 'accessing' }
EbiosRMFenetreRobot >> contexte [

	^ contexte
]

{ #category : 'accessing' }
EbiosRMFenetreRobot >> copier [

	^ copier
]

{ #category : 'actions' }
EbiosRMFenetreRobot >> copierLeTexte [
	"What is shown, and nothing else."

	copier isEnabled ifFalse: [ ^ self ].
	Clipboard clipboardText: self demande texte.
	bilan label: 'Texte copié : collez-le dans votre robot, puis reprenez sa réponse (menu Étude).'
]

{ #category : 'layout' }
EbiosRMFenetreRobot >> defaultLayout [

	| gauche droite |
	gauche := SpBoxLayout newTopToBottom
		          spacing: 8;
		          add: (self titre: 'Que demander ?') expand: false;
		          add: choix expand: false;
		          add: (self titre: 'Ce que vous donnez de l''étude') expand: false;
		          add: zoneCases expand: false;
		          add: (self titre: 'Ce que vous ajoutez') expand: false;
		          add: contexte;
		          add: manques height: 110;
		          yourself.
	droite := SpBoxLayout newTopToBottom
		          spacing: 8;
		          add: (self titre: 'Le texte exact qui sera copié') expand: false;
		          add: apercu;
		          yourself.
	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 8;
		  add: mention expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 12;
				   add: gauche width: 430;
				   add: droite;
				   yourself);
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   vAlignCenter;
				   add: bilan;
				   addLast: copier expand: false;
				   addLast: (self newButton label: 'Fermer'; action: [ self fermer ]; yourself) expand: false;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'accessing' }
EbiosRMFenetreRobot >> demande [

	^ choix choix
]

{ #category : 'accessing' }
EbiosRMFenetreRobot >> descriptions [

	^ descriptions
]

{ #category : 'actions' }
EbiosRMFenetreRobot >> fermer [

	self withWindowDo: [ :w | w close ]
]

{ #category : 'initialization' }
EbiosRMFenetreRobot >> initializePresenters [

	demandes := EbiosRMDemandeRobot toutesPour: etude.
	zoneCases := self newPresenter.
	choix := self instantiate: EbiosRMSelecteur.
	choix
		libelle: [ :d | d titreComplet ];
		valeurs: demandes.
	descriptions := self newCheckBox
		                label: 'Avec leurs descriptions';
		                help: 'Les descriptions en disent souvent plus que les noms : relisez-les.';
		                yourself.
	descriptions whenChangedDo: [ :actif |
		self demande avecDescriptions: actif.
		self rafraichir ].
	contexte := self newText
		            placeholder: 'L''organisation, son métier, l''objet de l''étude : avec vos mots, sans information sensible.';
		            yourself.
	contexte whenTextChangedDo: [ :texte | self rafraichir ].
	mention := self newLabel.
	manques := self newText beNotEditable; yourself.
	apercu := self newText beNotEditable; yourself.
	bilan := self newLabel.
	copier := self newButton
		          label: 'Copier';
		          help: 'Met le texte dans le presse-papiers ; l''application n''envoie rien.';
		          action: [ self copierLeTexte ];
		          yourself.
	choix choix: demandes first.
	choix whenChoixDo: [ :d | self changerDeDemande ].
	self changerDeDemande
]

{ #category : 'initialization' }
EbiosRMFenetreRobot >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Demander à un robot';
		initialExtent: 1100 @ 680.
	aWindowPresenter addShortcutWith: [ :raccourci |
		raccourci
			shortcutKey: Character escape asKeyCombination;
			action: [ self fermer ] ].
	aWindowPresenter whenOpenedDo: [ aWindowPresenter centered ]
]

{ #category : 'accessing' }
EbiosRMFenetreRobot >> manques [

	^ manques
]

{ #category : 'accessing' }
EbiosRMFenetreRobot >> mention [

	^ mention
]

{ #category : 'testing' }
EbiosRMFenetreRobot >> mentionManquante [

	^ (etude mention ifNil: [ '' ]) isEmpty
]

{ #category : 'actions' }
EbiosRMFenetreRobot >> rafraichir [

	| demande |
	demande := self demande.
	demande contexte: contexte text.
	bilan label: ''.
	apercu text: demande texte.
	manques text: (String cr join: demande manques).
	mention label: (demande avecContenu
			 ifFalse: [ 'Rien de l''étude n''est dans ce texte.' ]
			 ifTrue: [
				 self mentionManquante
					 ifTrue: [ 'Choisissez d''abord la mention de protection de l''étude (activité 1a) : elle figure sur tout export.' ]
					 ifFalse: [ 'Étude en « ' , etude mention , ' » : ne collez ce texte que dans un robot autorisé pour cette mention.' ] ]).
	copier enabled: (demande avecContenu and: [ self mentionManquante ]) not
]

{ #category : 'initialization' }
EbiosRMFenetreRobot >> setModelBeforeInitialization: uneEtude [

	etude := uneEtude
]

{ #category : 'private' }
EbiosRMFenetreRobot >> titre: unTexte [

	^ self newLabel
		  label: unTexte;
		  displayBold: [ :x | true ];
		  yourself
]
