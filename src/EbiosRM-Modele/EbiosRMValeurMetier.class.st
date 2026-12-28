"
I am a business asset of the object of the study (activity 1b, EXI_M1_05): a process or an information that it needs for its missions. My #libelle is my name. I have a #nature (one of #natures), a #description, and an entity or a person that owns me (#proprietaire, « propriétaire » in the guide v1.5; « responsable » in the 2021 edition), inside or outside the organisation.

#missions are the missions that I serve: links, removed when a mission is deleted. The supporting assets that I rely on refer to me (EbiosRMBienSupport>>#valeursMetier): one supporting asset can serve several business assets, as the office servers of the example of the guide (p. 22-23).
"
Class {
	#name : 'EbiosRMValeurMetier',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#nature => EbiosRMAttribut',
		'#description => EbiosRMAttribut',
		'#proprietaire => EbiosRMAttribut',
		'#missions => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMValeurMetier class >> activite [

	^ '1b'
]

{ #category : 'model' }
EbiosRMValeurMetier class >> estFeminin [

	^ true
]

{ #category : 'instance creation' }
EbiosRMValeurMetier class >> libelle: unNom nature: uneNature [

	^ self new
		  libelle: unNom;
		  nature: uneNature;
		  yourself
]

{ #category : 'model' }
EbiosRMValeurMetier class >> natures [
	"The natures of a business asset in the guide (p. 22)."

	^ #( 'Processus' 'Information' )
]

{ #category : 'model' }
EbiosRMValeurMetier class >> nomType [

	^ 'valeur métier'
]

{ #category : 'model' }
EbiosRMValeurMetier class >> prefixe [

	^ 'VM'
]

{ #category : 'accessing' }
EbiosRMValeurMetier >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMValeurMetier >> description: aString [

	description := aString
]

{ #category : 'accessing' }
EbiosRMValeurMetier >> missions [

	^ missions ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMValeurMetier >> missions: desMissions [

	missions := desMissions
]

{ #category : 'accessing' }
EbiosRMValeurMetier >> nature [
	"Answer 'Processus', 'Information', or nil if it is not chosen yet."

	^ nature
]

{ #category : 'accessing' }
EbiosRMValeurMetier >> nature: aString [

	nature := aString
]

{ #category : 'accessing' }
EbiosRMValeurMetier >> proprietaire [

	^ proprietaire ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMValeurMetier >> proprietaire: aString [

	proprietaire := aString
]
