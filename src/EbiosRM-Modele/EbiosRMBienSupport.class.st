"
I am a supporting asset (activity 1b, EXI_M1_06): a part of the information system on which business assets rely. My #libelle is my name. I have a detailed #description, and an entity or a person that owns me (#proprietaire, « propriétaire » in the guide v1.5; « responsable » in the 2021 edition), inside or outside the organisation.

#valeursMetier are the business assets that rely on me: links, removed when a business asset is deleted. I can serve several of them.
"
Class {
	#name : 'EbiosRMBienSupport',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#description => EbiosRMAttribut',
		'#proprietaire => EbiosRMAttribut',
		'#valeursMetier => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMBienSupport class >> activite [

	^ '1b'
]

{ #category : 'instance creation' }
EbiosRMBienSupport class >> libelle: unNom description: uneDescription proprietaire: unProprietaire [

	^ self new
		  libelle: unNom;
		  description: uneDescription;
		  proprietaire: unProprietaire;
		  yourself
]

{ #category : 'model' }
EbiosRMBienSupport class >> nomType [

	^ 'bien support'
]

{ #category : 'model' }
EbiosRMBienSupport class >> prefixe [

	^ 'BS'
]

{ #category : 'accessing' }
EbiosRMBienSupport >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMBienSupport >> description: aString [

	description := aString
]

{ #category : 'accessing' }
EbiosRMBienSupport >> proprietaire [

	^ proprietaire ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMBienSupport >> proprietaire: aString [

	proprietaire := aString
]

{ #category : 'accessing' }
EbiosRMBienSupport >> valeursMetier [

	^ valeursMetier ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMBienSupport >> valeursMetier: desValeurs [

	valeursMetier := desValeurs
]
