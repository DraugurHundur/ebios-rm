"
I describe where an import goes: the columns that it reads (EbiosRMColonneImport), the column that identifies an element (#cle: two rows with the same key, without case nor accents, are the same element), the columns that are known but not imported because they are computed (#ignorer:), and three blocks: the elements already in the study, the creation of a new element, its addition to the study.

	modele := EbiosRMModeleImport titre: 'Importer des actions élémentaires' racine: base.
	modele colonne: (EbiosRMColonneImport nom: 'Action élémentaire' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :a | a libelle ] ecrire: [ :a :v | a libelle: v ]).
	modele cle: 'Action élémentaire'.
	modele existants: [ base actions ] creer: [ EbiosRMActionElementaire new ] ajouter: [ :a | base ajouter: a dans: #actions ].

#completerCle: adds columns to the key, for tables where a name alone is not enough: the same measure on two stakeholders. #sansCreation: is for the tables that complete elements entered elsewhere, #refuserNouvelleSi: for the new rows that must not be created (J67).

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
		'ajout',
		'complementsCle',
		'notes',
		'phraseSansCreation',
		'refus'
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
	ignorees := #(  ).
	complementsCle := #(  ).
	notes := #(  )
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

{ #category : 'accessing' }
EbiosRMModeleImport >> choisirPour: desNomsDeColonnes [
	"Answer the model that reads a file with these columns: myself. See EbiosRMModelesImport."

	^ self
]

{ #category : 'accessing' }
EbiosRMModeleImport >> colonnesCle [
	"The columns that identify an element, the main one first."

	^ { self cle } , (complementsCle collect: [ :nom | colonnes detect: [ :each | each nom = nom ] ])
]

{ #category : 'accessing' }
EbiosRMModeleImport >> completerCle: desNomsDeColonnes [
	"These columns, when the file has them, identify an element together with the main one."

	complementsCle := desNomsDeColonnes
]

{ #category : 'accessing' }
EbiosRMModeleImport >> noter: unTexte [
	"Something that the preview tells each time."

	notes := notes copyWith: unTexte
]

{ #category : 'accessing' }
EbiosRMModeleImport >> notes [

	^ notes
]

{ #category : 'accessing' }
EbiosRMModeleImport >> politiqueInitiale [
	"A table that only completes elements of the study is imported to change them."

	^ phraseSansCreation ifNil: [ #conserver ] ifNotNil: [ #mettreAJour ]
]

{ #category : 'importing' }
EbiosRMModeleImport >> refusDe: desValeurs [
	"Answer why a new row with desValeurs (name of the column -> value read) cannot be created, or nil."

	phraseSansCreation ifNotNil: [ ^ phraseSansCreation ].
	^ refus ifNotNil: [ refus value: desValeurs ]
]

{ #category : 'accessing' }
EbiosRMModeleImport >> refuserNouvelleSi: unBloc [
	"unBloc receives the values read in a new row, by name of column, and answers the reason to refuse it, or nil."

	refus := unBloc
]

{ #category : 'accessing' }
EbiosRMModeleImport >> sansCreation: unePhrase [
	"I only change elements of the study: a row that matches none is an error, explained by unePhrase."

	phraseSansCreation := unePhrase
]
