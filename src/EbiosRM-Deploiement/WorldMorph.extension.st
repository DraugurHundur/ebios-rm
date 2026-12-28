Extension { #name : 'WorldMorph' }

{ #category : '*EbiosRM-Deploiement' }
WorldMorph >> invokeWorldMenu: evt [
	"No world menu in a closed application (EbiosRMDeploiement)."

	EbiosRMDeploiement estFerme ifTrue: [ ^ self ].
	^ super invokeWorldMenu: evt
]

{ #category : '*EbiosRM-Deploiement' }
WorldMorph >> popUpContentsMenu: evt [
	"No contents menu of the desktop in a closed application (EbiosRMDeploiement)."

	EbiosRMDeploiement estFerme ifTrue: [ ^ self ].
	^ super popUpContentsMenu: evt
]
