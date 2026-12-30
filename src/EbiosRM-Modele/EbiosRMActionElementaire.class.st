"
I am an elementary action of the knowledge base of the study (activity 4a, EXI_M4_03, EXI_M4_04, J41): a means or technique commonly observed, such as « Message piégé (hameçonnage) ». My #libelle is my name; I belong to a #categorie of actions (EbiosRMCategorieAction) and to a #phase of the attack sequence (EbiosRMPhaseAttaque).

My phase is that of my category unless it is set (#phase:): the user may add a phase and put existing actions in it. A new study takes those of its knowledge base (EbiosRMBaseConnaissances).

My #techniques are numbers of MITRE ATT&CK (« T1566 », EbiosRMAttack, J76): as many as needed, often none for an action that is not technical.

The operational scenarios of workshop 4 (J42) take their actions from this base.
"
Class {
	#name : 'EbiosRMActionElementaire',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#categorie => EbiosRMAttribut',
		'#phase => EbiosRMAttribut',
		'#description => EbiosRMAttribut',
		'#techniques => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMActionElementaire class >> activite [

	^ '4a'
]

{ #category : 'model' }
EbiosRMActionElementaire class >> estFeminin [

	^ true
]

{ #category : 'instance creation' }
EbiosRMActionElementaire class >> libelle: unNom categorie: uneCategorie [

	^ self new
		  libelle: unNom;
		  categorie: uneCategorie;
		  yourself
]

{ #category : 'model' }
EbiosRMActionElementaire class >> nomType [

	^ 'action élémentaire'
]

{ #category : 'model' }
EbiosRMActionElementaire class >> prefixe [

	^ 'AE'
]

{ #category : 'accessing' }
EbiosRMActionElementaire >> categorie [
	"Answer my category (EbiosRMCategorieAction), or nil."

	^ categorie
]

{ #category : 'accessing' }
EbiosRMActionElementaire >> categorie: uneCategorie [

	categorie := uneCategorie
]

{ #category : 'accessing' }
EbiosRMActionElementaire >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMActionElementaire >> description: aString [

	description := aString
]

{ #category : 'accessing' }
EbiosRMActionElementaire >> phase [
	"Answer my phase: the one set, else that of my category, else nil."

	^ phase ifNil: [ categorie ifNotNil: [ :c | c phase ] ]
]

{ #category : 'accessing' }
EbiosRMActionElementaire >> phase: unePhase [
	"Set my phase; that of my category, or nil, means: follow my category."

	phase := (categorie notNil and: [ unePhase == categorie phase ])
		         ifTrue: [ nil ]
		         ifFalse: [ unePhase ]
]

{ #category : 'accessing' }
EbiosRMActionElementaire >> phasePropre [
	"Answer the phase set on me, or nil when I follow my category."

	^ phase
]

{ #category : 'accessing' }
EbiosRMActionElementaire >> techniques [
	"The numbers of my techniques of MITRE ATT&CK."

	^ techniques ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMActionElementaire >> techniques: desNumeros [

	techniques := desNumeros
]

{ #category : 'testing' }
EbiosRMActionElementaire >> techniquesJamaisChoisies [
	"True for an action older than J76, or new: a knowledge base may complete it. False when the user emptied the list."

	^ techniques isNil
]
