"
I test the splitting of a text into lines.
"
Class {
	#name : 'EbiosRMDecoupeTexteTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'helpers' }
EbiosRMDecoupeTexteTest >> lignes: aString largeur: largeur [

	^ EbiosRMDecoupeTexte lignesDe: aString largeur: largeur police: StandardFonts defaultFont
]

{ #category : 'tests' }
EbiosRMDecoupeTexteTest >> testAucunMotPerduEtLargeurRespectee [

	| texte lignes |
	texte := 'Interruption pendant plus d''une semaine, avec rupture d''approvisionnement des clients'.
	lignes := self lignes: texte largeur: 150.
	self assert: lignes size > 1.
	self assert: (' ' join: lignes) equals: texte.
	lignes do: [ :each | self assert: (StandardFonts defaultFont widthOfString: each) <= 150 ]
]

{ #category : 'tests' }
EbiosRMDecoupeTexteTest >> testMotTropLong [

	| mot lignes |
	mot := 'anticonstitutionnellement'.
	lignes := self lignes: mot largeur: 50.
	self assert: lignes size > 1.
	self assert: ('' join: lignes) equals: mot
]

{ #category : 'tests' }
EbiosRMDecoupeTexteTest >> testRetoursALaLigneConserves [

	self assert: (self lignes: 'un' , String cr , 'deux' largeur: 500) equals: #( 'un' 'deux' )
]

{ #category : 'tests' }
EbiosRMDecoupeTexteTest >> testTexteVide [

	self assert: (self lignes: '' largeur: 100) equals: #( '' )
]
