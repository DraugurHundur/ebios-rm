"
I am the superclass of everything stored in a study.

My subclasses declare their state with EbiosRMAttribut slots. An attribute holding elements is either:
- a list of components (class method #composants): the elements belong to me, and are deleted with me. Every element of a study belongs to exactly one other element, except the study itself;
- a link: I only refer to the elements. When one of them is deleted, the link is removed, or I am deleted too if the attribute is in the class method #suppressionAvecCible.

See EbiosRMSuppression. While I belong to no study, I can be changed freely. As soon as I am reachable from a study, I know its journal and can only be changed inside an action (EbiosRMJournal>>#executer:pendant:).
"
Class {
	#name : 'EbiosRMElement',
	#superclass : 'Object',
	#instVars : [
		'journal',
		'identifiant'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'accessing' }
EbiosRMElement class >> attributs [
	"Answer the slots recorded by the journal, inherited ones included."

	^ self allSlots select: [ :each | each isKindOf: EbiosRMAttribut ]
]

{ #category : 'private' }
EbiosRMElement >> attribut: index ecrire: aValue [
	"All the assignments of attributes come here, see EbiosRMAttribut."

	| ancienne nouvelle |
	ancienne := self instVarAt: index.
	nouvelle := self figer: aValue.
	(self valeur: ancienne identiqueA: nouvelle) ifTrue: [ ^ ancienne ].
	journal ifNotNil: [ journal noter: self attribut: index ancienne: ancienne nouvelle: nouvelle ].
	self instVarAt: index put: nouvelle.
	^ nouvelle
]

{ #category : 'enumerating' }
EbiosRMElement >> elementsLies [
	"Answer the elements that I hold or that I refer to."

	^ Array streamContents: [ :flux |
		  self class attributs do: [ :attribut |
			  | valeur |
			  valeur := attribut read: self.
			  (valeur isKindOf: EbiosRMElement) ifTrue: [ flux nextPut: valeur ].
			  valeur isArray ifTrue: [
				  valeur do: [ :each | (each isKindOf: EbiosRMElement) ifTrue: [ flux nextPut: each ] ] ] ] ]
]

{ #category : 'private' }
EbiosRMElement >> figer: aValue [
	"A stored list or string must not change behind the back of the journal."

	(aValue isString or: [ aValue isCollection ]) ifFalse: [ ^ aValue ].
	aValue isSymbol ifTrue: [ ^ aValue ].
	aValue isString ifTrue: [
		aValue isReadOnlyObject ifTrue: [ ^ aValue ].
		^ aValue copy
			  beReadOnlyObject;
			  yourself ].
	(aValue isArray and: [ aValue isReadOnlyObject ]) ifTrue: [ ^ aValue ].
	^ (Array withAll: aValue)
		  beReadOnlyObject;
		  yourself
]

{ #category : 'accessing' }
EbiosRMElement >> identifiant [
	"Answer my name in the files. It never changes, so that two versions of a study can be compared. It is not an attribute: giving it is not a change of the study."

	^ identifiant ifNil: [ identifiant := UUID new asString36 ]
]

{ #category : 'private' }
EbiosRMElement >> identifiant: aString [
	"Only for reading a file."

	identifiant := aString
]

{ #category : 'accessing' }
EbiosRMElement >> journal [

	^ journal
]

{ #category : 'actions' }
EbiosRMElement >> oublier: unElement [
	"Remove every reference that I have to unElement."

	self class attributs do: [ :attribut |
		| valeur |
		valeur := attribut read: self.
		valeur == unElement ifTrue: [ attribut write: nil to: self ].
		(valeur isArray and: [ valeur identityIncludes: unElement ]) ifTrue: [
			attribut write: (valeur reject: [ :each | each == unElement ]) to: self ] ]
]

{ #category : 'private' }
EbiosRMElement >> rattacherA: unJournal [
	"Give the journal to me and to the new elements that I reach."

	| aVisiter |
	(self recoitJournal: unJournal) ifFalse: [ ^ self ].
	aVisiter := OrderedCollection with: self.
	[ aVisiter isEmpty ] whileFalse: [
		aVisiter removeFirst elementsLies do: [ :each |
			(each recoitJournal: unJournal) ifTrue: [ aVisiter add: each ] ] ]
]

{ #category : 'private' }
EbiosRMElement >> recoitJournal: unJournal [
	"Answer whether I was new."

	journal == unJournal ifTrue: [ ^ false ].
	journal ifNotNil: [ self error: 'Cet élément appartient déjà à une autre étude' ].
	journal := unJournal.
	^ true
]

{ #category : 'private' }
EbiosRMElement >> valeur: a identiqueA: b [
	"Lists are compared by identity of their elements; a Float is not its Integer."

	a == b ifTrue: [ ^ true ].
	a class == b class ifFalse: [ ^ false ].
	a isArray ifTrue: [ ^ a size = b size and: [ (1 to: a size) allSatisfy: [ :i | self valeur: (a at: i) identiqueA: (b at: i) ] ] ].
	(a isKindOf: EbiosRMElement) ifTrue: [ ^ false ].
	^ a = b
]

{ #category : 'model' }
EbiosRMElement class >> composants [
	"Answer the names of my attributes whose elements belong to me."

	^ #(  )
]

{ #category : 'model' }
EbiosRMElement class >> estFeminin [

	^ false
]

{ #category : 'model' }
EbiosRMElement class >> leType [
	"Answer my type name with its definite article: « la valeur métier », « l'événement redouté »."

	| nom |
	nom := self nomType.
	('aeiouyhàâéèêëîïôûAEIOUYHÉÈÊ' includes: nom first) ifTrue: [ ^ 'l''' , nom ].
	^ (self estFeminin ifTrue: [ 'la ' ] ifFalse: [ 'le ' ]) , nom
]

{ #category : 'model' }
EbiosRMElement class >> nomType [
	"Answer my name for the user, in French, without article."

	^ 'élément'
]

{ #category : 'model' }
EbiosRMElement class >> suppressionAvecCible [
	"Answer the names of my link attributes that I cannot live without: when the element they refer to is deleted, I am deleted too."

	^ #(  )
]

{ #category : 'actions' }
EbiosRMElement >> ajouter: unElement dans: nomAttribut [
	"Add unElement to the list of components nomAttribut, as one action, and answer it."

	| attribut |
	(self class composants includes: nomAttribut) ifFalse: [ self error: 'Pas une liste de composants : ' , nomAttribut ].
	attribut := self class slotNamed: nomAttribut.
	^ self executer: 'Ajouter ' , unElement class leType pendant: [
		  journal ifNotNil: [ unElement preparerAjoutA: journal racine ].
		  attribut write: ((attribut read: self) ifNil: [ #(  ) ]) , { unElement } to: self.
		  unElement ]
]

{ #category : 'accessing' }
EbiosRMElement >> racine [
	"Answer the study I belong to, or nil without a journal."

	^ journal ifNotNil: [ journal racine ]
]

{ #category : 'enumerating' }
EbiosRMElement >> composantsDirects [
	"Answer the elements that belong to me."

	^ Array streamContents: [ :flux |
		  self class composants do: [ :nom | self valeursElements: ((self class slotNamed: nom) read: self) dans: flux ] ]
]

{ #category : 'accessing' }
EbiosRMElement >> designation [
	"Answer how the user names me in a message."

	^ self class leType
]

{ #category : 'private' }
EbiosRMElement >> executer: aString pendant: aBlock [
	"Do aBlock as an action of my journal, if I have one."

	^ journal
		  ifNil: [ aBlock value ]
		  ifNotNil: [ journal executer: aString pendant: aBlock ]
]

{ #category : 'private' }
EbiosRMElement >> preparerAjoutA: uneRacine [
	"I am about to be added to the study uneRacine."

	
]

{ #category : 'actions' }
EbiosRMElement >> retirer: unElement de: nomAttribut [
	"Remove unElement from my attribute nomAttribut only."

	| attribut valeur |
	attribut := self class slotNamed: nomAttribut.
	valeur := attribut read: self.
	valeur == unElement ifTrue: [ ^ attribut write: nil to: self ].
	(valeur isArray and: [ valeur identityIncludes: unElement ]) ifTrue: [
		attribut write: (valeur reject: [ :each | each == unElement ]) to: self ]
]

{ #category : 'enumerating' }
EbiosRMElement >> valeursElements: aValue dans: aStream [
	"Put the elements found in aValue, a value of an attribute, on aStream."

	(aValue isKindOf: EbiosRMElement) ifTrue: [ ^ aStream nextPut: aValue ].
	aValue isArray ifTrue: [ aValue do: [ :each | (each isKindOf: EbiosRMElement) ifTrue: [ aStream nextPut: each ] ] ]
]

{ #category : 'versions' }
EbiosRMElement class >> activite [
	"Answer the code of the activity of the method where I am created (see EbiosRMProcessus), or nil if I am not followed by the versions of the study."

	^ nil
]

{ #category : 'versions' }
EbiosRMElement class >> activiteDe: nomAttribut [
	"Answer the code of the activity where nomAttribut is entered, or nil if its changes do not count. The components count as elements of their own."

	(self composants includes: nomAttribut) ifTrue: [ ^ nil ].
	^ self activite
]

{ #category : 'versions' }
EbiosRMElement >> empreintesParActivite [
	"Answer activity code -> short digest of my attributes entered in that activity: a change of the digest is a change in the activity."

	| textes |
	textes := Dictionary new.
	self class attributs do: [ :attribut |
		(self class activiteDe: attribut name) ifNotNil: [ :code |
			| flux |
			flux := textes at: code ifAbsentPut: [ WriteStream on: String new ].
			flux nextPutAll: attribut name; nextPut: $=.
			self ecrireEmpreinte: (attribut read: self) sur: flux.
			flux nextPut: $; ] ].
	^ textes collect: [ :flux |
		  | octets |
		  octets := flux contents utf8Encoded.
		  (CRC crc32FromCollection: octets) printString , '-' , octets size printString ]
]

{ #category : 'versions' }
EbiosRMElement >> ecrireEmpreinte: aValue sur: aStream [

	(aValue isKindOf: EbiosRMElement) ifTrue: [ ^ aStream nextPut: $@; nextPutAll: aValue identifiant ].
	aValue isArray ifTrue: [
		aStream nextPut: $(.
		aValue do: [ :each | self ecrireEmpreinte: each sur: aStream ] separatedBy: [ aStream space ].
		^ aStream nextPut: $) ].
	aStream print: aValue
]

{ #category : 'evaluations' }
EbiosRMElement >> evaluation: unNom [
	"Answer the value unNom, computed or forced (EbiosRMEvaluation): the method unNomCalculee, the attributes unNomForcee and unNomJustification."

	^ self memoriser: unNom par: [
		  EbiosRMEvaluation
			  calculee: (self perform: (unNom , 'Calculee') asSymbol)
			  forcee: ((self class slotNamed: unNom , 'Forcee') read: self)
			  justification: ((self class slotNamed: unNom , 'Justification') read: self) ]
]

{ #category : 'evaluations' }
EbiosRMElement >> forcer: unNom a: uneValeur justification: unTexte [
	"Force the value unNom, as one action. A nil value goes back to the computation."

	uneValeur ifNil: [ ^ self revenirAuCalcul: unNom ].
	^ self executer: 'Forcer ' , (self class libelleEvaluation: unNom) pendant: [
		  (self class slotNamed: unNom , 'Forcee') write: uneValeur to: self.
		  (self class slotNamed: unNom , 'Justification') write: unTexte to: self ]
]

{ #category : 'evaluations' }
EbiosRMElement >> justifier: unNom par: unTexte [
	"Change only the justification of a forced value, as one action."

	^ self executer: 'Justifier ' , (self class libelleEvaluation: unNom) pendant: [
		  (self class slotNamed: unNom , 'Justification') write: unTexte to: self ]
]

{ #category : 'evaluations' }
EbiosRMElement >> revenirAuCalcul: unNom [
	"Follow the computation again, as one action. The justification goes with the forced value."

	^ self executer: 'Revenir au calcul de ' , (self class libelleEvaluation: unNom) pendant: [
		  (self class slotNamed: unNom , 'Forcee') write: nil to: self.
		  (self class slotNamed: unNom , 'Justification') write: nil to: self ]
]

{ #category : 'evaluations' }
EbiosRMElement class >> libelleEvaluation: unNom [
	"Answer the name of the value unNom for the user, with its article: « la gravité »."

	^ 'la valeur'
]

{ #category : 'actions' }
EbiosRMElement >> remplacer: unElement par: unAutre dans: nomAttribut [
	"Refer to unAutre instead of unElement in my attribute nomAttribut (a link or a list of links)."

	| attribut valeur |
	attribut := self class slotNamed: nomAttribut.
	valeur := attribut read: self.
	valeur == unElement ifTrue: [ ^ attribut write: unAutre to: self ].
	valeur isArray ifFalse: [ ^ self ].
	attribut write: ((valeur collect: [ :each | each == unElement ifTrue: [ unAutre ] ifFalse: [ each ] ]) asArray
			 in: [ :liste | liste asIdentitySet size = liste size ifTrue: [ liste ] ifFalse: [ liste asOrderedCollection removeDuplicates; asArray ] ])
		to: self
]

{ #category : 'memory' }
EbiosRMElement >> memoriser: uneCle par: aBlock [
	"Answer the value of aBlock, kept until the next change of the study (EbiosRMJournal, J56). Outside a study, nothing tells that something changed: it is computed each time."

	^ journal
		  ifNil: [ aBlock value ]
		  ifNotNil: [ journal memoriser: uneCle pour: self par: aBlock ]
]
