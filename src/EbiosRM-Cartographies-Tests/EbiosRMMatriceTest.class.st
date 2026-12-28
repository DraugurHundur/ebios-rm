"
I test the description of a risk matrix, without drawing.
"
Class {
	#name : 'EbiosRMMatriceTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Cartographies-Tests',
	#package : 'EbiosRM-Cartographies-Tests'
}

{ #category : 'tests' }
EbiosRMMatriceTest >> matrice [

	^ EbiosRMMatrice titre: 'Essai' gravites: #( 'G1' 'G2' 'G3' 'G4' ) vraisemblances: #( 'V1' 'V2' 'V3' 'V4' )
]

{ #category : 'tests' }
EbiosRMMatriceTest >> testDeplacement [

	| point |
	point := EbiosRMMatricePoint libelle: 'R1' gravite: 3 vraisemblance: 2.
	self deny: point estDeplace.
	point depuisGravite: 3 vraisemblance: 2.
	self deny: point estDeplace.
	point depuisGravite: 3 vraisemblance: 3.
	self assert: point estDeplace
]

{ #category : 'tests' }
EbiosRMMatriceTest >> testHorsEchelle [

	| matrice |
	matrice := self matrice.
	self should: [ matrice ajouterPoint: (EbiosRMMatricePoint libelle: 'R1' gravite: 5 vraisemblance: 1) ] raise: EbiosRMMatriceInvalide.
	self should: [ matrice ajouterPoint: (EbiosRMMatricePoint libelle: 'R1' gravite: 1 vraisemblance: 0) ] raise: EbiosRMMatriceInvalide.
	self should: [ matrice ajouterPoint: (EbiosRMMatricePoint libelle: 'R1' gravite: nil vraisemblance: 1) ] raise: EbiosRMMatriceInvalide.
	self should: [
		matrice ajouterPoint: ((EbiosRMMatricePoint libelle: 'R1' gravite: 1 vraisemblance: 1)
				 depuisGravite: 1 vraisemblance: 9;
				 yourself) ]
		raise: EbiosRMMatriceInvalide.
	self assert: matrice points isEmpty.
	self should: [ EbiosRMMatrice titre: 'Vide' gravites: #(  ) vraisemblances: #( 'V1' ) ] raise: EbiosRMMatriceInvalide
]

{ #category : 'tests' }
EbiosRMMatriceTest >> testOrdreDansUneCase [

	| matrice |
	matrice := self matrice.
	#( 'R3' 'R1' 'R2' ) do: [ :each | matrice ajouterPoint: (EbiosRMMatricePoint libelle: each gravite: 4 vraisemblance: 1) ].
	matrice ajouterPoint: (EbiosRMMatricePoint libelle: 'R9' gravite: 1 vraisemblance: 4).
	self assert: ((matrice pointsEnGravite: 4 vraisemblance: 1) collect: #libelle) asArray equals: #( 'R3' 'R1' 'R2' ).
	self assert: (matrice pointsEnGravite: 2 vraisemblance: 2) isEmpty
]

{ #category : 'tests' }
EbiosRMMatriceTest >> testStrategieDuGuide [
	"Guide EBIOS Risk Manager, atelier 5: the colours of the cells, from the top row."

	| matrice attendu |
	matrice := self matrice.
	attendu := #( #( #tolerable #tolerable #inacceptable #inacceptable ) #( #acceptable #tolerable #inacceptable #inacceptable )
	              #( #acceptable #acceptable #tolerable #inacceptable ) #( #acceptable #acceptable #tolerable #tolerable ) ).
	1 to: 4 do: [ :ligne |
		1 to: 4 do: [ :v | self assert: (matrice strategieEnGravite: 5 - ligne vraisemblance: v) equals: ((attendu at: ligne) at: v) ] ].
	matrice definirStrategie: #acceptable gravite: 4 vraisemblance: 4.
	self assert: (matrice strategieEnGravite: 4 vraisemblance: 4) equals: #acceptable.
	self should: [ matrice definirStrategie: #rouge gravite: 1 vraisemblance: 1 ] raise: EbiosRMMatriceInvalide
]

{ #category : 'tests' }
EbiosRMMatriceTest >> testStrategieMonotone [
	"Whatever the size, a cell is never less serious than a cell of lower severity and likelihood."

	| rang |
	rang := [ :s | EbiosRMMatrice strategies indexOf: s ].
	#( 3 4 5 6 ) do: [ :n |
		| matrice |
		matrice := EbiosRMMatrice titre: nil gravites: (1 to: n) asArray vraisemblances: (1 to: n + 1) asArray.
		1 to: n do: [ :g |
			1 to: n + 1 do: [ :v |
				| s |
				s := rang value: (matrice strategieEnGravite: g vraisemblance: v).
				g > 1 ifTrue: [ self assert: s >= (rang value: (matrice strategieEnGravite: g - 1 vraisemblance: v)) ].
				v > 1 ifTrue: [ self assert: s >= (rang value: (matrice strategieEnGravite: g vraisemblance: v - 1)) ] ] ].
		self assert: (matrice strategieEnGravite: 1 vraisemblance: 1) equals: #acceptable.
		self assert: (matrice strategieEnGravite: n vraisemblance: n + 1) equals: #inacceptable ]
]
