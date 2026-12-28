"
I am a text to export: a formatted text (Microdown subset of EbiosRMTexteEnrichi), shown under my title in the HTML document. An empty text is written « (non renseigné) », so that a reader sees it was not forgotten by the export.
"
Class {
	#name : 'EbiosRMContenuTexte',
	#superclass : 'EbiosRMContenuExport',
	#instVars : [
		'source'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMContenuTexte class >> titre: unTitre source: uneSource [

	^ (self titre: unTitre)
		  setSource: uneSource;
		  yourself
]

{ #category : 'writing' }
EbiosRMContenuTexte >> ajouterA: unExportHtml [

	unExportHtml ajouterTitre: titre.
	self estVide
		ifTrue: [ unExportHtml ajouterNote: '(non renseigné)' ]
		ifFalse: [ unExportHtml ajouterTexte: source ]
]

{ #category : 'accessing' }
EbiosRMContenuTexte >> nomType [

	^ 'texte'
]

{ #category : 'initialization' }
EbiosRMContenuTexte >> setSource: uneSource [

	source := uneSource
]

{ #category : 'accessing' }
EbiosRMContenuTexte >> source [

	^ source
]

{ #category : 'testing' }
EbiosRMContenuTexte >> estVide [

	^ source isNil or: [ source trimBoth isEmpty ]
]
