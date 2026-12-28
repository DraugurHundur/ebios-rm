"
I am the page of activity 2.a, « Identifier les sources de risque et les objectifs visés » (EXI_M2_01 to EXI_M2_03). One tab for each list, each a filterable table (EbiosRMListe, J21) with its buttons:
- « Sources de risque »: name, category (typed by its name: « etat » gives « Organisation étatique »), description, and the target objectives of the risk origin, read only;
- « Couples SR/OV »: the table of the guide (p. 37 of v1.5): the risk origin, typed as its reference (« SR1 »), the target objective in words, its category. A risk origin may have several couples;
- « Catégories de sources » and « Catégories d'objectifs »: the generic categories, those of the fiche méthode n° 4 in a new study, that the user adds, renames, describes or deletes (EXI_M2_01, EXI_M2_02). Deleting a category leaves the elements that used it without category, after a question that names them.

The cells of references and categories propose their values as the user types (EbiosRMCompletionCellule). Every change is one action of the journal. « Exporter la page… » writes the couples (the table of the guide), the risk origins and both lists of categories; « Importer dans la page… » fills the list of the current tab, and merges a file of categories with those of the study (EXI_M2_03): a category of the same name is kept or updated, as chosen.
"
Class {
	#name : 'EbiosRMPageSources',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'onglets',
		'sources',
		'couples',
		'categoriesSources',
		'categoriesObjectifs',
		'ajouterSource',
		'retirerSource',
		'ajouterCouple',
		'retirerCouple',
		'ajouterCategorieSource',
		'retirerCategorieSource',
		'ajouterCategorieObjectif',
		'retirerCategorieObjectif'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageSources class >> activite [

	^ '2a'
]

{ #category : 'private' }
EbiosRMPageSources class >> nomDe: uneCategorie [

	^ uneCategorie ifNil: [ '' ] ifNotNil: [ uneCategorie libelle ifNil: [ '' ] ]
]

{ #category : 'private' }
EbiosRMPageSources class >> texteDeSource: uneSource [
	"« SR1 Activiste »."

	^ uneSource
		  ifNil: [ '' ]
		  ifNotNil: [ uneSource reference , ' ' , (uneSource libelle ifNil: [ '' ]) ]
]

{ #category : 'actions' }
EbiosRMPageSources >> ajouterCategorieObjectif [

	self
		ajouter: (EbiosRMCategorieObjectif libelle: 'Nouvelle catégorie' description: '')
		dans: #categoriesObjectifs
		liste: categoriesObjectifs
		colonne: 'Catégorie d''objectif visé'
]

{ #category : 'actions' }
EbiosRMPageSources >> ajouterCategorieSource [

	self
		ajouter: (EbiosRMCategorieSource libelle: 'Nouvelle catégorie' description: '')
		dans: #categoriesSources
		liste: categoriesSources
		colonne: 'Catégorie de source de risque'
]

{ #category : 'actions' }
EbiosRMPageSources >> ajouterCouple [
	"Add a couple to the risk origin chosen in the filter, else to the risk origin of the selected couple, else to the last risk origin; edit its target objective. Without any risk origin, the button is disabled."

	| source |
	source := self sourceDuFiltre ifNil: [
		          couples tableau selectedItems
			          ifEmpty: [ self etude sourcesRisque ifEmpty: [ ^ self ] ifNotEmpty: [ :desSources | desSources last ] ]
			          ifNotEmpty: [ :desCouples | desCouples first source ] ].
	self
		ajouter: (EbiosRMCouple source: source objectif: 'Nouvel objectif visé' categorie: nil)
		dans: #couples
		liste: couples
		colonne: 'Objectif visé'
]

{ #category : 'accessing' }
EbiosRMPageSources >> ajouterCoupleBouton [

	^ ajouterCouple
]

{ #category : 'actions' }
EbiosRMPageSources >> ajouterSource [

	self
		ajouter: (EbiosRMSourceRisque libelle: 'Nouvelle source de risque' categorie: nil)
		dans: #sourcesRisque
		liste: sources
		colonne: 'Source de risque'
]

{ #category : 'accessing' }
EbiosRMPageSources >> ajouterSourceBouton [

	^ ajouterSource
]

{ #category : 'accessing' }
EbiosRMPageSources >> categoriesObjectifs [

	^ categoriesObjectifs
]

{ #category : 'accessing' }
EbiosRMPageSources >> categoriesSources [

	^ categoriesSources
]

{ #category : 'initialization' }
EbiosRMPageSources >> connectPresenters [

	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageSources >> contenusExport [
	"The couples, as the table of the guide (p. 37 of v1.5), then the risk origins and both lists of categories."

	| etude |
	etude := self etude.
	^ {
		  (EbiosRMContenuTableau
			   titre: 'Sources de risque et objectifs visés'
			   entetes: #( 'Source de risque' 'Objectif visé' 'Réf.' 'Catégorie de source' 'Catégorie d''objectif' )
			   lignes: (etude couples collect: [ :c |
					    {
						    (self class texteDeSource: c source).
						    c libelle.
						    c designationCourte.
						    (self class nomDe: (c source ifNotNil: [ :s | s categorie ])).
						    (self class nomDe: c categorie) } ])).
		  (EbiosRMContenuTableau
			   titre: 'Sources de risque'
			   entetes: #( 'Réf.' 'Source de risque' 'Catégorie' 'Description' 'Objectifs visés' )
			   lignes: (etude sourcesRisque collect: [ :s |
					    { s reference. s libelle. (self class nomDe: s categorie). s description. self referencesCouplesDe: s } ])).
		  (EbiosRMContenuTableau
			   titre: 'Catégories de sources de risque'
			   entetes: #( 'Catégorie de source de risque' 'Description' )
			   lignes: (etude categoriesSources collect: [ :c | { c libelle. c description } ])) enAnnexe.
		  (EbiosRMContenuTableau
			   titre: 'Catégories d''objectifs visés'
			   entetes: #( 'Catégorie d''objectif visé' 'Description' )
			   lignes: (etude categoriesObjectifs collect: [ :c | { c libelle. c description } ])) enAnnexe }
]

{ #category : 'accessing' }
EbiosRMPageSources >> couples [

	^ couples
]

{ #category : 'layout' }
EbiosRMPageSources >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: onglets;
		  yourself
]

{ #category : 'initialization' }
EbiosRMPageSources >> initializeCategories: nomAttribut titre: unTitre cle: uneCle [
	"A list of categories: name, description, and the elements that use each one."

	| liste |
	liste := self instantiate: EbiosRMListe.
	liste
		ajouterColonne: (self
				 colonne: unTitre
				 texte: [ :c | c libelle ifNil: [ '' ] ]
				 largeur: 220
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer la catégorie'
				 faire: [ :c :texte | c libelle: texte ]);
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :c | c description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire la catégorie'
				 faire: [ :c :texte | c description: texte ]);
		ajouterColonne: (self colonne: 'Utilisée par' texte: [ :c | self referencesUtilisant: c ] largeur: 110).
	liste cle: uneCle.
	liste whenSupprimerDo: [ :desCategories | self retirer: desCategories ].
	liste whenSelectionDo: [ :c | self rafraichirBoutons ].
	^ liste
]

{ #category : 'initialization' }
EbiosRMPageSources >> initializeCouples [

	couples := self instantiate: EbiosRMListe.
	couples
		ajouterColonne: (self colonne: 'Réf.' texte: [ :c | c reference ] largeur: 50);
		ajouterColonne: ((self
				  colonne: 'Source de risque'
				  texte: [ :c | self class texteDeSource: c source ]
				  largeur: 170
				  regle: ((EbiosRMRegleSaisie reference: [ self etude sourcesRisque ] modele: 'SR1') obligatoire; yourself)
				  action: 'Changer la source de risque du couple'
				  faire: [ :c :s | c source: s ])
				 indication: 'SR1';
				 yourself)
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Objectif visé'
				 texte: [ :c | c libelle ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Changer l''objectif visé'
				 faire: [ :c :texte | c libelle: texte ]);
		ajouterColonne: ((self
				  colonne: 'Catégorie d''objectif'
				  texte: [ :c | self class nomDe: c categorie ]
				  largeur: 170
				  regle: (EbiosRMRegleSaisie nommeParmi: [ self etude categoriesObjectifs ])
				  action: 'Changer la catégorie de l''objectif visé'
				  faire: [ :c :uneCategorie | c categorie: uneCategorie ])
				 indication: 'Espionnage, Lucratif…';
				 yourself)
		filtrable: true.
	couples cle: 'sources.couples'.
	couples whenSupprimerDo: [ :desCouples | self retirer: desCouples ].
	couples whenSelectionDo: [ :c | self rafraichirBoutons ].
	ajouterCouple := self newButton
		                 label: 'Ajouter un couple SR/OV';
		                 action: [ self ajouterCouple ];
		                 yourself.
	retirerCouple := self newButton
		                 label: 'Retirer…';
		                 action: [ self retirer: couples tableau selectedItems ];
		                 yourself
]

{ #category : 'initialization' }
EbiosRMPageSources >> initializePresenters [

	self initializeSources.
	self initializeCouples.
	categoriesSources := self initializeCategories: #categoriesSources titre: 'Catégorie de source de risque' cle: 'sources.categoriesSources'.
	categoriesObjectifs := self initializeCategories: #categoriesObjectifs titre: 'Catégorie d''objectif visé' cle: 'sources.categoriesObjectifs'.
	ajouterCategorieSource := self newButton
		                          label: 'Ajouter une catégorie';
		                          action: [ self ajouterCategorieSource ];
		                          yourself.
	retirerCategorieSource := self newButton
		                          label: 'Retirer…';
		                          action: [ self retirer: categoriesSources tableau selectedItems ];
		                          yourself.
	ajouterCategorieObjectif := self newButton
		                            label: 'Ajouter une catégorie';
		                            action: [ self ajouterCategorieObjectif ];
		                            yourself.
	retirerCategorieObjectif := self newButton
		                            label: 'Retirer…';
		                            action: [ self retirer: categoriesObjectifs tableau selectedItems ];
		                            yourself.
	onglets := self newNotebook.
	{
		('Sources de risque' -> [ self pageListe: sources boutons: { ajouterSource. retirerSource } ]).
		('Couples SR/OV' -> [ self pageListe: couples boutons: { ajouterCouple. retirerCouple } ]).
		('Catégories de sources' -> [ self pageListe: categoriesSources boutons: { ajouterCategorieSource. retirerCategorieSource } ]).
		('Catégories d''objectifs' -> [ self pageListe: categoriesObjectifs boutons: { ajouterCategorieObjectif. retirerCategorieObjectif } ]) }
		do: [ :paire | onglets addPageTitle: paire key provider: paire value ].
	self clavierSuitOnglets: onglets
]

{ #category : 'initialization' }
EbiosRMPageSources >> initializeSources [

	sources := self instantiate: EbiosRMListe.
	sources
		ajouterColonne: (self colonne: 'Réf.' texte: [ :s | s reference ] largeur: 50);
		ajouterColonne: (self
				 colonne: 'Source de risque'
				 texte: [ :s | s libelle ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer la source de risque'
				 faire: [ :s :texte | s libelle: texte ]);
		ajouterColonne: ((self
				  colonne: 'Catégorie'
				  texte: [ :s | self class nomDe: s categorie ]
				  largeur: 170
				  regle: (EbiosRMRegleSaisie nommeParmi: [ self etude categoriesSources ])
				  action: 'Changer la catégorie de la source de risque'
				  faire: [ :s :uneCategorie | s categorie: uneCategorie ])
				 indication: 'Concurrent, Activiste…';
				 yourself)
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :s | s description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire la source de risque'
				 faire: [ :s :texte | s description: texte ]);
		ajouterColonne: (self colonne: 'Objectifs visés' texte: [ :s | self referencesCouplesDe: s ] largeur: 100).
	sources cle: 'sources.sourcesRisque'.
	sources whenSupprimerDo: [ :desSources | self retirer: desSources ].
	sources whenSelectionDo: [ :s | self rafraichirBoutons ].
	ajouterSource := self newButton
		                 label: 'Ajouter une source de risque';
		                 action: [ self ajouterSource ];
		                 yourself.
	retirerSource := self newButton
		                 label: 'Retirer…';
		                 action: [ self retirer: sources tableau selectedItems ];
		                 yourself
]

{ #category : 'importing' }
EbiosRMPageSources >> modeleImport [
	"The list of the current tab."

	| index |
	index := onglets pages indexOf: onglets selectedPage.
	index = 1 ifTrue: [ ^ self modeleImportSources ].
	index = 2 ifTrue: [ ^ self modeleImportCouples ].
	index = 3 ifTrue: [ ^ self modeleImportCategories: #categoriesSources classe: EbiosRMCategorieSource titre: 'Catégorie de source de risque' ].
	index = 4 ifTrue: [ ^ self modeleImportCategories: #categoriesObjectifs classe: EbiosRMCategorieObjectif titre: 'Catégorie d''objectif visé' ].
	^ nil
]

{ #category : 'importing' }
EbiosRMPageSources >> modeleImportCategories: nomAttribut classe: uneClasse titre: unTitre [
	"A knowledge base of categories, merged with those of the study by name (EXI_M2_03)."

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des catégories' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: unTitre regle: EbiosRMRegleSaisie texte obligatoire lire: [ :c | c libelle ] ecrire: [ :c :v | c libelle: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :c | c description ] ecrire: [ :c :v | c description: v ]).
	modele cle: unTitre.
	modele ignorer: #( 'Utilisée par' ).
	modele existants: [ etude perform: nomAttribut ] creer: [ uneClasse new ] ajouter: [ :c | etude ajouter: c dans: nomAttribut ].
	^ modele
]

{ #category : 'importing' }
EbiosRMPageSources >> modeleImportCouples [

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des couples SR/OV' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Objectif visé' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :c | c libelle ] ecrire: [ :c :v | c libelle: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Source de risque'
			 regle: ((EbiosRMRegleSaisie reference: [ etude sourcesRisque ] modele: 'SR1') obligatoire; yourself)
			 lire: [ :c | c source ]
			 ecrire: [ :c :v | c source: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Catégorie d''objectif'
			 regle: (EbiosRMRegleSaisie nommeParmi: [ etude categoriesObjectifs ])
			 lire: [ :c | c categorie ]
			 ecrire: [ :c :v | c categorie: v ]).
	modele cle: 'Objectif visé'.
	modele ignorer: #( 'Réf.' ).
	modele existants: [ etude couples ] creer: [ EbiosRMCouple new ] ajouter: [ :c | etude ajouter: c dans: #couples ].
	^ modele
]

{ #category : 'importing' }
EbiosRMPageSources >> modeleImportSources [

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des sources de risque' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Source de risque' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :s | s libelle ] ecrire: [ :s :v | s libelle: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Catégorie'
			 regle: (EbiosRMRegleSaisie nommeParmi: [ etude categoriesSources ])
			 lire: [ :s | s categorie ]
			 ecrire: [ :s :v | s categorie: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :s | s description ] ecrire: [ :s :v | s description: v ]).
	modele cle: 'Source de risque'.
	modele ignorer: #( 'Réf.' 'Objectifs visés' ).
	modele existants: [ etude sourcesRisque ] creer: [ EbiosRMSourceRisque new ] ajouter: [ :s | etude ajouter: s dans: #sourcesRisque ].
	^ modele
]

{ #category : 'accessing' }
EbiosRMPageSources >> onglets [

	^ onglets
]

{ #category : 'private' }
EbiosRMPageSources >> pageListe: uneListe boutons: desBoutons [
	"The buttons over the list, in one box shown in the tab."

	| barre |
	barre := SpBoxLayout newLeftToRight spacing: 8.
	desBoutons do: [ :each | barre add: each width: (each label size * 8 + 30 max: 100) ].
	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: barre expand: false;
				   add: uneListe;
				   yourself);
		  yourself
]

{ #category : 'actions' }
EbiosRMPageSources >> rafraichir [

	| etude |
	etude := self etude.
	sources elements: etude sourcesRisque.
	couples elements: etude couples.
	categoriesSources elements: etude categoriesSources.
	categoriesObjectifs elements: etude categoriesObjectifs.
	self rafraichirBoutons
]

{ #category : 'actions' }
EbiosRMPageSources >> rafraichirBoutons [

	retirerSource enabled: sources tableau selectedItems notEmpty.
	ajouterCouple enabled: self etude sourcesRisque notEmpty.
	ajouterCouple help: (self etude sourcesRisque
			 ifEmpty: [ 'Ajoutez d''abord une source de risque.' ]
			 ifNotEmpty: [ 'Le couple est ajouté à la source de risque du filtre, ou à celle du couple choisi.' ]).
	retirerCouple enabled: couples tableau selectedItems notEmpty.
	retirerCategorieSource enabled: categoriesSources tableau selectedItems notEmpty.
	retirerCategorieObjectif enabled: categoriesObjectifs tableau selectedItems notEmpty
]

{ #category : 'private' }
EbiosRMPageSources >> referencesCouplesDe: uneSource [

	^ ', ' join: ((self etude couplesDe: uneSource) collect: [ :c | c reference ])
]

{ #category : 'private' }
EbiosRMPageSources >> referencesUtilisant: uneCategorie [
	"The references of the risk origins or couples in uneCategorie."

	| etude |
	etude := self etude.
	^ ', ' join: (((etude sourcesRisque , etude couples) select: [ :each | each categorie == uneCategorie ]) collect: [ :each | each reference ])
]

{ #category : 'private' }
EbiosRMPageSources >> sourceDuFiltre [
	"Answer the risk origin chosen in the criterion « Source de risque » of the couples, or nil."

	| colonne texte |
	colonne := couples colonnesVisibles detect: [ :each | each title = 'Source de risque' ] ifNone: [ ^ nil ].
	texte := (couples critereDe: colonne) choix ifNil: [ ^ nil ].
	^ self etude sourcesRisque detect: [ :s | (self class texteDeSource: s) = texte ] ifNone: [ nil ]
]

{ #category : 'accessing' }
EbiosRMPageSources >> sources [

	^ sources
]
