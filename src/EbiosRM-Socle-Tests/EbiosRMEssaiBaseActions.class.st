"
I am a trial base of elementary actions (EbiosRMEssaiAction), used to try the import engine before the real bases exist (J41).

#modeleImport reads the columns of the table of the actions exported by the trial screen of J23: Action élémentaire, Phase, Pr, Diff; the cumulated values are computed, so not imported.
"
Class {
	#name : 'EbiosRMEssaiBaseActions',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#actions => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'model' }
EbiosRMEssaiBaseActions class >> composants [

	^ #( #actions )
]

{ #category : 'examples' }
EbiosRMEssaiBaseActions class >> exemple [
	"Three actions of method sheet 8: one with another probability, one written in lower case, one absent from the export of phase « Rentrer »."

	| base |
	base := self new.
	base actions: {
			((EbiosRMEssaiAction intitule: 'Reconnaissance externe sources ouvertes' phase: 1)
				 probabilite: 3;
				 difficulte: 1;
				 yourself).
			((EbiosRMEssaiAction intitule: 'Intrusion via un canal d''accès préexistant' phase: 2)
				 probabilite: 3;
				 difficulte: 1;
				 yourself).
			((EbiosRMEssaiAction intitule: 'intrusion via mail de hameçonnage sur service RH' phase: 2)
				 probabilite: 4;
				 difficulte: 1;
				 yourself) }.
	EbiosRMJournal sur: base.
	^ base
]

{ #category : 'accessing' }
EbiosRMEssaiBaseActions class >> phases [

	^ #( 'Connaître' 'Rentrer' 'Trouver' 'Exploiter' )
]

{ #category : 'accessing' }
EbiosRMEssaiBaseActions >> actions [

	^ actions ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMEssaiBaseActions >> actions: desActions [

	actions := desActions
]

{ #category : 'import' }
EbiosRMEssaiBaseActions >> modeleImport [

	| modele phases |
	phases := self class phases.
	modele := EbiosRMModeleImport titre: 'Importer des actions élémentaires' racine: self.
	modele colonne: (EbiosRMColonneImport
			 nom: 'Action élémentaire'
			 regle: EbiosRMRegleSaisie texte obligatoire
			 lire: [ :a | a intitule ]
			 ecrire: [ :a :v | a intitule: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Phase'
			 regle: (EbiosRMRegleSaisie parmi: phases) obligatoire
			 lire: [ :a | a phase ifNotNil: [ :i | phases at: i ] ]
			 ecrire: [ :a :v | a phase: (phases indexOf: v) ]).
	(modele colonne: (EbiosRMColonneImport
			  nom: 'Pr'
			  regle: (EbiosRMRegleSaisie entierDe: 1 a: 4)
			  lire: [ :a | a probabilite ]
			  ecrire: [ :a :v | a probabilite: v ])) synonymes: #( 'Probabilité' 'Probabilité de succès' ).
	(modele colonne: (EbiosRMColonneImport
			  nom: 'Diff'
			  regle: (EbiosRMRegleSaisie entierDe: 0 a: 4)
			  lire: [ :a | a difficulte ]
			  ecrire: [ :a :v | a difficulte: v ])) synonymes: #( 'Difficulté' 'Difficulté technique' ).
	modele cle: 'Action élémentaire'.
	modele ignorer: #( 'Pr cumulée' 'Diff cumulée' ).
	modele
		existants: [ self actions ]
		creer: [ EbiosRMEssaiAction new ]
		ajouter: [ :a | self ajouter: a dans: #actions ].
	^ modele
]
