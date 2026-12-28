"
I am a piece of a screen that can be exported (J23): a table, a formatted text or a drawing, with its title. EbiosRMExportation writes me in the formats I accept (#formats): all pieces of a screen together in one HTML document, a table alone in a CSV file, a drawing alone in a PNG image.

A screen gives its pieces through #contenusExport; I hold what the screen shows at the time of the export (rows filtered and sorted, visible columns), not a link to the screen.

In the report of the whole study (J54), a piece marked #enAnnexe goes at the end (a knowledge base, a grid), and one with nothing to say (#estVide) is left out unless the user wants it.
"
Class {
	#name : 'EbiosRMContenuExport',
	#superclass : 'Object',
	#instVars : [
		'titre',
		'annexe'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMContenuExport class >> titre: unTitre [

	^ self new setTitre: unTitre
]

{ #category : 'writing' }
EbiosRMContenuExport >> ajouterA: unExportHtml [
	"Add me to an HTML document, under my title."

	self subclassResponsibility
]

{ #category : 'accessing' }
EbiosRMContenuExport >> formats [
	"The formats I can be exported to alone, besides the HTML document of the whole screen: #csv or #png."

	^ #(  )
]

{ #category : 'accessing' }
EbiosRMContenuExport >> nomType [

	^ self subclassResponsibility
]

{ #category : 'initialization' }
EbiosRMContenuExport >> setTitre: unTitre [

	titre := unTitre
]

{ #category : 'accessing' }
EbiosRMContenuExport >> titre [

	^ titre
]

{ #category : 'accessing' }
EbiosRMContenuExport >> enAnnexe [
	"In the report of the study, I go with the annexes: a base or a grid that the reader looks up."

	annexe := true
]

{ #category : 'testing' }
EbiosRMContenuExport >> estAnnexe [

	^ annexe == true
]

{ #category : 'testing' }
EbiosRMContenuExport >> estVide [
	"Whether I have nothing to show."

	^ false
]
