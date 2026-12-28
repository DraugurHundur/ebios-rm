"
I test the drawing of a risk matrix: places of the risks, drag to another cell, export.
"
Class {
	#name : 'EbiosRMMatriceDessinTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Cartographies-Tests',
	#package : 'EbiosRM-Cartographies-Tests'
}

{ #category : 'examples' }
EbiosRMMatriceDessinTest class >> aleatoire: n graine: anInteger [

	| hasard matrice |
	hasard := Random seed: anInteger.
	matrice := self matriceVide.
	1 to: n do: [ :i |
		matrice ajouterPoint: (EbiosRMMatricePoint libelle: 'R' , i printString gravite: (hasard nextInteger: 4) vraisemblance: (hasard nextInteger: 4)) ].
	^ matrice
]

{ #category : 'examples' }
EbiosRMMatriceDessinTest class >> guide [
	"Guide EBIOS Risk Manager, atelier 5: the initial risk map."

	| matrice |
	matrice := self matriceVide.
	#( #( 'R1' 3 3 ) #( 'R2' 3 2 ) #( 'R3' 3 4 ) #( 'R4' 4 2 ) #( 'R5' 4 1 ) ) do: [ :each |
		matrice ajouterPoint: (EbiosRMMatricePoint libelle: each first gravite: each second vraisemblance: each third) ].
	^ matrice
]

{ #category : 'examples' }
EbiosRMMatriceDessinTest class >> matriceVide [

	^ self matriceVide: 'Risque initial'
]

{ #category : 'examples' }
EbiosRMMatriceDessinTest class >> matriceVide: aString [

	^ EbiosRMMatrice
		  titre: aString
		  gravites: #( 'Mineure' 'Significative' 'Grave' 'Critique' )
		  vraisemblances: #( 'Peu vraisemblable' 'Vraisemblable' 'Très vraisemblable' 'Quasi certain' )
]

{ #category : 'examples' }
EbiosRMMatriceDessinTest class >> residuelleDuGuide [
	"Guide EBIOS Risk Manager, atelier 5: the residual risk map, each risk coming from its initial place."

	| matrice |
	matrice := self matriceVide: 'Risque résiduel'.
	#( #( 'R1' 3 2 3 3 ) #( 'R2' 3 1 3 2 ) #( 'R3' 3 3 3 4 ) #( 'R4' 4 1 4 2 ) #( 'R5' 4 1 4 1 ) ) do: [ :each |
		matrice ajouterPoint: ((EbiosRMMatricePoint libelle: each first gravite: each second vraisemblance: each third)
				 depuisGravite: each fourth vraisemblance: each fifth;
				 yourself) ].
	^ matrice
]

{ #category : 'running' }
EbiosRMMatriceDessinTest >> dessin: uneMatrice [

	| dessin |
	dessin := EbiosRMMatriceDessin matrice: uneMatrice.
	dessin dessinerDans: RSCanvas new.
	^ dessin
]

{ #category : 'tests' }
EbiosRMMatriceDessinTest >> testCasesEtCentres [

	| dessin |
	dessin := self dessin: self class guide.
	1 to: 4 do: [ :g |
		1 to: 4 do: [ :v | self assert: (dessin celluleEn: (dessin centreDeGravite: g vraisemblance: v)) equals: g @ v ] ].
	self assert: (dessin centreDeGravite: 4 vraisemblance: 1) y < (dessin centreDeGravite: 1 vraisemblance: 1) y description: 'la gravité la plus forte en haut'.
	self assert: (dessin centreDeGravite: 1 vraisemblance: 4) x > (dessin centreDeGravite: 1 vraisemblance: 1) x.
	self assert: (dessin celluleEn: -5 @ 10) isNil.
	self assert: (dessin celluleEn: (dessin centreDeGravite: 1 vraisemblance: 4) + (200 @ 0)) isNil.
	self assert: (dessin celluleEn: (dessin centreDeGravite: 1 vraisemblance: 1) + (0 @ 200)) isNil
]

{ #category : 'tests' }
EbiosRMMatriceDessinTest >> testCasesPleines [
	"However many risks, each pastille lies within its cell and covers no other one."

	#( 5 30 80 ) do: [ :n |
		1 to: 5 do: [ :graine |
			| matrice dessin rectangles |
			matrice := self class aleatoire: n graine: graine.
			dessin := self dessin: matrice.
			rectangles := matrice points collect: [ :each |
				              | r |
				              r := (dessin pastilleDe: each) encompassingRectangle.
				              self assert: (dessin celluleEn: r topLeft) equals: each gravite @ each vraisemblance.
				              self assert: (dessin celluleEn: r bottomRight) equals: each gravite @ each vraisemblance.
				              r ].
			rectangles doWithIndex: [ :a :i |
				i + 1 to: rectangles size do: [ :j | self deny: (a intersects: (rectangles at: j)) ] ] ] ].
	self assert: (self dessin: (self class aleatoire: 80 graine: 1)) hauteurCellule > (self dessin: self class guide) hauteurCellule
]

{ #category : 'tests' }
EbiosRMMatriceDessinTest >> testClic [

	| dessin recu |
	dessin := EbiosRMMatriceDessin matrice: self class guide.
	dessin whenClicDo: [ :point | recu := point ].
	dessin dessinerDans: RSCanvas new.
	EbiosRMSourisSimulee cliquer: (dessin pastilleDe: dessin matrice points first).
	self assert: recu libelle equals: 'R1'
]

{ #category : 'tests' }
EbiosRMMatriceDessinTest >> testDuree [

	| matrice temps |
	matrice := self class aleatoire: 100 graine: 1.
	temps := [ self dessin: matrice ] timeToRun.
	self assert: temps < 1 second
]

{ #category : 'tests' }
EbiosRMMatriceDessinTest >> testExportPng [

	| fichier extent forme |
	fichier := FileLocator imageDirectory / 'essai-matrice é.png'.
	[
	extent := (EbiosRMMatriceDessin matrice: self class residuelleDuGuide) exporterPng: fichier largeur: 1200.
	self assert: fichier exists.
	forme := PNGReadWriter formFromStream: fichier binaryReadStream.
	self assert: forme extent equals: extent.
	self assert: (forme colorAt: 1 @ 1) equals: Color white ] ensure: [ fichier ensureDelete ]
]

{ #category : 'tests' }
EbiosRMMatriceDessinTest >> testFantomes [
	"On the residual map of the guide, the four moved risks are also shown at their initial place, with an arrow."

	| dessin matrice canvas |
	matrice := self class residuelleDuGuide.
	dessin := EbiosRMMatriceDessin matrice: matrice.
	canvas := dessin dessinerDans: RSCanvas new.
	matrice points do: [ :each |
		each libelle = 'R5'
			ifTrue: [ self assert: (dessin fantomeDe: each) isNil ]
			ifFalse: [
				self
					assert: (dessin celluleEn: (dessin fantomeDe: each) position)
					equals: each graviteInitiale @ each vraisemblanceInitiale ] ].
	self assert: (canvas shapes select: [ :each | each isKindOf: RSBezier ]) size equals: 4
]

{ #category : 'tests' }
EbiosRMMatriceDessinTest >> testGlisser [

	| dessin r1 recu pastille depart |
	dessin := EbiosRMMatriceDessin matrice: self class guide.
	dessin whenDeplacerDo: [ :point :g :v | recu := { point. g. v } ].
	dessin dessinerDans: RSCanvas new.
	r1 := dessin matrice points first.
	pastille := dessin pastilleDe: r1.
	depart := pastille position.
	EbiosRMSourisSimulee glisser: pastille vers: (dessin centreDeGravite: 2 vraisemblance: 1).
	self assert: recu equals: { r1. 2. 1 }.
	self assert: pastille position = depart description: 'le dessin ne change pas de lui-même'.
	self assert: r1 gravite equals: 3
]

{ #category : 'tests' }
EbiosRMMatriceDessinTest >> testGlisserSansEffet [
	"Back to its own cell, or out of the matrix: nothing is given to the owner."

	| dessin pastille depart appels |
	appels := 0.
	dessin := EbiosRMMatriceDessin matrice: self class guide.
	dessin whenDeplacerDo: [ :point :g :v | appels := appels + 1 ].
	dessin dessinerDans: RSCanvas new.
	pastille := dessin pastilleDe: dessin matrice points first.
	depart := pastille position.
	EbiosRMSourisSimulee glisser: pastille vers: depart + (20 @ 10).
	EbiosRMSourisSimulee glisser: pastille vers: (dessin centreDeGravite: 1 vraisemblance: 1) - (300 @ 0).
	self assert: appels equals: 0.
	self assert: pastille position equals: depart
]

{ #category : 'tests' }
EbiosRMMatriceDessinTest >> testLectureSeule [
	"Without a block for the moves, a pastille cannot be dragged."

	| dessin pastille depart |
	dessin := self dessin: self class guide.
	pastille := dessin pastilleDe: dessin matrice points first.
	depart := pastille position.
	EbiosRMSourisSimulee glisser: pastille vers: (dessin centreDeGravite: 1 vraisemblance: 1).
	self assert: pastille position equals: depart
]

{ #category : 'tests' }
EbiosRMMatriceDessinTest >> testSelection [

	| dessin r2 |
	dessin := self dessin: self class guide.
	r2 := dessin matrice points second.
	dessin selectionner: r2.
	self assert: (dessin pastilleDe: r2) shapes first border width equals: 3.
	self assert: (dessin pastilleDe: dessin matrice points first) shapes first border width equals: 1.
	dessin selectionner: nil.
	self assert: (dessin pastilleDe: r2) shapes first border width equals: 1
]

{ #category : 'tests' }
EbiosRMMatriceDessinTest >> testCaseCliquee [
	"J49: a click on a cell gives its severity and likelihood; without strategies, the cells are white and there is no legend."

	| dessin recue souris matrice |
	dessin := EbiosRMMatriceDessin matrice: self class guide.
	dessin whenCaseDo: [ :g :v | recue := g @ v ].
	dessin dessinerDans: RSCanvas new.
	(dessin caseGravite: 3 vraisemblance: 2) announce: (RSMouseClick new
			 shape: (dessin caseGravite: 3 vraisemblance: 2);
			 yourself).
	self assert: recue equals: 3 @ 2.
	self assert: (dessin consigne includesSubstring: 'Cliquez une case').
	matrice := self class guide.
	matrice sansStrategies.
	dessin := self dessin: matrice.
	self assert: (dessin caseGravite: 4 vraisemblance: 4) color equals: Color white
]
