"
I am a cell of the likelihood grid changed by the user (activity 4b, EXI_M4_14, J45): the #vraisemblance given to a #probabilite of success crossed with a technical #difficulte, all three levels of their grids. The other cells follow the grid of the fiche méthode n° 8 (EbiosRMEtude>>#vraisemblanceParDefautPour:difficulte:); a cell that lost one of its levels follows it again.
"
Class {
	#name : 'EbiosRMCroisement',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#probabilite => EbiosRMAttribut',
		'#difficulte => EbiosRMAttribut',
		'#vraisemblance => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMCroisement class >> activite [

	^ '4b'
]

{ #category : 'model' }
EbiosRMCroisement class >> nomType [

	^ 'croisement de la grille de vraisemblance'
]

{ #category : 'instance creation' }
EbiosRMCroisement class >> probabilite: unNiveau difficulte: unAutre vraisemblance: unTroisieme [

	^ self new
		  probabilite: unNiveau;
		  difficulte: unAutre;
		  vraisemblance: unTroisieme;
		  yourself
]

{ #category : 'accessing' }
EbiosRMCroisement >> designation [

	| texte |
	texte := [ :n | n ifNil: [ '?' ] ifNotNil: [ n texte ] ].
	^ 'le croisement ' , (texte value: probabilite) , ' × ' , (texte value: difficulte)
]

{ #category : 'accessing' }
EbiosRMCroisement >> difficulte [

	^ difficulte
]

{ #category : 'accessing' }
EbiosRMCroisement >> difficulte: unNiveau [

	difficulte := unNiveau
]

{ #category : 'accessing' }
EbiosRMCroisement >> probabilite [

	^ probabilite
]

{ #category : 'accessing' }
EbiosRMCroisement >> probabilite: unNiveau [

	probabilite := unNiveau
]

{ #category : 'accessing' }
EbiosRMCroisement >> vraisemblance [

	^ vraisemblance
]

{ #category : 'accessing' }
EbiosRMCroisement >> vraisemblance: unNiveau [

	vraisemblance := unNiveau
]

{ #category : 'model' }
EbiosRMCroisement class >> suppressionAvecCible [
	"I am a cell named by these two levels: without one of them I am the cell of nothing."

	^ #( #probabilite #difficulte )
]
