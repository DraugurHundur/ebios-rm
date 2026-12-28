"
I am one version of a study (cahier des charges §3.4): its number x.y, its cycle, its date, what the user declared (major changes, workshops concerned) and, once the next version starts, the activities that changed during me.

#activites holds texts 'code:added:modified:deleted', such as '1b:2:1:0'. It is nil while I am the current version: the study computes it then (EbiosRMEtude>>#activitesModifiees).
"
Class {
	#name : 'EbiosRMMiseAJour',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#version => EbiosRMAttribut',
		'#cycle => EbiosRMAttribut',
		'#date => EbiosRMAttribut',
		'#modifications => EbiosRMAttribut',
		'#ateliers => EbiosRMAttribut',
		'#activites => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'model' }
EbiosRMMiseAJour class >> estFeminin [

	^ true
]

{ #category : 'model' }
EbiosRMMiseAJour class >> nomType [

	^ 'mise à jour'
]

{ #category : 'accessing' }
EbiosRMMiseAJour >> activites [

	^ activites
]

{ #category : 'accessing' }
EbiosRMMiseAJour >> activites: desTextes [

	activites := desTextes
]

{ #category : 'accessing' }
EbiosRMMiseAJour >> ateliers [
	"Answer the numbers of the workshops that the user declared concerned."

	^ ateliers ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMMiseAJour >> ateliers: desNumeros [

	ateliers := desNumeros asArray sorted
]

{ #category : 'accessing' }
EbiosRMMiseAJour >> cycle [
	"'initial', 'operationnel' or 'strategique'."

	^ cycle
]

{ #category : 'accessing' }
EbiosRMMiseAJour >> cycle: aString [

	cycle := aString
]

{ #category : 'accessing' }
EbiosRMMiseAJour >> date [

	^ date
]

{ #category : 'accessing' }
EbiosRMMiseAJour >> date: aDate [

	date := aDate
]

{ #category : 'accessing' }
EbiosRMMiseAJour >> designation [

	^ 'la version ' , version
]

{ #category : 'accessing' }
EbiosRMMiseAJour >> libelleCycle [

	^ {
		  ('initial' -> 'Version initiale').
		  ('operationnel' -> 'Cycle opérationnel').
		  ('strategique' -> 'Cycle stratégique') } asDictionary at: cycle
]

{ #category : 'accessing' }
EbiosRMMiseAJour >> modifications [
	"Answer the major changes, as declared by the user."

	^ modifications ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMMiseAJour >> modifications: aString [

	modifications := aString
]

{ #category : 'accessing' }
EbiosRMMiseAJour >> version [

	^ version
]

{ #category : 'accessing' }
EbiosRMMiseAJour >> version: aString [

	version := aString
]
