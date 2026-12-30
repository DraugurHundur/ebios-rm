"
I am a technique of MITRE ATT&CK (EbiosRMAttack, J76): my number (« T1566.001 »), my name in English as MITRE writes it, the name of my parent first for a sub-technique (« Phishing: Spearphishing Attachment »), and my tactics. An elementary action keeps my number only.
"
Class {
	#name : 'EbiosRMTechnique',
	#superclass : 'Object',
	#instVars : [
		'numero',
		'nom',
		'tactiques'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'accessing' }
EbiosRMTechnique >> nom [

	^ nom
]

{ #category : 'accessing' }
EbiosRMTechnique >> numero [

	^ numero
]

{ #category : 'accessing' }
EbiosRMTechnique >> phases [
	"The names of the phases of the attack sequence that my tactics are for."

	^ EbiosRMAttack phasesDe: tactiques
]

{ #category : 'initialization' }
EbiosRMTechnique >> setNumero: unTexte nom: unNom tactiques: desNoms [

	numero := unTexte.
	nom := unNom.
	tactiques := desNoms
]

{ #category : 'accessing' }
EbiosRMTechnique >> tactiques [

	^ tactiques
]

{ #category : 'accessing' }
EbiosRMTechnique >> texte [

	^ numero , ' ' , nom
]
