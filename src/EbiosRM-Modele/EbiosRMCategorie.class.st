"
I am a category of risk origins or of target objectives (activity 2a, EXI_M2_01 and EXI_M2_02): a generic family to sort them, such as « Organisation étatique » or « Espionnage ». My #libelle is my name, my #description says who or what I gather.

A new study holds the categories of the fiche méthode n° 4 of the ANSSI (#categoriesSources, #categoriesObjectifs of EbiosRMEtude); the user may add, rename, describe or delete them. I have no reference: I am chosen by my name. Deleting me removes the links to me, never the elements that refer to me.

My subclasses say what I sort.
"
Class {
	#name : 'EbiosRMCategorie',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#libelle => EbiosRMAttribut',
		'#description => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMCategorie class >> activite [

	^ '2a'
]

{ #category : 'model' }
EbiosRMCategorie class >> estFeminin [

	^ true
]

{ #category : 'instance creation' }
EbiosRMCategorie class >> libelle: unNom description: uneDescription [

	^ self new
		  libelle: unNom;
		  description: uneDescription;
		  yourself
]

{ #category : 'accessing' }
EbiosRMCategorie >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMCategorie >> description: aString [

	description := aString
]

{ #category : 'accessing' }
EbiosRMCategorie >> designation [
	"« la catégorie de source de risque « Concurrent » »."

	^ self class leType , ' « ' , (libelle ifNil: [ '' ]) , ' »'
]

{ #category : 'accessing' }
EbiosRMCategorie >> libelle [

	^ libelle
]

{ #category : 'accessing' }
EbiosRMCategorie >> libelle: aString [

	libelle := aString
]
