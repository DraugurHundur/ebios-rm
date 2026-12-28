"
I am the superclass of the drawings of the application: the radar, the risk matrix. I give them one font object per size, labels, and the export to PNG.

My subclasses implement #dessinerDans:, which draws into a Roassal canvas and answers it.
"
Class {
	#name : 'EbiosRMDessin',
	#superclass : 'Object',
	#classVars : [
		'Polices'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'fonts' }
EbiosRMDessin class >> police: aSize [
	"One font object per size, kept for the life of the image, instead of a new font for each label.

	During J06, a title was once drawn with letters over each other, after several exports in the same session; the fault depends on the state of memory and its cause is not found (docs/bugs-amont/007). Athens keeps the Cairo fonts in a cache with weak keys: keeping our fonts alive takes the life cycle of the fonts out of the suspects, at no cost."

	Polices ifNil: [ Polices := Dictionary new ].
	^ Polices at: aSize ifAbsentPut: [ LogicalFont familyName: StandardFonts defaultFont familyName pointSize: aSize ]
]

{ #category : 'private' }
EbiosRMDessin >> ajouterLibelle: aString a: aPoint taille: aNumber couleur: aColor dans: aCanvas [

	| label |
	label := RSLabel new
		         text: aString;
		         font: (self class police: aNumber);
		         color: aColor;
		         yourself.
	label position: aPoint.
	aCanvas add: label.
	^ label
]

{ #category : 'private' }
EbiosRMDessin >> ajouterEntete: desLignes dans: aCanvas [
	"Write desLignes above the drawing, left aligned, in a size that follows the width of the drawing."

	| cadre taille y |
	cadre := aCanvas encompassingRectangle.
	taille := (cadre width / 70) rounded max: 9.
	y := cadre top - (desLignes size * taille * 1.7) - taille.
	desLignes doWithIndex: [ :ligne :i |
		| label |
		label := self ajouterLibelle: ligne a: 0 @ 0 taille: taille couleur: (i = 1 ifTrue: [ Color r: 0.69 g: 0 b: 0.125 ] ifFalse: [ Color black ]) dans: aCanvas.
		label position: (cadre left + (label width / 2)) @ (y + (label height / 2)).
		y := y + (taille * 1.7) ]
]

{ #category : 'drawing' }
EbiosRMDessin >> dessinerDans: aCanvas [
	"Draw into aCanvas and answer it."

	^ self subclassResponsibility
]

{ #category : 'exporting' }
EbiosRMDessin >> exporterPng: aFileReference largeur: aNumber [

	^ self exporterPng: aFileReference largeur: aNumber entete: nil
]

{ #category : 'exporting' }
EbiosRMDessin >> exporterPng: aFileReference largeur: aNumber entete: desLignes [
	"Write the drawing as a PNG image aNumber pixels wide, on a white background. desLignes, if given, are written above the drawing, the first one in red: the protection marking and the version of the study (J23), since an image goes around without its document. Cairo writes the file: the encoder of Pharo takes 5 s for such an image, Cairo 0,3 s. The image goes first to a temporary file beside the target, which it replaces once complete."

	| canvas cadre extent surface temporaire |
	canvas := self dessinerDans: RSCanvas new.
	desLignes ifNotNil: [ self ajouterEntete: desLignes dans: canvas ].
	cadre := canvas encompassingRectangle expandBy: 12.
	extent := aNumber @ (cadre height * aNumber / cadre width) ceiling.
	canvas
		extent: extent;
		shouldClearBackground: false.
	canvas camera zoomToFit: extent rectangle: cadre.
	surface := AthensCairoSurface extent: extent.
	surface drawDuring: [ :athens |
		athens setPaint: Color white.
		athens drawShape: (0 @ 0 extent: extent).
		canvas accept: (RSAthensRenderer new
				 surface: surface;
				 canvas: athens;
				 yourself) ].
	temporaire := aFileReference parent / (aFileReference basename , '.partiel').
	temporaire ensureDelete.
	surface writeToPng: temporaire fullName.
	(temporaire exists and: [ temporaire size > 0 ]) ifFalse: [
		EbiosRMExportImpossible signal: 'L''image n''a pas pu être écrite dans ' , aFileReference fullName , '.' ].
	aFileReference ensureDelete.
	temporaire renameTo: aFileReference basename.
	"Athens makes its surfaces one row higher than asked, and never draws on this last row: it stays transparent in the file."
	^ extent + (0 @ 1)
]

{ #category : 'exporting' }
EbiosRMDessin >> pngLargeur: aNumber [
	"Answer the bytes of the drawing as a PNG image aNumber pixels wide, to put inside a document. Cairo writes only to a file: the image goes through a temporary file, deleted at once."

	| fichier |
	fichier := FileReference newTempFilePrefix: 'ebiosrm-' suffix: '.png'.
	^ [
	  self exporterPng: fichier largeur: aNumber.
	  fichier binaryReadStreamDo: [ :s | s upToEnd ] ] ensure: [ fichier ensureDelete ]
]
