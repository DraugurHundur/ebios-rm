"
I am the page of activity 2.b, « Évaluer les couples SR/OV » (EXI_M2_04 to EXI_M2_07): one filterable list of the couples (EbiosRMListe), as the table of the guide v1.5 (p. 39).

For each couple, the user types the motivation, the resources and the activity of the risk origin (« Faible », « Modérée », « Significative », « Importante »; « sig » is enough), and the justification of the assessment (EXI_M2_06). The relevance is computed from motivation and resources with the grid of the fiche méthode n° 4 (EbiosRMCouple class>>#grille); the user may choose another one, shown in bold (EXI_M2_05); emptying the cell gives the computation back. The levels sort in their order, not alphabetically.

« Exporter la page… » writes the table of the guide, with the justifications (EXI_M2_07). The couples themselves are entered in activity 2a.
"
Class {
	#name : 'EbiosRMPageEvaluation',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'liste',
		'aide'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageEvaluation class >> activite [

	^ '2b'
]

{ #category : 'private' }
EbiosRMPageEvaluation class >> rang: unNiveau dans: desNiveaux [
	"The rank of unNiveau, for sorting; nil without level."

	| rang |
	rang := desNiveaux indexOf: unNiveau.
	^ rang = 0
		  ifTrue: [ nil ]
		  ifFalse: [ rang ]
]

{ #category : 'accessing' }
EbiosRMPageEvaluation >> aide [

	^ aide
]

{ #category : 'private' }
EbiosRMPageEvaluation >> colonne: unTitre lire: unBlocLecture niveaux: desNiveaux largeur: uneLargeur action: unLibelle ecrire: unBlocEcriture [
	"A level among desNiveaux, typed as a word or its start; sorted by its rank. unBlocEcriture receives the row and the level, inside an action, only when it changes."

	| colonne regle |
	regle := EbiosRMRegleSaisie parmi: desNiveaux.
	colonne := EbiosRMColonne title: unTitre evaluated: [ :c | self class rang: (unBlocLecture value: c) dans: desNiveaux ].
	colonne
		formatted: [ :rang | rang ifNil: [ '' ] ifNotNil: [ desNiveaux at: rang ] ];
		width: uneLargeur;
		beEditable;
		regle: regle;
		onAcceptEdition: [ :c :niveau |
			niveau = (unBlocLecture value: c) ifFalse: [ self executer: unLibelle pendant: [ unBlocEcriture value: c value: niveau ] ] ].
	^ colonne
]

{ #category : 'initialization' }
EbiosRMPageEvaluation >> connectPresenters [

	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageEvaluation >> contenusExport [
	"The table of the guide (p. 39), with the justification of each assessment (EXI_M2_06, 07); a chosen relevance is marked."

	^ { (EbiosRMContenuTableau
		   titre: 'Évaluation des couples SR/OV'
		   entetes: #( 'Couple' 'Source de risque' 'Objectif visé' 'Motivation' 'Ressources' 'Activité' 'Pertinence' 'Justification' )
		   lignes: (self etude couples collect: [ :c |
				    {
					    c designationCourte.
					    (EbiosRMPageSources texteDeSource: c source).
					    c libelle.
					    (c motivation ifNil: [ '' ]).
					    (c ressources ifNil: [ '' ]).
					    (c activite ifNil: [ '' ]).
					    (self texteExportDe: c).
					    c justification } ])) }
]

{ #category : 'layout' }
EbiosRMPageEvaluation >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: aide expand: false;
		  add: liste;
		  yourself
]

{ #category : 'initialization' }
EbiosRMPageEvaluation >> initializePresenters [

	| niveaux |
	niveaux := EbiosRMCouple niveaux.
	aide := self newLabel
		        label: 'Pertinence calculée : motivation × ressources (fiche méthode n° 4). En gras : choisie ; vider la cellule rend le calcul.';
		        yourself.
	liste := self instantiate: EbiosRMListe.
	liste
		ajouterColonne: ((EbiosRMColonne title: 'Couple' evaluated: [ :c | c designationCourte ]) width: 85; yourself);
		ajouterColonne: ((EbiosRMColonne title: 'Source de risque' evaluated: [ :c | EbiosRMPageSources texteDeSource: c source ]) width: 150; yourself)
		filtrable: true;
		ajouterColonne: (EbiosRMColonne title: 'Objectif visé' evaluated: [ :c | c libelle ]);
		ajouterColonne: (self
				 colonne: 'Motivation'
				 lire: [ :c | c motivation ]
				 niveaux: niveaux
				 largeur: 105
				 action: 'Coter la motivation'
				 ecrire: [ :c :n | c motivation: n ])
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Ressources'
				 lire: [ :c | c ressources ]
				 niveaux: niveaux
				 largeur: 105
				 action: 'Coter les ressources'
				 ecrire: [ :c :n | c ressources: n ])
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Activité'
				 lire: [ :c | c activite ]
				 niveaux: niveaux
				 largeur: 105
				 action: 'Coter l''activité'
				 ecrire: [ :c :n | c activite: n ])
		filtrable: true;
		ajouterColonne: ((self
				  colonne: 'Pertinence'
				  lire: [ :c | c pertinence ]
				  niveaux: EbiosRMCouple pertinences
				  largeur: 95
				  action: 'Choisir la pertinence'
				  ecrire: [ :c :n | c choisirPertinence: n ])
				 displayBold: [ :c | c estForce ];
				 indication: 'À coter';
				 yourself)
		filtrable: true;
		ajouterColonne: ((EbiosRMColonne title: 'Justification' evaluated: [ :c | c justification ])
				 beEditable;
				 regle: EbiosRMRegleSaisie texte;
				 onAcceptEdition: [ :c :texte |
					 texte = c justification ifFalse: [ self executer: 'Justifier la cotation' pendant: [ c justification: texte ] ] ];
				 yourself).
	liste cle: 'evaluation.couples' masqueesParDefaut: #( 'Source de risque' )
]

{ #category : 'accessing' }
EbiosRMPageEvaluation >> liste [

	^ liste
]

{ #category : 'actions' }
EbiosRMPageEvaluation >> rafraichir [

	liste elements: self etude couples
]

{ #category : 'private' }
EbiosRMPageEvaluation >> texteExportDe: unCouple [

	unCouple pertinence ifNil: [ ^ '' ].
	^ unCouple estForce
		  ifTrue: [ unCouple pertinence , ' (choisie)' ]
		  ifFalse: [ unCouple pertinence ]
]

{ #category : 'importing' }
EbiosRMPageEvaluation >> modeleImport [
	"The assessment of the couples of the study; the relevance is computed, unless the file says it was chosen."

	| modele niveaux |
	modele := self modeleImportCouples: 'Importer l''évaluation des couples SR/OV'.
	niveaux := EbiosRMRegleSaisie parmi: EbiosRMCouple niveaux.
	modele colonne: (EbiosRMColonneImport nom: 'Motivation' regle: niveaux lire: [ :c | c motivation ] ecrire: [ :c :v | c motivation: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Ressources' regle: niveaux lire: [ :c | c ressources ] ecrire: [ :c :v | c ressources: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Activité' regle: niveaux lire: [ :c | c activite ] ecrire: [ :c :v | c activite: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Pertinence'
			 regle: self reglePertinenceChoisie
			 lire: [ :c | c estForce ifTrue: [ c pertinence ] ifFalse: [ nil ] ]
			 ecrire: [ :c :v | v ifNotNil: [ c choisirPertinence: v ] ]).
	modele colonne: (EbiosRMColonneImport nom: 'Justification' regle: EbiosRMRegleSaisie texte lire: [ :c | c justification ] ecrire: [ :c :v | c justification: v ]).
	modele noter: 'La pertinence est calculée ; seule celle suivie de « (choisie) » est importée.'.
	^ modele
]

{ #category : 'importing' }
EbiosRMPageEvaluation >> reglePertinenceChoisie [
	"« Élevée (choisie) » gives « Élevée »; without this mark, nil: computed."

	| parmi |
	parmi := EbiosRMRegleSaisie parmi: EbiosRMCouple pertinences.
	^ EbiosRMRegleSaisie new
		  setAnalyse: [ :texte |
			  | valeur |
			  valeur := parmi analyser: (texte copyReplaceAll: '(choisie)' with: '') trimBoth.
			  (texte includesSubstring: '(choisie)') ifTrue: [ valeur ] ifFalse: [ nil ] ]
		  affichage: [ :valeur | valeur , ' (choisie)' ]
		  modele: ''
		  vide: nil
]
