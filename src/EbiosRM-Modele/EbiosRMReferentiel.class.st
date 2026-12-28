"
I am a security baseline of the study (activity 1d, EXI_M1_17 to EXI_M1_22): a guide, a standard or a regulation that applies to the object of the study, with its requirements (EbiosRMExigence), which belong to me.

- #type: « Règles d'hygiène informatique et bonnes pratiques », « Normes », « Réglementation »… (#types, the kinds of the guide, p. 28), or any other text;
- #etat: my state of application, computed from my requirements (#etatCalcule: all met, some, none), unless the user chose one (#etatForce, EXI_M1_22); the three states of the guide, each with its colour (#couleurDe:);
- #justification: why this state, for instance why a state was chosen against the computation.
"
Class {
	#name : 'EbiosRMReferentiel',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#type => EbiosRMAttribut',
		'#exigences => EbiosRMAttribut',
		'#etatForce => EbiosRMAttribut',
		'#justification => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMReferentiel class >> activite [

	^ '1d'
]

{ #category : 'model' }
EbiosRMReferentiel class >> composants [

	^ #( #exigences )
]

{ #category : 'states' }
EbiosRMReferentiel class >> couleurDe: unEtat [
	"The colours of the guide (p. 28): green, orange, red; nil for no state."

	unEtat = self etatApplique ifTrue: [ ^ Color r: 0.30 g: 0.69 b: 0.31 ].
	unEtat = self etatRestrictions ifTrue: [ ^ Color r: 1.0 g: 0.65 b: 0.30 ].
	unEtat = self etatNonApplique ifTrue: [ ^ Color r: 0.90 g: 0.25 b: 0.25 ].
	^ nil
]

{ #category : 'states' }
EbiosRMReferentiel class >> etatApplique [

	^ 'Appliqué sans restriction'
]

{ #category : 'states' }
EbiosRMReferentiel class >> etatNonApplique [

	^ 'Non appliqué'
]

{ #category : 'states' }
EbiosRMReferentiel class >> etatRestrictions [

	^ 'Appliqué avec restrictions'
]

{ #category : 'states' }
EbiosRMReferentiel class >> etats [

	^ { self etatApplique. self etatRestrictions. self etatNonApplique }
]

{ #category : 'instance creation' }
EbiosRMReferentiel class >> libelle: unNom type: unType [

	^ self new
		  libelle: unNom;
		  type: unType;
		  yourself
]

{ #category : 'model' }
EbiosRMReferentiel class >> nomType [

	^ 'référentiel'
]

{ #category : 'model' }
EbiosRMReferentiel class >> prefixe [

	^ 'RS'
]

{ #category : 'model' }
EbiosRMReferentiel class >> types [
	"The kinds of baselines named by the guide (p. 28)."

	^ #( 'Règles d''hygiène informatique et bonnes pratiques' 'Règles de sécurité internes' 'Normes' 'Réglementation' )
]

{ #category : 'actions' }
EbiosRMReferentiel >> ajouterExigence: unLibelle [
	"Add a requirement, not met yet, as one action, and answer it."

	^ self executer: 'Ajouter une exigence' pendant: [
		  | exigence |
		  exigence := EbiosRMExigence libelle: unLibelle.
		  exigence setReferentiel: self.
		  self ajouter: exigence dans: #exigences ]
]

{ #category : 'actions' }
EbiosRMReferentiel >> cocherTout [
	"EXI_M1_18: all my requirements met, or none if they all are; one action."

	| valeur |
	valeur := self toutRespecte not.
	^ self executer: (valeur
			   ifTrue: [ 'Cocher toutes les exigences' ]
			   ifFalse: [ 'Décocher toutes les exigences' ])
		  pendant: [ self exigences do: [ :each | each respectee: valeur ] ]
]

{ #category : 'accessing' }
EbiosRMReferentiel >> etat [
	"Answer my state of application: chosen, else computed; nil without requirement nor choice."

	^ etatForce ifNil: [ self etatCalcule ]
]

{ #category : 'accessing' }
EbiosRMReferentiel >> etatCalcule [

	| respectees |
	self exigences ifEmpty: [ ^ nil ].
	respectees := (self exigences select: [ :each | each respectee ]) size.
	respectees = self exigences size ifTrue: [ ^ self class etatApplique ].
	respectees = 0 ifTrue: [ ^ self class etatNonApplique ].
	^ self class etatRestrictions
]

{ #category : 'accessing' }
EbiosRMReferentiel >> etatForce [
	"Answer the state chosen by the user, or nil to follow the requirements."

	^ etatForce
]

{ #category : 'accessing' }
EbiosRMReferentiel >> etatForce: unEtat [

	etatForce := unEtat
]

{ #category : 'testing' }
EbiosRMReferentiel >> estForce [

	^ etatForce notNil
]

{ #category : 'accessing' }
EbiosRMReferentiel >> exigences [

	^ exigences ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMReferentiel >> justification [

	^ justification ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMReferentiel >> justification: aString [

	justification := aString
]

{ #category : 'accessing' }
EbiosRMReferentiel >> nonRespectees [

	^ self exigences reject: [ :each | each respectee ]
]

{ #category : 'testing' }
EbiosRMReferentiel >> toutRespecte [

	^ self exigences allSatisfy: [ :each | each respectee ]
]

{ #category : 'accessing' }
EbiosRMReferentiel >> type [

	^ type ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMReferentiel >> type: aString [

	type := aString
]
