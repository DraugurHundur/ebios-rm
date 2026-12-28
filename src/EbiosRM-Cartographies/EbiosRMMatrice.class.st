"
I describe a risk map: a matrix of severity (rows, the highest on top) by likelihood (columns), the treatment strategy of each cell, and the risks placed in it. I do not draw: see EbiosRMMatriceDessin.

	matrice := EbiosRMMatrice titre: 'Risque initial' gravites: #('Mineure' 'Significative' 'Grave' 'Critique') vraisemblances: #('Peu vraisemblable' 'Vraisemblable' 'Très vraisemblable' 'Quasi certain').
	matrice ajouterPoint: (EbiosRMMatricePoint libelle: 'R1' gravite: 3 vraisemblance: 3).

With #sansStrategies, the cells are drawn without colour nor legend, as the first map of the guide (v1.5, p. 72).

The initial and residual maps of a study use the same scales (EXI_M5_10): build them with the same labels and strategies.
"
Class {
	#name : 'EbiosRMMatrice',
	#superclass : 'Object',
	#instVars : [
		'titre',
		'libellesGravite',
		'libellesVraisemblance',
		'strategies',
		'points',
		'neutre'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'strategies' }
EbiosRMMatrice class >> couleurDe: aStrategie [
	"Colours of EXI_M5_04: green, orange, red."

	^ aStrategie caseOf: {
			  ([ #acceptable ] -> [ Color r: 0.42 g: 0.72 b: 0.24 ]).
			  ([ #tolerable ] -> [ Color r: 0.96 g: 0.58 b: 0 ]).
			  ([ #inacceptable ] -> [ Color r: 0.9 g: 0.1 b: 0.15 ]) }
]

{ #category : 'strategies' }
EbiosRMMatrice class >> libelleDe: aStrategie [

	^ aStrategie caseOf: {
			  ([ #acceptable ] -> [ 'Acceptable en l''état' ]).
			  ([ #tolerable ] -> [ 'Tolérable sous contrôle' ]).
			  ([ #inacceptable ] -> [ 'Inacceptable' ]) }
]

{ #category : 'strategies' }
EbiosRMMatrice class >> strategieParDefautGravite: g sur: nG vraisemblance: v sur: nV [
	"With four levels on each axis, the matrix of the example of the guide (atelier 5). Otherwise, a rule on the sum of the relative levels."

	| s |
	(nG = 4 and: [ nV = 4 ]) ifTrue: [
		^ (#( #( #acceptable #acceptable #tolerable #tolerable ) #( #acceptable #acceptable #tolerable #inacceptable )
		      #( #acceptable #tolerable #inacceptable #inacceptable ) #( #tolerable #tolerable #inacceptable #inacceptable ) ) at: g) at: v ].
	s := (g - 1 / (nG - 1 max: 1)) + (v - 1 / (nV - 1 max: 1)).
	s < (3 / 4) ifTrue: [ ^ #acceptable ].
	s >= (5 / 4) ifTrue: [ ^ #inacceptable ].
	^ #tolerable
]

{ #category : 'strategies' }
EbiosRMMatrice class >> strategies [

	^ #( #acceptable #tolerable #inacceptable )
]

{ #category : 'instance creation' }
EbiosRMMatrice class >> titre: aString gravites: desLibelles vraisemblances: dAutresLibelles [

	^ self new
		  setTitre: aString gravites: desLibelles vraisemblances: dAutresLibelles;
		  yourself
]

{ #category : 'adding' }
EbiosRMMatrice >> ajouterPoint: unPoint [
	"Answer unPoint. A risk outside the scales would be shown nowhere: it is refused."

	self verifierGravite: unPoint gravite vraisemblance: unPoint vraisemblance pour: unPoint libelle.
	unPoint graviteInitiale ifNotNil: [
		self verifierGravite: unPoint graviteInitiale vraisemblance: unPoint vraisemblanceInitiale pour: unPoint libelle ].
	points := points copyWith: unPoint.
	^ unPoint
]

{ #category : 'accessing' }
EbiosRMMatrice >> definirStrategie: aStrategie gravite: g vraisemblance: v [

	(self class strategies includes: aStrategie) ifFalse: [
		EbiosRMMatriceInvalide signal: 'Stratégie inconnue : ' , aStrategie printString , '.' ].
	self verifierGravite: g vraisemblance: v pour: 'la case'.
	(strategies at: g) at: v put: aStrategie
]

{ #category : 'testing' }
EbiosRMMatrice >> estGravite: g vraisemblance: v [
	"Answer whether the two levels name a cell of mine."

	^ (g isInteger and: [ g between: 1 and: self nombreGravites ]) and: [
		  v isInteger and: [ v between: 1 and: self nombreVraisemblances ] ]
]

{ #category : 'accessing' }
EbiosRMMatrice >> libellesGravite [

	^ libellesGravite
]

{ #category : 'accessing' }
EbiosRMMatrice >> libellesVraisemblance [

	^ libellesVraisemblance
]

{ #category : 'accessing' }
EbiosRMMatrice >> nombreGravites [

	^ libellesGravite size
]

{ #category : 'accessing' }
EbiosRMMatrice >> nombreVraisemblances [

	^ libellesVraisemblance size
]

{ #category : 'accessing' }
EbiosRMMatrice >> points [

	^ points
]

{ #category : 'accessing' }
EbiosRMMatrice >> pointsEnGravite: g vraisemblance: v [
	"In the order in which they were added."

	^ points select: [ :each | each gravite = g and: [ each vraisemblance = v ] ]
]

{ #category : 'initialization' }
EbiosRMMatrice >> setTitre: aString gravites: desLibelles vraisemblances: dAutresLibelles [

	(desLibelles isEmpty or: [ dAutresLibelles isEmpty ]) ifTrue: [
		EbiosRMMatriceInvalide signal: 'Une matrice demande au moins un niveau de gravité et un niveau de vraisemblance.' ].
	titre := aString.
	libellesGravite := desLibelles asArray.
	libellesVraisemblance := dAutresLibelles asArray.
	strategies := (1 to: self nombreGravites) collect: [ :g |
		              (1 to: self nombreVraisemblances) collect: [ :v |
			              self class
				              strategieParDefautGravite: g
				              sur: self nombreGravites
				              vraisemblance: v
				              sur: self nombreVraisemblances ] ].
	points := #(  )
]

{ #category : 'accessing' }
EbiosRMMatrice >> strategieEnGravite: g vraisemblance: v [

	^ (strategies at: g) at: v
]

{ #category : 'accessing' }
EbiosRMMatrice >> titre [

	^ titre
]

{ #category : 'private' }
EbiosRMMatrice >> verifierGravite: g vraisemblance: v pour: aString [

	(self estGravite: g vraisemblance: v) ifFalse: [
		EbiosRMMatriceInvalide signal: aString asString , ' : gravité ' , g printString , ' et vraisemblance ' , v printString
			, ' hors des échelles (gravité de 1 à ' , self nombreGravites printString , ', vraisemblance de 1 à '
			, self nombreVraisemblances printString , ').' ]
]

{ #category : 'strategies' }
EbiosRMMatrice >> sansStrategies [
	"Draw the cells without the colour of their strategy."

	neutre := true
]

{ #category : 'testing' }
EbiosRMMatrice >> montreStrategies [

	^ neutre ~= true
]
