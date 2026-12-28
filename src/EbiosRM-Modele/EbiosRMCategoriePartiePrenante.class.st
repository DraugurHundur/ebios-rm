"
I am a category of stakeholders (activity 3a, EXI_M3_01 to EXI_M3_03): « Clients », « Prestataires »… A new study takes those of its knowledge base (EbiosRMBaseConnaissances), external then internal.

#nature is « Externe » or « Interne » (the fiche advises distinct maps for each). #code starts the references of my stakeholders: « C » gives C1, C2… as in the example of the guide (v1.5, p. 47); without a code, they are PP1, PP2…
"
Class {
	#name : 'EbiosRMCategoriePartiePrenante',
	#superclass : 'EbiosRMCategorie',
	#instVars : [
		'#nature => EbiosRMAttribut',
		'#code => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMCategoriePartiePrenante class >> activite [

	^ '3a'
]

{ #category : 'instance creation' }
EbiosRMCategoriePartiePrenante class >> libelle: unNom description: uneDescription nature: uneNature code: unCode [

	^ (self libelle: unNom description: uneDescription)
		  nature: uneNature;
		  code: unCode;
		  yourself
]

{ #category : 'accessing' }
EbiosRMCategoriePartiePrenante class >> natures [

	^ #( 'Externe' 'Interne' )
]

{ #category : 'model' }
EbiosRMCategoriePartiePrenante class >> nomType [

	^ 'catégorie de parties prenantes'
]

{ #category : 'accessing' }
EbiosRMCategoriePartiePrenante >> code [
	"Answer the start of the references of my stakeholders, maybe empty."

	^ code ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMCategoriePartiePrenante >> code: aString [

	code := aString
]

{ #category : 'accessing' }
EbiosRMCategoriePartiePrenante >> nature [
	"Answer « Externe », « Interne », or nil."

	^ nature
]

{ #category : 'accessing' }
EbiosRMCategoriePartiePrenante >> nature: aString [

	nature := aString
]
