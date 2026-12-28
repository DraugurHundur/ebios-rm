"
I am the page of activity 1.b, « Définir le périmètre métier et technique » (EXI_M1_04 to EXI_M1_08). One tab for each list, each a filterable table (EbiosRMListe, J21) with its buttons:
- « Missions »: name and description (EXI_M1_04);
- « Valeurs métier »: name, nature (process or information), description, entity or person responsible, and the missions served, typed as references (« M1, M2 ») (EXI_M1_05);
- « Biens supports »: name, detailed description, entity or person responsible, and the business assets served, typed as references (« VM1, VM3 ») (EXI_M1_06). One supporting asset may serve several business assets;
- « Vue d'ensemble »: the table of the guide (p. 22-23), one row for each business asset and supporting asset, read only.

Every change is one action of the journal (EXI_M1_07). « Exporter la page… » writes the three lists and the overview; « Importer dans la page… » fills the list of the current tab (EXI_M1_08). The criterion « Valeurs métier » of the supporting assets shows only those of one business asset (the example of EXI_M1_08). The hidden columns of each list are kept in the preferences.
"
Class {
	#name : 'EbiosRMPagePerimetre',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'onglets',
		'missions',
		'valeurs',
		'biens',
		'vueEnsemble',
		'ajouterMission',
		'retirerMission',
		'ajouterValeur',
		'retirerValeur',
		'ajouterBien',
		'retirerBien'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPagePerimetre class >> activite [

	^ '1b'
]

{ #category : 'private' }
EbiosRMPagePerimetre class >> designationsDe: desObjets [
	"« VM1 Recherche & développement », for a criterion: the reference alone is not enough to choose."

	^ desObjets collect: [ :each | each reference , ' ' , (each libelle ifNil: [ '' ]) ]
]

{ #category : 'private' }
EbiosRMPagePerimetre class >> referencesDe: desObjets [

	^ ', ' join: (desObjets collect: [ :each | each reference ])
]

{ #category : 'actions' }
EbiosRMPagePerimetre >> ajouterBien [

	self
		ajouter: (EbiosRMBienSupport libelle: 'Nouveau bien support' description: '' proprietaire: '')
		dans: #biensSupports
		liste: biens
		colonne: 'Bien support'
]

{ #category : 'accessing' }
EbiosRMPagePerimetre >> ajouterBienBouton [

	^ ajouterBien
]

{ #category : 'actions' }
EbiosRMPagePerimetre >> ajouterMission [

	self
		ajouter: (EbiosRMMission libelle: 'Nouvelle mission' description: '')
		dans: #missions
		liste: missions
		colonne: 'Mission'
]

{ #category : 'accessing' }
EbiosRMPagePerimetre >> ajouterMissionBouton [

	^ ajouterMission
]

{ #category : 'actions' }
EbiosRMPagePerimetre >> ajouterValeur [

	self
		ajouter: (EbiosRMValeurMetier libelle: 'Nouvelle valeur métier' nature: nil)
		dans: #valeursMetier
		liste: valeurs
		colonne: 'Valeur métier'
]

{ #category : 'accessing' }
EbiosRMPagePerimetre >> ajouterValeurBouton [

	^ ajouterValeur
]

{ #category : 'accessing' }
EbiosRMPagePerimetre >> biens [

	^ biens
]

{ #category : 'exporting' }
EbiosRMPagePerimetre >> contenusExport [
	"The three lists, whole, then the overview (EXI_M1_08)."

	| etude |
	etude := self etude.
	^ {
		  (EbiosRMContenuTableau
			   titre: 'Missions'
			   entetes: #( 'Réf.' 'Mission' 'Description' 'Valeurs métier' )
			   lignes: (etude missions collect: [ :m | { m reference. m libelle. m description. self class referencesDe: (etude valeursMetierDe: m) } ])).
		  (EbiosRMContenuTableau
			   titre: 'Valeurs métier'
			   entetes: #( 'Réf.' 'Valeur métier' 'Nature' 'Description' 'Propriétaire' 'Missions' 'Biens supports' )
			   lignes: (etude valeursMetier collect: [ :v |
					    { v reference. v libelle. v nature. v description. v proprietaire. self class referencesDe: v missions.
					    self class referencesDe: (etude biensSupportsDe: v) } ])).
		  (EbiosRMContenuTableau
			   titre: 'Biens supports'
			   entetes: #( 'Réf.' 'Bien support' 'Description' 'Propriétaire' 'Valeurs métier' )
			   lignes: (etude biensSupports collect: [ :b | { b reference. b libelle. b description. b proprietaire. self class referencesDe: b valeursMetier } ])).
		  (EbiosRMContenuTableau
			   titre: 'Vue d''ensemble : valeurs métier et biens supports'
			   entetes: self class entetesVueEnsemble
			   lignes: (self lignesVueEnsemble collect: [ :ligne | self class celluleVueEnsemble: ligne ])) }
]

{ #category : 'layout' }
EbiosRMPagePerimetre >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: onglets;
		  yourself
]

{ #category : 'initialization' }
EbiosRMPagePerimetre >> initializeBiens [

	biens := self instantiate: EbiosRMListe.
	biens
		ajouterColonne: (self colonne: 'Réf.' texte: [ :b | b reference ] largeur: 50);
		ajouterColonne: (self
				 colonne: 'Bien support'
				 texte: [ :b | b libelle ifNil: [ '' ] ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer le bien support'
				 faire: [ :b :texte | b libelle: texte ]);
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :b | b description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire le bien support'
				 faire: [ :b :texte | b description: texte ]);
		ajouterColonne: (self
				 colonne: 'Propriétaire'
				 texte: [ :b | b proprietaire ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Changer le propriétaire du bien support'
				 faire: [ :b :texte | b proprietaire: texte ])
		filtrable: true;
		ajouterColonne: ((self
				  colonne: 'Valeurs métier'
				  texte: [ :b | self class referencesDe: b valeursMetier ]
				  largeur: 100
				  regle: (EbiosRMRegleSaisie references: [ self etude valeursMetier ] modele: 'VM1, VM2')
				  action: 'Changer les valeurs métier du bien support'
				  faire: [ :b :desValeurs | b valeursMetier: desValeurs ])
				 valeursFiltre: [ :b | self class designationsDe: b valeursMetier ];
				 yourself)
		filtrable: true.
	biens cle: 'perimetre.biensSupports'.
	biens whenSupprimerDo: [ :desBiens | self retirer: desBiens ].
	biens whenSelectionDo: [ :b | self rafraichirBoutons ].
	ajouterBien := self newButton
		               label: 'Ajouter un bien support';
		               action: [ self ajouterBien ];
		               yourself.
	retirerBien := self newButton
		               label: 'Retirer…';
		               action: [ self retirer: biens tableau selectedItems ];
		               yourself
]

{ #category : 'initialization' }
EbiosRMPagePerimetre >> initializeMissions [

	missions := self instantiate: EbiosRMListe.
	missions
		ajouterColonne: (self colonne: 'Réf.' texte: [ :m | m reference ] largeur: 50);
		ajouterColonne: (self
				 colonne: 'Mission'
				 texte: [ :m | m libelle ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer la mission'
				 faire: [ :m :texte | m libelle: texte ]);
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :m | m description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire la mission'
				 faire: [ :m :texte | m description: texte ]);
		ajouterColonne: (self colonne: 'Valeurs métier' texte: [ :m | self class referencesDe: (self etude valeursMetierDe: m) ] largeur: 110).
	missions cle: 'perimetre.missions'.
	missions whenSupprimerDo: [ :desMissions | self retirer: desMissions ].
	missions whenSelectionDo: [ :m | self rafraichirBoutons ].
	ajouterMission := self newButton
		                  label: 'Ajouter une mission';
		                  action: [ self ajouterMission ];
		                  yourself.
	retirerMission := self newButton
		                  label: 'Retirer…';
		                  action: [ self retirer: missions tableau selectedItems ];
		                  yourself
]

{ #category : 'initialization' }
EbiosRMPagePerimetre >> initializePresenters [

	self initializeMissions.
	self initializeValeurs.
	self initializeBiens.
	vueEnsemble := self instantiate: EbiosRMTableau.
	self class entetesVueEnsemble doWithIndex: [ :titre :i |
		vueEnsemble addColumn: ((EbiosRMColonne title: titre evaluated: [ :ligne | (self class celluleVueEnsemble: ligne) at: i ])
				 width: (#( nil nil 90 nil nil nil ) at: i);
				 yourself) ].
	onglets := self newNotebook.
	{
		('Missions' -> [ self pageListe: missions boutons: { ajouterMission. retirerMission } ]).
		('Valeurs métier' -> [ self pageListe: valeurs boutons: { ajouterValeur. retirerValeur } ]).
		('Biens supports' -> [ self pageListe: biens boutons: { ajouterBien. retirerBien } ]).
		('Vue d''ensemble' -> [ vueEnsemble ]) } do: [ :paire | onglets addPageTitle: paire key provider: paire value ].
	self clavierSuitOnglets: onglets
]

{ #category : 'initialization' }
EbiosRMPagePerimetre >> initializeValeurs [

	valeurs := self instantiate: EbiosRMListe.
	valeurs
		ajouterColonne: (self colonne: 'Réf.' texte: [ :v | v reference ] largeur: 50);
		ajouterColonne: (self
				 colonne: 'Valeur métier'
				 texte: [ :v | v libelle ifNil: [ '' ] ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer la valeur métier'
				 faire: [ :v :texte | v libelle: texte ]);
		ajouterColonne: (self
				 colonne: 'Nature'
				 texte: [ :v | v nature ifNil: [ '' ] ]
				 largeur: 90
				 regle: (EbiosRMRegleSaisie parmi: EbiosRMValeurMetier natures)
				 action: 'Changer la nature de la valeur métier'
				 faire: [ :v :texte | v nature: texte ])
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :v | v description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire la valeur métier'
				 faire: [ :v :texte | v description: texte ]);
		ajouterColonne: (self
				 colonne: 'Propriétaire'
				 texte: [ :v | v proprietaire ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Changer le propriétaire de la valeur métier'
				 faire: [ :v :texte | v proprietaire: texte ]);
		ajouterColonne: ((self
				  colonne: 'Missions'
				  texte: [ :v | self class referencesDe: v missions ]
				  largeur: 80
				  regle: (EbiosRMRegleSaisie references: [ self etude missions ] modele: 'M1, M2')
				  action: 'Changer les missions de la valeur métier'
				  faire: [ :v :desMissions | v missions: desMissions ])
				 valeursFiltre: [ :v | self class designationsDe: v missions ];
				 yourself)
		filtrable: true;
		ajouterColonne: (self colonne: 'Biens supports' texte: [ :v | self class referencesDe: (self etude biensSupportsDe: v) ] largeur: 90).
	valeurs cle: 'perimetre.valeursMetier'.
	valeurs whenSupprimerDo: [ :desValeurs | self retirer: desValeurs ].
	valeurs whenSelectionDo: [ :v | self rafraichirBoutons ].
	ajouterValeur := self newButton
		                 label: 'Ajouter une valeur métier';
		                 action: [ self ajouterValeur ];
		                 yourself.
	retirerValeur := self newButton
		                 label: 'Retirer…';
		                 action: [ self retirer: valeurs tableau selectedItems ];
		                 yourself
]

{ #category : 'initialization' }
EbiosRMPagePerimetre >> connectPresenters [

	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'overview' }
EbiosRMPagePerimetre class >> celluleVueEnsemble: uneLigne [
	"The cells of a row of the overview: a business asset (or nil) -> a supporting asset (or nil)."

	| v b |
	v := uneLigne key.
	b := uneLigne value.
	^ {
		  (v ifNil: [ '' ] ifNotNil: [ ', ' join: (v missions collect: [ :m | m libelle ]) ]).
		  (v ifNil: [ '(aucune valeur métier)' ] ifNotNil: [ v reference , ' ' , (v libelle ifNil: [ '' ]) ]).
		  (v ifNil: [ '' ] ifNotNil: [ v nature ifNil: [ '' ] ]).
		  (v ifNil: [ '' ] ifNotNil: [ v proprietaire ]).
		  (b ifNil: [ '' ] ifNotNil: [ b reference , ' ' , (b libelle ifNil: [ '' ]) ]).
		  (b ifNil: [ '' ] ifNotNil: [ b proprietaire ]) }
]

{ #category : 'overview' }
EbiosRMPagePerimetre class >> entetesVueEnsemble [

	^ #( 'Missions' 'Valeur métier' 'Nature' 'Propriétaire de la valeur métier' 'Bien support' 'Propriétaire du bien support' )
]

{ #category : 'overview' }
EbiosRMPagePerimetre >> lignesVueEnsemble [
	"One row for each business asset and each of its supporting assets, as in the guide (p. 22-23); a business asset without supporting asset has a row of its own, and so has a supporting asset without business asset, at the end."

	| etude lignes |
	etude := self etude.
	lignes := OrderedCollection new.
	etude valeursMetier do: [ :v |
		(etude biensSupportsDe: v)
			ifEmpty: [ lignes add: v -> nil ]
			ifNotEmpty: [ :desBiens | desBiens do: [ :b | lignes add: v -> b ] ] ].
	etude biensSupports do: [ :b | b valeursMetier ifEmpty: [ lignes add: nil -> b ] ].
	^ lignes asArray
]

{ #category : 'importing' }
EbiosRMPagePerimetre >> modeleImport [
	"The list of the current tab; nothing on the overview."

	| index |
	index := onglets pages indexOf: onglets selectedPage.
	index = 1 ifTrue: [ ^ self modeleImportMissions ].
	index = 2 ifTrue: [ ^ self modeleImportValeurs ].
	index = 3 ifTrue: [ ^ self modeleImportBiens ].
	^ nil
]

{ #category : 'importing' }
EbiosRMPagePerimetre >> modeleImportBiens [

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des biens supports' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Bien support' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :b | b libelle ] ecrire: [ :b :v | b libelle: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :b | b description ] ecrire: [ :b :v | b description: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Propriétaire' regle: EbiosRMRegleSaisie texte lire: [ :b | b proprietaire ] ecrire: [ :b :v | b proprietaire: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Valeurs métier'
			 regle: (EbiosRMRegleSaisie references: [ etude valeursMetier ] modele: 'VM1, VM2')
			 lire: [ :b | b valeursMetier ]
			 ecrire: [ :b :v | b valeursMetier: v ]).
	modele cle: 'Bien support'.
	modele ignorer: #( 'Réf.' ).
	modele existants: [ etude biensSupports ] creer: [ EbiosRMBienSupport new ] ajouter: [ :b | etude ajouter: b dans: #biensSupports ].
	^ modele
]

{ #category : 'importing' }
EbiosRMPagePerimetre >> modeleImportMissions [

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des missions' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Mission' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :m | m libelle ] ecrire: [ :m :v | m libelle: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :m | m description ] ecrire: [ :m :v | m description: v ]).
	modele cle: 'Mission'.
	modele ignorer: #( 'Réf.' 'Valeurs métier' ).
	modele existants: [ etude missions ] creer: [ EbiosRMMission new ] ajouter: [ :m | etude ajouter: m dans: #missions ].
	^ modele
]

{ #category : 'importing' }
EbiosRMPagePerimetre >> modeleImportValeurs [

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des valeurs métier' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Valeur métier' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :v | v libelle ] ecrire: [ :v :x | v libelle: x ]).
	modele colonne: (EbiosRMColonneImport nom: 'Nature' regle: (EbiosRMRegleSaisie parmi: EbiosRMValeurMetier natures) lire: [ :v | v nature ] ecrire: [ :v :x | v nature: x ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :v | v description ] ecrire: [ :v :x | v description: x ]).
	modele colonne: (EbiosRMColonneImport nom: 'Propriétaire' regle: EbiosRMRegleSaisie texte lire: [ :v | v proprietaire ] ecrire: [ :v :x | v proprietaire: x ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Missions'
			 regle: (EbiosRMRegleSaisie references: [ etude missions ] modele: 'M1, M2')
			 lire: [ :v | v missions ]
			 ecrire: [ :v :x | v missions: x ]).
	modele cle: 'Valeur métier'.
	modele ignorer: #( 'Réf.' 'Biens supports' ).
	modele existants: [ etude valeursMetier ] creer: [ EbiosRMValeurMetier new ] ajouter: [ :v | etude ajouter: v dans: #valeursMetier ].
	^ modele
]

{ #category : 'accessing' }
EbiosRMPagePerimetre >> missions [

	^ missions
]

{ #category : 'accessing' }
EbiosRMPagePerimetre >> onglets [

	^ onglets
]

{ #category : 'private' }
EbiosRMPagePerimetre >> pageListe: uneListe boutons: desBoutons [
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
EbiosRMPagePerimetre >> rafraichir [

	| etude |
	etude := self etude.
	missions elements: etude missions.
	valeurs elements: etude valeursMetier.
	biens elements: etude biensSupports.
	vueEnsemble items: self lignesVueEnsemble.
	self rafraichirBoutons
]

{ #category : 'actions' }
EbiosRMPagePerimetre >> rafraichirBoutons [

	retirerMission enabled: missions tableau selectedItems notEmpty.
	retirerValeur enabled: valeurs tableau selectedItems notEmpty.
	retirerBien enabled: biens tableau selectedItems notEmpty
]

{ #category : 'accessing' }
EbiosRMPagePerimetre >> valeurs [

	^ valeurs
]

{ #category : 'accessing' }
EbiosRMPagePerimetre >> vueEnsemble [

	^ vueEnsemble
]
