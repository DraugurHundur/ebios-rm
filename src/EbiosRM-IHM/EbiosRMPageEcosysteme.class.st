"
I am the page of activity 3.a, « Construire la cartographie de menace numérique de l'écosystème », (J34 to J36, EXI_M3_01 to EXI_M3_17): five tabs.

- « Parties prenantes »: the stakeholders of the ecosystem, each with a reference, a name, a category, the nature of its category and a description. A change of category gives the next reference of the new one (C4, P2…).
- « Dangerosité »: the grid of the fiche méthode n° 5 (J35). For each stakeholder, a level of each criterion; the dangerousness computed by (dependence × penetration) / (cyber maturity × trust), each level raised to the weight of its criterion; the user may type another one, shown in bold (EXI_M3_11, EXI_M3_15), and emptying the cell gives the computation back; the zone given by the thresholds; whether the user retains it as critical (EXI_M3_14: a click on the box, or the space bar); the justification (EXI_M3_10).
- « Cartographie »: the map of the initial dangerousness (EbiosRMCartographieDangerosite, EXI_M3_13), filtered by nature, category or on the critical stakeholders (EXI_M3_17); a click on a point retains it as critical, or no longer; « Retenir danger et contrôle » retains those the fiche méthode n° 5 advises.
- « Catégories »: the categories of stakeholders, those of the knowledge base in a new study: name, nature (« Externe » or « Interne »), code of the references, description, and the stakeholders that use each one. A change of code gives the stakeholders of the category the references of the new code.

« Importer dans la page… » imports into the tab shown: stakeholders, or categories merged by name (EXI_M3_03). The imported stakeholders may bring their levels.
- « Critères et seuils »: the thresholds of the zones of watch, control and danger (EXI_M3_12, those of the guide in a new study), the weight of each criterion (EXI_M3_09), and the metrics of each criterion (EbiosRMEditeurCriteres, EXI_M3_08).

« Exporter la page… » writes the stakeholders, the grid, the categories, the thresholds and the metrics.
"
Class {
	#name : 'EbiosRMPageEcosysteme',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'partiesPrenantes',
		'categories',
		'onglets',
		'ajouterPartiePrenante',
		'retirerPartiePrenante',
		'ajouterCategorie',
		'retirerCategorie',
		'dangerosite',
		'criteres',
		'editeurCriteres',
		'seuils',
		'aideDangerosite',
		'cartographie',
		'radar',
		'filtreNature',
		'filtreCategorie',
		'critiquesSeulement',
		'noteRadar',
		'retenirDangereuses',
		'enMiseAJour'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageEcosysteme class >> activite [

	^ '3a'
]

{ #category : 'actions' }
EbiosRMPageEcosysteme >> ajouterCategorie [

	self
		ajouter: (EbiosRMCategoriePartiePrenante libelle: 'Nouvelle catégorie' description: '' nature: 'Externe' code: '')
		dans: #categoriesPartiesPrenantes
		liste: categories
		colonne: 'Catégorie de parties prenantes'
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> ajouterCategorieBouton [

	^ ajouterCategorie
]

{ #category : 'actions' }
EbiosRMPageEcosysteme >> ajouterPartiePrenante [
	"Add a stakeholder to the category chosen in the filter, else to that of the selected stakeholder, else to none; edit its name."

	| categorie |
	categorie := self categorieDuFiltre ifNil: [
		             partiesPrenantes tableau selectedItems
			             ifEmpty: [ nil ]
			             ifNotEmpty: [ :desParties | desParties first categorie ] ].
	self
		ajouter: (EbiosRMPartiePrenante libelle: 'Nouvelle partie prenante' categorie: categorie)
		dans: #partiesPrenantes
		liste: partiesPrenantes
		colonne: 'Partie prenante'
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> ajouterPartiePrenanteBouton [

	^ ajouterPartiePrenante
]

{ #category : 'private' }
EbiosRMPageEcosysteme >> categorieDuFiltre [
	"Answer the category chosen in the criterion « Catégorie » of the stakeholders, or nil."

	| colonne texte |
	colonne := partiesPrenantes colonnesVisibles detect: [ :each | each title = 'Catégorie' ] ifNone: [ ^ nil ].
	texte := (partiesPrenantes critereDe: colonne) choix ifNil: [ ^ nil ].
	^ self etude categoriesPartiesPrenantes detect: [ :c | c libelle = texte ] ifNone: [ nil ]
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> categories [

	^ categories
]

{ #category : 'initialization' }
EbiosRMPageEcosysteme >> connectPresenters [

	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	filtreNature whenSelectedItemChangedDo: [ :x | enMiseAJour == true ifFalse: [ self rafraichirRadar ] ].
	filtreCategorie whenSelectedItemChangedDo: [ :x | enMiseAJour == true ifFalse: [ self dessinerRadar ] ].
	critiquesSeulement whenChangedDo: [ :x | self rafraichirRadar ].
	radar whenClicDo: [ :point |
		self executer: (point objet estCritique
				 ifTrue: [ 'Ne plus retenir la partie prenante comme critique' ]
				 ifFalse: [ 'Retenir la partie prenante comme critique' ])
			pendant: [ point objet basculerCritique ] ].
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageEcosysteme >> contenusExport [
	"The stakeholders, as the table of the guide (p. 47 of v1.5), then the categories."

	| etude |
	etude := self etude.
	^ {
		  (EbiosRMContenuTableau
			   titre: 'Parties prenantes de l''écosystème'
			   entetes: #( 'Catégorie' 'Réf.' 'Partie prenante' 'Nature' 'Description' )
			   lignes: (etude partiesPrenantes collect: [ :p |
					    {
						    (EbiosRMPageSources nomDe: p categorie).
						    p reference.
						    p libelle.
						    (p nature ifNil: [ '' ]).
						    p description } ])).
		  (EbiosRMContenuTableau
			   titre: 'Dangerosité des parties prenantes'
			   entetes: #( 'Réf.' 'Partie prenante' ) , (etude criteresDangerosite collect: [ :c | c nom ]) , #( 'Dangerosité' 'Zone' 'Critique' 'Justification' )
			   lignes: (etude partiesPrenantes collect: [ :p |
					    { p reference. p libelle } , (etude criteresDangerosite collect: [ :c | (p niveauPour: c) ifNil: [ '' ] ifNotNil: [ :n | n libelle ] ])
					    , { (self texteExportDangerositeDe: p). ((etude zoneDe: (etude dangerositeDe: p)) ifNil: [ '' ]). (p estCritique ifTrue: [ 'Oui' ] ifFalse: [ '' ]). p justification } ])).
		  (EbiosRMContenuTableau
			   titre: 'Seuils et critères'
			   entetes: #( 'Élément' 'Valeur' )
			   lignes: ((#( 'Seuil de veille' 'Seuil de contrôle' 'Seuil de danger' ) with: etude seuilsDangerosite reversed collect: [ :nom :v |
					     { nom. (EbiosRMRegleSaisie texteDeNombre: v) } ]) , (etude criteresDangerosite collect: [ :c |
					     { ('Poids du critère « ' , c nom , ' »'). (EbiosRMRegleSaisie texteDeNombre: c poids) } ]) , { { 'Formule'. self formule } })).
		  (EbiosRMContenuTableau
			   titre: 'Catégories de parties prenantes'
			   entetes: #( 'Catégorie de parties prenantes' 'Nature' 'Code des références' 'Description' )
			   lignes: (etude categoriesPartiesPrenantes collect: [ :c | { c libelle. (c nature ifNil: [ '' ]). c code. c description } ])) enAnnexe } , (editeurCriteres contenusExport do: [ :c | c enAnnexe ]) , self contenusRadar
]

{ #category : 'layout' }
EbiosRMPageEcosysteme >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: onglets;
		  yourself
]

{ #category : 'initialization' }
EbiosRMPageEcosysteme >> initializeCategories [

	categories := self instantiate: EbiosRMListe.
	categories
		ajouterColonne: (self
				 colonne: 'Catégorie de parties prenantes'
				 texte: [ :c | c libelle ifNil: [ '' ] ]
				 largeur: 220
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer la catégorie'
				 faire: [ :c :texte | c libelle: texte ]);
		ajouterColonne: ((self
				  colonne: 'Nature'
				  texte: [ :c | c nature ifNil: [ '' ] ]
				  largeur: 80
				  regle: (EbiosRMRegleSaisie parmi: EbiosRMCategoriePartiePrenante natures)
				  action: 'Changer la nature de la catégorie'
				  faire: [ :c :uneNature | c nature: uneNature ])
				 indication: 'Externe, Interne';
				 yourself)
		filtrable: true;
		ajouterColonne: ((self
				  colonne: 'Code'
				  texte: [ :c | c code ]
				  largeur: 60
				  regle: EbiosRMRegleSaisie codeReference
				  action: 'Changer le code des références'
				  faire: [ :c :unCode |
					  c code: unCode.
					  self etude renumeroterPartiesPrenantesDe: c ])
				 indication: 'PP';
				 yourself);
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :c | c description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire la catégorie'
				 faire: [ :c :texte | c description: texte ]);
		ajouterColonne: (self colonne: 'Utilisée par' texte: [ :c | self referencesUtilisant: c ] largeur: 110).
	categories cle: 'ecosysteme.categories'.
	categories whenSupprimerDo: [ :desCategories | self retirer: desCategories ].
	categories whenSelectionDo: [ :c | self rafraichirBoutons ].
	ajouterCategorie := self newButton
		                    label: 'Ajouter une catégorie';
		                    action: [ self ajouterCategorie ];
		                    yourself.
	retirerCategorie := self newButton
		                    label: 'Retirer…';
		                    action: [ self retirer: categories tableau selectedItems ];
		                    yourself
]

{ #category : 'initialization' }
EbiosRMPageEcosysteme >> initializePartiesPrenantes [

	partiesPrenantes := self instantiate: EbiosRMListe.
	partiesPrenantes
		ajouterColonne: (self colonne: 'Réf.' texte: [ :p | p reference ] largeur: 50);
		ajouterColonne: (self
				 colonne: 'Partie prenante'
				 texte: [ :p | p libelle ]
				 largeur: 260
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer la partie prenante'
				 faire: [ :p :texte | p libelle: texte ]);
		ajouterColonne: ((self
				  colonne: 'Catégorie'
				  texte: [ :p | EbiosRMPageSources nomDe: p categorie ]
				  largeur: 190
				  regle: (EbiosRMRegleSaisie nommeParmi: [ self etude categoriesPartiesPrenantes ])
				  action: 'Changer la catégorie de la partie prenante'
				  faire: [ :p :uneCategorie | p categorie: uneCategorie dans: self etude ])
				 indication: 'Clients, Prestataires…';
				 yourself)
		filtrable: true;
		ajouterColonne: ((self colonne: 'Nature' texte: [ :p | p nature ifNil: [ '' ] ] largeur: 80) yourself) filtrable: true;
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :p | p description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire la partie prenante'
				 faire: [ :p :texte | p description: texte ]).
	partiesPrenantes cle: 'ecosysteme.partiesPrenantes'.
	partiesPrenantes whenSupprimerDo: [ :desParties | self retirer: desParties ].
	partiesPrenantes whenSelectionDo: [ :p | self rafraichirBoutons ].
	ajouterPartiePrenante := self newButton
		                         label: 'Ajouter une partie prenante';
		                         help: 'Elle est ajoutée à la catégorie du filtre, ou à celle de la partie prenante choisie.';
		                         action: [ self ajouterPartiePrenante ];
		                         yourself.
	retirerPartiePrenante := self newButton
		                         label: 'Retirer…';
		                         action: [ self retirer: partiesPrenantes tableau selectedItems ];
		                         yourself
]

{ #category : 'initialization' }
EbiosRMPageEcosysteme >> initializePresenters [

	self initializePartiesPrenantes.
	self initializeCategories.
	self initializeDangerosite.
	self initializeCriteres.
	self initializeCartographie.
	onglets := self newNotebook.
	{
		('Parties prenantes' -> [ self pageListe: partiesPrenantes boutons: { ajouterPartiePrenante. retirerPartiePrenante } ]).
		('Dangerosité' -> [ self pageDangerosite ]).
		('Cartographie' -> [ self pageCartographie ]).
		('Catégories' -> [ self pageListe: categories boutons: { ajouterCategorie. retirerCategorie } ]).
		('Critères et seuils' -> [ self pageCriteres ]) } do: [ :paire |
		onglets addPageTitle: paire key provider: paire value ].
	self clavierSuitOnglets: onglets
]

{ #category : 'importing' }
EbiosRMPageEcosysteme >> modeleImport [
	"The list of the current tab."

	onglets selectedPage title = 'Catégories' ifTrue: [ ^ self modeleImportCategories ].
	^ self modeleImportPartiesPrenantes
]

{ #category : 'importing' }
EbiosRMPageEcosysteme >> modeleImportCategories [
	"A knowledge base of categories, merged with those of the study by name (EXI_M3_03)."

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des catégories de parties prenantes' racine: etude.
	modele colonne: (EbiosRMColonneImport
			 nom: 'Catégorie de parties prenantes'
			 regle: EbiosRMRegleSaisie texte obligatoire
			 lire: [ :c | c libelle ]
			 ecrire: [ :c :v | c libelle: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Nature'
			 regle: (EbiosRMRegleSaisie parmi: EbiosRMCategoriePartiePrenante natures)
			 lire: [ :c | c nature ]
			 ecrire: [ :c :v | c nature: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Code' regle: EbiosRMRegleSaisie codeReference lire: [ :c | c code ] ecrire: [ :c :v | c code: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :c | c description ] ecrire: [ :c :v | c description: v ]).
	modele cle: 'Catégorie de parties prenantes'.
	modele ignorer: #( 'Utilisée par' ).
	modele
		existants: [ etude categoriesPartiesPrenantes ]
		creer: [ EbiosRMCategoriePartiePrenante new ]
		ajouter: [ :c | etude ajouter: c dans: #categoriesPartiesPrenantes ].
	^ modele
]

{ #category : 'importing' }
EbiosRMPageEcosysteme >> modeleImportPartiesPrenantes [

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des parties prenantes' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Partie prenante' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :p | p libelle ] ecrire: [ :p :v | p libelle: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Catégorie'
			 regle: (EbiosRMRegleSaisie nommeParmi: [ etude categoriesPartiesPrenantes ])
			 lire: [ :p | p categorie ]
			 ecrire: [ :p :v | p categorie: v dans: etude ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :p | p description ] ecrire: [ :p :v | p description: v ]).
	etude criteresDangerosite do: [ :critere |
		modele colonne: (EbiosRMColonneImport
				 nom: critere nom
				 regle: (EbiosRMRegleSaisie nommeParmi: [ critere niveaux ])
				 lire: [ :p | p niveauPour: critere ]
				 ecrire: [ :p :v | p niveau: v pour: critere ]) ].
	modele colonne: (EbiosRMColonneImport nom: 'Justification' regle: EbiosRMRegleSaisie texte lire: [ :p | p justification ] ecrire: [ :p :v | p justification: v ]).
	modele cle: 'Partie prenante'.
	modele ignorer: #( 'Réf.' 'Nature' 'Dangerosité' 'Zone' ).
	modele existants: [ etude partiesPrenantes ] creer: [ EbiosRMPartiePrenante new ] ajouter: [ :p | etude ajouter: p dans: #partiesPrenantes ].
	^ modele
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> onglets [

	^ onglets
]

{ #category : 'private' }
EbiosRMPageEcosysteme >> pageListe: uneListe boutons: desBoutons [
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

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> partiesPrenantes [

	^ partiesPrenantes
]

{ #category : 'actions' }
EbiosRMPageEcosysteme >> rafraichir [

	| etude |
	etude := self etude.
	partiesPrenantes elements: etude partiesPrenantes.
	categories elements: etude categoriesPartiesPrenantes.
	dangerosite elements: etude partiesPrenantes.
	self rafraichirRadar.
	aideDangerosite label: 'Dangerosité = ' , self formule , ' ; une valeur forcée est en gras, et vider sa cellule revient au calcul.'.
	criteres items: etude criteresDangerosite.
	seuils with: etude seuilsDangerosite do: [ :champ :valeur | champ valeur: valeur ].
	self rafraichirBoutons
]

{ #category : 'actions' }
EbiosRMPageEcosysteme >> rafraichirBoutons [

	retirerPartiePrenante enabled: partiesPrenantes tableau selectedItems notEmpty.
	retirerCategorie enabled: categories tableau selectedItems notEmpty
]

{ #category : 'private' }
EbiosRMPageEcosysteme >> referencesUtilisant: uneCategorie [

	^ ', ' join: ((self etude partiesPrenantesDe: uneCategorie) collect: [ :p | p reference ])
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> criteres [

	^ criteres
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> aideDangerosite [

	^ aideDangerosite
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> dangerosite [

	^ dangerosite
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> editeurCriteres [

	^ editeurCriteres
]

{ #category : 'private' }
EbiosRMPageEcosysteme >> formule [
	"Answer the formula with the weights of the criteria: (Dépendance × Pénétration) / (Maturité cyber × Confiance²)."

	| terme exposition fiabilite criteres0 |
	criteres0 := self etude criteresDangerosite reject: [ :c | c poids = 0 ].
	terme := [ :c | c poids = 1 ifTrue: [ c nom ] ifFalse: [ c nom , '^' , (EbiosRMRegleSaisie texteDeNombre: c poids) ] ].
	exposition := (criteres0 select: [ :c | c estExposition ]) collect: terme.
	fiabilite := (criteres0 reject: [ :c | c estExposition ]) collect: terme.
	^ '(' , ((exposition ifEmpty: [ #( '1' ) ]) asArray joinUsing: ' × ') , ') / (' , ((fiabilite ifEmpty: [ #( '1' ) ]) asArray joinUsing: ' × ') , ')'
]

{ #category : 'initialization' }
EbiosRMPageEcosysteme >> initializeCriteres [

	criteres := self instantiate: EbiosRMTableau.
	criteres
		addColumn: ((EbiosRMColonne title: 'Critère' evaluated: [ :c | c nom ]) width: 160; yourself);
		addColumn: ((EbiosRMColonne title: 'Effet' evaluated: [ :c |
					   c estExposition
						   ifTrue: [ 'Exposition : accroît la menace' ]
						   ifFalse: [ 'Fiabilité cyber : l''atténue' ] ])
				 width: 230;
				 yourself);
		addColumn: ((EbiosRMColonne title: 'Poids' evaluated: [ :c | c poids ])
				 formatted: [ :v | EbiosRMRegleSaisie texteDeNombre: v ];
				 width: 80;
				 beEditable;
				 regle: (EbiosRMRegleSaisie decimalDe: 0 a: 5);
				 displayBold: [ :c | c poids ~= 1 ];
				 onAcceptEdition: [ :c :v |
					 | poids |
					 poids := v ifNil: [ 1 ].
					 poids = c poids ifFalse: [ self executer: 'Pondérer le critère « ' , c nom , ' »' pendant: [ c poids: poids ] ] ];
				 yourself);
		addColumn: (EbiosRMColonne title: 'Niveaux' evaluated: [ :c | (c niveaux collect: [ :n | n libelle ]) asArray joinUsing: ', ' ]).
	editeurCriteres := self instantiate: EbiosRMEditeurCriteres on: self etude.
	seuils := (1 to: 3) collect: [ :i |
		          (self instantiate: EbiosRMChampControle)
			          regle: (EbiosRMRegleSaisie decimalDe: 0 a: 1000);
			          yourself ].
	seuils doWithIndex: [ :champ :i | champ whenValideDo: [ :valeur | self seuil: i valeur: valeur ] ]
]

{ #category : 'initialization' }
EbiosRMPageEcosysteme >> initializeDangerosite [

	aideDangerosite := self newLabel.
	dangerosite := self instantiate: EbiosRMListe.
	dangerosite
		ajouterColonne: (self colonne: 'Réf.' texte: [ :p | p reference ] largeur: 50);
		ajouterColonne: (self colonne: 'Partie prenante' texte: [ :p | p libelle ] largeur: 220);
		ajouterColonne: (self colonne: 'Catégorie' texte: [ :p | EbiosRMPageSources nomDe: p categorie ] largeur: 120) filtrable: true.
	self etude criteresDangerosite do: [ :critere |
		dangerosite ajouterColonne: ((EbiosRMColonne title: critere nom evaluated: [ :p | (p niveauPour: critere) ifNotNil: [ :n | n valeur ] ])
				 formatted: [ :v | v ifNil: [ '' ] ifNotNil: [ (critere niveau: v) ifNil: [ '' ] ifNotNil: [ :n | n libelle ] ] ];
				 width: 95;
				 beEditable;
				 regle: (EbiosRMRegleSaisie nommeParmi: [ critere niveaux ]);
				 onAcceptEdition: [ :p :niveau |
					 niveau == (p niveauPour: critere) ifFalse: [
							 self executer: 'Coter le critère « ' , critere nom , ' »' pendant: [ p niveau: niveau pour: critere ] ] ];
				 yourself) ].
	dangerosite
		ajouterColonne: ((EbiosRMColonne title: 'Dangerosité' evaluated: [ :p | self etude dangerositeDe: p ])
				 formatted: [ :v | EbiosRMRegleSaisie texteDeNombre: v ];
				 width: 95;
				 beEditable;
				 regle: (EbiosRMRegleSaisie decimalDe: 0 a: 1000);
				 displayBold: [ :p | p estForcee ];
				 indication: 'À coter';
				 onAcceptEdition: [ :p :v |
					 v = p dangerositeForcee ifFalse: [
							 self executer: (v ifNil: [ 'Revenir à la dangerosité calculée' ] ifNotNil: [ 'Forcer la dangerosité' ]) pendant: [ p dangerositeForcee: v ] ] ];
				 yourself);
		ajouterColonne: ((EbiosRMColonne title: 'Zone' evaluated: [ :p | (self etude zoneDe: (self etude dangerositeDe: p)) ifNil: [ '' ] ]) width: 105; yourself)
		filtrable: true;
		ajouterColonne: ((EbiosRMColonne title: 'Critique' evaluated: [ :p | p estCritique ifTrue: [ 'Oui' ] ifFalse: [ 'Non' ] ])
				 width: 75;
				 icone: [ :p | EbiosRMPageSocle iconeCase: p estCritique ];
				 auClic: [ :p | self basculerCritique: p ];
				 aussiParEspace;
				 yourself)
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Justification'
				 texte: [ :p | p justification ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Justifier la cotation'
				 faire: [ :p :texte | p justification: texte ]).
	dangerosite cle: 'ecosysteme.dangerosite' masqueesParDefaut: #( 'Catégorie' )
]

{ #category : 'private' }
EbiosRMPageEcosysteme >> pageCriteres [

	| ligne |
	ligne := SpBoxLayout newLeftToRight spacing: 10.
	#( 'Seuil de veille' 'Seuil de contrôle' 'Seuil de danger' ) with: seuils reversed do: [ :nom :champ |
		ligne add: nom width: 120.
		ligne add: champ width: 110 ].
	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: ligne expand: false;
				   add: (self newLabel label: 'Poids : l''exposant du niveau du critère dans la formule ; 0 le retire. Un poids autre que 1 est en gras.'; yourself) expand: false;
				   add: criteres height: 130;
				   add: editeurCriteres;
				   yourself);
		  yourself
]

{ #category : 'private' }
EbiosRMPageEcosysteme >> pageDangerosite [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: aideDangerosite expand: false;
				   add: dangerosite;
				   yourself);
		  yourself
]

{ #category : 'actions' }
EbiosRMPageEcosysteme >> seuil: unIndex valeur: unNombre [
	"Change one threshold (1: danger, 2: control, 3: watch), refused unless watch < control < danger."

	| nouveaux |
	unNombre ifNil: [ ^ self rafraichir ].
	nouveaux := self etude seuilsDangerosite copy.
	nouveaux at: unIndex put: unNombre.
	nouveaux = self etude seuilsDangerosite ifTrue: [ ^ self ].
	(nouveaux first > nouveaux second and: [ nouveaux second > nouveaux third ]) ifFalse: [
		self rafraichir.
		^ EbiosRMMessage afficher: 'Les seuils doivent croître de la veille au danger : veille < contrôle < danger.' titre: 'Seuils des zones' ].
	self executer: 'Changer les seuils des zones' pendant: [ self etude seuilsDangerosite: nouveaux ]
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> seuils [
	"The fields of the thresholds of danger, control and watch."

	^ seuils
]

{ #category : 'private' }
EbiosRMPageEcosysteme >> texteExportDangerositeDe: unePartie [

	| texte |
	texte := EbiosRMRegleSaisie texteDeNombre: (self etude dangerositeDe: unePartie).
	^ unePartie estForcee
		  ifTrue: [ texte , ' (forcée)' ]
		  ifFalse: [ texte ]
]

{ #category : 'actions' }
EbiosRMPageEcosysteme >> basculerCritique: unePartie [

	self
		executer: (unePartie estCritique
				 ifTrue: [ 'Ne plus retenir la partie prenante comme critique' ]
				 ifFalse: [ 'Retenir la partie prenante comme critique' ])
		pendant: [ unePartie basculerCritique ]
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> cartographie [

	^ cartographie
]

{ #category : 'exporting' }
EbiosRMPageEcosysteme >> contenusRadar [
	"The map of initial dangerousness (EXI_M3_17): one for the external stakeholders and one for the internal ones when both are placed, as the fiche advises; else one."

	| natures |
	natures := (EbiosRMCategoriePartiePrenante natures select: [ :n |
		            ((EbiosRMCartographieDangerosite etude: self etude) nature: n; partiesMontrees) notEmpty ]) asArray.
	natures size < 2 ifTrue: [ natures := { nil } ].
	^ (natures collect: [ :n | (EbiosRMCartographieDangerosite etude: self etude) nature: n; radar ]) reject: [ :carte | carte isNil ] thenCollect: [ :carte |
		  EbiosRMContenuDessin titre: carte titre dessin: (EbiosRMRadarDessin radar: carte) largeur: 600 ]
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> critiquesSeulement [

	^ critiquesSeulement
]

{ #category : 'actions' }
EbiosRMPageEcosysteme >> dessinerRadar [
	"Draw the radar again, with the category chosen."

	| carte |
	cartographie categorie: (filtreCategorie selectedIndex > 1
			 ifTrue: [ filtreCategorie selectedItem ]
			 ifFalse: [ nil ]).
	carte := cartographie radar.
	carte ifNil: [ radar effacer ] ifNotNil: [ radar radar: carte ].
	noteRadar label: (carte
			 ifNil: [ 'Aucune partie prenante à placer : la dangerosité se cote dans l''onglet « Dangerosité ».' ]
			 ifNotNil: [
				 cartographie nonPlaces = 0
					 ifTrue: [ 'Un clic sur une partie prenante la retient comme critique, ou plus.' ]
					 ifFalse: [ cartographie nonPlaces printString , ' partie(s) prenante(s) sans dangerosité, non placée(s).' ] ])
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> filtreCategorie [

	^ filtreCategorie
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> filtreNature [

	^ filtreNature
]

{ #category : 'initialization' }
EbiosRMPageEcosysteme >> initializeCartographie [

	cartographie := EbiosRMCartographieDangerosite etude: self etude.
	radar := self instantiate: EbiosRMRadarPresenter.
	filtreNature := self newDropList
		                items: #( 'Externes et internes' 'Externes' 'Internes' );
		                help: 'La fiche méthode n° 5 conseille une cartographie pour les externes et une pour les internes.';
		                yourself.
	filtreCategorie := self newDropList
		                   items: #( 'Toutes les catégories' );
		                   help: 'Ne montrer qu''une catégorie';
		                   yourself.
	critiquesSeulement := self newCheckBox
		                      label: 'Critiques seulement';
		                      yourself.
	noteRadar := self newLabel.
	retenirDangereuses := self newButton
		                      label: 'Retenir danger et contrôle';
		                      help: 'Retenir comme critiques les parties prenantes des zones de danger et de contrôle, comme le conseille la fiche méthode n° 5 ; les parties prenantes déjà retenues le restent, et le choix revient à l''équipe (guide, p. 48).';
		                      action: [ self retenirDangereuses ];
		                      yourself
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> noteRadar [

	^ noteRadar
]

{ #category : 'private' }
EbiosRMPageEcosysteme >> pageCartographie [
	"Two rows, so that the bar fits in 1280 pixels: the filters, then the button and the note."

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 8;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 12;
						    add: filtreNature width: 200;
						    add: filtreCategorie width: 200;
						    add: critiquesSeulement expand: false;
						    yourself)
				   expand: false;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 12;
						    vAlignCenter;
						    add: retenirDangereuses width: 200;
						    add: noteRadar;
						    yourself)
				   expand: false;
				   add: radar;
				   yourself);
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> radar [

	^ radar
]

{ #category : 'actions' }
EbiosRMPageEcosysteme >> rafraichirRadar [
	"The categories of the filter follow the nature and the stakeholders; the one chosen stays when it is still there."

	| choix |
	cartographie
		nature: (filtreNature selectedIndex > 1
				 ifTrue: [ EbiosRMCategoriePartiePrenante natures at: filtreNature selectedIndex - 1 ]
				 ifFalse: [ nil ]);
		critiquesSeulement: critiquesSeulement state.
	choix := filtreCategorie selectedItem.
	enMiseAJour := true.
	[
	filtreCategorie items: { 'Toutes les catégories' } , cartographie categories.
	(filtreCategorie items includes: choix)
		ifTrue: [ filtreCategorie selectItem: choix ]
		ifFalse: [ filtreCategorie selectIndex: 1 ] ] ensure: [ enMiseAJour := false ].
	self dessinerRadar
]

{ #category : 'actions' }
EbiosRMPageEcosysteme >> retenirDangereuses [

	self executer: 'Retenir les parties prenantes des zones de danger et de contrôle' pendant: [ self etude retenirPartiesPrenantesDangereuses ]
]

{ #category : 'accessing' }
EbiosRMPageEcosysteme >> retenirDangereusesBouton [

	^ retenirDangereuses
]

