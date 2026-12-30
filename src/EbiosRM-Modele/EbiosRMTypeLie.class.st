"
I am a type of element in a file of linked tables (EbiosRMSchemaLie, J66): the class of the elements, their fields (EbiosRMChampLie), the attribute that holds their name, and #candidats, the elements of the study that a link of the file can designate.
"
Class {
	#name : 'EbiosRMTypeLie',
	#superclass : 'Object',
	#instVars : [
		'nom',
		'classe',
		'champs',
		'attributNom',
		'candidats'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMTypeLie class >> nom: unSymbole classe: uneClasse champs: desChamps candidats: unBloc [

	^ self new setNom: unSymbole classe: uneClasse champs: desChamps candidats: unBloc
]

{ #category : 'initialization' }
EbiosRMTypeLie >> setNom: unSymbole classe: uneClasse champs: desChamps candidats: unBloc [

	nom := unSymbole.
	classe := uneClasse.
	champs := desChamps.
	candidats := unBloc.
	attributNom := #libelle
]

{ #category : 'accessing' }
EbiosRMTypeLie >> attributNom: unSymbole [

	attributNom := unSymbole
]

{ #category : 'accessing' }
EbiosRMTypeLie >> nom [

	^ nom
]

{ #category : 'accessing' }
EbiosRMTypeLie >> classe [

	^ classe
]

{ #category : 'accessing' }
EbiosRMTypeLie >> champs [

	^ champs
]

{ #category : 'accessing' }
EbiosRMTypeLie >> candidats [

	^ candidats value
]

{ #category : 'accessing' }
EbiosRMTypeLie >> nomDe: unElement [

	"A step of the treatment plan is known by its number of months (J77)."

	^ ((unElement class slotNamed: attributNom) read: unElement) ifNil: [ '' ] ifNotNil: [ :valeur | valeur asString ]
]
