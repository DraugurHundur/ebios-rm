"
I edit the grids that rate the operational scenarios (EXI_M4_12, J44): the likelihood scale of the study, the probability of success and the technical difficulty (EbiosRMGrilleCotation), as EbiosRMEditeurEchelles does for the scales, with the threshold of each level.

#modeleImport imports the levels of the grid shown (EXI_M4_13): a row whose « Niveau » is known (« Pr3 ») updates that level, the next free one adds a level at the top.
"
Class {
	#name : 'EbiosRMEditeurGrilles',
	#superclass : 'EbiosRMEditeurEchelles',
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'exporting' }
EbiosRMEditeurGrilles >> contenusExport [

	^ self echelles collect: [ :echelle |
		  EbiosRMContenuTableau
			  titre: 'Grille de cotation « ' , echelle nom , ' »'
			  entetes: #( 'Niveau' 'Intitulé' 'Description' 'Seuil (%)' )
			  lignes: (echelle niveaux collect: [ :n | { n texte. n libelle. n description. (EbiosRMRegleSaisie texteDeNombre: n seuil) } ]) ]
]

{ #category : 'accessing' }
EbiosRMEditeurGrilles >> echelles [

	"Those of the current method (annexe A 9, J56): the likelihood alone with the express method, the probability too with the standard one, all with the advanced one."

	| methode |
	methode := etude methodeVraisemblance.
	^ ((etude echelleDe: 'vraisemblance') ifNil: [ #(  ) ] ifNotNil: [ :e | { e } ]) , (etude grillesCotation select: [ :g |
		   methode = 'avancee' or: [ methode = 'standard' and: [ g code = 'probabilite' ] ] ])
]

{ #category : 'initialization' }
EbiosRMEditeurGrilles >> initializePresenters [

	super initializePresenters.
	tableau addColumn: ((EbiosRMColonne title: 'Seuil (%)' evaluated: [ :n | n seuil ])
			 formatted: [ :seuil | EbiosRMRegleSaisie texteDeNombre: seuil ];
			 width: 85;
			 beEditable;
			 regle: (EbiosRMRegleSaisie decimalDe: 0 a: 100);
			 onAcceptEdition: [ :niveau :nombre |
				 nombre = niveau seuil ifFalse: [ self modifier: niveau par: 'Changer le seuil du niveau' pendant: [ niveau seuil: nombre ] ] ];
			 yourself)
]

{ #category : 'accessing' }
EbiosRMEditeurGrilles >> libelleChoix [

	^ 'Grille'
]

{ #category : 'importing' }
EbiosRMEditeurGrilles >> modeleImport [
	"The levels of the grid shown, or nil without grid. A level is recognised by its code: its rank in the grid."

	| echelle modele codes |
	echelle := self echelle ifNil: [ ^ nil ].
	modele := EbiosRMModeleImport titre: 'Importer la grille « ' , echelle nom , ' »' racine: etude.
	codes := IdentityDictionary new.
	modele colonne: (EbiosRMColonneImport
			 nom: 'Niveau'
			 regle: self regleCode
			 lire: [ :n | codes at: n ifAbsent: [ n texte ] ]
			 ecrire: [ :n :code | codes at: n put: code ]).
	modele colonne: (EbiosRMColonneImport nom: 'Intitulé' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :n | n libelle ] ecrire: [ :n :v | n libelle: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :n | n description ] ecrire: [ :n :v | n description: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Seuil (%)' regle: (EbiosRMRegleSaisie decimalDe: 0 a: 100) lire: [ :n | n seuil ] ecrire: [ :n :v | n seuil: v ]).
	modele cle: 'Niveau'.
	modele
		existants: [ echelle niveaux ]
		creer: [ EbiosRMNiveau new ]
		ajouter: [ :n |
			n setEchelle: echelle.
			echelle ajouter: n dans: #niveaux ].
	^ modele
]

{ #category : 'importing' }
EbiosRMEditeurGrilles >> regleCode [
	"« Pr3 » for the grid Pr: its prefix, then a rank. A rank further than the next free one would silently become another."

	| echelle |
	echelle := self echelle.
	^ (EbiosRMRegleSaisie new
		   setAnalyse: [ :texte |
			   | cle prefixe rang |
			   cle := EbiosRMCleTexte de: texte trimBoth.
			   prefixe := EbiosRMCleTexte de: echelle prefixe.
			   rang := (cle beginsWith: prefixe) ifTrue: [ cle allButFirst: prefixe size ] ifFalse: [ '' ].
			   (rang notEmpty and: [ (rang allSatisfy: [ :c | c isDigit ]) and: [ rang asNumber between: 1 and: echelle niveaux size + 1 ] ]) ifFalse: [
				   EbiosRMSaisieInvalide signal: 'Niveau attendu : ' , echelle prefixe , '1 à ' , echelle prefixe , (echelle niveaux size + 1) printString , ' (le dernier ajoute un niveau).' ].
			   echelle prefixe , rang asNumber printString ]
		   affichage: [ :code | code ]
		   modele: echelle prefixe , '1'
		   vide: nil)
		  obligatoire;
		  yourself
]
