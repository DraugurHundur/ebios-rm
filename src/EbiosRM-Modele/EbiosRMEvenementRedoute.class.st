"
I am a feared event (activity 1c, EXI_M1_09 to EXI_M1_15): what the study fears for a business asset. My #libelle says it (« Fuite des informations d'études et recherches de l'entreprise »).

- #valeurMetier: the business asset concerned. I am deleted with it. I may have none, to bring in non-intentional risks (EXI_M1_15): their likelihood will be estimated in express mode (workshop 4);
- #impacts: texts, usually among #typesImpacts (the impacts of the example of the guide, p. 27), others allowed;
- #gravite: a level of the severity scale of the study (EbiosRMNiveau), or nil while it is not assessed;
- #justification: why these impacts and this severity (EXI_M1_14).
"
Class {
	#name : 'EbiosRMEvenementRedoute',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#valeurMetier => EbiosRMAttribut',
		'#impacts => EbiosRMAttribut',
		'#gravite => EbiosRMAttribut',
		'#justification => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMEvenementRedoute class >> activite [

	^ '1c'
]

{ #category : 'instance creation' }
EbiosRMEvenementRedoute class >> libelle: unTexte valeurMetier: uneValeur [

	^ self new
		  libelle: unTexte;
		  valeurMetier: uneValeur;
		  yourself
]

{ #category : 'model' }
EbiosRMEvenementRedoute class >> nomType [

	^ 'événement redouté'
]

{ #category : 'model' }
EbiosRMEvenementRedoute class >> prefixe [

	^ 'ER'
]

{ #category : 'model' }
EbiosRMEvenementRedoute class >> suppressionAvecCible [

	^ #( #valeurMetier )
]

{ #category : 'model' }
EbiosRMEvenementRedoute class >> typesImpacts [
	"The impacts named in the example of the guide (p. 27), offered when typing; any other text is allowed."

	^ #( 'Impacts sur les missions et services de l''organisme' 'Impacts sur la sécurité ou la santé des personnes' 'Impacts sur l''image et la confiance'
	     'Impacts juridiques' 'Impacts financiers' 'Impacts sur la gouvernance de l''organisme' 'Impacts sur les coûts de développement' )
]

{ #category : 'accessing' }
EbiosRMEvenementRedoute >> gravite [
	"Answer a level of the severity scale, or nil."

	^ gravite
]

{ #category : 'accessing' }
EbiosRMEvenementRedoute >> gravite: unNiveau [

	gravite := unNiveau
]

{ #category : 'accessing' }
EbiosRMEvenementRedoute >> impacts [

	^ impacts ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMEvenementRedoute >> impacts: desTextes [

	impacts := desTextes
]

{ #category : 'accessing' }
EbiosRMEvenementRedoute >> justification [

	^ justification ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMEvenementRedoute >> justification: aString [

	justification := aString
]

{ #category : 'accessing' }
EbiosRMEvenementRedoute >> valeurMetier [
	"Answer the business asset concerned, or nil (EXI_M1_15)."

	^ valeurMetier
]

{ #category : 'accessing' }
EbiosRMEvenementRedoute >> valeurMetier: uneValeur [

	valeurMetier := uneValeur
]
