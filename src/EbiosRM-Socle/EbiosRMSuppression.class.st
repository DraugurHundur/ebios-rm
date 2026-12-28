"
I compute, then do, the deletion of elements of a study, so that no link is left broken:
- the components of a deleted element are deleted too;
- an element whose link is in its class #suppressionAvecCible is deleted with the target of that link;
- every other link to a deleted element is removed.

	suppression := EbiosRMSuppression de: { valeur } dans: etude.
	suppression avertissement. "" nil, or the text that warns the user ""
	suppression executer

The deletion is one action of the journal: it can be undone.
"
Class {
	#name : 'EbiosRMSuppression',
	#superclass : 'Object',
	#instVars : [
		'racine',
		'cibles',
		'supprimes',
		'proprietaires',
		'referents',
		'liens'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMSuppression class >> de: desElements dans: uneRacine [

	^ self new setCibles: desElements racine: uneRacine
]

{ #category : 'private' }
EbiosRMSuppression >> ajouterSupprime: unElement a: aFaire [

	unElement == racine ifTrue: [ self error: 'L''étude elle-même ne peut pas être supprimée' ].
	(supprimes includes: unElement) ifTrue: [ ^ self ].
	supprimes add: unElement.
	aFaire add: unElement
]

{ #category : 'accessing' }
EbiosRMSuppression >> autresSupprimes [
	"Answer the elements deleted although they were not asked for."

	^ supprimes reject: [ :each | cibles identityIncludes: each ]
]

{ #category : 'accessing' }
EbiosRMSuppression >> avertissement [
	"Answer nil if only the asked elements disappear, else the text that tells the user what else will change."

	| autres |
	autres := self autresSupprimes.
	(autres isEmpty and: [ liens isEmpty ]) ifTrue: [ ^ nil ].
	^ String streamContents: [ :flux |
		  flux nextPutAll: self libelle; nextPutAll: ' :'.
		  autres ifNotEmpty: [
			  flux cr; nextPutAll: 'supprime aussi'.
			  self ecrireListe: (autres collect: [ :each | each designation ]) sur: flux ].
		  liens ifNotEmpty: [
			  flux cr; nextPutAll: 'retire le lien depuis'.
			  self ecrireListe: (liens collect: [ :each | each first designation ]) asSet asArray sorted sur: flux ] ]
]

{ #category : 'private' }
EbiosRMSuppression >> calculer [

	| aFaire |
	self indexer.
	cibles do: [ :each |
		((proprietaires includesKey: each) or: [ each == racine ]) ifFalse: [ self error: 'Élément absent de l''étude : ' , each designation ] ].
	supprimes := OrderedCollection new.
	aFaire := OrderedCollection new.
	cibles do: [ :each | self ajouterSupprime: each a: aFaire ].
	[ aFaire isEmpty ] whileFalse: [
		| courant |
		courant := aFaire removeFirst.
		courant composantsDirects do: [ :each | self ajouterSupprime: each a: aFaire ].
		(referents at: courant ifAbsent: [ #(  ) ]) do: [ :lien |
			(lien key class suppressionAvecCible includes: lien value) ifTrue: [ self ajouterSupprime: lien key a: aFaire ] ] ].
	supprimes := supprimes asIdentitySet.
	liens := OrderedCollection new.
	supprimes do: [ :each |
		(referents at: each ifAbsent: [ #(  ) ]) do: [ :lien |
			(supprimes includes: lien key) ifFalse: [ liens add: { lien key. lien value. each } ] ] ].
	supprimes := (EbiosRMEmpreinte de: racine) elements select: [ :each | supprimes includes: each ]
]

{ #category : 'private' }
EbiosRMSuppression >> ecrireListe: desTextes sur: flux [

	desTextes do: [ :each | flux cr; nextPutAll: '- '; nextPutAll: each ]
]

{ #category : 'actions' }
EbiosRMSuppression >> executer [
	"Delete, as one action."

	| journal |
	journal := racine journal ifNil: [ self error: 'Étude sans journal' ].
	journal executer: self libelle pendant: [
		supprimes do: [ :each |
			| proprietaire |
			proprietaire := proprietaires at: each ifAbsent: [ nil ].
			(proprietaire isNil or: [ supprimes includes: proprietaire key ]) ifFalse: [
				proprietaire key retirer: each de: proprietaire value ] ].
		liens do: [ :lien | lien first retirer: lien third de: lien second ] ]
]

{ #category : 'private' }
EbiosRMSuppression >> indexer [
	"Find the owner of each element (element -> (owner -> attribute name)) and who refers to it (element -> list of (referrer -> attribute name))."

	| aVisiter vus |
	proprietaires := IdentityDictionary new.
	referents := IdentityDictionary new.
	vus := IdentitySet with: racine.
	aVisiter := OrderedCollection with: racine.
	[ aVisiter isEmpty ] whileFalse: [
		| courant |
		courant := aVisiter removeFirst.
		courant class attributs do: [ :attribut |
			| nom trouves |
			nom := attribut name.
			trouves := Array streamContents: [ :flux | courant valeursElements: (attribut read: courant) dans: flux ].
			trouves do: [ :each |
				(courant class composants includes: nom)
					ifTrue: [ proprietaires at: each put: courant -> nom ]
					ifFalse: [ (referents at: each ifAbsentPut: [ OrderedCollection new ]) add: courant -> nom ].
				(vus includes: each) ifFalse: [
					vus add: each.
					aVisiter add: each ] ] ] ]
]

{ #category : 'accessing' }
EbiosRMSuppression >> libelle [
	"Answer the name of the action."

	cibles size = 1 ifTrue: [ ^ 'Supprimer ' , cibles first class leType ].
	^ 'Supprimer ' , cibles size printString , ' éléments'
]

{ #category : 'accessing' }
EbiosRMSuppression >> liensRetires [
	"Answer the links that will be removed, as arrays: referrer, attribute name, deleted element."

	^ liens asArray
]

{ #category : 'initialization' }
EbiosRMSuppression >> setCibles: desElements racine: uneRacine [

	cibles := desElements asArray.
	racine := uneRacine.
	self calculer
]

{ #category : 'accessing' }
EbiosRMSuppression >> supprimes [
	"Answer every element that will be deleted, in the order of the study."

	^ supprimes
]
