"
I show a value computed by the tool, that the user may force (EbiosRMEvaluation, J22): the severity of a strategic scenario, a likelihood…

- the list shows the value used; choosing another level forces it (one action, Ctrl+Z);
- under it, on its own line since W5b (« Forcée – l » was all one read at the default size), « Calculée » in grey, or « Forcée – le calcul donne G3 » in orange and bold: a forced value is always marked;
- « Revenir au calcul » drops the forced value;
- the justification of a forced value is entered below.

	champ := EbiosRMChampEvalue on: scenario.
	champ nom: #gravite choix: [ (etude echelleDe: 'gravite') niveaux ].

For now the values are levels of a scale; the numbers (dangerousness, EXI_M3_11) come with workshop 3.
"
Class {
	#name : 'EbiosRMChampEvalue',
	#superclass : 'SpPresenter',
	#instVars : [
		'element',
		'nom',
		'choix',
		'valeur',
		'etat',
		'retour',
		'justification',
		'affichage',
		'libelleCalcul'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'colours' }
EbiosRMChampEvalue class >> couleurForcee [
	"Orange, readable on white; the text says it too, for whoever does not see the colour."

	^ Color r: 0.75 g: 0.35 b: 0.0
]

{ #category : 'actions' }
EbiosRMChampEvalue >> choisir: unNiveau [

	| evaluation |
	affichage ifTrue: [ ^ self ].
	unNiveau ifNil: [ ^ self ].
	evaluation := self evaluation.
	(evaluation estForcee not and: [ unNiveau == evaluation calculee ]) ifTrue: [ ^ self ].
	unNiveau == evaluation forcee ifTrue: [ ^ self ].
	element forcer: nom a: unNiveau justification: (evaluation justification ifNil: [ '' ])
]

{ #category : 'initialization' }
EbiosRMChampEvalue >> connectPresenters [

	valeur whenChoixDo: [ :each | self choisir: each ].
	justification whenValideDo: [ :texte |
		(affichage not and: [ self evaluation estForcee ]) ifTrue: [ element justifier: nom par: texte ] ].
	element journal whenModifieeDo: [ :annonce | self rafraichir ] for: self
]

{ #category : 'layout' }
EbiosRMChampEvalue >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 5;
				   vAlignCenter;
				   add: valeur;
				   add: retour expand: false;
				   yourself)
		  expand: false;
		  add: etat expand: false;
		  add: justification expand: false;
		  yourself
]

{ #category : 'accessing' }
EbiosRMChampEvalue >> etat [

	^ etat
]

{ #category : 'accessing' }
EbiosRMChampEvalue >> evaluation [

	^ element evaluation: nom
]

{ #category : 'initialization' }
EbiosRMChampEvalue >> initialize [

	affichage := false.
	libelleCalcul := 'Calculée'.
	super initialize
]

{ #category : 'initialization' }
EbiosRMChampEvalue >> initializePresenters [

	valeur := self instantiate: EbiosRMSelecteur.
	valeur libelle: [ :niveau | niveau titre ].
	etat := self newLabel.
	retour := self newButton
		          label: 'Revenir au calcul';
		          help: 'Ne plus forcer la valeur : le logiciel la calcule de nouveau';
		          action: [ element revenirAuCalcul: nom ];
		          yourself.
	justification := self instantiate: EbiosRMChampTexte.
	justification placeholder: 'Justification de la valeur forcée'
]

{ #category : 'accessing' }
EbiosRMChampEvalue >> justification [

	^ justification
]

{ #category : 'accessing' }
EbiosRMChampEvalue >> nom: unNom choix: aBlock [
	"unNom: the name of the value in the element (#gravite); aBlock answers the levels to choose from."

	nom := unNom.
	choix := aBlock.
	self rafraichir
]

{ #category : 'actions' }
EbiosRMChampEvalue >> rafraichir [

	| evaluation |
	nom ifNil: [ ^ self ].
	evaluation := self evaluation.
	affichage := true.
	[
	valeur valeurs: choix value.
	valeur choix: evaluation valeur.
	justification valeur: (evaluation justification ifNil: [ '' ]).
	justification enabled: evaluation estForcee ] ensure: [ affichage := false ].
	retour enabled: evaluation estForcee.
	etat
		displayColor: [ :x | evaluation estForcee ifTrue: [ self class couleurForcee ] ifFalse: [ Color gray ] ];
		displayBold: [ :x | evaluation estForcee ];
		label: self texteEtat.
	etat help: evaluation explication
]

{ #category : 'accessing' }
EbiosRMChampEvalue >> retour [

	^ retour
]

{ #category : 'accessing - model' }
EbiosRMChampEvalue >> setModelBeforeInitialization: unElement [

	element := unElement
]

{ #category : 'accessing' }
EbiosRMChampEvalue >> texteEtat [

	| evaluation |
	evaluation := self evaluation.
	evaluation estForcee ifFalse: [
		^ evaluation calculee
			  ifNil: [ libelleCalcul , ' : pas encore de valeur' ]
			  ifNotNil: [ libelleCalcul ] ].
	^ 'Forcée – le calcul donne ' , (evaluation calculee ifNil: [ 'aucune valeur' ] ifNotNil: [ :n | EbiosRMEvaluation texteDe: n ])
]

{ #category : 'accessing' }
EbiosRMChampEvalue >> valeur [

	^ valeur
]

{ #category : 'accessing - model' }
EbiosRMChampEvalue >> element [

	^ element
]

{ #category : 'accessing - model' }
EbiosRMChampEvalue >> element: unElement [
	"Show the value of another element of the same study (the scenario selected in a list, J38)."

	element := unElement.
	self rafraichir
]

{ #category : 'accessing' }
EbiosRMChampEvalue >> libelleCalcul: unTexte [
	"What is said of a value that is not forced: « Calculée », unless the user rates it elsewhere."

	libelleCalcul := unTexte
]
