"
I test the J11 test deliverable: three files, the maps inside the HTML as PNG images.
"
Class {
	#name : 'EbiosRMRapportEssaiTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Prototypes-Tests',
	#package : 'EbiosRM-Prototypes-Tests'
}

{ #category : 'tests' }
EbiosRMRapportEssaiTest >> testTroisFichiers [

	| dossier html actions |
	dossier := FileSystem memory / 'exports'.
	EbiosRMRapportEssai ecrireDans: dossier.
	html := (dossier / 'rapport.html') contents.
	self assert: (html occurrencesOf: $<) > 100.
	self assert: ((html allRangesOfSubstring: 'src="data:image/png;base64,iVBORw0KGgo') size) equals: 3.
	actions := (dossier / 'actions.csv') contents lines.
	self assert: actions size equals: 13.
	self assert: actions second equals: 'Reconnaissance externe sources ouvertes;Connaître;3;1;3;1'.
	self assert: ((dossier / 'mesures.csv') contents includesSubstring: '''=1+1 (texte, pas une formule)')
]
