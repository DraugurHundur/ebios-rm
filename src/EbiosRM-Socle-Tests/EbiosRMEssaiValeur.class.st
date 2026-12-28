"
I am a business asset of the trial study EbiosRMEssaiEtude.
"
Class {
	#name : 'EbiosRMEssaiValeur',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#nom => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'instance creation' }
EbiosRMEssaiValeur class >> nom: aString [

	^ self new
		  nom: aString;
		  yourself
]

{ #category : 'accessing' }
EbiosRMEssaiValeur >> nom [

	^ nom
]

{ #category : 'accessing' }
EbiosRMEssaiValeur >> nom: aString [

	nom := aString
]
