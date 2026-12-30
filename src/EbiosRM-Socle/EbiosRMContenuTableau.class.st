"
I am a table to export: the headers of its visible columns and its rows, as the screen shows them (filtered and sorted). A partial table carries a note that says so, such as « recherche « fuite » – 3 sur 12 lignes »: it goes under the title in the HTML document and in the header of the CSV file, so that an extract is not taken for the whole.

With #grouperParPremiereColonne, the HTML document writes the first column as a heading above its rows, as the categories of measures in the treatment plan of the guide (v1.5, p. 77); the CSV file keeps the column. With #enPaysage, a wide table is printed on landscape pages (J50); so is a table of five columns or more in the annexes, whose texts are long (W6). #remarque: adds a sentence of another kind, such as a source or the columns left out, at the same places.

Each cell is a value (string, number, boolean or nil) or the source of a formatted text, given as #texte -> source.
"
Class {
	#name : 'EbiosRMContenuTableau',
	#superclass : 'EbiosRMContenuExport',
	#instVars : [
		'entetes',
		'lignes',
		'note',
		'groupes',
		'paysage',
		'remarque',
		'aValider'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMContenuTableau class >> titre: unTitre entetes: desEntetes lignes: desLignes [

	^ (self titre: unTitre)
		  setEntetes: desEntetes lignes: desLignes;
		  yourself
]

{ #category : 'writing' }
EbiosRMContenuTableau >> ajouterA: unExportHtml [

	paysage = true ifTrue: [ ^ unExportHtml enPaysage: [ self ecrireDans: unExportHtml ] ].
	self ecrireDans: unExportHtml
]

{ #category : 'accessing' }
EbiosRMContenuTableau >> entetes [

	^ entetes
]

{ #category : 'accessing' }
EbiosRMContenuTableau >> formats [

	^ #( #csv )
]

{ #category : 'accessing' }
EbiosRMContenuTableau >> lignes [

	^ lignes
]

{ #category : 'accessing' }
EbiosRMContenuTableau >> lignesCsv [
	"The rows for a CSV file: a formatted text becomes plain text."

	^ { entetes } , (lignes collect: [ :ligne |
		   ligne collect: [ :valeur |
			   (valeur isKindOf: Association)
				   ifTrue: [ EbiosRMTexteEnrichi texteBrutDe: valeur value ]
				   ifFalse: [ valeur ] ] ])
]

{ #category : 'accessing' }
EbiosRMContenuTableau >> nomType [

	^ 'tableau'
]

{ #category : 'accessing' }
EbiosRMContenuTableau >> note [

	^ note
]

{ #category : 'accessing' }
EbiosRMContenuTableau >> note: unTexte [

	note := unTexte
]

{ #category : 'initialization' }
EbiosRMContenuTableau >> setEntetes: desEntetes lignes: desLignes [

	entetes := desEntetes asArray.
	lignes := desLignes asArray
]

{ #category : 'writing' }
EbiosRMContenuTableau >> ecrireDans: unExportHtml [

	unExportHtml ajouterTitre: titre.
	note ifNotNil: [ unExportHtml ajouterNote: 'Filtre : ' , note ].
	remarque ifNotNil: [ unExportHtml ajouterNote: remarque ].
	self referencesAValider ifNotEmpty: [ unExportHtml ajouterNote: '* Proposé par un robot, à valider.' ].
	groupes = true
		ifTrue: [ unExportHtml ajouterTableauGroupe: entetes lignes: self lignesMarquees ]
		ifFalse: [ unExportHtml ajouterTableau: entetes lignes: self lignesMarquees ]
]

{ #category : 'accessing' }
EbiosRMContenuTableau >> enAnnexe [

	super enAnnexe.
	entetes size >= 5 ifTrue: [ self enPaysage ]
]

{ #category : 'accessing' }
EbiosRMContenuTableau >> enPaysage [

	paysage := true
]

{ #category : 'accessing' }
EbiosRMContenuTableau >> grouperParPremiereColonne [
	"The rows of a same group must follow each other."

	groupes := true
]

{ #category : 'accessing' }
EbiosRMContenuTableau >> remarque [

	^ remarque
]

{ #category : 'accessing' }
EbiosRMContenuTableau >> remarque: unTexte [

	remarque := unTexte
]

{ #category : 'testing' }
EbiosRMContenuTableau >> estVide [

	^ lignes isEmpty
]

{ #category : 'robot' }
EbiosRMContenuTableau >> aValider: desReferences [
	"The references of the study that a robot proposed and the user has not validated yet (J71)."

	aValider := desReferences
]

{ #category : 'robot' }
EbiosRMContenuTableau >> colonneDesReferences [

	^ (entetes indexOf: 'Réf.') max: 1
]

{ #category : 'robot' }
EbiosRMContenuTableau >> referencesAValider [
	"Those that a row of mine is about."

	| presentes |
	(aValider isNil or: [ aValider isEmpty ]) ifTrue: [ ^ #(  ) ].
	presentes := (lignes collect: [ :l | l at: self colonneDesReferences ifAbsent: [ nil ] ]) asSet.
	^ aValider select: [ :r | presentes includes: r ]
]

{ #category : 'robot' }
EbiosRMContenuTableau >> lignesMarquees [
	"The rows for a reader: « ER5* ». A CSV file keeps the references bare, to be imported again."

	| marquees rang |
	marquees := self referencesAValider ifEmpty: [ ^ lignes ].
	rang := self colonneDesReferences.
	^ lignes collect: [ :l | ((l at: rang ifAbsent: [ nil ]) isString and: [ marquees includes: (l at: rang) ]) ifTrue: [ l copy at: rang put: (l at: rang) , '*'; yourself ] ifFalse: [ l ] ]
]
