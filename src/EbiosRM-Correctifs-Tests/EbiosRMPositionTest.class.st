"
I test the correction of bugs-amont/016: moving a morph does not lay out again a subtree whose layout is invalid.
"
Class {
	#name : 'EbiosRMPositionTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Correctifs-Tests',
	#package : 'EbiosRM-Correctifs-Tests'
}

{ #category : 'tests' }
EbiosRMPositionTest >> testDeplacerNeRecalculePasLaMiseEnPage [

	| exterieur interieur |
	exterieur := Morph new.
	interieur := Morph new.
	exterieur addMorph: interieur.
	exterieur fullBounds.
	interieur layoutChanged.
	self assert: (exterieur instVarNamed: 'fullBounds') isNil.
	exterieur position: 50 @ 40.
	self assert: exterieur position equals: 50 @ 40.
	self assert: interieur position equals: 50 @ 40.
	self assert: (exterieur instVarNamed: 'fullBounds') isNil.
	self assert: exterieur fullBounds equals: exterieur bounds
]

{ #category : 'tests' }
EbiosRMPositionTest >> testDeplacerUnMorpheAJour [
	"A valid layout is moved, not computed again."

	| exterieur interieur avant |
	exterieur := Morph new.
	interieur := Morph new.
	exterieur addMorph: interieur.
	interieur position: 10 @ 10.
	avant := exterieur fullBounds.
	exterieur position: exterieur position + (30 @ 0).
	self assert: (exterieur instVarNamed: 'fullBounds') equals: (avant translateBy: 30 @ 0)
]

{ #category : 'tests' }
EbiosRMPositionTest >> testBoitesImbriqueesSansDecalage [
	"bugs-amont/025: in a window of an odd width, each box was one pixel to the left of the one around it (W4b)."

	| boites |
	boites := (1 to: 5) collect: [ :i |
		          Morph new
			          layoutPolicy: TableLayout new;
			          hResizing: #spaceFill;
			          vResizing: #spaceFill;
			          yourself ].
	boites overlappingPairsDo: [ :dehors :dedans | dehors addMorph: dedans ].
	boites do: [ :each | each privateBounds: (404.5 @ 77 extent: 876 @ 540) ].
	boites first layoutInBounds: (388 @ 77 extent: 841 @ 540).
	boites first fullBounds.
	boites do: [ :each | self assert: each bounds equals: (388 @ 77 extent: 841 @ 540) ]
]
