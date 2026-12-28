Class {
	#name : 'EbiosRMProduitTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'tests' }
EbiosRMProduitTest >> testTitreContientNomEtVersion [

	self assert: (EbiosRMProduit titre includesSubstring: EbiosRMProduit nom).
	self assert: (EbiosRMProduit titre includesSubstring: EbiosRMProduit version)
]

{ #category : 'tests' }
EbiosRMProduitTest >> testVersionEnTroisNombres [

	| parties |
	parties := $. split: EbiosRMProduit version.
	self assert: parties size equals: 3.
	self assert: (parties allSatisfy: [ :each | each isAllDigits ])
]
