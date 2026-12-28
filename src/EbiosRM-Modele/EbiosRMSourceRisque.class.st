"
I am a risk origin (activity 2a, EXI_M2_01): who could attack the object of the study (« Activiste », « Concurrent »). My #libelle is my name. I belong to a #categorie of risk origins (EbiosRMCategorieSource), or to none; my #description characterises me.

My target objectives are the couples that refer to me (EbiosRMCouple>>#source): one risk origin may have several, as the activist of the example of the guide (p. 37 of v1.5).
"
Class {
	#name : 'EbiosRMSourceRisque',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#categorie => EbiosRMAttribut',
		'#description => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMSourceRisque class >> activite [

	^ '2a'
]

{ #category : 'model' }
EbiosRMSourceRisque class >> estFeminin [

	^ true
]

{ #category : 'instance creation' }
EbiosRMSourceRisque class >> libelle: unNom categorie: uneCategorie [

	^ self new
		  libelle: unNom;
		  categorie: uneCategorie;
		  yourself
]

{ #category : 'model' }
EbiosRMSourceRisque class >> nomType [

	^ 'source de risque'
]

{ #category : 'model' }
EbiosRMSourceRisque class >> prefixe [

	^ 'SR'
]

{ #category : 'accessing' }
EbiosRMSourceRisque >> categorie [
	"Answer my category (EbiosRMCategorieSource), or nil."

	^ categorie
]

{ #category : 'accessing' }
EbiosRMSourceRisque >> categorie: uneCategorie [

	categorie := uneCategorie
]

{ #category : 'accessing' }
EbiosRMSourceRisque >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMSourceRisque >> description: aString [

	description := aString
]
