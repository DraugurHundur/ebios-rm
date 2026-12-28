"
I am a sheet to export: the model of the guide for a residual risk (v1.5, p. 78, J52), a title band then blocks. #sections: associations, title of the block -> its content, one of:

- a String: a paragraph;
- an Array of strings: a bulleted list;
- #tableau -> an Array of rows: a small table without header.

An empty block says « (non renseigné) ». I only go into the HTML document: a table of the same data makes the CSV file.
"
Class {
	#name : 'EbiosRMContenuFiche',
	#superclass : 'EbiosRMContenuExport',
	#instVars : [
		'sections'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMContenuFiche class >> titre: unTitre sections: desAssociations [

	^ (self titre: unTitre)
		  setSections: desAssociations;
		  yourself
]

{ #category : 'writing' }
EbiosRMContenuFiche >> ajouterA: unExportHtml [

	unExportHtml ajouterFiche: titre sections: sections
]

{ #category : 'accessing' }
EbiosRMContenuFiche >> nomType [

	^ 'fiche'
]

{ #category : 'accessing' }
EbiosRMContenuFiche >> sections [

	^ sections
]

{ #category : 'initialization' }
EbiosRMContenuFiche >> setSections: desAssociations [

	sections := desAssociations asArray
]
