"
I am a row of the table « Chemins d'attaque et événements » of activity 3b, for its import (J67): an event of an attack path, or a path that has none yet. I am not part of the study: #ajouter puts my event at the end of its path, and creates the path if its scenario has none of this name.
"
Class {
	#name : 'EbiosRMLigneChemin',
	#superclass : 'Object',
	#instVars : [
		'scenario',
		'nomChemin',
		'numero',
		'evenement'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMLigneChemin class >> scenario: unScenario chemin: unChemin numero: unNumero evenement: unEvenement [

	^ self new
		  scenario: unScenario;
		  nomChemin: (EbiosRMRegleSaisie nomDe: unChemin);
		  numero: unNumero;
		  setEvenement: unEvenement;
		  yourself
]

{ #category : 'instance creation' }
EbiosRMLigneChemin class >> toutesDe: uneEtude [

	^ uneEtude scenariosStrategiques flatCollect: [ :s |
		  s chemins flatCollect: [ :c |
			  c evenements
				  ifEmpty: [ { (self scenario: s chemin: c numero: nil evenement: nil) } ]
				  ifNotEmpty: [ :tous | tous withIndexCollect: [ :e :i | self scenario: s chemin: c numero: i evenement: e ] ] ] ]
]

{ #category : 'adding' }
EbiosRMLigneChemin >> ajouter [

	| chemin |
	chemin := scenario chemins
		          detect: [ :c | (EbiosRMRegleSaisie nomDe: c) = nomChemin ]
		          ifNone: [ scenario ajouter: (EbiosRMCheminAttaque libelle: nomChemin) dans: #chemins ].
	evenement ifNotNil: [ chemin ajouter: evenement dans: #evenements ]
]

{ #category : 'accessing' }
EbiosRMLigneChemin >> evenementAEcrire [

	^ evenement ifNil: [ evenement := EbiosRMEvenementStrategique new ]
]

{ #category : 'accessing' }
EbiosRMLigneChemin >> libelle [

	^ evenement ifNil: [ '' ] ifNotNil: [ evenement libelle ifNil: [ '' ] ]
]

{ #category : 'accessing' }
EbiosRMLigneChemin >> libelle: unTexte [

	unTexte trimBoth ifNotEmpty: [ self evenementAEcrire libelle: unTexte ]
]

{ #category : 'accessing' }
EbiosRMLigneChemin >> lien [
	"The stakeholder of an intermediate event, or the feared event."

	^ evenement ifNotNil: [ evenement partiePrenante ifNil: [ evenement evenementRedoute ] ]
]

{ #category : 'accessing' }
EbiosRMLigneChemin >> lien: unElement [

	unElement ifNil: [ ^ self ].
	(unElement isKindOf: EbiosRMPartiePrenante)
		ifTrue: [ self evenementAEcrire partiePrenante: unElement ]
		ifFalse: [ self evenementAEcrire evenementRedoute: unElement ]
]

{ #category : 'accessing' }
EbiosRMLigneChemin >> nomChemin [

	^ nomChemin
]

{ #category : 'accessing' }
EbiosRMLigneChemin >> nomChemin: aString [

	nomChemin := aString
]

{ #category : 'accessing' }
EbiosRMLigneChemin >> numero [
	"My place in the path, or nil for a path without event."

	^ numero
]

{ #category : 'accessing' }
EbiosRMLigneChemin >> numero: anInteger [

	numero := anInteger
]

{ #category : 'accessing' }
EbiosRMLigneChemin >> scenario [

	^ scenario
]

{ #category : 'accessing' }
EbiosRMLigneChemin >> scenario: unScenario [

	scenario := unScenario
]

{ #category : 'initialization' }
EbiosRMLigneChemin >> setEvenement: unEvenement [

	evenement := unEvenement
]
