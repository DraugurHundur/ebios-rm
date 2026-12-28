"
I am an element that the user identifies by a reference, such as VM1 for the first business asset, and a short title.

My subclasses give #prefixe and #nomType. The reference is given when I am added to a study (EbiosRMElement>>#ajouter:dans:) and is unique among the elements of the same prefix.
"
Class {
	#name : 'EbiosRMObjet',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#reference => EbiosRMAttribut',
		'#libelle => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMObjet class >> libelle: aString [

	^ self new
		  libelle: aString;
		  yourself
]

{ #category : 'model' }
EbiosRMObjet class >> prefixe [
	"Answer the start of my references, such as VM."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
EbiosRMObjet >> designation [
	"« la valeur métier VM1 « Recherche » »."

	^ String streamContents: [ :flux |
		  flux nextPutAll: self class leType.
		  reference ifNotNil: [ flux space; nextPutAll: reference ].
		  (libelle isNil or: [ libelle isEmpty ]) ifFalse: [
			  flux nextPutAll: ' « '; nextPutAll: libelle; nextPutAll: ' »' ] ]
]

{ #category : 'accessing' }
EbiosRMObjet >> libelle [

	^ libelle
]

{ #category : 'accessing' }
EbiosRMObjet >> libelle: aString [

	libelle := aString
]

{ #category : 'references' }
EbiosRMObjet >> numeroPour: unPrefixe [
	"Answer the number at the end of my reference, or 0 if it is not unPrefixe followed by digits."

	| fin |
	((reference beginsWith: unPrefixe) and: [ reference size > unPrefixe size ]) ifFalse: [ ^ 0 ].
	fin := reference allButFirst: unPrefixe size.
	(fin allSatisfy: [ :each | each isDigit ]) ifFalse: [ ^ 0 ].
	^ fin asInteger
]

{ #category : 'private' }
EbiosRMObjet >> preparerAjoutA: uneRacine [

	(reference isNil and: [ uneRacine respondsTo: #prochaineReference: ]) ifTrue: [
		reference := uneRacine prochaineReference: self prefixeReference ]
]

{ #category : 'references' }
EbiosRMObjet >> prefixeReference [
	"Answer the start of my reference: the prefix of my class, unless my subclass says otherwise (EbiosRMPartiePrenante)."

	^ self class prefixe
]

{ #category : 'printing' }
EbiosRMObjet >> printOn: aStream [

	super printOn: aStream.
	aStream nextPutAll: '('; nextPutAll: self designation; nextPutAll: ')'
]

{ #category : 'accessing' }
EbiosRMObjet >> reference [

	^ reference
]

{ #category : 'accessing' }
EbiosRMObjet >> reference: aString [

	reference := aString
]
