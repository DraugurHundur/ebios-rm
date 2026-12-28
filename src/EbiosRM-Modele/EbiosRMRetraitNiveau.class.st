"
I compute, then do, the removal of a level of a scale: a controlled change of the scale (J22).

The elements that use the level (its uses: element -> attribute) either move to another level (#executerEnReportantSur:), or lose their value (#executer, after the warning of EbiosRMSuppression: a computed value is computed again, a forced value goes back to the computation). The last level of a scale cannot be removed. Both are one action of the journal.

	retrait := etude retraitDe: niveau.
	retrait utilisations.     ""what uses it""
	retrait reportsPossibles. ""the other levels""
	retrait executerEnReportantSur: (retrait reportsPossibles first)
"
Class {
	#name : 'EbiosRMRetraitNiveau',
	#superclass : 'Object',
	#instVars : [
		'niveau',
		'suppression'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMRetraitNiveau class >> de: unNiveau dans: uneEtude [

	^ self new setNiveau: unNiveau etude: uneEtude
]

{ #category : 'accessing' }
EbiosRMRetraitNiveau >> avertissement [
	"Answer nil if the level is not used, else the text that warns the user."

	^ suppression avertissement
]

{ #category : 'testing' }
EbiosRMRetraitNiveau >> estPossible [
	"The last level of a scale stays."

	^ niveau echelle niveaux size > 1
]

{ #category : 'testing' }
EbiosRMRetraitNiveau >> estUtilise [

	"A cell of a map named by the level counts: it goes with it."

	^ self avertissement notNil
]

{ #category : 'actions' }
EbiosRMRetraitNiveau >> executer [
	"Remove the level; its uses lose their value."

	self verifier.
	suppression executer
]

{ #category : 'actions' }
EbiosRMRetraitNiveau >> executerEnReportantSur: unAutre [
	"Move every use of the level to unAutre, then remove it, as one action."

	self verifier.
	(self reportsPossibles identityIncludes: unAutre) ifFalse: [ self error: 'Le report doit se faire sur un autre niveau de la même échelle' ].
	niveau journal
		executer: self libelle , ', remplacé par ' , unAutre texte
		pendant: [
			self utilisations do: [ :lien | lien key remplacer: niveau par: unAutre dans: lien value ].
			"With the level go the cells of the maps that it names."
			(EbiosRMSuppression de: { niveau } dans: niveau journal racine) executer ]
]

{ #category : 'accessing' }
EbiosRMRetraitNiveau >> libelle [

	^ 'Retirer le niveau ' , niveau texte , ' « ' , niveau libelle , ' »'
]

{ #category : 'accessing' }
EbiosRMRetraitNiveau >> niveau [

	^ niveau
]

{ #category : 'accessing' }
EbiosRMRetraitNiveau >> reportsPossibles [
	"Answer the other levels of the scale, the nearest first: the one below, the one above, then further."

	| autres |
	autres := niveau echelle niveaux reject: [ :each | each == niveau ].
	^ autres asArray sort: [ :a :b |
		  | da db |
		  da := (a valeur - niveau valeur) abs.
		  db := (b valeur - niveau valeur) abs.
		  da < db or: [ da = db and: [ a valeur < b valeur ] ] ]
]

{ #category : 'initialization' }
EbiosRMRetraitNiveau >> setNiveau: unNiveau etude: uneEtude [

	niveau := unNiveau.
	suppression := EbiosRMSuppression de: { unNiveau } dans: uneEtude
]

{ #category : 'accessing' }
EbiosRMRetraitNiveau >> utilisations [
	"Answer element -> attribute name for each use of the level, without the link of the level to its scale."

	^ (suppression liensRetires collect: [ :lien | lien first -> lien second ]) asArray
]

{ #category : 'private' }
EbiosRMRetraitNiveau >> verifier [

	self estPossible ifFalse: [ self error: 'Une échelle garde au moins un niveau' ]
]
