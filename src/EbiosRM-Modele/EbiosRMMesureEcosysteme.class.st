"
I am a security measure on the ecosystem (activity 3c, EXI_M3_24, EXI_M3_28, J39): a name (#libelle), a #description, the stakeholder I apply to (#partiePrenante, EbiosRMPartiePrenante) and the attack paths I act upon (#chemins, EbiosRMCheminAttaque), as in the table of the guide (v1.5, p. 54).

The effect of a measure on the dangerousness is the target level of a criterion of its stakeholder (EbiosRMPartiePrenante>>#cible:pour:): « Diminuer la pénétration des laboratoires (3 → 2) ». The guide warns (p. 53, note 26) that only a measure applied before the rest of the analysis may lower the dangerousness.
"
Class {
	#name : 'EbiosRMMesureEcosysteme',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#partiePrenante => EbiosRMAttribut',
		'#chemins => EbiosRMAttribut',
		'#description => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMMesureEcosysteme class >> activite [

	^ '3c'
]

{ #category : 'model' }
EbiosRMMesureEcosysteme class >> estFeminin [

	^ true
]

{ #category : 'instance creation' }
EbiosRMMesureEcosysteme class >> libelle: unLibelle partiePrenante: unePartie [

	^ self new
		  libelle: unLibelle;
		  partiePrenante: unePartie;
		  yourself
]

{ #category : 'model' }
EbiosRMMesureEcosysteme class >> nomType [

	^ 'mesure de sécurité sur l''écosystème'
]

{ #category : 'model' }
EbiosRMMesureEcosysteme class >> prefixe [

	^ 'ME'
]

{ #category : 'accessing' }
EbiosRMMesureEcosysteme >> chemins [

	^ chemins ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMMesureEcosysteme >> chemins: desChemins [

	chemins := desChemins asArray
]

{ #category : 'accessing' }
EbiosRMMesureEcosysteme >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMMesureEcosysteme >> description: aString [

	description := aString
]

{ #category : 'accessing' }
EbiosRMMesureEcosysteme >> partiePrenante [

	^ partiePrenante
]

{ #category : 'accessing' }
EbiosRMMesureEcosysteme >> partiePrenante: unePartie [

	partiePrenante := unePartie
]
