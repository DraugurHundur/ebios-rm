"
I test the keys used to search and sort French texts.
"
Class {
	#name : 'EbiosRMCleTexteTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'tests' }
EbiosRMCleTexteTest >> testAccentsCasseEtLigatures [

	self assert: (EbiosRMCleTexte de: 'Œuvre À PROTÉGER, ça') equals: 'oeuvre a proteger, ca'
]

{ #category : 'tests' }
EbiosRMCleTexteTest >> testAccentsDecomposes [
	"Texts copied from macOS use a letter followed by a combining accent."

	self assert: (EbiosRMCleTexte de: 'e' , (Character value: 16r301) asString , 'tude') equals: 'etude'
]

{ #category : 'tests' }
EbiosRMCleTexteTest >> testTriAlphabetiqueFrancais [

	self
		assert: (EbiosRMCleTexte trier: #( 'Zone' 'étude' 'Facture' 'Échange' 'eau' ) par: [ :each | each ])
		equals: #( 'eau' 'Échange' 'étude' 'Facture' 'Zone' )
]

{ #category : 'tests' }
EbiosRMCleTexteTest >> testTriStable [

	self
		assert: ((EbiosRMCleTexte trier: { 1 -> 'Étude'. 2 -> 'etude'. 3 -> 'a' } par: [ :each | each value ]) collect: #key)
		equals: #( 3 1 2 )
]

{ #category : 'tests' }
EbiosRMCleTexteTest >> testTriDesNombres [
	"J50: the numbers in a text count as numbers."

	self assert: (EbiosRMCleTexte trier: #( 'R10' 'R2' 'Échec' 'R1' '12 mois' '3 mois' ) par: [ :t | t ]) asArray equals: #( '3 mois' '12 mois' 'Échec' 'R1' 'R2' 'R10' )
]
