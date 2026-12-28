"
I describe where an import goes: the columns that it reads (EbiosRMColonneImport), the column that identifies an element (#cle: two rows with the same key, without case nor accents, are the same element), the columns that are known but not imported because they are computed (#ignorer:), and three blocks: the elements already in the study, the creation of a new element, its addition to the study.

	modele := EbiosRMModeleImport titre: 'Importer des actions élémentaires' racine: base.
	modele colonne: (EbiosRMColonneImport nom: 'Action élémentaire' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :a | a libelle ] ecrire: [ :a :v | a libelle: v ]).
	modele cle: 'Action élémentaire'.
	modele existants: [ base actions ] creer: [ EbiosRMActionElementaire new ] ajouter: [ :a | base ajouter: a dans: #actions ].

#racine is the element whose journal records the import as one action.
"
Class {
	#name : 'EbiosRMModeleImport',
	#superclass : 'Object',
	#instVars : [
		'titre',
		'racine',
		'colonnes',
		'cle',
		'ignorees',
		'existants',
		'creation',
		'ajout'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMModeleImport class >> titre: aString racine: unElement [

	^ self new
		  setTitre: aString racine: unElement;
		  yourself
]

{ #category : 'actions' }
EbiosRMModeleImport >> ajouter: unElement [

	ajout value: unElement
]

{ #category : 'accessing' }
EbiosRMModeleImport >> cle [
	"Answer the column that identifies an element."

	^ colonnes detect: [ :each | each nom = cle ]
]

{ #category : 'accessing' }
EbiosRMModeleImport >> cle: unNomDeColonne [

	cle := unNomDeColonne
]

{ #category : 'accessing' }
EbiosRMModeleImport >> colonne: uneColonne [

	colonnes add: uneColonne.
	^ uneColonne
]

{ #category : 'accessing' }
EbiosRMModeleImport >> colonnePour: unNomDeColonne [
	"Answer my column that a file names unNomDeColonne, or nil."

	^ colonnes detect: [ :each | each accepte: unNomDeColonne ] ifNone: [ nil ]
]

{ #category : 'accessing' }
EbiosRMModeleImport >> colonnes [

	^ colonnes
]

{ #category : 'actions' }
EbiosRMModeleImport >> creer [

	^ creation value
]

{ #category : 'testing' }
EbiosRMModeleImport >> estIgnoree: unNomDeColonne [
	"Answer whether unNomDeColonne is a computed column, known but not imported."

	| nom |
	nom := EbiosRMColonneImport normaliser: unNomDeColonne.
	^ ignorees anySatisfy: [ :each | (EbiosRMColonneImport normaliser: each) = nom ]
]

{ #category : 'accessing' }
EbiosRMModeleImport >> existants [

	^ existants value
]

{ #category : 'accessing' }
EbiosRMModeleImport >> existants: unBloc creer: unAutreBloc ajouter: unBlocAUnArgument [

	existants := unBloc.
	creation := unAutreBloc.
	ajout := unBlocAUnArgument
]

{ #category : 'accessing' }
EbiosRMModeleImport >> ignorer: desNomsDeColonnes [
	"Columns that an export writes but that are computed: they are not imported, and the preview says so."

	ignorees := desNomsDeColonnes
]

{ #category : 'initialization' }
EbiosRMModeleImport >> initialize [

	super initialize.
	colonnes := OrderedCollection new.
	ignorees := #(  )
]

{ #category : 'accessing' }
EbiosRMModeleImport >> racine [

	^ racine
]

{ #category : 'initialization' }
EbiosRMModeleImport >> setTitre: aString racine: unElement [

	titre := aString.
	racine := unElement
]

{ #category : 'accessing' }
EbiosRMModeleImport >> titre [
	"Answer the name of the import for the user: « Importer des actions élémentaires »."

	^ titre
]
