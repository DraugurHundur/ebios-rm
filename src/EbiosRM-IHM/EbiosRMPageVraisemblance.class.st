"
I am the page of activity 4.b, « Évaluer la vraisemblance des scénarios opérationnels » (J44, EXI_M4_07 to EXI_M4_13, EXI_M4_15). At the top, the method of the fiche méthode n° 8 used for all the scenarios; it may change at any time: each method shows its own ratings and leaves the others in the study. Then seven tabs:

- « Cotation »: with the express method, every scenario followed by its operating modes, each with its likelihood (the modes are optional). With the standard one, the actions of the scenario chosen, with their probability of success; with the advanced one, their technical difficulty as well. Under the actions, what helps to rate the selected one: the elements of the base for its category.
- « Vraisemblance » (J45, EXI_M4_14, EXI_M4_16): for each scenario, its indices and its likelihood, computed (EbiosRMCalculVraisemblance) or forced; for the one selected, the likelihood to force with its justification, and its ways to the objective, each with its indices. With the advanced method, the computation is chosen at the top. A control tells what is missing or doubtful; « Retirer un niveau » applies the level less proposed for long chains (T46).
- « Points critiques » (J46, EXI_M4_17): for the scenario chosen, the operating mode of least effort and the most critical actions, in words and on the attack graph.
- « Synthèse », the last one (J47, EXI_M4_18): the table of the guide (v1.5, p. 67), the attack path of each operational scenario with its likelihood, and its severity, that of its strategic scenario (p. 65); with its operating modes if wished. Only the scenarios from a likelihood on may be shown, besides the filters of any list; the export follows, and says so.
- « Grilles »: the likelihood scale and the grids of the actions, with their thresholds (EbiosRMEditeurGrilles).
- « Croisement »: the likelihood of each probability (row) and difficulty (column), that of the fiche unless changed: in bold.
- « Aide à la cotation »: the knowledge base (EbiosRMElementCotation), that of EbiosRMBaseConnaissances in a new study; « Compléter la base » adds what is missing, by name, and the grids to a study saved before J44.

« Importer dans la page… » fills the grid shown or the knowledge base; the ratings are not imported.
"
Class {
	#name : 'EbiosRMPageVraisemblance',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'noteCroisement',
		'choixMethode',
		'onglets',
		'cotation',
		'methodeAffichee',
		'directes',
		'choixScenario',
		'cotesStandard',
		'cotesAvancees',
		'aide',
		'controle',
		'grilles',
		'elements',
		'ajouterElement',
		'retirerElement',
		'ajouterBase',
		'choixAlgorithme',
		'resultats',
		'titreResultat',
		'vraisemblance',
		'retirerNiveau',
		'voies',
		'controleCalcul',
		'croisement',
		'choixGraphe',
		'graphe',
		'textePoints',
		'voirTout',
		'voirLisible',
		'synthese',
		'seuil',
		'avecModes',
		'noteSynthese',
		'vraisemblancesModes'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageVraisemblance class >> activite [

	^ '4b'
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> aide [

	^ aide
]

{ #category : 'actions' }
EbiosRMPageVraisemblance >> ajouterBase [
	"Merge the elements of the knowledge base that help to rate, and the grids if the study has none; say what was added."

	^ self avecBaseChoisie: [ :base |
		  | ajoutes |
		  ajoutes := 0.
		  ((self etude elementsCotationManquantsDe: base) notEmpty or: [ self grillesManquent ]) ifTrue: [
			  self executer: 'Ajouter la base d''aide à la cotation' pendant: [
				  self etude ajouterGrillesCotationDe: base.
				  ajoutes := self etude ajouterElementsCotationDe: base ] ].
		  self direAjoutsDe: base nombre: ajoutes ]
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> ajouterBaseBouton [

	^ ajouterBase
]

{ #category : 'actions' }
EbiosRMPageVraisemblance >> ajouterElement [
	"Add an element with the theme and the categories of the selected one; edit its name."

	| element |
	element := EbiosRMElementCotation libelle: 'Nouvel élément' description: ''.
	elements tableau selectedItems ifNotEmpty: [ :choisis |
		element
			theme: choisis first theme;
			categories: choisis first categories ].
	self ajouter: element dans: #elementsCotation liste: elements colonne: 'Élément'
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> ajouterElementBouton [

	^ ajouterElement
]

{ #category : 'actions' }
EbiosRMPageVraisemblance >> changerMethode: unCode [

	self etude changerMethodeVraisemblance: unCode
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> choixMethode [

	^ choixMethode
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> choixScenario [

	^ choixScenario
]

{ #category : 'initialization' }
EbiosRMPageVraisemblance >> connectPresenters [

	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageVraisemblance >> contenusExport [
	"The summary as shown, the ratings of the current method, the likelihoods, the grids, the knowledge base."

	^ { self contenuSynthese. self contenuCotation } , self contenusVraisemblance , self contenusPointsCritiques , (grilles contenusExport , self contenuCroisement do: [ :c | c enAnnexe ]) , { (EbiosRMContenuTableau
		   titre: 'Aide à la cotation des actions élémentaires'
		   entetes: #( 'Thème' 'Élément' 'Catégories d''actions' 'Description' )
		   lignes: (self etude elementsCotation collect: [ :e | { e theme. e libelle. (self texteCategories: e categories). e description } ])) enAnnexe }
]

{ #category : 'exporting' }
EbiosRMPageVraisemblance >> contenuCotation [

	| methode titre avancee |
	methode := self etude methodeVraisemblance.
	titre := 'Cotation – méthode ' , (methode = 'avancee' ifTrue: [ 'avancée' ] ifFalse: [ methode ]).
	methode = 'expresse' ifTrue: [
		^ EbiosRMContenuTableau
			  titre: titre
			  entetes: #( 'Scénario' 'Mode opératoire' 'Vraisemblance' )
			  lignes: (self lignesDirectes collect: [ :x |
					   | scenario |
					   scenario := self scenarioDe: x.
					   {
						   scenario reference , ' ' , (scenario libelle ifNil: [ '' ]).
						   (x == scenario ifTrue: [ '' ] ifFalse: [ (scenario numeroDe: x) printString , '. ' , (x libelle ifNil: [ '' ]) ]).
						   (self texteDeNiveau: x vraisemblanceDirecte) } ]) ].
	avancee := methode = 'avancee'.
	^ EbiosRMContenuTableau
		  titre: titre
		  entetes: #( 'Scénario' 'N°' 'Action' 'Bien support' 'Probabilité de succès' ) , (avancee ifTrue: [ #( 'Difficulté technique' ) ] ifFalse: [ #(  ) ])
		  lignes: (self etude scenariosOperationnels flatCollect: [ :s |
				   s actions collect: [ :a |
					   {
						   s reference.
						   (s numeroDe: a) printString.
						   (a libelle ifNil: [ '' ]).
						   (EbiosRMPageScenarios texteDeLien: a bienSupport).
						   (self texteDeNiveau: a probabilite) } , (avancee ifTrue: [ { (self texteDeNiveau: a difficulte) } ] ifFalse: [ #(  ) ]) ] ])
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> controle [

	^ controle
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> cotes [
	"Answer the table of the actions of the current method."

	^ self etude methodeVraisemblance = 'avancee'
		  ifTrue: [ cotesAvancees ]
		  ifFalse: [ cotesStandard ]
]

{ #category : 'layout' }
EbiosRMPageVraisemblance >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   vAlignCenter;
				   add: 'Méthode' expand: false;
				   add: choixMethode width: 400;
				   add: (self newLabel label: 'En changer ne perd aucune cote.'; yourself);
				   yourself)
		  expand: false;
		  add: onglets;
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> directes [
	"Answer the table of the express method."

	^ directes
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> elements [

	^ elements
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> grilles [

	^ grilles
]

{ #category : 'testing' }
EbiosRMPageVraisemblance >> grillesManquent [

	^ (self etude grilleCotation: 'probabilite') isNil or: [ (self etude grilleCotation: 'difficulte') isNil ]
]

{ #category : 'initialization' }
EbiosRMPageVraisemblance >> initializeCotation [

	| etude |
	etude := self etude.
	directes := self instantiate: EbiosRMTableau.
	directes
		addColumn: (self colonne: 'Réf.' texte: [ :x | (self estScenario: x) ifTrue: [ x reference ] ifFalse: [ ((self scenarioDe: x) numeroDe: x) printString ] ] largeur: 50);
		addColumn: ((self colonne: 'Scénario opérationnel ou mode opératoire' texte: [ :x | ((self estScenario: x) ifTrue: [ '' ] ifFalse: [ 'Mode opératoire : ' ]) , (x libelle ifNil: [ '' ]) ] largeur: 270)
				 displayBold: [ :x | self estScenario: x ];
				 yourself);
		addColumn: (self
				 colonneCote: 'Vraisemblance'
				 lire: [ :x | x vraisemblanceDirecte ]
				 niveaux: [ (etude echelleDe: 'vraisemblance') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ]
				 largeur: 170
				 action: 'Coter la vraisemblance'
				 faire: [ :x :n | x vraisemblanceDirecte: n ]);
		addColumn: (self colonne: 'Description' texte: [ :x | x description ] largeur: nil).
	choixScenario := self instantiate: EbiosRMSelecteur.
	choixScenario libelle: [ :s | EbiosRMPageScenarios texteDeLien: s ].
	choixScenario whenChoixDo: [ :s | self rafraichirCotes ].
	cotesStandard := self tableauCotes: false.
	cotesAvancees := self tableauCotes: true.
	aide := self newText
		        beNotEditable;
		        yourself.
	controle := self newLabel.
	cotation := self newPresenter
]

{ #category : 'initialization' }
EbiosRMPageVraisemblance >> initializeElements [

	| etude |
	etude := self etude.
	elements := self instantiate: EbiosRMListe.
	elements
		ajouterColonne: (self colonne: 'Thème' texte: [ :e | e theme ] largeur: 150 regle: EbiosRMRegleSaisie texte action: 'Changer le thème de l''élément' faire: [ :e :v | e theme: v ])
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Élément'
				 texte: [ :e | e libelle ifNil: [ '' ] ]
				 largeur: 200
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer l''élément d''aide à la cotation'
				 faire: [ :e :v | e libelle: v ]);
		ajouterColonne: ((self
				  colonne: 'Catégories d''actions'
				  texte: [ :e | self texteCategories: e categories ]
				  largeur: 220
				  regle: self regleCategories
				  action: 'Changer les catégories de l''élément'
				  faire: [ :e :v | e categories: v ])
				 valeursFiltre: [ :e | e categories collect: [ :c | c libelle ifNil: [ '' ] ] ];
				 yourself)
		filtrable: true;
		ajouterColonne: (self colonne: 'Description' texte: [ :e | e description ] largeur: nil regle: EbiosRMRegleSaisie texte action: 'Décrire l''élément' faire: [ :e :v | e description: v ]).
	elements cle: 'vraisemblance.elements'.
	elements whenSupprimerDo: [ :desElements | self retirer: desElements ].
	elements whenSelectionDo: [ :e | self rafraichirBoutons ].
	ajouterElement := self newButton
		                  label: 'Ajouter un élément';
		                  help: 'Avec le thème et les catégories de l''élément choisi.';
		                  action: [ self ajouterElement ];
		                  yourself.
	retirerElement := self newButton
		                  label: 'Retirer…';
		                  action: [ self retirer: elements tableau selectedItems ];
		                  yourself.
	ajouterBase := self newButton
		               label: 'Compléter la base';
		               help: 'Ajoute les éléments qui manquent, par leur nom ; ceux qui sont déjà là sont gardés tels quels. La base se choisit dans « Options ».';
		               action: [ self ajouterBase ];
		               yourself
]

{ #category : 'initialization' }
EbiosRMPageVraisemblance >> initializePresenters [

	choixMethode := self instantiate: EbiosRMSelecteur.
	choixMethode
		libelle: [ :paire | paire value ];
		valeurs: EbiosRMEtude methodesVraisemblance;
		whenChoixDo: [ :paire | paire ifNotNil: [ self changerMethode: paire key ] ].
	self initializeCotation.
	self initializeVraisemblance.
	self initializePointsCritiques.
	self initializeSynthese.
	croisement := self instantiate: EbiosRMTableau.
	noteCroisement := self newLabel.
	self initializeElements.
	grilles := self instantiate: EbiosRMEditeurGrilles on: self etude.
	onglets := self newNotebook.
	{
		('Cotation' -> [ self pageCotation ]).
		('Vraisemblance' -> [ self pageVraisemblance ]).
		('Points critiques' -> [ self pagePointsCritiques ]).
		('Grilles' -> [ grilles ]).
		('Croisement' -> [ self pageCroisement ]).
		('Aide à la cotation' -> [ self pageElements ]).
		('Synthèse' -> [ self pageSynthese ]) } do: [ :paire | onglets addPageTitle: paire key provider: paire value ].
	self clavierSuitOnglets: onglets
]

{ #category : 'testing' }
EbiosRMPageVraisemblance >> estScenario: unObjet [

	^ unObjet isKindOf: EbiosRMScenarioOperationnel
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> lignesDirectes [
	"Each scenario, then its operating modes."

	^ self etude scenariosOperationnels flatCollect: [ :s | { s } , s modes ]
]

{ #category : 'importing' }
EbiosRMPageVraisemblance >> modeleImport [
	"What the current tab shows; the ratings from any other tab, and before the first display."

	| titre |
	titre := onglets selectedPage ifNotNil: [ :page | page title ].
	titre = 'Grilles' ifTrue: [ ^ grilles modeleImport ].
	titre = 'Aide à la cotation' ifTrue: [ ^ self modeleImportElements ].
	^ self modeleImportReponse
]

{ #category : 'importing' }
EbiosRMPageVraisemblance >> modeleImportReponse [

	^ self importsParmi: (self etude methodeVraisemblance = 'expresse'
			   ifTrue: [ { self modeleImportDirectes. self modeleImportCotes } ]
			   ifFalse: [ { self modeleImportCotes. self modeleImportDirectes } ])
]

{ #category : 'importing' }
EbiosRMPageVraisemblance >> modeleImportElements [

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des éléments d''aide à la cotation' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Thème' regle: EbiosRMRegleSaisie texte lire: [ :e | e theme ] ecrire: [ :e :v | e theme: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Élément' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :e | e libelle ] ecrire: [ :e :v | e libelle: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Catégories d''actions' regle: self regleCategories lire: [ :e | e categories ] ecrire: [ :e :v | e categories: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :e | e description ] ecrire: [ :e :v | e description: v ]).
	modele cle: 'Élément'.
	modele
		existants: [ etude elementsCotation ]
		creer: [ EbiosRMElementCotation new ]
		ajouter: [ :e | etude ajouter: e dans: #elementsCotation ].
	^ modele
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> onglets [

	^ onglets
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> dispositionCotation [
	"The layout of the first tab for the current method."

	self etude methodeVraisemblance = 'expresse' ifTrue: [
		^ SpBoxLayout newTopToBottom
			  spacing: 6;
			  add: (self newLabel
					   label: 'La vraisemblance de chaque scénario, donnée directement. Coter aussi ses modes opératoires est facultatif.';
					   yourself)
			  expand: false;
			  add: directes;
			  add: controle expand: false;
			  yourself ].
	^ SpBoxLayout newTopToBottom
		  spacing: 6;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   vAlignCenter;
				   add: 'Scénario opérationnel' expand: false;
				   add: choixScenario width: 500;
				   yourself)
		  expand: false;
		  add: self cotes;
		  add: controle expand: false;
		  add: aide height: 190;
		  yourself
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> pageElements [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    add: ajouterElement width: 170;
						    add: retirerElement width: 100;
						    add: ajouterBase width: 220;
						    yourself)
				   expand: false;
				   add: elements;
				   yourself);
		  yourself
]

{ #category : 'actions' }
EbiosRMPageVraisemblance >> rafraichir [

	| methode tous choisi |
	methode := self etude methodeVraisemblance.
	choixMethode choix: (EbiosRMEtude methodesVraisemblance detect: [ :paire | paire key = methode ]).
	methode = methodeAffichee ifFalse: [
		methodeAffichee := methode.
		cotation layout: self dispositionCotation ].
	tous := self etude scenariosOperationnels.
	choisi := choixScenario choix.
	choixScenario valeurs: tous.
	(tous identityIncludes: choisi) ifFalse: [ choixScenario choix: (tous ifEmpty: [ nil ] ifNotEmpty: [ tous first ]) ].
	self garderSelection: directes pendant: [ directes items: self lignesDirectes ].
	self rafraichirCotes.
	elements elements: self etude elementsCotation.
	self rafraichirResultats.
	self rafraichirPointsCritiques.
	self rafraichirSynthese.
	self rafraichirCroisement.
	self rafraichirBoutons
]

{ #category : 'actions' }
EbiosRMPageVraisemblance >> rafraichirAide [

	aide text: self texteAide
]

{ #category : 'actions' }
EbiosRMPageVraisemblance >> rafraichirBoutons [

	retirerElement enabled: elements tableau selectedItems notEmpty
]

{ #category : 'actions' }
EbiosRMPageVraisemblance >> rafraichirCotes [

	| actions |
	actions := choixScenario choix ifNil: [ #(  ) ] ifNotNil: [ :s | s actions ].
	{ cotesStandard. cotesAvancees } do: [ :table | self garderSelection: table pendant: [ table items: actions ] ].
	controle label: self texteControle.
	self rafraichirAide
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> garderSelection: unTableau pendant: unBloc [

	| choisi |
	choisi := unTableau selectedItem.
	unBloc value.
	(choisi notNil and: [ unTableau items identityIncludes: choisi ]) ifTrue: [ unTableau selectItem: choisi ]
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> regleCategories [
	"Names of categories separated by semicolons: some hold a comma. Empty: none."

	| etude |
	etude := self etude.
	^ EbiosRMRegleSaisie new
		  setAnalyse: [ :texte |
			  | une |
			  une := EbiosRMRegleSaisie nommeParmi: [ etude categoriesActions ].
			  (((texte substrings: ';') collect: [ :mot | mot trimBoth ]) reject: [ :mot | mot isEmpty ]) inject: #(  ) into: [ :liste :mot |
				  | categorie |
				  categorie := une analyser: mot.
				  (liste identityIncludes: categorie) ifTrue: [ liste ] ifFalse: [ liste copyWith: categorie ] ] ]
		  affichage: [ :desCategories | self texteCategories: desCategories ]
		  modele: 'Reconnaissance interne ; Intrusion…'
		  vide: #(  );
		  propositions: [ etude categoriesActions collect: [ :c | (c libelle ifNil: [ '' ]) -> (c libelle ifNil: [ '' ]) ] ] separateurs: ';';
		  yourself
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> scenarioDe: unScenarioOuUnMode [

	^ (self estScenario: unScenarioOuUnMode)
		  ifTrue: [ unScenarioOuUnMode ]
		  ifFalse: [ self etude scenarioOperationnelDe: unScenarioOuUnMode ]
]

{ #category : 'initialization' }
EbiosRMPageVraisemblance >> tableauCotes: avecDifficulte [

	| etude table |
	etude := self etude.
	table := self instantiate: EbiosRMTableau.
	table
		addColumn: (self colonne: 'N°' texte: [ :a | (choixScenario choix ifNil: [ 0 ] ifNotNil: [ :s | s numeroDe: a ]) printString ] largeur: 35);
		addColumn: (self colonne: 'Action' texte: [ :a | a libelle ifNil: [ '' ] ] largeur: 290);
		addColumn: (self colonne: 'Bien support' texte: [ :a | EbiosRMPageScenarios texteDeLien: a bienSupport ] largeur: 170);
		addColumn: (self
				 colonneCote: 'Probabilité de succès'
				 lire: [ :a | a probabilite ]
				 niveaux: [ self niveauxDe: 'probabilite' ]
				 largeur: (avecDifficulte ifTrue: [ 170 ] ifFalse: [ nil ])
				 action: 'Coter la probabilité de succès'
				 faire: [ :a :n | a probabilite: n ]).
	avecDifficulte ifTrue: [
		table addColumn: (self
				 colonneCote: 'Difficulté technique'
				 lire: [ :a | a difficulte ]
				 niveaux: [ self niveauxDe: 'difficulte' ]
				 largeur: nil
				 action: 'Coter la difficulté technique'
				 faire: [ :a :n | a difficulte: n ]) ].
	table whenSelectionChangedDo: [ self rafraichirAide ].
	^ table
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> niveauxDe: unCode [

	^ (self etude grilleCotation: unCode)
		  ifNil: [ #(  ) ]
		  ifNotNil: [ :g | g niveaux ]
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> texteAide [
	"The elements of the base for the category of the selected action, by theme."

	| action categorie trouves |
	action := self cotes selectedItem ifNil: [ ^ 'Choisissez une action : les éléments qui aident à la coter s''affichent ici.' ].
	categorie := action categorie ifNil: [ ^ 'Aucune aide : cette action n''a pas d''action élémentaire avec une catégorie (activité 4a).' ].
	trouves := self etude elementsCotationDe: categorie.
	trouves ifEmpty: [ ^ 'Aucun élément d''aide pour la catégorie « ' , (categorie libelle ifNil: [ '' ]) , ' » (onglet « Aide à la cotation »).' ].
	^ String streamContents: [ :flux |
		  | theme |
		  flux nextPutAll: 'Aide à la cotation – '; nextPutAll: (categorie libelle ifNil: [ '' ]).
		  trouves do: [ :e |
			  e theme = theme ifFalse: [
				  theme := e theme.
				  flux cr; nextPutAll: theme ].
			  flux cr; nextPutAll: '• '; nextPutAll: (e libelle ifNil: [ '' ]).
			  e description ifNotEmpty: [ :d | flux nextPutAll: ' : '; nextPutAll: d ] ] ]
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> texteCategories: desCategories [

	^ ' ; ' join: (desCategories collect: [ :c | c libelle ifNil: [ '' ] ])
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> texteControle [
	"What remains to rate with the current method, and grids whose sizes differ (note of the fiche, p. 3)."

	| methode phrases echelle |
	methode := self etude methodeVraisemblance.
	self etude scenariosOperationnels ifEmpty: [ ^ 'Aucun scénario opérationnel : ils se saisissent dans l''activité 4a.' ].
	phrases := OrderedCollection new.
	methode = 'expresse'
		ifTrue: [
			| sans |
			sans := self etude scenariosOperationnels select: [ :s | s vraisemblanceDirecte isNil ].
			phrases add: (sans
					 ifEmpty: [ 'Tous les scénarios sont cotés.' ]
					 ifNotEmpty: [ 'À coter : ' , (', ' join: (sans collect: [ :s | s reference ])) , '.' ]) ]
		ifFalse: [
			| sans |
			self grillesManquent ifTrue: [ ^ 'Cette étude n''a pas de grille de cotation : « Compléter la base », dans l''onglet « Aide à la cotation », les ajoute.' ].
			sans := self etude scenariosOperationnels select: [ :s | (s actionsSansCote: methode) notEmpty ].
			phrases add: (sans
					 ifEmpty: [ 'Toutes les actions sont cotées.' ]
					 ifNotEmpty: [ 'À coter : ' , (' ; ' join: (sans collect: [ :s | s reference , ', actions ' , (s texteNumeros: (s actionsSansCote: methode)) ])) , '.' ]).
			echelle := self etude echelleDe: 'vraisemblance'.
			(echelle notNil and: [
				 (self etude grillesCotation select: [ :g | methode = 'avancee' or: [ g code = 'probabilite' ] ]) anySatisfy: [ :g | g niveaux size ~= echelle niveaux size ] ])
				ifTrue: [ phrases add: 'Les grilles doivent avoir autant de niveaux que l''échelle de vraisemblance (fiche méthode n° 8).' ].
			phrases addAll: (EbiosRMCoherenceEtude de: self etude) grilles ].
	^ ' ' join: phrases
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> choixAlgorithme [

	^ choixAlgorithme
]

{ #category : 'exporting' }
EbiosRMPageVraisemblance >> contenuCroisement [
	"The grid of the advanced method, the highest probability first; nothing without grids."

	| colonnes |
	(self grillesManquent or: [ self etude methodeVraisemblance ~= 'avancee' ]) ifTrue: [ ^ #(  ) ].
	colonnes := self niveauxDe: 'difficulte'.
	^ { (EbiosRMContenuTableau
		   titre: 'Croisement de la probabilité de succès et de la difficulté technique'
		   entetes: #( 'Probabilité de succès' ) , (colonnes collect: [ :d | self texteDeNiveau: d ])
		   lignes: ((self niveauxDe: 'probabilite') reversed collect: [ :p | { (self texteDeNiveau: p) } , (colonnes collect: [ :d | self texteDeNiveau: (self croiser: p avec: d) ]) ])) }
]

{ #category : 'exporting' }
EbiosRMPageVraisemblance >> contenusVraisemblance [

	| etude indices |
	etude := self etude.
	indices := self entetesIndices.
	^ {
		  (EbiosRMContenuTableau
			   titre: 'Vraisemblance des scénarios opérationnels'
			   entetes: #( 'Scénario' ) , indices , #( 'Vraisemblance' )
			   lignes: (etude scenariosOperationnels collect: [ :s |
					    { (EbiosRMPageScenarios texteDeLien: s) } , (self indicesDe: s calcul) , { (EbiosRMPageScenarios texteEvaluation: (s evaluation: #vraisemblance)) } ])).
		  (EbiosRMContenuTableau
			   titre: 'Vraisemblance des modes opératoires'
			   entetes: #( 'Scénario' 'Mode opératoire' ) , indices , #( 'Vraisemblance' )
			   lignes: (etude scenariosOperationnels flatCollect: [ :s |
					    s calcul voies collect: [ :v | { s reference. (self texteDeVoie: v dans: s) } , (self indicesDe: v) , { (self texteDeNiveau: v vraisemblance) } ] ])) }
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> controleCalcul [

	^ controleCalcul
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> croiser: uneProbabilite avec: uneDifficulte [

	^ self etude vraisemblancePour: uneProbabilite valeur difficulte: uneDifficulte valeur
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> croisement [

	^ croisement
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> entetesIndices [
	"The indices that the current method computes."

	^ Dictionary new
		  at: 'expresse' put: #(  );
		  at: 'standard' put: #( 'Probabilité de succès' );
		  at: 'avancee' put: #( 'Probabilité de succès' 'Difficulté technique' );
		  at: self etude methodeVraisemblance
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> indicesDe: unCalculOuUneVoie [

	^ { (self texteIndice: unCalculOuUneVoie probabilite dans: 'probabilite'). (self texteIndice: unCalculOuUneVoie difficulte dans: 'difficulte') } first: self entetesIndices size
]

{ #category : 'initialization' }
EbiosRMPageVraisemblance >> initializeVraisemblance [

	| etude |
	etude := self etude.
	choixAlgorithme := self instantiate: EbiosRMSelecteur.
	choixAlgorithme
		libelle: [ :paire | paire value ];
		valeurs: EbiosRMEtude algorithmesVraisemblance;
		whenChoixDo: [ :paire | paire ifNotNil: [ etude changerAlgorithmeVraisemblance: paire key ] ].
	resultats := self instantiate: EbiosRMTableau.
	resultats
		addColumn: (self colonne: 'Réf.' texte: [ :s | s reference ] largeur: 50);
		addColumn: (self colonne: 'Scénario opérationnel' texte: [ :s | s libelle ifNil: [ '' ] ] largeur: 330);
		addColumn: (self colonne: 'Probabilité de succès' texte: [ :s | self texteIndice: s calcul probabilite dans: 'probabilite' ] largeur: 160);
		addColumn: (self colonne: 'Difficulté technique' texte: [ :s | self texteIndice: s calcul difficulte dans: 'difficulte' ] largeur: 150);
		addColumn: self colonneVraisemblance.
	resultats whenSelectionChangedDo: [ self rafraichirDetailResultat ].
	titreResultat := self newLabel.
	vraisemblance := self instantiate: EbiosRMChampEvalue on: etude.
	retirerNiveau := self newButton
		                 label: 'Retirer un niveau';
		                 help: 'Le calcul surestime une longue chaîne d''actions (fiche méthode n° 8) : force un niveau de moins, avec cette justification.';
		                 action: [ self scenarioResultat ifNotNil: [ :s | s appliquerNiveauPropose ] ];
		                 yourself.
	voies := self instantiate: EbiosRMTableau.
	voies
		addColumn: (self colonne: 'Mode opératoire' texte: [ :v | self texteDeVoie: v dans: self scenarioResultat ] largeur: 380);
		addColumn: (self colonne: 'Probabilité de succès' texte: [ :v | self texteIndice: v probabilite dans: 'probabilite' ] largeur: 160);
		addColumn: (self colonne: 'Difficulté technique' texte: [ :v | self texteIndice: v difficulte dans: 'difficulte' ] largeur: 150);
		addColumn: (self colonne: 'Vraisemblance' texte: [ :v | self texteDeNiveau: v vraisemblance ] largeur: nil).
	controleCalcul := self newText
		                  beNotEditable;
		                  yourself
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> pageCroisement [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: noteCroisement expand: false;
				   add: (self newLabel
						    label: 'Une case changée est en gras. Si vous videz une case, elle reprend la valeur de la fiche n° 8.';
						    yourself)
				   expand: false;
				   add: croisement;
				   yourself);
		  yourself
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> pageVraisemblance [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    vAlignCenter;
						    add: 'Calcul (méthode avancée)' expand: false;
						    add: choixAlgorithme width: 480;
						    yourself)
				   expand: false;
				   add: resultats;
				   add: titreResultat expand: false;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    add: vraisemblance;
						    add: retirerNiveau width: 150;
						    yourself)
				   height: 88;
				   add: voies;
				   add: controleCalcul height: 90;
				   yourself);
		  yourself
]

{ #category : 'actions' }
EbiosRMPageVraisemblance >> rafraichirCroisement [
	"One row per probability, the highest first; one column per difficulty. The columns are made again only when the grid of the difficulties changes, so that a cell being edited stays."

	| difficultes titres |
	noteCroisement label: (self etude methodeVraisemblance = 'avancee'
			 ifTrue: [ 'La vraisemblance de chaque probabilité (ligne) et difficulté (colonne).' ]
			 ifFalse: [ 'Cette grille ne sert qu''à la méthode avancée : la méthode choisie ne la lit pas.' ]).
	difficultes := self niveauxDe: 'difficulte'.
	titres := #( 'Probabilité de succès' ) , (difficultes collect: [ :d | self texteDeNiveau: d ]).
	(croisement columns collect: [ :c | c title ]) asArray = titres ifFalse: [
		croisement columns: { (self colonne: titres first texte: [ :p | self texteDeNiveau: p ] largeur: 170) } , (difficultes collect: [ :d |
				 (self
					  colonneCote: (self texteDeNiveau: d)
					  lire: [ :p | self croiser: p avec: d ]
					  niveaux: [ (self etude echelleDe: 'vraisemblance') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ]
					  largeur: 160
					  action: 'Changer la grille de croisement'
					  faire: [ :p :n | self etude croiser: p difficulte: d donne: n ])
					 displayBold: [ :p | (self etude croisementDe: p difficulte: d) notNil ];
					 yourself ]) ].
	self garderSelection: croisement pendant: [ croisement items: (self niveauxDe: 'probabilite') reversed ]
]

{ #category : 'actions' }
EbiosRMPageVraisemblance >> rafraichirDetailResultat [

	| scenario |
	scenario := self scenarioResultat.
	vraisemblance enabled: scenario notNil.
	retirerNiveau enabled: (scenario notNil and: [ (scenario evaluation: #vraisemblance) estForcee not and: [ scenario calcul niveauPropose notNil ] ]).
	scenario ifNil: [
		titreResultat label: 'Choisissez un scénario pour voir ses modes opératoires, ou forcer sa vraisemblance.'.
		voies items: #(  ).
		^ self ].
	titreResultat label: 'Scénario ' , scenario reference , ' : vraisemblance globale, puis ses modes opératoires'.
	vraisemblance libelleCalcul: (scenario calcul estExpresse ifTrue: [ 'Cotée directement' ] ifFalse: [ 'Calculée' ]).
	vraisemblance element: scenario.
	vraisemblance nom: #vraisemblance choix: [ (self etude echelleDe: 'vraisemblance') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ].
	voies items: scenario calcul voies
]

{ #category : 'actions' }
EbiosRMPageVraisemblance >> rafraichirResultats [

	| etude |
	etude := self etude.
	choixAlgorithme choix: (EbiosRMEtude algorithmesVraisemblance detect: [ :paire | paire key = etude algorithmeVraisemblance ]).
	choixAlgorithme enabled: etude methodeVraisemblance = 'avancee'.
	self garderSelection: resultats pendant: [ resultats items: etude scenariosOperationnels ].
	(resultats selectedItem isNil and: [ etude scenariosOperationnels notEmpty ]) ifTrue: [ resultats selectItem: etude scenariosOperationnels first ].
	controleCalcul text: self texteControleCalcul.
	self rafraichirDetailResultat
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> resultats [

	^ resultats
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> retirerNiveauBouton [

	^ retirerNiveau
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> scenarioResultat [
	"The scenario selected among the results; nil when it has just been deleted."

	^ resultats selectedItem ifNotNil: [ :s | (self etude scenariosOperationnels identityIncludes: s) ifTrue: [ s ] ifFalse: [ nil ] ]
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> texteControleCalcul [
	"What prevents the computation, what it ignores, and the level less proposed for long chains."

	| lignes |
	lignes := OrderedCollection new.
	self etude scenariosOperationnels do: [ :s |
		| calcul note |
		calcul := s calcul.
		note := [ :texte | lignes add: '• ' , s reference , ' : ' , texte ].
		calcul estExpresse
			ifTrue: [ s vraisemblance ifNil: [ note value: 'vraisemblance à donner, dans l''onglet « Cotation ».' ] ]
			ifFalse: [
				s versObjectif ifEmpty: [ note value: 'pas de calcul : aucune action ne mène à l''objectif visé (activité 4a).' ].
				calcul actionsNonCotees ifNotEmpty: [ :a | note value: 'pas de calcul : à coter, actions ' , (s texteNumeros: a) , '.' ].
				calcul modesIncoherents do: [ :m | note value: 'pas de calcul : ' , (self texteIncoherence: m de: s) ].
				calcul actionsHorsModes ifNotEmpty: [ :a |
					note value: 'actions ' , (s texteNumeros: a) , ' : elles atteignent l''objectif hors des modes opératoires saisis ; le calcul en tient compte.' ].
				((s evaluation: #vraisemblance) estForcee not and: [ calcul niveauPropose notNil ]) ifTrue: [
					note value: 'longue chaîne d''actions, vraisemblance sans doute surestimée ; ' , calcul niveauPropose texte , ' proposé (bouton « Retirer un niveau »).' ] ].
		(s evaluation: #vraisemblance) differeDuCalcul ifTrue: [
			note value: 'vraisemblance forcée à ' , s vraisemblance texte , ' ; le calcul donne ' , (s vraisemblanceCalculee ifNil: [ 'aucune valeur' ] ifNotNil: [ :n | n texte ]) , '.' ] ].
	^ lignes
		  ifEmpty: [ 'Contrôle : rien à signaler.' ]
		  ifNotEmpty: [ 'Contrôle du calcul :' , String cr , (String cr join: lignes) ]
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> texteDeVoie: uneVoie dans: unScenario [
	"« 2. Corruption d'un salarié », or « Hors des modes opératoires : actions 1, 6 »."

	unScenario ifNil: [ ^ '' ].
	^ uneVoie mode
		  ifNil: [ (unScenario modes ifEmpty: [ 'Actions ' ] ifNotEmpty: [ 'Hors des modes opératoires : actions ' ]) , (unScenario texteNumeros: uneVoie actions) ]
		  ifNotNil: [ :m | (unScenario numeroDe: m) printString , '. ' , (m libelle ifNil: [ '' ]) ]
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> texteIndice: unRang dans: unCode [

	unRang ifNil: [ ^ '' ].
	^ self texteDeNiveau: ((self etude grilleCotation: unCode) ifNotNil: [ :g | g niveau: unRang ])
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> voies [

	^ voies
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> vraisemblance [

	^ vraisemblance
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> choixGraphe [

	^ choixGraphe
]

{ #category : 'exporting' }
EbiosRMPageVraisemblance >> contenusPointsCritiques [
	"A row per scenario, then the graph of each one that has ratings to show."

	| etude |
	etude := self etude.
	^ { (EbiosRMContenuTableau
		   titre: 'Points critiques des scénarios opérationnels'
		   entetes: #( 'Scénario' 'Mode opératoire de moindre effort' 'Chemin de moindre effort' 'Actions les plus critiques' )
		   lignes: (etude scenariosOperationnels collect: [ :s |
				    | calcul |
				    calcul := s calcul.
				    {
					    (EbiosRMPageScenarios texteDeLien: s).
					    (String lf join: (calcul voiesMoindreEffort collect: [ :v | self texteDeVoie: v dans: s ])).
					    (s texteNumeros: calcul cheminMoindreEffort).
					    (String lf join: (calcul actionsCritiques collect: [ :a | (s numeroDe: a) printString , '. ' , (a libelle ifNil: [ '' ]) ])) } ])) } , ((etude scenariosOperationnels select: [ :s |
			    etude methodeVraisemblance ~= 'expresse' and: [ s actions notEmpty ] ]) collect: [ :s |
			   (EbiosRMContenuDessin titre: 'Points critiques du scénario ' , s reference dessin: (EbiosRMGrapheDessin graphe: (self grapheDe: s)) largeur: 1000)
				   bePaysage;
				   yourself ])
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> graphe [

	^ graphe
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> grapheDe: unScenario [

	^ (EbiosRMGrapheOperationnel scenario: unScenario phases: self etude phasesAttaque)
		  methode: self etude methodeVraisemblance;
		  pointsCritiques: unScenario calcul;
		  graphe
]

{ #category : 'initialization' }
EbiosRMPageVraisemblance >> initializePointsCritiques [

	choixGraphe := self instantiate: EbiosRMSelecteur.
	choixGraphe libelle: [ :s | EbiosRMPageScenarios texteDeLien: s ].
	choixGraphe whenChoixDo: [ :s | self montrerPointsCritiques ].
	graphe := self instantiate: EbiosRMGraphePresenter.
	graphe differer.
	textePoints := self newText
		               beNotEditable;
		               yourself.
	voirTout := self newButton
		            label: 'Voir tout';
		            action: [ graphe voirTout ];
		            yourself.
	voirLisible := self newButton
		               label: 'Taille lisible';
		               action: [ graphe voirLisible ];
		               yourself
]

{ #category : 'actions' }
EbiosRMPageVraisemblance >> montrerPointsCritiques [

	| scenario |
	scenario := choixGraphe choix.
	textePoints text: (self textePointsDe: scenario).
	graphe graphe: (scenario
			 ifNil: [ EbiosRMGrapheAttaque titre: '' phases: (self etude phasesAttaque collect: [ :p | p libelle ifNil: [ '' ] ]) ]
			 ifNotNil: [ self grapheDe: scenario ])
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> pagePointsCritiques [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    vAlignCenter;
						    add: 'Scénario opérationnel' expand: false;
						    add: choixGraphe width: 430;
						    add: voirTout width: 90;
						    add: voirLisible width: 110;
						    yourself)
				   expand: false;
				   add: textePoints height: 70;
				   add: graphe;
				   yourself);
		  yourself
]

{ #category : 'actions' }
EbiosRMPageVraisemblance >> rafraichirPointsCritiques [

	| tous choisi |
	tous := self etude scenariosOperationnels.
	choisi := choixGraphe choix.
	choixGraphe valeurs: tous.
	(tous identityIncludes: choisi) ifFalse: [ choixGraphe choix: (tous ifEmpty: [ nil ] ifNotEmpty: [ tous first ]) ].
	self montrerPointsCritiques
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> textePoints [

	^ textePoints
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> textePointsDe: unScenario [
	"The operating mode of least effort, the way through it, the most critical actions; or why they are not known."

	| calcul moindres |
	unScenario ifNil: [ ^ 'Aucun scénario opérationnel : ils se saisissent dans l''activité 4a.' ].
	calcul := unScenario calcul.
	(calcul estExpresse not and: [ calcul modesIncoherents notEmpty ]) ifTrue: [
		^ 'Pas connu : ' , (' ; ' join: (calcul modesIncoherents collect: [ :m | self texteIncoherence: m de: unScenario ])) ].
	moindres := calcul voiesMoindreEffort.
	moindres ifEmpty: [
		^ calcul estExpresse
			  ifTrue: [ 'Cotez les modes opératoires (onglet « Cotation ») pour connaître le plus vraisemblable. Les actions critiques demandent la méthode standard ou avancée.' ]
			  ifFalse: [ 'Pas encore connu : des actions sont à coter, ou aucune ne mène à l''objectif visé (voir le contrôle de l''onglet « Vraisemblance »).' ] ].
	^ String streamContents: [ :flux |
		  flux
			  nextPutAll: 'Moindre effort : ';
			  nextPutAll: (' ; ' join: (moindres collect: [ :v | (self texteDeVoie: v dans: unScenario) , ' (' , v vraisemblance texte , ')' ])).
		  calcul estExpresse
			  ifTrue: [ flux cr; nextPutAll: 'Les actions critiques demandent la méthode standard ou avancée.' ]
			  ifFalse: [
				  flux
					  cr;
					  nextPutAll: 'Chemin : actions ';
					  nextPutAll: (unScenario texteNumeros: calcul cheminMoindreEffort);
					  nextPutAll: '. Actions les plus critiques : ';
					  nextPutAll: (unScenario texteNumeros: calcul actionsCritiques) ] ]
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> texteIncoherence: unMode de: unScenario [
	"« mode opératoire 3 incohérent, à corriger dans l'activité 4a (l'action 8 doit être précédée de 7…). »"

	^ 'mode opératoire ' , (unScenario numeroDe: unMode) printString , ' incohérent, à corriger dans l''activité 4a ('
	  , (' ; ' join: (unScenario coherenceDe: unMode) messages) , ').'
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> avecModes [

	^ avecModes
]

{ #category : 'exporting' }
EbiosRMPageVraisemblance >> contenuSynthese [
	"The summary as the screen shows it; a note tells the threshold and the filters, so that an extract is not taken for the whole."

	| contenu notes |
	contenu := synthese contenuExport: 'Synthèse des scénarios opérationnels'.
	notes := OrderedCollection new.
	noteSynthese label ifNotEmpty: [ :texte | notes add: 'vraisemblance ' , texte ].
	contenu note ifNotNil: [ :texte | notes add: texte ].
	notes ifNotEmpty: [ contenu note: (' ; ' join: notes) ].
	^ contenu
]

{ #category : 'initialization' }
EbiosRMPageVraisemblance >> initializeSynthese [

	vraisemblancesModes := IdentityDictionary new.
	seuil := self instantiate: EbiosRMSelecteur.
	seuil
		libelle: [ :n | n titre ];
		accepteVide: true;
		indication: 'Toutes les vraisemblances';
		whenChoixDo: [ :n | self rafraichirSynthese ].
	avecModes := self newCheckBox
		             label: 'Avec les modes opératoires';
		             yourself.
	avecModes whenChangedDo: [ :x | self rafraichirSynthese ].
	noteSynthese := self newLabel.
	noteSynthese label: ''.
	synthese := self instantiate: EbiosRMListe.
	synthese
		ajouterColonne: (self colonne: 'Chemin d''attaque stratégique' texte: [ :x | EbiosRMPageScenarios texteDeLien: (self scenarioDe: x) chemin ] largeur: 230);
		ajouterColonne: ((self colonne: 'Scénario opérationnel' texte: [ :x | self texteSyntheseDe: x ] largeur: 300)
				 displayBold: [ :x | self estScenario: x ];
				 yourself);
		ajouterColonne: (self colonne: 'Scénario stratégique' texte: [ :x | EbiosRMPageScenarios texteDeLien: (self scenarioDe: x) scenarioStrategique ] largeur: 200) filtrable: true;
		ajouterColonne: (self
				 colorerGravite: (self
						  colonne: 'Gravité'
						  texte: [ :x | (self scenarioDe: x) scenarioStrategique ifNil: [ '' ] ifNotNil: [ :s | self texteDeNiveau: s gravite ] ]
						  largeur: 100)
				 de: [ :x | (self scenarioDe: x) scenarioStrategique ifNotNil: [ :s | s gravite ] ])
		filtrable: true;
		ajouterColonne: ((self colonne: 'Vraisemblance globale' texte: [ :x | self texteVraisemblanceDe: x ] largeur: nil)
				 valeursFiltre: [ :x | { (self texteDeNiveau: (self vraisemblanceDe: x)) } ];
				 yourself)
		filtrable: true.
	synthese cle: 'vraisemblance.synthese' masqueesParDefaut: #( 'Scénario stratégique' )
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> lignesSynthese [
	"The scenarios at least as likely as the threshold, each followed by its operating modes if wished. With a threshold, a scenario without likelihood is left out: the note counts it."

	| retenus |
	retenus := self etude scenariosOperationnels.
	seuil choix ifNotNil: [ :niveau | retenus := retenus select: [ :s | s vraisemblance notNil and: [ s vraisemblance valeur >= niveau valeur ] ] ].
	avecModes state ifFalse: [ ^ retenus ].
	^ retenus flatCollect: [ :s | { s } , s modes ]
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> pageSynthese [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    vAlignCenter;
						    add: 'À partir de' expand: false;
						    add: seuil width: 230;
						    add: avecModes expand: false;
						    add: noteSynthese;
						    yourself)
				   expand: false;
				   add: synthese;
				   yourself);
		  yourself
]

{ #category : 'actions' }
EbiosRMPageVraisemblance >> rafraichirSynthese [

	| tous sans montres |
	seuil valeurs: ((self etude echelleDe: 'vraisemblance') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ]).
	tous := self etude scenariosOperationnels.
	vraisemblancesModes := IdentityDictionary new.
	avecModes state ifTrue: [
		tous do: [ :s | s calcul voies do: [ :v | v mode ifNotNil: [ :m | vraisemblancesModes at: m put: v vraisemblance ] ] ] ].
	synthese elements: self lignesSynthese.
	noteSynthese label: (seuil choix
			 ifNil: [ '' ]
			 ifNotNil: [ :niveau |
				 sans := (tous select: [ :s | s vraisemblance isNil ]) size.
				 montres := (tous select: [ :s | s vraisemblance notNil and: [ s vraisemblance valeur >= niveau valeur ] ]) size.
				 niveau texte , ' ou plus : ' , montres printString , ' sur ' , tous size printString , ' scénarios'
				 , (sans = 0 ifTrue: [ '' ] ifFalse: [ ' ; sans vraisemblance : ' , sans printString ]) ])
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> seuil [

	^ seuil
]

{ #category : 'accessing' }
EbiosRMPageVraisemblance >> synthese [

	^ synthese
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> texteSyntheseDe: unScenarioOuUnMode [
	"« SO1 Vol des travaux… », « SO1, mode 2 : Corruption d'un salarié »."

	| scenario |
	(self estScenario: unScenarioOuUnMode) ifTrue: [ ^ EbiosRMPageScenarios texteDeLien: unScenarioOuUnMode ].
	scenario := self scenarioDe: unScenarioOuUnMode.
	^ scenario reference , ', mode ' , (scenario numeroDe: unScenarioOuUnMode) printString , ' : ' , (unScenarioOuUnMode libelle ifNil: [ '' ])
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> texteVraisemblanceDe: unScenarioOuUnMode [

	| texte |
	texte := self texteDeNiveau: (self vraisemblanceDe: unScenarioOuUnMode).
	^ ((self estScenario: unScenarioOuUnMode) and: [ (unScenarioOuUnMode evaluation: #vraisemblance) estForcee ])
		  ifTrue: [ texte , ' (forcée)' ]
		  ifFalse: [ texte ]
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> vraisemblanceDe: unScenarioOuUnMode [

	^ (self estScenario: unScenarioOuUnMode)
		  ifTrue: [ unScenarioOuUnMode vraisemblance ]
		  ifFalse: [ vraisemblancesModes at: unScenarioOuUnMode ifAbsent: [ nil ] ]
]

{ #category : 'private' }
EbiosRMPageVraisemblance >> pageCotation [
	"The notebook keeps the first widget of a page: the layout that follows the method changes inside a page that stays (J48)."

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   add: cotation;
				   yourself);
		  yourself
]

{ #category : 'initialization' }
EbiosRMPageVraisemblance >> colonneVraisemblance [
	"The likelihood of a scenario, forced by typing a level in its cell (asked in W3), as the list below the table does; an empty cell goes back to the computation."

	| etude |
	etude := self etude.
	^ (EbiosRMColonne title: 'Vraisemblance' evaluation: #vraisemblance)
		  beEditable;
		  regle: (EbiosRMRegleSaisie new
				   setAnalyse: [ :texte |
					   | saisi |
					   saisi := (texte copyReplaceAll: '(forcée)' with: '') trimBoth.
					   (EbiosRMRegleSaisie niveauParmi: [ (etude echelleDe: 'vraisemblance') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ]) analyser: saisi ]
				   affichage: [ :n | n texte ]
				   modele: ''
				   vide: nil;
				   propositions: [ (etude echelleDe: 'vraisemblance') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux collect: [ :n | n titre -> n texte ] ] ];
				   yourself);
		  onAcceptEdition: [ :s :niveau | self forcer: s a: niveau ];
		  yourself
]

{ #category : 'actions' }
EbiosRMPageVraisemblance >> forcer: unScenario a: unNiveau [
	"Force the likelihood of unScenario; nil goes back to the computation. The value already shown changes nothing."

	| evaluation |
	evaluation := unScenario evaluation: #vraisemblance.
	unNiveau ifNil: [
		evaluation estForcee ifTrue: [ unScenario revenirAuCalcul: #vraisemblance ].
		^ self ].
	unNiveau == evaluation valeur ifTrue: [ ^ self ].
	unScenario forcer: #vraisemblance a: unNiveau justification: (evaluation justification ifNil: [ '' ])
]

{ #category : 'exporting' }
EbiosRMPageVraisemblance >> listesExportees [

	^ { synthese }
]

{ #category : 'importing' }
EbiosRMPageVraisemblance >> modeleImportCotes [
	"The ratings of the actions of the operational scenarios (J70), whatever the method shown: the two others keep them. An action is found by its scenario and its number; its name, if given, is checked."

	| etude modele scenarios |
	etude := self etude.
	scenarios := IdentityDictionary new.
	etude scenariosOperationnels do: [ :s | s actions do: [ :a | scenarios at: a put: s ] ].
	modele := EbiosRMModeleImport titre: 'Importer la cotation des actions' racine: etude.
	modele colonne: (EbiosRMColonneImport
			 nom: 'N°'
			 regle: ((EbiosRMRegleSaisie entierDe: 1 a: 1000) obligatoire; yourself)
			 lire: [ :a | (scenarios at: a) numeroDe: a ]
			 ecrire: [ :a :v |  ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Scénario'
			 regle: ((EbiosRMRegleSaisie designation: [ etude scenariosOperationnels ] modele: 'SO1') obligatoire; yourself)
			 lire: [ :a | scenarios at: a ]
			 ecrire: [ :a :v |  ]).
	modele colonne: (EbiosRMColonneImport verification: 'Action' lire: [ :a | a libelle ifNil: [ '' ] ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Probabilité de succès'
			 regle: (self regleNiveau: [ (etude grilleCotation: 'probabilite') niveaux ])
			 lire: [ :a | a probabilite ]
			 ecrire: [ :a :v | v ifNotNil: [ a probabilite: v ] ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Difficulté technique'
			 regle: (self regleNiveau: [ (etude grilleCotation: 'difficulte') niveaux ])
			 lire: [ :a | a difficulte ]
			 ecrire: [ :a :v | v ifNotNil: [ a difficulte: v ] ]).
	modele cle: 'N°'; completerCle: #( 'Scénario' ).
	modele ignorer: #( 'Bien support' ).
	modele existants: [ etude scenariosOperationnels flatCollect: [ :s | s actions ] ] creer: [ nil ] ajouter: [ :a |  ].
	modele sansCreation: 'Cette action n''est pas dans le scénario : les actions s''ajoutent dans l''activité 4a.'.
	^ modele
]

{ #category : 'importing' }
EbiosRMPageVraisemblance >> modeleImportDirectes [
	"The likelihoods rated directly (« expresse » method): a row without operating mode is for the scenario itself."

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer la vraisemblance des modes opératoires' racine: etude.
	modele colonne: (EbiosRMColonneImport
			 nom: 'Mode opératoire'
			 regle: EbiosRMRegleSaisie numeroEtNom
			 lire: [ :x | (self estScenario: x) ifTrue: [ 0 ] ifFalse: [ (self scenarioDe: x) numeroDe: x ] ]
			 ecrire: [ :x :v |  ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Scénario'
			 regle: ((EbiosRMRegleSaisie designation: [ etude scenariosOperationnels ] modele: 'SO1') obligatoire; yourself)
			 lire: [ :x | self scenarioDe: x ]
			 ecrire: [ :x :v |  ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Vraisemblance'
			 regle: (self regleNiveau: [ (etude echelleDe: 'vraisemblance') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ])
			 lire: [ :x | x vraisemblanceDirecte ]
			 ecrire: [ :x :v | v ifNotNil: [ x vraisemblanceDirecte: v ] ]).
	modele cle: 'Mode opératoire'; completerCle: #( 'Scénario' ).
	modele existants: [ self lignesDirectes ] creer: [ nil ] ajouter: [ :x |  ].
	modele sansCreation: 'Ce mode opératoire n''est pas dans le scénario : il s''ajoute dans l''activité 4a.'.
	^ modele
]
