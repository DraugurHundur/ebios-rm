"
I test the context menu of the text fields, in an open window: only text commands, never those of the development environment.
"
Class {
	#name : 'EbiosRMMenuChampTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'fenetre'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'private' }
EbiosRMMenuChampTest >> libellesDuMenuDe: unPresenter [
	"The menu that a right click opens."

	^ ((unPresenter adapter widget textArea getMenu: false) items collect: [ :each | each contents asString ]) asArray
]

{ #category : 'running' }
EbiosRMMenuChampTest >> tearDown [

	fenetre ifNotNil: [ fenetre close ].
	super tearDown
]

{ #category : 'tests' }
EbiosRMMenuChampTest >> testChampMicrodown [

	| champ |
	champ := EbiosRMChampMicrodown new.
	fenetre := champ open.
	self assert: (self libellesDuMenuDe: champ saisie) equals: #( 'Annuler la saisie' 'Couper' 'Copier' 'Coller' 'Tout sélectionner' )
]

{ #category : 'tests' }
EbiosRMMenuChampTest >> testChampTexte [

	| champ |
	champ := EbiosRMChampTexte new.
	champ valeur: 'Recette'.
	fenetre := champ open.
	self assert: (self libellesDuMenuDe: champ) equals: #( 'Annuler la saisie' 'Couper' 'Copier' 'Coller' 'Tout sélectionner' ).
	champ text: 'Recette secrète'.
	(champ actions allCommands detect: [ :each | each name = 'Annuler la saisie' ]) execute.
	self assert: champ text equals: 'Recette'
]

{ #category : 'tests' }
EbiosRMMenuChampTest >> testCopierColler [

	| champ commande |
	champ := EbiosRMChampTexte new.
	champ valeur: 'abc'.
	fenetre := champ open.
	commande := [ :nom | (champ actions allCommands detect: [ :each | each name = nom ]) execute ].
	commande value: 'Tout sélectionner'.
	commande value: 'Copier'.
	champ adapter widget textArea editor selectFrom: 4 to: 3.
	commande value: 'Coller'.
	self assert: champ text asString equals: 'abcabc'
]

{ #category : 'tests' }
EbiosRMMenuChampTest >> testSelecteur [

	| selecteur |
	selecteur := EbiosRMSelecteur new.
	fenetre := selecteur open.
	self assert: (self libellesDuMenuDe: selecteur champ) equals: #( 'Couper' 'Copier' 'Coller' 'Tout sélectionner' )
]
