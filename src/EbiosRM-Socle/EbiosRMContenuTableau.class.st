"
I am a table to export: the headers of its visible columns and its rows, as the screen shows them (filtered and sorted). A partial table carries a note that says so, such as « recherche « fuite » – 3 sur 12 lignes »: it goes under the title in the HTML document and in the header of the CSV file, so that an extract is not taken for the whole.

With #grouperParPremiereColonne, the HTML document writes the first column as a heading above its rows, as the categories of measures in the treatment plan of the guide (v1.5, p. 77); the CSV file keeps the column. With #enPaysage, a wide table is printed on landscape pages (J50). #remarque: adds a sentence under the title of the HTML document.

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
		'remarque'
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
	groupes = true
		ifTrue: [ unExportHtml ajouterTableauGroupe: entetes lignes: lignes ]
		ifFalse: [ unExportHtml ajouterTableau: entetes lignes: lignes ]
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
