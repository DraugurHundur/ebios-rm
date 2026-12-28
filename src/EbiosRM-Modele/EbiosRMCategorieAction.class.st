"
I am a category of elementary actions (activity 4a, EXI_M4_03, J41): « Renseignement sur la cible », « Intrusion sur place »… I belong to a #phase of the attack sequence (EbiosRMPhaseAttaque), or to none: it is the phase of my actions unless they say otherwise.

A new study takes those of its knowledge base (EbiosRMBaseConnaissances); the user may add, rename, describe or delete them.
"
Class {
	#name : 'EbiosRMCategorieAction',
	#superclass : 'EbiosRMCategorie',
	#instVars : [
		'#phase => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMCategorieAction class >> activite [

	^ '4a'
]

{ #category : 'instance creation' }
EbiosRMCategorieAction class >> libelle: unNom description: uneDescription phase: unePhase [

	^ (self libelle: unNom description: uneDescription)
		  phase: unePhase;
		  yourself
]

{ #category : 'model' }
EbiosRMCategorieAction class >> nomType [

	^ 'catégorie d''actions élémentaires'
]

{ #category : 'accessing' }
EbiosRMCategorieAction >> phase [
	"Answer my phase (EbiosRMPhaseAttaque), or nil."

	^ phase
]

{ #category : 'accessing' }
EbiosRMCategorieAction >> phase: unePhase [

	phase := unePhase
]
