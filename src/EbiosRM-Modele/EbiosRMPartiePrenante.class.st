"
I am a stakeholder of the ecosystem of the object of the study (activity 3a, EXI_M3_04): a #libelle, my name, a #description, and a #categorie (EbiosRMCategoriePartiePrenante), or none.

My reference starts with the code of my category, as in the guide (v1.5, p. 47): C1, P3, F2; PP1 without a code. A change of category gives me the next reference of the new one (#categorie:dans:); the links to me hold the element, not its reference.
My evaluation (J35, EXI_M3_06 to EXI_M3_11): a level of each criterion of the study (#dependance, #penetration, #maturite, #confiance: EbiosRMNiveau of an EbiosRMCritere, or nil), a #justification, and a #dangerositeForcee, a number chosen by the user instead of the computation (EbiosRMEtude>>#dangerositeDe:), or nil. #critique tells that the user retained me as a critical stakeholder (EXI_M3_14, J36): the zone suggests it, the user decides (guide v1.5, p. 48). The residual level (J39, EXI_M3_24, EXI_M3_25): the target level of a criterion that the measures on the ecosystem should reach (#dependanceCible…, nil: unchanged; the guide, p. 54: « réduire la pénétration des fournisseurs de 3 à 2 »); the residual dangerousness is computed with the same formula (EbiosRMEtude>>#dangerositeResiduelleDe:).
"
Class {
	#name : 'EbiosRMPartiePrenante',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#categorie => EbiosRMAttribut',
		'#description => EbiosRMAttribut',
		'#dependance => EbiosRMAttribut',
		'#penetration => EbiosRMAttribut',
		'#maturite => EbiosRMAttribut',
		'#confiance => EbiosRMAttribut',
		'#justification => EbiosRMAttribut',
		'#dangerositeForcee => EbiosRMAttribut',
		'#critique => EbiosRMAttribut',
		'#dependanceCible => EbiosRMAttribut',
		'#penetrationCible => EbiosRMAttribut',
		'#maturiteCible => EbiosRMAttribut',
		'#confianceCible => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMPartiePrenante class >> activite [

	^ '3a'
]

{ #category : 'model' }
EbiosRMPartiePrenante class >> estFeminin [

	^ true
]

{ #category : 'instance creation' }
EbiosRMPartiePrenante class >> libelle: unNom categorie: uneCategorie [

	^ self new
		  libelle: unNom;
		  categorie: uneCategorie;
		  yourself
]

{ #category : 'model' }
EbiosRMPartiePrenante class >> nomType [

	^ 'partie prenante'
]

{ #category : 'model' }
EbiosRMPartiePrenante class >> prefixe [

	^ 'PP'
]

{ #category : 'accessing' }
EbiosRMPartiePrenante >> categorie [
	"Answer my category (EbiosRMCategoriePartiePrenante), or nil."

	^ categorie
]

{ #category : 'accessing' }
EbiosRMPartiePrenante >> categorie: uneCategorie [

	categorie := uneCategorie
]

{ #category : 'accessing' }
EbiosRMPartiePrenante >> categorie: uneCategorie dans: uneEtude [
	"Change my category, and take the next reference of its code when it changes my prefix."

	| avant |
	avant := self prefixeReference.
	categorie := uneCategorie.
	self prefixeReference = avant ifFalse: [ self reference: (uneEtude prochaineReference: self prefixeReference) ]
]

{ #category : 'accessing' }
EbiosRMPartiePrenante >> description [

	^ description ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMPartiePrenante >> description: aString [

	description := aString
]

{ #category : 'accessing' }
EbiosRMPartiePrenante >> nature [
	"Answer the nature of my category: « Externe », « Interne », or nil."

	^ categorie ifNotNil: [ :c | c nature ]
]

{ #category : 'references' }
EbiosRMPartiePrenante >> prefixeReference [
	"Answer the start of my references: the code of my category, else PP."

	^ (categorie isNil or: [ categorie code isEmpty ])
		  ifTrue: [ self class prefixe ]
		  ifFalse: [ categorie code ]
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> confiance [

	^ confiance
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> confiance: unNiveau [

	confiance := unNiveau
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> dangerositeForcee [
	"Answer the number chosen by the user instead of the computation, or nil."

	^ dangerositeForcee
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> dangerositeForcee: unNombre [

	dangerositeForcee := unNombre
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> dependance [

	^ dependance
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> dependance: unNiveau [

	dependance := unNiveau
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> estForcee [

	^ dangerositeForcee notNil
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> justification [

	^ justification ifNil: [ '' ]
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> justification: aString [

	justification := aString
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> maturite [

	^ maturite
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> maturite: unNiveau [

	maturite := unNiveau
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> niveauPour: unCritere [
	"Answer my level of unCritere (EbiosRMCritere), or nil."

	^ self perform: unCritere code asSymbol
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> niveau: unNiveau pour: unCritere [

	self perform: (unCritere code , ':') asSymbol with: unNiveau
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> penetration [

	^ penetration
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> penetration: unNiveau [

	penetration := unNiveau
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> basculerCritique [
	"Retain me as critical, or no longer."

	self critique: self estCritique not
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> critique [
	"Answer true when the user retained me as critical, else nil: the file keeps only the stakeholders retained."

	^ critique
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> critique: aBoolean [

	critique := aBoolean == true
		            ifTrue: [ true ]
		            ifFalse: [ nil ]
]

{ #category : 'evaluation' }
EbiosRMPartiePrenante >> estCritique [

	^ critique == true
]

{ #category : 'residual' }
EbiosRMPartiePrenante >> aDesCibles [
	"Answer whether a target level is set for at least one criterion."

	^ dependanceCible notNil or: [ penetrationCible notNil or: [ maturiteCible notNil or: [ confianceCible notNil ] ] ]
]

{ #category : 'residual' }
EbiosRMPartiePrenante >> cible: unNiveau pour: unCritere [
	"Set the target level of unCritere; nil, or the initial level, means unchanged."

	| niveau |
	niveau := unNiveau == (self niveauPour: unCritere)
		          ifTrue: [ nil ]
		          ifFalse: [ unNiveau ].
	self perform: (unCritere code , 'Cible:') asSymbol with: niveau
]

{ #category : 'residual' }
EbiosRMPartiePrenante >> ciblePour: unCritere [
	"Answer the target level of unCritere, or nil when it is unchanged."

	^ self perform: (unCritere code , 'Cible') asSymbol
]

{ #category : 'residual' }
EbiosRMPartiePrenante >> confianceCible [

	^ confianceCible
]

{ #category : 'residual' }
EbiosRMPartiePrenante >> confianceCible: unNiveau [

	confianceCible := unNiveau
]

{ #category : 'residual' }
EbiosRMPartiePrenante >> dependanceCible [

	^ dependanceCible
]

{ #category : 'residual' }
EbiosRMPartiePrenante >> dependanceCible: unNiveau [

	dependanceCible := unNiveau
]

{ #category : 'residual' }
EbiosRMPartiePrenante >> maturiteCible [

	^ maturiteCible
]

{ #category : 'residual' }
EbiosRMPartiePrenante >> maturiteCible: unNiveau [

	maturiteCible := unNiveau
]

{ #category : 'residual' }
EbiosRMPartiePrenante >> niveauResiduelPour: unCritere [
	"Answer the target level of unCritere, else its initial level."

	^ (self ciblePour: unCritere) ifNil: [ self niveauPour: unCritere ]
]

{ #category : 'residual' }
EbiosRMPartiePrenante >> penetrationCible [

	^ penetrationCible
]

{ #category : 'residual' }
EbiosRMPartiePrenante >> penetrationCible: unNiveau [

	penetrationCible := unNiveau
]

