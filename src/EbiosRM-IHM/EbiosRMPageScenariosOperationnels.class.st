"
I am the page of activity 4.a, « Élaborer les scénarios opérationnels »: the operational scenarios (J42, EXI_M4_01, EXI_M4_05) in three tabs, then the knowledge base of elementary actions (J41, EXI_M4_03, EXI_M4_04) in three more. Entered as tables (decision of J09: no drag and drop, EXI_M4_02 optional).

- « Scénarios »: each operational scenario with its reference, its name, its strategic scenario (« SS1 »), its attack path (« CA1 »: typing a path also sets its scenario), the name of its targeted objective in the graph (that of the couple when empty), its numbers of actions and of operating modes (hidden by default), its description. Below, a control: a scenario without strategic scenario, path or action, the actions without supporting asset (EXI_M4_05) or phase, the actions that do not lead to the targeted objective yet, the operating modes without action, the strategic scenarios without operational scenario.
- « Actions des scénarios »: the actions of the scenario chosen above the table, numbered: name, elementary action of the base (« AE11 »), phase (that of the elementary action unless another one is typed: in bold), supporting asset (« BS6 »), the numbers of the actions that precede it (« 3, 4, 5 »: a cycle is refused, with the cell kept), ET or OU when there are several (EXI_M4_06, J43), whether it reaches the targeted objective, description. A new action goes after the one selected; Monter and Descendre change the numbers, not the links. Under the table, the attack graph of the scenario (EbiosRMGrapheOperationnel), drawn again at each change, with the ratings of activity 4b (J45); the selected action is framed in it, and a click on an action selects its row.
- « Modes opératoires »: the operating modes of the chosen scenario: name, actions it goes through (« 1, 6, 13 »), description. Under the table, for the selected mode: what is not coherent in it (EbiosRMCoherenceMode); the actions of the scenario with a check box, what precedes and what follows each one; the graph where the mode is brought out, with the links it misses. « Compléter » adds the missing actions where the links leave no choice.

- « Actions élémentaires »: the actions of the base, those of the knowledge base in a new study: reference, name, category, phase, description, techniques of MITRE ATT&CK (J76: typed by number or name, or chosen with « Techniques ATT&CK… », EbiosRMFenetreTechniques). The phase of an action is that of its category unless another one is typed (in bold); typing the phase of its category, or nothing, makes it follow its category again.
- « Catégories »: the categories of actions, each in a phase.
- « Phases »: the phases of the attack sequence, in their order; a new phase goes after the one selected.

« Compléter la base » merges the actions of the knowledge base (EbiosRMBaseConnaissances class>>#choisie) into the study, by name: what is already there is kept as it is. « Importer dans la page… » imports into the tab shown, merged by name; a CSV exported from a tab imports back into it without duplicates (EXI_M4_04). « Exporter la page… » writes the three tables.
"
Class {
	#name : 'EbiosRMPageScenariosOperationnels',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'onglets',
		'scenarios',
		'ajouterScenario',
		'retirerScenario',
		'controle',
		'scenarioChoisi',
		'choixEtapes',
		'etapes',
		'ajouterEtape',
		'retirerEtape',
		'monter',
		'descendre',
		'choixModes',
		'modes',
		'ajouterMode',
		'retirerMode',
		'completerMode',
		'controleMode',
		'actionsMode',
		'grapheMode',
		'graphe',
		'actions',
		'categories',
		'phases',
		'ajouterAction',
		'retirerAction',
		'ajouterBase',
		'ajouterCategorie',
		'retirerCategorie',
		'ajouterPhase',
		'retirerPhase',
		'choisirTechniques'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels class >> activite [

	^ '4a'
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> actions [

	^ actions
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> ajouterAction [
	"Add an action to the category of the filter, else to that of the selected action, else to none; edit its name."

	| categorie |
	categorie := (self choixDuFiltre: 'Catégorie' parmi: self etude categoriesActions) ifNil: [
		             actions tableau selectedItems
			             ifEmpty: [ nil ]
			             ifNotEmpty: [ :desActions | desActions first categorie ] ].
	self
		ajouter: (EbiosRMActionElementaire libelle: 'Nouvelle action élémentaire' categorie: categorie)
		dans: #actionsElementaires
		liste: actions
		colonne: 'Action élémentaire'
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> ajouterActionBouton [

	^ ajouterAction
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> ajouterBase [
	"Merge the phases, categories and actions of the knowledge base, and say what was added."

	^ self avecBaseChoisie: [ :base |
		  | ajoutes |
		  ajoutes := 0.
		  (self etude aLesActionsDe: base) ifFalse: [ self executer: 'Ajouter la base d''actions' pendant: [ ajoutes := self etude ajouterActionsDe: base ] ].
		  self direAjoutsDe: base nombre: ajoutes ]
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> ajouterBaseBouton [

	^ ajouterBase
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> ajouterCategorie [

	| phase |
	phase := (self choixDuFiltre: 'Phase' dans: categories parmi: self etude phasesAttaque) ifNil: [
		         categories tableau selectedItems ifEmpty: [ nil ] ifNotEmpty: [ :desCategories | desCategories first phase ] ].
	self
		ajouter: (EbiosRMCategorieAction libelle: 'Nouvelle catégorie' description: '' phase: phase)
		dans: #categoriesActions
		liste: categories
		colonne: 'Catégorie d''actions'
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> ajouterCategorieBouton [

	^ ajouterCategorie
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> ajouterPhase [
	"Add a phase after the selected one, else at the end; edit its name."

	| phase apres |
	apres := phases tableau selectedItems ifEmpty: [ nil ] ifNotEmpty: [ :desPhases | desPhases first ].
	phase := EbiosRMPhaseAttaque libelle: 'Nouvelle phase' description: ''.
	phases effacerFiltres.
	self executer: 'Ajouter une phase' pendant: [
		self etude ajouter: phase dans: #phasesAttaque.
		apres ifNotNil: [
			| liste |
			liste := (self etude phasesAttaque copyWithout: phase) asOrderedCollection.
			liste add: phase afterIndex: (liste identityIndexOf: apres).
			self etude phasesAttaque: liste asArray ] ].
	phases tableau selectItems: { phase }.
	phases colonnesVisibles
		detect: [ :each | each title = 'Phase' ]
		ifFound: [ :colonne | phases tableau editerNouveau: phase colonne: colonne ]
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> ajouterPhaseBouton [

	^ ajouterPhase
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> categories [

	^ categories
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> choisirTechniques [
	"Open the window for the selected action, and answer it."

	| choisies |
	choisies := actions tableau selectedItems.
	choisies size = 1 ifFalse: [ ^ nil ].
	^ EbiosRMFenetreTechniques ouvrirPour: choisies first dans: self etude
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> choisirTechniquesBouton [

	^ choisirTechniques
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> choixDuFiltre: unTitre dans: uneListe parmi: desElements [
	"The element named by the filter of the column unTitre of uneListe, or nil."

	| colonne texte |
	colonne := uneListe colonnesVisibles detect: [ :each | each title = unTitre ] ifNone: [ ^ nil ].
	texte := (uneListe critereDe: colonne) choix ifNil: [ ^ nil ].
	^ desElements detect: [ :each | each libelle = texte ] ifNone: [ nil ]
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> choixDuFiltre: unTitre parmi: desElements [

	^ self choixDuFiltre: unTitre dans: actions parmi: desElements
]

{ #category : 'initialization' }
EbiosRMPageScenariosOperationnels >> connectPresenters [

	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageScenariosOperationnels >> contenusExport [
	"The operational scenarios, their actions and operating modes; then the base: actions, categories, phases, whose headers are those of the import."

	| etude |
	etude := self etude.
	^ self contenusExportScenarios , {
		  ((EbiosRMContenuTableau
			   titre: 'Actions élémentaires'
			   entetes: #( 'Réf.' 'Action élémentaire' 'Catégorie' 'Phase' 'Description' 'Techniques ATT&CK' )
			   lignes: (etude actionsElementaires collect: [ :a |
					    {
						    a reference.
						    a libelle.
						    (EbiosRMPageSources nomDe: a categorie).
						    (EbiosRMPageSources nomDe: a phase).
						    a description.
						    (EbiosRMAttack texteDe: a techniques) } ]))
			   remarque: ((etude actionsElementaires anySatisfy: [ :a | a techniques notEmpty ]) ifTrue: [ EbiosRMAttack mention ] ifFalse: [ nil ]);
			   yourself) enAnnexe.
		  (EbiosRMContenuTableau
			   titre: 'Catégories d''actions élémentaires'
			   entetes: #( 'Catégorie d''actions' 'Phase' 'Description' 'Actions' )
			   lignes: (etude categoriesActions collect: [ :c | { c libelle. (EbiosRMPageSources nomDe: c phase). c description. (self nombreActionsDe: c) } ])) enAnnexe.
		  (EbiosRMContenuTableau
			   titre: 'Phases de la séquence d''attaque'
			   entetes: #( 'Phase' 'Description' 'Catégories' 'Actions' )
			   lignes: (etude phasesAttaque collect: [ :p |
					    { p libelle. p description. (', ' join: ((etude categoriesDe: p) collect: [ :c | c libelle ])). (self nombreActionsDe: p) } ])) enAnnexe }
]

{ #category : 'layout' }
EbiosRMPageScenariosOperationnels >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: onglets;
		  yourself
]

{ #category : 'initialization' }
EbiosRMPageScenariosOperationnels >> initializeActions [

	| etude |
	etude := self etude.
	actions := self instantiate: EbiosRMListe.
	actions
		ajouterColonne: (self colonne: 'Réf.' texte: [ :a | a reference ] largeur: 55);
		ajouterColonne: (self
				 colonne: 'Action élémentaire'
				 texte: [ :a | a libelle ifNil: [ '' ] ]
				 largeur: 210
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer l''action élémentaire'
				 faire: [ :a :texte | a libelle: texte ]);
		ajouterColonne: ((self
				  colonne: 'Catégorie'
				  texte: [ :a | EbiosRMPageSources nomDe: a categorie ]
				  largeur: 150
				  regle: (EbiosRMRegleSaisie nommeParmi: [ etude categoriesActions ])
				  action: 'Changer la catégorie de l''action élémentaire'
				  faire: [ :a :c |
					  | phase |
					  phase := a phasePropre.
					  a categorie: c.
					  a phase: phase ])
				 indication: 'Reconnaissance interne…';
				 yourself)
		filtrable: true;
		ajouterColonne: ((self
				  colonne: 'Phase'
				  texte: [ :a | EbiosRMPageSources nomDe: a phase ]
				  largeur: 90
				  regle: (EbiosRMRegleSaisie nommeParmi: [ etude phasesAttaque ])
				  action: 'Changer la phase de l''action élémentaire'
				  faire: [ :a :p | a phase: p ])
				 displayBold: [ :a | a phasePropre notNil ];
				 indication: 'Rentrer…';
				 yourself)
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :a | a description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire l''action élémentaire'
				 faire: [ :a :texte | a description: texte ]);
		ajouterColonne: ((self
				  colonne: 'Techniques ATT&CK'
				  texte: [ :a | EbiosRMAttack texteDe: a techniques ]
				  largeur: nil
				  regle: EbiosRMAttack regle
				  action: 'Changer les techniques de l''action élémentaire'
				  faire: [ :a :desNumeros | a techniques: desNumeros ])
				 indication: 'Numéro ou nom…';
				 largeurLibre: 160;
				 yourself).
	actions cle: 'operationnels.actions'.
	actions whenSupprimerDo: [ :desActions | self retirer: desActions ].
	actions whenSelectionDo: [ :a | self rafraichirBoutons ].
	ajouterAction := self newButton
		                 label: 'Ajouter une action';
		                 help: 'Elle est ajoutée à la catégorie du filtre, ou à celle de l''action choisie.';
		                 action: [ self ajouterAction ];
		                 yourself.
	retirerAction := self newButton
		                 label: 'Retirer…';
		                 action: [ self retirer: actions tableau selectedItems ];
		                 yourself.
	choisirTechniques := self newButton
		                     label: 'Techniques ATT&CK…';
		                     help: 'Choisir les techniques de l''action, par nom, numéro ou phase';
		                     action: [ self choisirTechniques ];
		                     yourself.
	ajouterBase := self newButton
		               label: 'Compléter la base';
		               help: 'Ajoute les phases, catégories et actions qui manquent, par leur nom ; celles qui sont déjà là sont gardées telles quelles. La base se choisit dans « Options ».';
		               action: [ self ajouterBase ];
		               yourself
]

{ #category : 'initialization' }
EbiosRMPageScenariosOperationnels >> initializeCategories [

	| etude |
	etude := self etude.
	categories := self instantiate: EbiosRMListe.
	categories
		ajouterColonne: (self
				 colonne: 'Catégorie d''actions'
				 texte: [ :c | c libelle ifNil: [ '' ] ]
				 largeur: 300
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer la catégorie d''actions'
				 faire: [ :c :texte | c libelle: texte ]);
		ajouterColonne: ((self
				  colonne: 'Phase'
				  texte: [ :c | EbiosRMPageSources nomDe: c phase ]
				  largeur: 90
				  regle: (EbiosRMRegleSaisie nommeParmi: [ etude phasesAttaque ])
				  action: 'Changer la phase de la catégorie'
				  faire: [ :c :p | c phase: p ])
				 indication: 'Rentrer…';
				 yourself)
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :c | c description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire la catégorie d''actions'
				 faire: [ :c :texte | c description: texte ]);
		ajouterColonne: (self colonne: 'Actions' texte: [ :c | self nombreActionsDe: c ] largeur: 70).
	categories cle: 'operationnels.categories'.
	categories whenSupprimerDo: [ :desCategories | self retirer: desCategories ].
	categories whenSelectionDo: [ :c | self rafraichirBoutons ].
	ajouterCategorie := self newButton
		                    label: 'Ajouter une catégorie';
		                    help: 'Elle est ajoutée à la phase du filtre, ou à celle de la catégorie choisie.';
		                    action: [ self ajouterCategorie ];
		                    yourself.
	retirerCategorie := self newButton
		                    label: 'Retirer…';
		                    action: [ self retirer: categories tableau selectedItems ];
		                    yourself
]

{ #category : 'initialization' }
EbiosRMPageScenariosOperationnels >> initializePhases [

	| etude |
	etude := self etude.
	phases := self instantiate: EbiosRMListe.
	phases
		ajouterColonne: (self colonne: 'N°' texte: [ :p | (etude phasesAttaque identityIndexOf: p) printString ] largeur: 40);
		ajouterColonne: (self
				 colonne: 'Phase'
				 texte: [ :p | p libelle ifNil: [ '' ] ]
				 largeur: 120
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer la phase'
				 faire: [ :p :texte | p libelle: texte ]);
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :p | p description ]
				 largeur: 520
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire la phase'
				 faire: [ :p :texte | p description: texte ]);
		ajouterColonne: (self colonne: 'Catégories' texte: [ :p | (etude categoriesDe: p) size printString ] largeur: 85);
		ajouterColonne: (self colonne: 'Actions' texte: [ :p | self nombreActionsDe: p ] largeur: nil).
	phases cle: 'operationnels.phases'.
	phases whenSupprimerDo: [ :desPhases | self retirer: desPhases ].
	phases whenSelectionDo: [ :p | self rafraichirBoutons ].
	ajouterPhase := self newButton
		                label: 'Ajouter une phase';
		                help: 'Elle est ajoutée après la phase choisie, sinon à la fin de la séquence.';
		                action: [ self ajouterPhase ];
		                yourself.
	retirerPhase := self newButton
		                label: 'Retirer…';
		                action: [ self retirer: phases tableau selectedItems ];
		                yourself
]

{ #category : 'initialization' }
EbiosRMPageScenariosOperationnels >> initializePresenters [

	self initializeScenarios.
	self initializeEtapes.
	self initializeModes.
	self initializeActions.
	self initializeCategories.
	self initializePhases.
	onglets := self newNotebook.
	{
		('Scénarios' -> [ self pageScenarios ]).
		('Actions des scénarios' -> [ self pageEtapes ]).
		('Modes opératoires' -> [ self pageModes ]).
		('Actions élémentaires' -> [ self pageActions ]).
		('Catégories' -> [ self pageCategories ]).
		('Phases' -> [ self pagePhases ]) } do: [ :paire | onglets addPageTitle: paire key provider: paire value ].
	self clavierSuitOnglets: onglets
]

{ #category : 'importing' }
EbiosRMPageScenariosOperationnels >> modeleImport [
	"The list of the current tab of the base, merged by name (EXI_M4_04); the scenarios are not imported."

	(#( 'Scénarios' 'Actions des scénarios' 'Modes opératoires' ) includes: onglets selectedPage title) ifTrue: [ ^ nil ].
	onglets selectedPage title = 'Actions élémentaires' ifTrue: [ ^ self modeleImportActions ].
	onglets selectedPage title = 'Catégories' ifTrue: [ ^ self modeleImportCategories ].
	onglets selectedPage title = 'Phases' ifTrue: [ ^ self modeleImportPhases ].
	^ self modeleImportActions
]

{ #category : 'importing' }
EbiosRMPageScenariosOperationnels >> modeleImportActions [

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des actions élémentaires' racine: etude.
	modele colonne: (EbiosRMColonneImport
			 nom: 'Action élémentaire'
			 regle: EbiosRMRegleSaisie texte obligatoire
			 lire: [ :a | a libelle ]
			 ecrire: [ :a :v | a libelle: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Catégorie'
			 regle: (EbiosRMRegleSaisie nommeParmi: [ etude categoriesActions ])
			 lire: [ :a | a categorie ]
			 ecrire: [ :a :v |
				 | phase |
				 phase := a phasePropre.
				 a categorie: v.
				 a phase: phase ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Phase'
			 regle: (EbiosRMRegleSaisie nommeParmi: [ etude phasesAttaque ])
			 lire: [ :a | a phase ]
			 ecrire: [ :a :v | a phase: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :a | a description ] ecrire: [ :a :v | a description: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Techniques ATT&CK' regle: EbiosRMAttack regle lire: [ :a | a techniques ] ecrire: [ :a :v | a techniques: v ]).
	modele cle: 'Action élémentaire'.
	modele ignorer: #( 'Réf.' ).
	modele
		existants: [ etude actionsElementaires ]
		creer: [ EbiosRMActionElementaire new ]
		ajouter: [ :a | etude ajouter: a dans: #actionsElementaires ].
	^ modele
]

{ #category : 'importing' }
EbiosRMPageScenariosOperationnels >> modeleImportCategories [

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des catégories d''actions élémentaires' racine: etude.
	modele colonne: (EbiosRMColonneImport
			 nom: 'Catégorie d''actions'
			 regle: EbiosRMRegleSaisie texte obligatoire
			 lire: [ :c | c libelle ]
			 ecrire: [ :c :v | c libelle: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Phase'
			 regle: (EbiosRMRegleSaisie nommeParmi: [ etude phasesAttaque ])
			 lire: [ :c | c phase ]
			 ecrire: [ :c :v | c phase: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :c | c description ] ecrire: [ :c :v | c description: v ]).
	modele cle: 'Catégorie d''actions'.
	modele ignorer: #( 'Actions' ).
	modele
		existants: [ etude categoriesActions ]
		creer: [ EbiosRMCategorieAction new ]
		ajouter: [ :c | etude ajouter: c dans: #categoriesActions ].
	^ modele
]

{ #category : 'importing' }
EbiosRMPageScenariosOperationnels >> modeleImportPhases [

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des phases de la séquence d''attaque' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Phase' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :p | p libelle ] ecrire: [ :p :v | p libelle: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :p | p description ] ecrire: [ :p :v | p description: v ]).
	modele cle: 'Phase'.
	modele ignorer: #( 'N°' 'Catégories' 'Actions' ).
	modele
		existants: [ etude phasesAttaque ]
		creer: [ EbiosRMPhaseAttaque new ]
		ajouter: [ :p | etude ajouter: p dans: #phasesAttaque ].
	^ modele
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> nombreActionsDe: uneCategorieOuUnePhase [

	^ (self etude actionsDe: uneCategorieOuUnePhase) size printString
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> onglets [

	^ onglets
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> pageActions [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    add: ajouterAction width: 170;
						    add: retirerAction width: 100;
						    add: ajouterBase width: 170;
						    add: choisirTechniques width: 180;
						    yourself)
				   expand: false;
				   add: (self newLabel
						    label: 'Base de l''étude, selon la séquence d''attaque. Phase en gras : propre à l''action ; sinon, celle de sa catégorie.';
						    yourself)
				   expand: false;
				   add: actions;
				   yourself);
		  yourself
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> pageCategories [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    add: ajouterCategorie width: 170;
						    add: retirerCategorie width: 100;
						    yourself)
				   expand: false;
				   add: categories;
				   yourself);
		  yourself
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> pagePhases [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    add: ajouterPhase width: 170;
						    add: retirerPhase width: 100;
						    yourself)
				   expand: false;
				   add: (self newLabel
						    label: 'Les phases dans l''ordre de la séquence d''attaque : les graphes d''attaque de l''atelier 4 les présentent en colonnes.';
						    yourself)
				   expand: false;
				   add: phases;
				   yourself);
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> phases [

	^ phases
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> rafraichir [

	| etude |
	etude := self etude.
	scenarios elements: etude scenariosOperationnels.
	controle text: self texteControle.
	self rafraichirChoix.
	actions elements: etude actionsElementaires.
	categories elements: etude categoriesActions.
	phases elements: etude phasesAttaque.
	self rafraichirBoutons
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> rafraichirBoutons [

	| etape |
	etape := etapes selectedItem.
	retirerScenario enabled: scenarios tableau selectedItems notEmpty.
	ajouterEtape enabled: scenarioChoisi notNil.
	ajouterMode enabled: scenarioChoisi notNil.
	retirerEtape enabled: etape notNil.
	retirerMode enabled: modes selectedItem notNil.
	completerMode enabled: (self modeChoisi notNil and: [ (scenarioChoisi coherenceDe: self modeChoisi) complements notEmpty ]).
	monter enabled: (etape notNil and: [ scenarioChoisi notNil and: [ (scenarioChoisi numeroDe: etape) > 1 ] ]).
	descendre enabled: (etape notNil and: [ scenarioChoisi notNil and: [ (scenarioChoisi numeroDe: etape) between: 1 and: scenarioChoisi actions size - 1 ] ]).
	retirerAction enabled: actions tableau selectedItems notEmpty.
	choisirTechniques enabled: actions tableau selectedItems size = 1.
	retirerCategorie enabled: categories tableau selectedItems notEmpty.
	retirerPhase enabled: phases tableau selectedItems notEmpty
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> retirerActionBouton [

	^ retirerAction
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> ajouterEtape [
	"Add an action to the chosen scenario, after the selected one, else at the end; edit its name."

	| etape |
	scenarioChoisi ifNil: [ ^ self ].
	etape := scenarioChoisi ajouterAction: (EbiosRMActionScenario libelle: 'Nouvelle action') apres: etapes selectedItem.
	etapes selectItem: etape.
	etapes editerNouveau: etape colonne: (etapes columns detect: [ :each | each title = 'Action' ])
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> ajouterEtapeBouton [

	^ ajouterEtape
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> ajouterMode [

	| mode |
	scenarioChoisi ifNil: [ ^ self ].
	mode := scenarioChoisi ajouter: (EbiosRMModeOperatoire libelle: 'Nouveau mode opératoire') dans: #modes.
	modes selectItem: mode.
	modes editerNouveau: mode colonne: (modes columns detect: [ :each | each title = 'Mode opératoire' ])
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> ajouterModeBouton [

	^ ajouterMode
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> ajouterScenario [
	"Add an operational scenario, on the strategic scenario of the selected one; edit its name."

	| scenario |
	scenario := EbiosRMScenarioOperationnel libelle: 'Nouveau scénario opérationnel'.
	scenarios tableau selectedItems ifNotEmpty: [ :desScenarios | scenario scenarioStrategique: desScenarios first scenarioStrategique ].
	self
		ajouter: scenario
		dans: #scenariosOperationnels
		liste: scenarios
		colonne: 'Scénario opérationnel'.
	self choisirScenario: scenario
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> ajouterScenarioBouton [

	^ ajouterScenario
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> choisirScenario: unScenario [
	"Show the actions and operating modes of unScenario in their tabs."

	scenarioChoisi := unScenario.
	choixEtapes choix == unScenario ifFalse: [ choixEtapes choix: unScenario ].
	choixModes choix == unScenario ifFalse: [ choixModes choix: unScenario ].
	self rafraichirEtapes
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> choixEtapes [

	^ choixEtapes
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> choixModes [

	^ choixModes
]

{ #category : 'exporting' }
EbiosRMPageScenariosOperationnels >> contenusExportScenarios [

	| etude lien |
	etude := self etude.
	lien := [ :objet | EbiosRMPageScenarios texteDeLien: objet ].
	^ {
		  (EbiosRMContenuTableau
			   titre: 'Scénarios opérationnels'
			   entetes: #( 'Réf.' 'Scénario opérationnel' 'Scénario stratégique' 'Chemin d''attaque' 'Objectif visé' 'Modes opératoires' 'Description' )
			   lignes: (etude scenariosOperationnels collect: [ :s |
					    {
						    s reference.
						    (s libelle ifNil: [ '' ]).
						    (lien value: s scenarioStrategique).
						    (lien value: s chemin).
						    s texteObjectif.
						    (String lf join: (s modes withIndexCollect: [ :m :i | i printString , '. ' , (m libelle ifNil: [ '' ]) ])).
						    s description } ])).
		  (EbiosRMContenuTableau
			   titre: 'Actions des scénarios opérationnels'
			   entetes: #( 'Scénario' 'N°' 'Action' 'Action élémentaire' 'Phase' 'Bien support' 'Précédée de' 'Opérateur' 'Vers l''objectif' 'Modes opératoires' 'Description' )
			   lignes: (etude scenariosOperationnels flatCollect: [ :s |
					    s actions collect: [ :a |
						    {
							    s reference.
							    (s numeroDe: a) printString.
							    (a libelle ifNil: [ '' ]).
							    (lien value: a actionElementaire).
							    (EbiosRMPageSources nomDe: a phase).
							    (lien value: a bienSupport).
							    (s texteNumeros: a predecesseurs).
							    (a predecesseurs size > 1 ifTrue: [ a operateur asUppercase ] ifFalse: [ '' ]).
							    ((s versObjectif identityIncludes: a) ifTrue: [ 'oui' ] ifFalse: [ '' ]).
							    (s texteNumeros: (s modesDe: a)).
							    a description } ] ])).
		  (EbiosRMContenuTableau
			   titre: 'Modes opératoires'
			   entetes: #( 'Scénario' 'N°' 'Mode opératoire' 'Actions' 'Cohérence' 'Description' )
			   lignes: (etude scenariosOperationnels flatCollect: [ :s |
					    s modes collect: [ :m | { s reference. (s numeroDe: m) printString. (m libelle ifNil: [ '' ]). (s texteNumeros: m actions). (self texteCoherence: m dans: s). m description } ] ])) } , (etude scenariosOperationnels
		   select: [ :s | s actions notEmpty ]
		   thenCollect: [ :s |
			   (EbiosRMContenuDessin
				    titre: 'Scénario opérationnel ' , s reference , ' ' , (s libelle ifNil: [ '' ])
				    dessin: (EbiosRMGrapheDessin graphe: ((EbiosRMGrapheOperationnel scenario: s phases: etude phasesAttaque) methode: etude methodeVraisemblance; graphe))
				    largeur: 1000)
				   bePaysage;
				   yourself ])
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> controle [

	^ controle
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> deplacerEtape: unDecalage [

	| etape |
	etape := etapes selectedItem ifNil: [ ^ self ].
	(scenarioChoisi deplacer: etape de: unDecalage) ifTrue: [ etapes selectItem: etape ]
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> etapes [

	^ etapes
]

{ #category : 'initialization' }
EbiosRMPageScenariosOperationnels >> initializeEtapes [

	| etude regleNumeros |
	etude := self etude.
	choixEtapes := self instantiate: EbiosRMSelecteur.
	choixEtapes libelle: [ :s | EbiosRMPageScenarios texteDeLien: s ].
	choixEtapes whenChoixDo: [ :s | s == scenarioChoisi ifFalse: [ self choisirScenario: s ] ].
	regleNumeros := self regleNumeros.
	etapes := self instantiate: EbiosRMTableau.
	etapes
		addColumn: (self colonne: 'N°' texte: [ :a | (scenarioChoisi ifNil: [ 0 ] ifNotNil: [ :s | s numeroDe: a ]) printString ] largeur: 35);
		addColumn: (self
				 colonne: 'Action'
				 texte: [ :a | a libelle ifNil: [ '' ] ]
				 largeur: 200
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer l''action'
				 faire: [ :a :texte | a libelle: texte ]);
		addColumn: ((self
				  colonne: 'Action élémentaire'
				  texte: [ :a | EbiosRMPageScenarios texteDeLien: a actionElementaire ]
				  largeur: 130
				  regle: (EbiosRMRegleSaisie reference: [ etude actionsElementaires ] modele: 'AE11')
				  action: 'Choisir l''action élémentaire'
				  faire: [ :a :ae |
					  a actionElementaire: ae.
					  (ae notNil and: [ a libelle isNil or: [ a libelle = 'Nouvelle action' ] ]) ifTrue: [ a libelle: ae libelle ] ])
				 indication: 'AE11…';
				 yourself);
		addColumn: ((self
				  colonne: 'Phase'
				  texte: [ :a | EbiosRMPageSources nomDe: a phase ]
				  largeur: 75
				  regle: (EbiosRMRegleSaisie nommeParmi: [ etude phasesAttaque ])
				  action: 'Changer la phase de l''action'
				  faire: [ :a :p | a phase: p ])
				 displayBold: [ :a | a phasePropre notNil ];
				 yourself);
		addColumn: ((self
				  colonne: 'Bien support'
				  texte: [ :a | EbiosRMPageScenarios texteDeLien: a bienSupport ]
				  largeur: 120
				  regle: (EbiosRMRegleSaisie reference: [ etude biensSupports ] modele: 'BS1')
				  action: 'Choisir le bien support de l''action'
				  faire: [ :a :b | a bienSupport: b ])
				 indication: 'BS1…';
				 yourself);
		addColumn: ((self
				  colonne: 'Précédée de'
				  texte: [ :a | scenarioChoisi ifNil: [ '' ] ifNotNil: [ :s | s texteNumeros: a predecesseurs ] ]
				  largeur: 80
				  regle: regleNumeros
				  action: 'Relier l''action'
				  faire: [ :a :desActions | scenarioChoisi predecesseursDe: a sont: desActions ])
				 verifier: [ :a :desActions | scenarioChoisi verifierPredecesseursDe: a parmi: desActions ];
				 indication: '3, 4…';
				 yourself);
		addColumn: ((self
				  colonne: 'Opérateur'
				  texte: [ :a | a predecesseurs size > 1 ifTrue: [ a operateur asUppercase ] ifFalse: [ '' ] ]
				  largeur: 70
				  regle: (EbiosRMRegleSaisie new
						   setAnalyse: [ :texte |
							   | cle |
							   cle := EbiosRMCleTexte de: texte.
							   cle = 'et'
								   ifTrue: [ #et ]
								   ifFalse: [
									   (cle isEmpty or: [ cle = 'ou' ])
										   ifTrue: [ #ou ]
										   ifFalse: [ EbiosRMSaisieInvalide signal: 'ET (il faut toutes les actions qui précèdent) ou OU (une seule suffit).' ] ] ]
						   affichage: [ :o | o asUppercase ]
						   modele: 'ET ou OU'
						   vide: #ou;
						   propositions: [ { ('ET : il faut toutes les actions qui précèdent' -> 'ET'). ('OU : une seule suffit' -> 'OU') } ];
						   yourself)
				  action: 'Changer l''opérateur de l''action'
				  faire: [ :a :o | a operateur: o ])
				 modifiableSi: [ :a | a predecesseurs size > 1 ];
				 yourself);
		addColumn: ((self
				  colonne: 'Vers l''objectif'
				  texte: [ :a | (scenarioChoisi notNil and: [ scenarioChoisi versObjectif identityIncludes: a ]) ifTrue: [ 'oui' ] ifFalse: [ '' ] ]
				  largeur: 85
				  regle: EbiosRMRegleSaisie ouiNon
				  action: 'Relier l''action à l''objectif visé'
				  faire: [ :a :oui | scenarioChoisi mener: a aLObjectif: oui = true ])
				 indication: 'non';
				 yourself);
		addColumn: (self
				 colonne: 'Description'
				 texte: [ :a | a description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire l''action'
				 faire: [ :a :texte | a description: texte ]).
	etapes whenSelectionChangedDo: [
		self rafraichirBoutons.
		graphe selectionner: etapes selectedItem.
		etapes selectedItem ifNotNil: [ :a | graphe rendreVisible: a ] ].
	graphe := self instantiate: EbiosRMGraphePresenter.
	graphe
		differer;
		attendreTantQue: [ etapes estEnSaisie ].
	graphe whenClicDo: [ :noeud | (etapes items identityIncludes: noeud objet) ifTrue: [
			etapes selectItem: noeud objet.
			etapes montrer: noeud objet ] ].
	etapes whenSupprimerDo: [ :desEtapes | self retirer: desEtapes ].
	ajouterEtape := self newButton
		                label: 'Ajouter une action';
		                help: 'Après l''action choisie, sinon à la fin du scénario.';
		                action: [ self ajouterEtape ];
		                yourself.
	monter := self newButton
		          label: 'Monter';
		          action: [ self deplacerEtape: -1 ];
		          yourself.
	descendre := self newButton
		             label: 'Descendre';
		             action: [ self deplacerEtape: 1 ];
		             yourself.
	retirerEtape := self newButton
		                label: 'Retirer l''action';
		                action: [ self retirer: etapes selectedItems ];
		                yourself
]

{ #category : 'initialization' }
EbiosRMPageScenariosOperationnels >> initializeModes [

	choixModes := self instantiate: EbiosRMSelecteur.
	choixModes libelle: [ :s | EbiosRMPageScenarios texteDeLien: s ].
	choixModes whenChoixDo: [ :s | s == scenarioChoisi ifFalse: [ self choisirScenario: s ] ].
	modes := self instantiate: EbiosRMTableau.
	modes
		addColumn: (self colonne: 'N°' texte: [ :m | (scenarioChoisi ifNil: [ 0 ] ifNotNil: [ :s | s numeroDe: m ]) printString ] largeur: 35);
		addColumn: (self
				 colonne: 'Mode opératoire'
				 texte: [ :m | m libelle ifNil: [ '' ] ]
				 largeur: 300
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer le mode opératoire'
				 faire: [ :m :texte | m libelle: texte ]);
		addColumn: ((self
				  colonne: 'Actions'
				  texte: [ :m | scenarioChoisi ifNil: [ '' ] ifNotNil: [ :s | s texteNumeros: m actions ] ]
				  largeur: 170
				  regle: self regleNumeros
				  action: 'Changer les actions du mode opératoire'
				  faire: [ :m :desActions | m actions: desActions ])
				 indication: '1, 6, 13…';
				 displayColor: [ :m | (self estIncoherent: m) ifTrue: [ EbiosRMChampEvalue couleurForcee ] ifFalse: [ nil ] ];
				 displayBold: [ :m | self estIncoherent: m ];
				 yourself);
		addColumn: ((self
				  colonne: 'Description'
				  texte: [ :m | m description ]
				  largeur: nil
				  regle: EbiosRMRegleSaisie texte
				  action: 'Décrire le mode opératoire'
				  faire: [ :m :texte | m description: texte ])
				 lignesMaximum: 2;
				 yourself).
	modes whenSelectionChangedDo: [
		self rafraichirBoutons.
		self rafraichirMode ].
	self initializeActionsMode.
	modes whenSupprimerDo: [ :desModes | self retirer: desModes ].
	ajouterMode := self newButton
		               label: 'Ajouter un mode opératoire';
		               action: [ self ajouterMode ];
		               yourself.
	retirerMode := self newButton
		               label: 'Retirer le mode opératoire';
		               action: [ self retirer: modes selectedItems ];
		               yourself.
	completerMode := self newButton
		                 label: 'Compléter';
		                 help: 'Ajoute les actions manquantes quand les liens du scénario ne laissent pas le choix.';
		                 action: [ self completerMode ];
		                 yourself
]

{ #category : 'initialization' }
EbiosRMPageScenariosOperationnels >> initializeScenarios [

	| etude |
	etude := self etude.
	scenarios := self instantiate: EbiosRMListe.
	scenarios
		ajouterColonne: (self colonne: 'Réf.' texte: [ :s | s reference ] largeur: 50);
		ajouterColonne: (self
				 colonne: 'Scénario opérationnel'
				 texte: [ :s | s libelle ifNil: [ '' ] ]
				 largeur: 210
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer le scénario opérationnel'
				 faire: [ :s :texte | s libelle: texte ]);
		ajouterColonne: ((self
				  colonne: 'Scénario stratégique'
				  texte: [ :s | EbiosRMPageScenarios texteDeLien: s scenarioStrategique ]
				  largeur: 135
				  regle: (EbiosRMRegleSaisie reference: [ etude scenariosStrategiques ] modele: 'SS1')
				  action: 'Changer le scénario stratégique'
				  faire: [ :s :ss | s scenarioStrategique: ss ])
				 indication: 'SS1…';
				 yourself)
		filtrable: true;
		ajouterColonne: ((self
				  colonne: 'Chemin d''attaque'
				  texte: [ :s | EbiosRMPageScenarios texteDeLien: s chemin ]
				  largeur: 135
				  regle: (EbiosRMRegleSaisie reference: [ etude cheminsAttaque ] modele: 'CA1')
				  action: 'Changer le chemin d''attaque'
				  faire: [ :s :c | s chemin: c scenario: (c ifNil: [ s scenarioStrategique ] ifNotNil: [ etude scenarioDe: c ]) ])
				 indication: 'CA1…';
				 yourself);
		ajouterColonne: ((self
				  colonne: 'Objectif visé'
				  texte: [ :s | s texteObjectif ]
				  largeur: 135
				  regle: EbiosRMRegleSaisie texte
				  action: 'Nommer l''objectif visé du graphe'
				  faire: [ :s :texte | s libelleObjectif: texte ])
				 indication: 'Celui du couple SR/OV';
				 yourself);
		ajouterColonne: (self colonne: 'Actions' texte: [ :s | s actions size printString ] largeur: 55);
		ajouterColonne: (self colonne: 'Modes' texte: [ :s | s modes size printString ] largeur: 55);
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :s | s description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire le scénario opérationnel'
				 faire: [ :s :texte | s description: texte ]).
	scenarios cle: 'operationnels.scenarios' masqueesParDefaut: #( 'Actions' 'Modes' ).
	scenarios whenSupprimerDo: [ :desScenarios | self retirer: desScenarios ].
	scenarios whenSelectionDo: [ :s |
		s ifNotNil: [ self choisirScenario: s ].
		self rafraichirBoutons ].
	ajouterScenario := self newButton
		                   label: 'Ajouter un scénario';
		                   help: 'Sur le scénario stratégique du scénario choisi.';
		                   action: [ self ajouterScenario ];
		                   yourself.
	retirerScenario := self newButton
		                   label: 'Retirer…';
		                   help: 'Le scénario est retiré avec ses actions et ses modes opératoires.';
		                   action: [ self retirer: scenarios tableau selectedItems ];
		                   yourself.
	controle := self newText
		            beNotEditable;
		            yourself
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> modes [

	^ modes
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> barreChoix: unSelecteur [

	^ SpBoxLayout newLeftToRight
		  spacing: 8;
		  vAlignCenter;
		  add: 'Scénario opérationnel' expand: false;
		  add: unSelecteur width: 500;
		  yourself
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> pageEtapes [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (self barreChoix: choixEtapes) expand: false;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    add: ajouterEtape width: 160;
						    add: monter width: 80;
						    add: descendre width: 90;
						    add: retirerEtape width: 140;
						    yourself)
				   expand: false;
				   add: (self newLabel
						    label: '« Précédée de » : numéros des actions qui mènent à celle-ci ; à plusieurs, ET ou OU. Phase en gras : propre à l''action.';
						    yourself)
				   expand: false;
				   add: (SpPanedLayout newTopToBottom
						    positionOfSlider: 0.45;
						    add: etapes;
						    add: graphe;
						    yourself);
				   yourself);
		  yourself
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> pageModes [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (self barreChoix: choixModes) expand: false;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    add: ajouterMode width: 210;
						    add: retirerMode width: 190;
						    add: completerMode width: 100;
						    yourself)
				   expand: false;
				   add: (SpPanedLayout newTopToBottom
						    positionOfSlider: 0.3;
						    add: modes;
						    add: (SpBoxLayout newTopToBottom
								     spacing: 6;
								     add: controleMode height: 76;
								     add: (SpPanedLayout newLeftToRight
										      positionOfSlider: 0.48;
										      add: actionsMode;
										      add: grapheMode;
										      yourself);
								     yourself);
						    yourself);
				   yourself);
		  yourself
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> pageScenarios [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    add: ajouterScenario width: 170;
						    add: retirerScenario width: 100;
						    yourself)
				   expand: false;
				   add: scenarios;
				   add: controle height: 100;
				   yourself);
		  yourself
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> rafraichirChoix [
	"The scenarios to choose from follow the study; the one chosen stays when it is still there."

	| tous |
	tous := self etude scenariosOperationnels.
	choixEtapes valeurs: tous.
	choixModes valeurs: tous.
	(tous identityIncludes: scenarioChoisi) ifFalse: [ scenarioChoisi := tous ifEmpty: [ nil ] ifNotEmpty: [ tous first ] ].
	choixEtapes choix: scenarioChoisi.
	choixModes choix: scenarioChoisi.
	self rafraichirEtapes
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> rafraichirEtapes [

	| etape mode |
	etape := etapes selectedItem.
	mode := modes selectedItem.
	etapes items: (scenarioChoisi ifNil: [ #(  ) ] ifNotNil: [ :s | s actions ]).
	modes items: (scenarioChoisi ifNil: [ #(  ) ] ifNotNil: [ :s | s modes ]).
	(etape notNil and: [ etapes items identityIncludes: etape ]) ifTrue: [ etapes selectItem: etape ].
	self dessinerGraphe.
	(mode notNil and: [ modes items identityIncludes: mode ])
		ifTrue: [ modes selectItem: mode ]
		ifFalse: [ modes items ifNotEmpty: [ :desModes | modes selectItem: desModes first ] ].
	self rafraichirMode.
	self rafraichirBoutons
]

{ #category : 'importing' }
EbiosRMPageScenariosOperationnels >> raisonSansImport [

	^ 'Les scénarios opérationnels se saisissent dans l''application : ils relient des éléments de l''étude. La base d''actions élémentaires s''importe dans ses onglets.'
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> regleNumeros [
	"Numbers of actions of the chosen scenario: « 3, 4 5 »; empty: none."

	^ EbiosRMRegleSaisie new
		  setAnalyse: [ :texte |
			  scenarioChoisi
				  ifNil: [ #(  ) ]
				  ifNotNil: [ :s | s actionsDuTexte: texte ] ]
		  affichage: [ :desActions | scenarioChoisi ifNil: [ '' ] ifNotNil: [ :s | s texteNumeros: desActions ] ]
		  modele: ''
		  vide: #(  );
		  propositions: [ scenarioChoisi ifNil: [ #(  ) ] ifNotNil: [ :s | s actions withIndexCollect: [ :a :i | i printString , ' ' , (a libelle ifNil: [ '' ]) -> i printString ] ] ] separateurs: ',;';
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> scenarioChoisi [

	^ scenarioChoisi
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> scenarios [

	^ scenarios
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> texteControle [
	"What is missing in the operational scenarios (EXI_M4_01, EXI_M4_05)."

	| lignes etude |
	etude := self etude.
	lignes := OrderedCollection new.
	etude scenariosOperationnels do: [ :s |
		s scenarioStrategique ifNil: [ lignes add: '• ' , s reference , ' : sans scénario stratégique.' ].
		(s scenarioStrategique notNil and: [ s chemin isNil ]) ifTrue: [ lignes add: '• ' , s reference , ' : sans chemin d''attaque.' ].
		s actions ifEmpty: [ lignes add: '• ' , s reference , ' : sans action (onglet « Actions des scénarios »).' ].
		s actionsSansBienSupport ifNotEmpty: [ :desActions |
			lignes add: '• ' , s reference , ' : action' , (desActions size > 1 ifTrue: [ 's ' ] ifFalse: [ ' ' ]) , (s texteNumeros: desActions) , ' sans bien support.' ].
		(s actions select: [ :a | a phase isNil ]) ifNotEmpty: [ :desActions | lignes add: '• ' , s reference , ' : action' , (desActions size > 1 ifTrue: [ 's ' ] ifFalse: [ ' ' ]) , (s texteNumeros: desActions) , ' sans phase.' ].
		(s actions notEmpty and: [ s versObjectif isEmpty ]) ifTrue: [
			lignes add: '• ' , s reference , ' : aucune action ne mène à l''objectif visé (colonne « Vers l''objectif »).' ].
		(s versObjectif notEmpty and: [ s actionsSansIssue notEmpty ]) ifTrue: [
			| sans |
			sans := s actionsSansIssue.
			lignes add: '• ' , s reference , ' : action' , (sans size > 1 ifTrue: [ 's ' ] ifFalse: [ ' ' ]) , (s texteNumeros: sans) , ' ne mène'
				, (sans size > 1 ifTrue: [ 'nt' ] ifFalse: [ '' ]) , ' pas encore à l''objectif visé.' ].
		(s modes select: [ :m | m actions isEmpty ]) ifNotEmpty: [ :desModes | lignes add: '• ' , s reference , ' : mode' , (desModes size > 1 ifTrue: [ 's opératoires ' ] ifFalse: [ ' opératoire ' ]) , (s texteNumeros: desModes) , ' sans action.' ].
		s modesIncoherents do: [ :m |
			lignes add: '• ' , s reference , ' : mode opératoire ' , (s numeroDe: m) printString , ' incohérent : ' , (' ; ' join: (s coherenceDe: m) messages) , '.' ] ].
	(EbiosRMCoherenceEtude de: etude) actions do: [ :texte | lignes add: '• ' , texte ].
	(etude scenariosStrategiques select: [ :ss | (etude scenariosOperationnelsDe: ss) isEmpty ]) do: [ :ss |
		lignes add: '• ' , ss reference , ' : aucun scénario opérationnel.' ].
	^ lignes
		  ifEmpty: [ 'Contrôle : chaque scénario opérationnel a son scénario stratégique, son chemin et ses actions, chacune sur un bien support.' ]
		  ifNotEmpty: [ 'Contrôle des scénarios opérationnels :' , String cr , (String cr join: lignes) ]
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> descendreBouton [

	^ descendre
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> dessinerGraphe [
	"The graph of the chosen scenario, drawn again at each change (J43)."

	graphe graphe: (scenarioChoisi
			 ifNil: [ EbiosRMGrapheAttaque titre: '' phases: (self etude phasesAttaque collect: [ :p | p libelle ifNil: [ '' ] ]) ]
			 ifNotNil: [ :s | (EbiosRMGrapheOperationnel scenario: s phases: self etude phasesAttaque) methode: self etude methodeVraisemblance; graphe ]).
	graphe selectionner: etapes selectedItem
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> graphe [

	^ graphe
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> actionsMode [

	^ actionsMode
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> completerMode [

	| mode complements |
	mode := self modeChoisi ifNil: [ ^ self ].
	complements := (scenarioChoisi coherenceDe: mode) complements.
	complements ifEmpty: [ ^ self ].
	self executer: 'Compléter le mode opératoire' pendant: [
		mode actions: (scenarioChoisi actions select: [ :a | (mode actions identityIncludes: a) or: [ complements identityIncludes: a ] ]) ]
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> completerModeBouton [

	^ completerMode
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> controleMode [

	^ controleMode
]

{ #category : 'testing' }
EbiosRMPageScenariosOperationnels >> estIncoherent: unMode [

	^ scenarioChoisi notNil and: [ scenarioChoisi modesIncoherents identityIncludes: unMode ]
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> grapheMode [

	^ grapheMode
]

{ #category : 'initialization' }
EbiosRMPageScenariosOperationnels >> initializeActionsMode [
	"The actions of the scenario, those of the selected operating mode checked."

	| dedans |
	dedans := [ :a | self modeChoisi notNil and: [ self modeChoisi actions identityIncludes: a ] ].
	actionsMode := self instantiate: EbiosRMTableau.
	actionsMode
		beMultipleSelection;
		addColumn: ((EbiosRMColonne title: '' evaluated: [ :a | '' ])
				 width: 28;
				 icone: [ :a | EbiosRMPageSocle iconeCase: (dedans value: a) ];
				 auClic: [ :a | self modeChoisi ifNotNil: [ :m | scenarioChoisi basculer: a dansLeMode: m ] ];
				 aussiParEspace;
				 yourself);
		addColumn: (self colonne: 'N°' texte: [ :a | (scenarioChoisi ifNil: [ 0 ] ifNotNil: [ :s | s numeroDe: a ]) printString ] largeur: 32);
		addColumn: (self colonne: 'Action' texte: [ :a | a libelle ifNil: [ '' ] ] largeur: nil);
		addColumn: (self signaler: (self colonne: 'Précédée de' texte: [ :a | self textePrecedentes: a ] largeur: 85) si: [ :c :a | c predecesseursManquants anySatisfy: [ :paire | paire key == a ] ]);
		addColumn: (self signaler: (self colonne: 'Mène à' texte: [ :a | self texteSuites: a ] largeur: 75) si: [ :c :a | c actionsSansSuite identityIncludes: a ]).
	actionsMode columns do: [ :c | c displayBold: [ :a | dedans value: a ] ].
	grapheMode := self instantiate: EbiosRMGraphePresenter.
	"A click on the name of a mode edits it: the graph does not wait for the end, it would show the mode chosen before."
	grapheMode differer.
	grapheMode whenClicDo: [ :noeud | (actionsMode items identityIncludes: noeud objet) ifTrue: [
			actionsMode selectItem: noeud objet.
			actionsMode montrer: noeud objet ] ].
	actionsMode whenSelectionChangedDo: [ grapheMode selectionner: actionsMode selectedItem ].
	controleMode := self newText
		                beNotEditable;
		                yourself
]

{ #category : 'accessing' }
EbiosRMPageScenariosOperationnels >> modeChoisi [
	"The operating mode selected in the table, or nil."

	^ (scenarioChoisi notNil and: [ modes selectedItem notNil and: [ scenarioChoisi modes identityIncludes: modes selectedItem ] ])
		  ifTrue: [ modes selectedItem ]
		  ifFalse: [ nil ]
]

{ #category : 'actions' }
EbiosRMPageScenariosOperationnels >> rafraichirMode [
	"The check, the actions and the graph of the selected operating mode."

	| choisies mode |
	mode := self modeChoisi.
	choisies := actionsMode selectedItems.
	actionsMode items: (mode ifNil: [ #(  ) ] ifNotNil: [ scenarioChoisi actions ]).
	choisies := choisies select: [ :a | actionsMode items identityIncludes: a ].
	choisies ifNotEmpty: [ actionsMode selectItems: choisies ].
	controleMode text: self texteControleMode.
	grapheMode graphe: (scenarioChoisi
			 ifNil: [ EbiosRMGrapheAttaque titre: '' phases: (self etude phasesAttaque collect: [ :p | p libelle ifNil: [ '' ] ]) ]
			 ifNotNil: [ :s | (EbiosRMGrapheOperationnel scenario: s phases: self etude phasesAttaque) modeMontre: mode; graphe ]).
	(mode notNil and: [ mode actions notEmpty ]) ifTrue: [ grapheMode rendreVisible: (self actionAMontrer: mode) ]
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> actionAMontrer: unMode [
	"The first action of the mode where a link is missing, else its first action."

	| coherence |
	coherence := scenarioChoisi coherenceDe: unMode.
	coherence predecesseursManquants ifNotEmpty: [ :manquants | ^ manquants first key ].
	^ coherence actionsSansSuite ifEmpty: [ unMode actions first ] ifNotEmpty: [ :sansSuite | sansSuite first ]
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> signaler: uneColonne si: unBloc [
	"Orange where unBloc answers true for the check of the selected mode and an action of this mode."

	^ uneColonne
		  displayColor: [ :a |
			  | mode |
			  mode := self modeChoisi.
			  (mode notNil and: [ (mode actions identityIncludes: a) and: [ unBloc value: (scenarioChoisi coherenceDe: mode) value: a ] ])
				  ifTrue: [ EbiosRMChampEvalue couleurForcee ]
				  ifFalse: [ nil ] ];
		  yourself
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> texteCoherence: unMode dans: unScenario [
	"For the export: « Oui », or what is wrong."

	| messages |
	unMode actions ifEmpty: [ ^ 'Sans action' ].
	messages := (unScenario coherenceDe: unMode) messages.
	^ messages ifEmpty: [ 'Oui' ] ifNotEmpty: [ 'Non : ' , (' ; ' join: messages) ]
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> texteControleMode [

	| mode messages debut |
	mode := self modeChoisi.
	mode ifNil: [
		^ (scenarioChoisi isNil or: [ scenarioChoisi modes isEmpty ])
			  ifTrue: [ 'Aucun mode opératoire. Un mode opératoire est une façon d''atteindre l''objectif visé en suivant les liens du scénario.' ]
			  ifFalse: [ 'Choisissez un mode opératoire.' ] ].
	debut := 'Mode opératoire ' , (scenarioChoisi numeroDe: mode) printString.
	mode actions ifEmpty: [ ^ debut , ' : cochez ses actions, de la première jusqu''à l''objectif visé.' ].
	messages := (scenarioChoisi coherenceDe: mode) messages.
	messages ifEmpty: [ ^ debut , ' : cohérent, de sa première action à l''objectif visé.' ].
	debut := debut , ' incohérent' , (self etude methodeVraisemblance = 'expresse' ifTrue: [ ' :' ] ifFalse: [ ' (vraisemblance du scénario non calculée) :' ]).
	^ debut , String cr , (String cr join: (messages collect: [ :m | '• ' , m , '.' ]))
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> textePrecedentes: uneAction [
	"« 3, 4, 5 (OU) »; empty for a first action."

	| texte |
	scenarioChoisi ifNil: [ ^ '' ].
	texte := scenarioChoisi texteNumeros: uneAction predecesseurs.
	^ uneAction predecesseurs size > 1
		  ifTrue: [ texte , ' (' , uneAction operateur asUppercase , ')' ]
		  ifFalse: [ texte ]
]

{ #category : 'private' }
EbiosRMPageScenariosOperationnels >> texteSuites: uneAction [
	"The actions that follow it, and « objectif »."

	| textes |
	scenarioChoisi ifNil: [ ^ '' ].
	textes := OrderedCollection new.
	(scenarioChoisi successeursDe: uneAction) ifNotEmpty: [ :suites | textes add: (scenarioChoisi texteNumeros: suites) ].
	(scenarioChoisi versObjectif identityIncludes: uneAction) ifTrue: [ textes add: 'objectif' ].
	^ ', ' join: textes
]
