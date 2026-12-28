"
I am a small study for the risk treatment workshop, used to test the risk matrix before the real model exists.

#biotech gives the five risks of the example of the guide (atelier 5): a company making vaccines.
"
Class {
	#name : 'EbiosRMEssaiTraitement',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#risques => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'instance creation' }
EbiosRMEssaiTraitement class >> aleatoire: n graine: anInteger [
	"n risks spread at random over a four by four matrix."

	| hasard |
	hasard := Random seed: anInteger.
	^ self new
		  risques: ((1 to: n) collect: [ :i |
				   EbiosRMEssaiRisque
					   reference: 'R' , i printString
					   intitule: 'Scénario de risque ' , i printString
					   gravite: (hasard nextInteger: 4)
					   vraisemblance: (hasard nextInteger: 4) ]);
		  yourself
]

{ #category : 'instance creation' }
EbiosRMEssaiTraitement class >> biotech [
	"Guide EBIOS Risk Manager, atelier 5, initial risk map."

	^ self new
		  risques: {
				  (EbiosRMEssaiRisque reference: 'R1' intitule: 'Un concurrent vole des informations de R&D grâce à un canal d''exfiltration direct' gravite: 3 vraisemblance: 3).
				  (EbiosRMEssaiRisque reference: 'R2' intitule: 'Un concurrent vole des informations de R&D en exfiltrant celles détenues par le laboratoire' gravite: 3 vraisemblance: 2).
				  (EbiosRMEssaiRisque reference: 'R3' intitule: 'Un concurrent vole des informations de R&D grâce à un canal d''exfiltration via le prestataire informatique' gravite: 3 vraisemblance: 4).
				  (EbiosRMEssaiRisque reference: 'R4' intitule: 'Un hacktiviste provoque un arrêt de la production des vaccins en compromettant l''équipement de maintenance du fournisseur de matériel' gravite: 4 vraisemblance: 2).
				  (EbiosRMEssaiRisque reference: 'R5' intitule: 'Un hacktiviste perturbe la distribution de vaccins en modifiant leur étiquetage' gravite: 4 vraisemblance: 1) };
		  yourself
]

{ #category : 'accessing' }
EbiosRMEssaiTraitement >> risques [

	^ risques ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMEssaiTraitement >> risques: aCollection [

	risques := aCollection
]
