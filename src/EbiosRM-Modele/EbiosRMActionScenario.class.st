"
I am an action of an operational scenario (EbiosRMScenarioOperationnel, activity 4a, EXI_M4_01, EXI_M4_05, J42): a step of the attacker, such as « Intrusion via un mail d'hameçonnage sur le service RH ».

- #libelle: my name, proper to the scenario;
- #actionElementaire: the elementary action of the knowledge base that I apply (EbiosRMActionElementaire, J41), or nil;
- #phase: my phase of the attack sequence (EbiosRMPhaseAttaque); when it is not set, that of my elementary action;
- #bienSupport: the supporting asset on which I apply (EbiosRMBienSupport, EXI_M4_05);
- #predecesseurs: the actions of my scenario that lead to me. My scenario refuses a cycle (EbiosRMScenarioOperationnel>>#predecesseursDe:sont:);
- #operateur: with several predecessors, #ou (nil: one of them is enough, the default) or #et (all of them are needed; EXI_M4_06, J43);
- #probabilite and #difficulte: my ratings, levels of the grids of the study (EbiosRMGrilleCotation, EXI_M4_10, EXI_M4_11, J44); both are kept whatever the method of the study.

I have no reference: my scenario numbers its actions (1, 2…) in their order.
"
Class {
	#name : 'EbiosRMActionScenario',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#libelle => EbiosRMAttribut',
		'#actionElementaire => EbiosRMAttribut',
		'#phase => EbiosRMAttribut',
		'#bienSupport => EbiosRMAttribut',
		'#predecesseurs => EbiosRMAttribut',
		'#operateur => EbiosRMAttribut',
		'#description => EbiosRMAttribut',
		'#probabilite => EbiosRMAttribut',
		'#difficulte => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMActionScenario class >> activite [

	^ '4a'
]

{ #category : 'model' }
EbiosRMActionScenario class >> estFeminin [

	^ true
]

{ #category : 'instance creation' }
EbiosRMActionScenario class >> libelle: unNom [

	^ self new
		  libelle: unNom;
		  yourself
]

{ #category : 'instance creation' }
EbiosRMActionScenario class >> libelle: unNom action: uneActionElementaire bienSupport: unBien [

	^ self new
		  libelle: unNom;
		  actionElementaire: uneActionElementaire;
		  bienSupport: unBien;
		  yourself
]

{ #category : 'model' }
EbiosRMActionScenario class >> nomType [

	^ 'action du scénario opérationnel'
]

{ #category : 'accessing' }
EbiosRMActionScenario >> actionElementaire [

	^ actionElementaire
]

{ #category : 'accessing' }
EbiosRMActionScenario >> actionElementaire: uneAction [
	"Apply uneAction of the base; a phase equal to its own is forgotten."

	actionElementaire := uneAction.
	(phase notNil and: [ uneAction notNil and: [ phase == uneAction phase ] ]) ifTrue: [ phase := nil ]
]

{ #category : 'accessing' }
EbiosRMActionScenario >> bienSupport [

	^ bienSupport
]

{ #category : 'accessing' }
EbiosRMActionScenario >> bienSupport: unBien [

	bienSupport := unBien
]

{ #category : 'accessing' }
EbiosRMActionScenario >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMActionScenario >> description: aString [

	description := aString
]

{ #category : 'accessing' }
EbiosRMActionScenario >> designation [
	"« l'action du scénario opérationnel « Clé USB piégée… » »."

	^ self class leType , ' « ' , (libelle ifNil: [ '' ]) , ' »'
]

{ #category : 'accessing' }
EbiosRMActionScenario >> libelle [

	^ libelle
]

{ #category : 'accessing' }
EbiosRMActionScenario >> libelle: aString [

	libelle := aString
]

{ #category : 'accessing' }
EbiosRMActionScenario >> phase [
	"Answer my phase: the one set, else that of my elementary action, else nil."

	^ phase ifNil: [ actionElementaire ifNotNil: [ :a | a phase ] ]
]

{ #category : 'accessing' }
EbiosRMActionScenario >> phase: unePhase [
	"Set my phase; that of my elementary action, or nil, means: follow it."

	phase := (actionElementaire notNil and: [ unePhase == actionElementaire phase ])
		         ifTrue: [ nil ]
		         ifFalse: [ unePhase ]
]

{ #category : 'accessing' }
EbiosRMActionScenario >> phasePropre [
	"Answer the phase set on me, or nil when I follow my elementary action."

	^ phase
]

{ #category : 'accessing' }
EbiosRMActionScenario >> predecesseurs [

	^ predecesseurs ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMActionScenario >> predecesseurs: desActions [
	"Set the actions that lead to me; see EbiosRMScenarioOperationnel>>#predecesseursDe:sont:, which checks them."

	predecesseurs := desActions asArray
]

{ #category : 'accessing' }
EbiosRMActionScenario >> estEt [

	^ operateur = 'et'
]

{ #category : 'accessing' }
EbiosRMActionScenario >> operateur [
	"Answer #et or #ou; it only matters with several predecessors."

	^ operateur = 'et'
		  ifTrue: [ #et ]
		  ifFalse: [ #ou ]
]

{ #category : 'accessing' }
EbiosRMActionScenario >> operateur: unSymbole [
	"#et, or #ou (stored as nil, the default); the file keeps the text 'et'."

	operateur := unSymbole == #et
		             ifTrue: [ 'et' ]
		             ifFalse: [ nil ]
]

{ #category : 'versions' }
EbiosRMActionScenario class >> activiteDe: nomAttribut [
	"The ratings are entered in activity 4b."

	(#( #probabilite #difficulte ) includes: nomAttribut) ifTrue: [ ^ '4b' ].
	^ super activiteDe: nomAttribut
]

{ #category : 'rating' }
EbiosRMActionScenario >> categorie [
	"Answer the category of my elementary action, or nil: it tells which elements help to rate me."

	^ actionElementaire ifNotNil: [ :a | a categorie ]
]

{ #category : 'rating' }
EbiosRMActionScenario >> difficulte [
	"Answer my technical difficulty (EbiosRMNiveau), or nil."

	^ difficulte
]

{ #category : 'rating' }
EbiosRMActionScenario >> difficulte: unNiveau [

	difficulte := unNiveau
]

{ #category : 'rating' }
EbiosRMActionScenario >> probabilite [
	"Answer my probability of success (EbiosRMNiveau), or nil."

	^ probabilite
]

{ #category : 'rating' }
EbiosRMActionScenario >> probabilite: unNiveau [

	probabilite := unNiveau
]
