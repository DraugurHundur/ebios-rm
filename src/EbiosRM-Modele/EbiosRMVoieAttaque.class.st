"
I am a way to the targeted objective, as EbiosRMCalculVraisemblance rates it (J45): an operating mode of the scenario (#mode), or, when an action reaches the objective outside every operating mode entered, this action and all those that lead to it (#mode is nil). I hold the ranks #probabilite and #difficulte (nil when unknown), the level #vraisemblance, and #longueur, the number of actions of my longest chain.
"
Class {
	#name : 'EbiosRMVoieAttaque',
	#superclass : 'Object',
	#instVars : [
		'mode',
		'actions',
		'probabilite',
		'difficulte',
		'vraisemblance',
		'longueur'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'accessing' }
EbiosRMVoieAttaque >> actions [

	^ actions
]

{ #category : 'accessing' }
EbiosRMVoieAttaque >> actions: desActions [

	actions := desActions
]

{ #category : 'accessing' }
EbiosRMVoieAttaque >> difficulte [

	^ difficulte
]

{ #category : 'accessing' }
EbiosRMVoieAttaque >> difficulte: unRang [

	difficulte := unRang
]

{ #category : 'accessing' }
EbiosRMVoieAttaque >> longueur [

	^ longueur
]

{ #category : 'accessing' }
EbiosRMVoieAttaque >> longueur: unEntier [

	longueur := unEntier
]

{ #category : 'accessing' }
EbiosRMVoieAttaque >> mode [

	^ mode
]

{ #category : 'accessing' }
EbiosRMVoieAttaque >> mode: unMode [

	mode := unMode
]

{ #category : 'accessing' }
EbiosRMVoieAttaque >> probabilite [

	^ probabilite
]

{ #category : 'accessing' }
EbiosRMVoieAttaque >> probabilite: unRang [

	probabilite := unRang
]

{ #category : 'accessing' }
EbiosRMVoieAttaque >> vraisemblance [

	^ vraisemblance
]

{ #category : 'accessing' }
EbiosRMVoieAttaque >> vraisemblance: unNiveau [

	vraisemblance := unNiveau
]
