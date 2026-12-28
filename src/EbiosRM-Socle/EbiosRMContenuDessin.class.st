"
I am a drawing to export (a map of EbiosRM-Cartographies, or any object that answers #pngLargeur: and #exporterPng:largeur:entete:). In the HTML document, I am an image shown #largeur pixels wide and drawn with twice as many, or alone on a landscape page (#paysage). Alone, I am a PNG image #largeurPng pixels wide, with the marking and the version written above the drawing: an image goes around without its document.
"
Class {
	#name : 'EbiosRMContenuDessin',
	#superclass : 'EbiosRMContenuExport',
	#instVars : [
		'dessin',
		'largeur',
		'paysage'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMContenuDessin class >> titre: unTitre dessin: unDessin largeur: uneLargeur [

	^ (self titre: unTitre)
		  setDessin: unDessin largeur: uneLargeur;
		  yourself
]

{ #category : 'writing' }
EbiosRMContenuDessin >> ajouterA: unExportHtml [

	unExportHtml ajouterTitre: titre.
	paysage
		ifTrue: [ unExportHtml ajouterImagePaysage: (dessin pngLargeur: self largeurPng) legende: titre ]
		ifFalse: [ unExportHtml ajouterImage: (dessin pngLargeur: self largeurPng) largeur: largeur legende: titre ]
]

{ #category : 'accessing' }
EbiosRMContenuDessin >> bePaysage [

	paysage := true
]

{ #category : 'accessing' }
EbiosRMContenuDessin >> dessin [

	^ dessin
]

{ #category : 'accessing' }
EbiosRMContenuDessin >> formats [

	^ #( #png )
]

{ #category : 'accessing' }
EbiosRMContenuDessin >> largeurPng [
	"Twice the width shown, for a sharp print; a landscape page is about 1 000 CSS pixels wide, and 2 400 points give about 230 per inch on paper; 3 000 took half as long again to draw (J56)."

	^ paysage
		  ifTrue: [ 2400 ]
		  ifFalse: [ largeur * 2 ]
]

{ #category : 'accessing' }
EbiosRMContenuDessin >> nomType [

	^ 'image'
]

{ #category : 'initialization' }
EbiosRMContenuDessin >> setDessin: unDessin largeur: uneLargeur [

	dessin := unDessin.
	largeur := uneLargeur.
	paysage := false
]
