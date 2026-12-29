"
I am a field of an element in a file of linked tables (EbiosRMSchemaLie, J66): its name in the file, the attribute of the element that holds it, and my kind:
- #valeur: a text, a number, a yes or no, or a level, read by a rule (EbiosRMRegleSaisie);
- #textes: a list of texts, each read by the rule;
- #lien, #liens: elements of the type #cible, designated by their names;
- #freres: other components of the same owner, designated by their names or by their ranks in the file;
- #composants: a list of elements of the type #cible, written inside their owner.
"
Class {
	#name : 'EbiosRMChampLie',
	#superclass : 'Object',
	#instVars : [
		'nom',
		'attribut',
		'genre',
		'regle',
		'cible',
		'conversion'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMChampLie class >> nom: unNom regle: uneRegle [

	^ self new setNom: unNom genre: #valeur regle: uneRegle cible: nil
]

{ #category : 'instance creation' }
EbiosRMChampLie class >> nom: unNom textes: uneRegle [

	^ self new setNom: unNom genre: #textes regle: uneRegle cible: nil
]

{ #category : 'instance creation' }
EbiosRMChampLie class >> nom: unNom genre: unGenre vers: unType [

	^ self new setNom: unNom genre: unGenre regle: nil cible: unType
]

{ #category : 'initialization' }
EbiosRMChampLie >> setNom: unNom genre: unGenre regle: uneRegle cible: unType [

	nom := unNom.
	attribut := unNom asSymbol.
	genre := unGenre.
	regle := uneRegle.
	cible := unType
]

{ #category : 'accessing' }
EbiosRMChampLie >> attribut: unSymbole [

	"The attribute, when its name is not mine."

	attribut := unSymbole
]

{ #category : 'accessing' }
EbiosRMChampLie >> convertir: unBloc [
	"unBloc answers what the study stores for a value of the file: nil for « non », when only « oui » is kept."

	conversion := unBloc
]

{ #category : 'accessing' }
EbiosRMChampLie >> nom [

	^ nom
]

{ #category : 'accessing' }
EbiosRMChampLie >> genre [

	^ genre
]

{ #category : 'accessing' }
EbiosRMChampLie >> regle [

	^ regle
]

{ #category : 'accessing' }
EbiosRMChampLie >> cible [

	^ cible
]

{ #category : 'accessing' }
EbiosRMChampLie >> estObligatoire [

	^ regle notNil and: [ regle estObligatoire ]
]

{ #category : 'values' }
EbiosRMChampLie >> lire: unElement [

	"Answer the value stored, not the one computed or by default."

	^ (unElement class slotNamed: attribut) read: unElement
]

{ #category : 'values' }
EbiosRMChampLie >> ecrire: uneValeur dans: unElement [

	(unElement class slotNamed: attribut)
		write: (conversion ifNil: [ uneValeur ] ifNotNil: [ conversion value: uneValeur ])
		to: unElement
]
