"
I am a row of the sheet of a residual risk (EbiosRMFicheRisque): a title, and a block that reads the content from a risk. With #ecrire:action:, the user can type it; #aide says what the guide expects there (v1.5, p. 78), in grey while it is empty. #partie: is the title of a part of the sheet, without content.
"
Class {
	#name : 'EbiosRMRubriqueFiche',
	#superclass : 'Object',
	#instVars : [
		'titre',
		'lecture',
		'ecriture',
		'action',
		'aide',
		'estPartie'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMRubriqueFiche class >> partie: unTitre [

	^ (self titre: unTitre lire: [ :r | '' ])
		  setPartie;
		  yourself
]

{ #category : 'instance creation' }
EbiosRMRubriqueFiche class >> titre: unTitre lire: unBloc [

	^ self new
		  setTitre: unTitre lire: unBloc;
		  yourself
]

{ #category : 'accessing' }
EbiosRMRubriqueFiche >> action [
	"The name of the action in the journal."

	^ action
]

{ #category : 'accessing' }
EbiosRMRubriqueFiche >> aide [

	^ aide ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMRubriqueFiche >> ecrire: unTexte dans: unRisque [

	ecriture value: unRisque value: unTexte
]

{ #category : 'accessing' }
EbiosRMRubriqueFiche >> ecrire: unBloc action: unLibelle aide: unTexte [
	"unBloc receives the risk and the text typed."

	ecriture := unBloc.
	action := unLibelle.
	aide := unTexte
]

{ #category : 'testing' }
EbiosRMRubriqueFiche >> estPartie [

	^ estPartie = true
]

{ #category : 'initialization' }
EbiosRMRubriqueFiche >> setPartie [

	estPartie := true
]

{ #category : 'testing' }
EbiosRMRubriqueFiche >> estModifiable [

	^ ecriture notNil
]

{ #category : 'accessing' }
EbiosRMRubriqueFiche >> lire: unRisque [

	^ unRisque ifNil: [ '' ] ifNotNil: [ lecture value: unRisque ]
]

{ #category : 'initialization' }
EbiosRMRubriqueFiche >> setTitre: unTitre lire: unBloc [

	titre := unTitre.
	lecture := unBloc
]

{ #category : 'accessing' }
EbiosRMRubriqueFiche >> titre [

	^ titre
]
