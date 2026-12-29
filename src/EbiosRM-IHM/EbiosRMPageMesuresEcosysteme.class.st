"
I am the page of activity 3.c, « Définir des mesures de sécurité sur l'écosystème » (EXI_M3_24 to EXI_M3_28, J39): three tabs.

- « Mesures »: the security measures, each on a stakeholder (« F3 ») and on attack paths (« CA2, CA3 »), with a description, as the table of the guide (v1.5, p. 54).
- « Niveaux cibles »: for each stakeholder, the level that the measures should reach for each criterion (« 3 → 2 », in bold; typing the initial level, or nothing, cancels the target), the initial and residual dangerousness, computed with the same formula, and the residual zone. The guide (p. 53, note 26): only a measure applied before the rest of the analysis may lower the dangerousness.
- « Cartographie »: the map of the initial or residual dangerousness (EbiosRMCartographieDangerosite), with the same thresholds and bounds (EXI_M3_27), filtered as in activity 3a.

« Exporter la page… » writes the summary table of the guide (p. 54), the measures and the map of the residual dangerousness (EXI_M3_28).
"
Class {
	#name : 'EbiosRMPageMesuresEcosysteme',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'controleMesures',
		'controleCibles',
		'onglets',
		'mesures',
		'cibles',
		'ajouterMesure',
		'retirerMesure',
		'cartographie',
		'radar',
		'vue',
		'filtreNature',
		'filtreCategorie',
		'critiquesSeulement',
		'noteRadar',
		'enMiseAJour'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageMesuresEcosysteme class >> activite [

	^ '3c'
]

{ #category : 'actions' }
EbiosRMPageMesuresEcosysteme >> ajouterMesure [
	"Add a measure on the stakeholder of the filter, else on that of the selected measure, else on none; edit its name."

	| partie mesure |
	partie := self partieDuFiltre ifNil: [
		          mesures tableau selectedItems
			          ifEmpty: [ nil ]
			          ifNotEmpty: [ :desMesures | desMesures first partiePrenante ] ].
	mesures effacerFiltres.
	mesure := self etude ajouter: (EbiosRMMesureEcosysteme libelle: 'Nouvelle mesure de sécurité' partiePrenante: partie) dans: #mesuresEcosysteme.
	mesures tableau selectItems: { mesure }.
	mesures colonnesVisibles
		detect: [ :each | each title = 'Mesure de sécurité' ]
		ifFound: [ :colonne | mesures tableau editerNouveau: mesure colonne: colonne ]
]

{ #category : 'accessing' }
EbiosRMPageMesuresEcosysteme >> ajouterMesureBouton [

	^ ajouterMesure
]

{ #category : 'accessing' }
EbiosRMPageMesuresEcosysteme >> cartographie [

	^ cartographie
]

{ #category : 'accessing' }
EbiosRMPageMesuresEcosysteme >> cibles [

	^ cibles
]

{ #category : 'private' }
EbiosRMPageMesuresEcosysteme >> colonneCible: unCritere [
	"The level of unCritere: « 3 », or « 3 → 2 » in bold when a target is set; the target is typed."

	^ (EbiosRMColonne title: unCritere nom evaluated: [ :p | self texteCible: p pour: unCritere ])
		  width: 100;
		  displayBold: [ :p | (p ciblePour: unCritere) notNil ];
		  beEditable;
		  regle: (EbiosRMRegleSaisie nommeParmi: [ unCritere niveaux ]);
		  onAcceptEdition: [ :p :niveau |
			  | nouveau |
			  nouveau := niveau == (p niveauPour: unCritere)
				             ifTrue: [ nil ]
				             ifFalse: [ niveau ].
			  nouveau == (p ciblePour: unCritere) ifFalse: [
					  self
						  executer: (nouveau
								   ifNil: [ 'Retirer le niveau cible « ' , unCritere nom , ' »' ]
								   ifNotNil: [ 'Fixer le niveau cible « ' , unCritere nom , ' »' ])
						  pendant: [ p cible: nouveau pour: unCritere ] ] ];
		  yourself
]

{ #category : 'initialization' }
EbiosRMPageMesuresEcosysteme >> connectPresenters [

	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	filtreNature whenSelectedItemChangedDo: [ :x | enMiseAJour == true ifFalse: [ self rafraichirRadar ] ].
	filtreCategorie whenSelectedItemChangedDo: [ :x | enMiseAJour == true ifFalse: [ self dessinerRadar ] ].
	critiquesSeulement whenChangedDo: [ :x | self rafraichirRadar ].
	vue whenSelectedItemChangedDo: [ :x | enMiseAJour == true ifFalse: [ self rafraichirRadar ] ].
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageMesuresEcosysteme >> contenusExport [
	"The summary table of the guide (p. 54): the stakeholders with measures or targets; the measures; the map of the residual dangerousness, one per nature when both are placed (EXI_M3_28)."

	| etude parties natures |
	etude := self etude.
	parties := etude partiesPrenantes select: [ :p | p aDesCibles or: [ (etude mesuresDe: p) notEmpty ] ].
	natures := (EbiosRMCategoriePartiePrenante natures select: [ :n |
		            ((EbiosRMCartographieDangerosite etude: etude) nature: n; partiesMontrees) notEmpty ]) asArray.
	natures size < 2 ifTrue: [ natures := { nil } ].
	^ {
		  (EbiosRMContenuTableau
			   titre: 'Mesures de sécurité sur l''écosystème'
			   entetes: #( 'Partie prenante' 'Chemins d''attaque stratégiques' 'Mesures de sécurité' 'Niveaux cibles' 'Menace initiale' 'Menace résiduelle' )
			   lignes: (parties collect: [ :p |
					    | lesMesures |
					    lesMesures := etude mesuresDe: p.
					    {
						    (p reference , ' ' , (p libelle ifNil: [ '' ])).
						    (String lf join: ((lesMesures flatCollect: [ :m | m chemins ]) asOrderedCollection removeDuplicates collect: [ :c |
								      c reference , ' ' , (c libelle ifNil: [ '' ]) ])).
						    (String lf join: (lesMesures collect: [ :m | m reference , ' ' , (m libelle ifNil: [ '' ]) ])).
						    (', ' join: ((etude criteresDangerosite select: [ :c | (p ciblePour: c) notNil ]) collect: [ :c | c nom , ' ' , (self texteCible: p pour: c) ])).
						    (EbiosRMRegleSaisie texteDeNombre: (etude dangerositeDe: p)).
						    (EbiosRMRegleSaisie texteDeNombre: (etude dangerositeResiduelleDe: p)) } ])).
		  (EbiosRMContenuTableau
			   titre: 'Détail des mesures'
			   entetes: #( 'Réf.' 'Mesure de sécurité' 'Partie prenante' 'Chemins d''attaque' 'Description' )
			   lignes: (etude mesuresEcosysteme collect: [ :m |
					    {
						    m reference.
						    (m libelle ifNil: [ '' ]).
						    (m partiePrenante ifNil: [ '' ] ifNotNil: [ :p | p reference ]).
						    (', ' join: (m chemins collect: [ :c | c reference ])).
						    m description } ])) }
	  , ((natures collect: [ :n | (EbiosRMCartographieDangerosite etude: etude) residuelle: true; nature: n; radar ]) reject: [ :carte | carte isNil ] thenCollect: [ :carte |
			   EbiosRMContenuDessin titre: carte titre dessin: (EbiosRMRadarDessin radar: carte) largeur: 600 ])
]

{ #category : 'accessing' }
EbiosRMPageMesuresEcosysteme >> critiquesSeulement [

	^ critiquesSeulement
]

{ #category : 'layout' }
EbiosRMPageMesuresEcosysteme >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: onglets;
		  yourself
]

{ #category : 'actions' }
EbiosRMPageMesuresEcosysteme >> dessinerRadar [

	| carte |
	cartographie categorie: (filtreCategorie selectedIndex > 1
			 ifTrue: [ filtreCategorie selectedItem ]
			 ifFalse: [ nil ]).
	carte := cartographie radar.
	carte ifNil: [ radar effacer ] ifNotNil: [ radar radar: carte ].
	noteRadar label: (carte
			 ifNil: [ 'Aucune partie prenante à placer : la dangerosité se cote dans l''activité 3a.' ]
			 ifNotNil: [ 'Mêmes seuils et mêmes bornes pour les cartographies initiale et résiduelle.' ])
]

{ #category : 'accessing' }
EbiosRMPageMesuresEcosysteme >> filtreCategorie [

	^ filtreCategorie
]

{ #category : 'accessing' }
EbiosRMPageMesuresEcosysteme >> filtreNature [

	^ filtreNature
]

{ #category : 'initialization' }
EbiosRMPageMesuresEcosysteme >> initializeCartographie [

	cartographie := (EbiosRMCartographieDangerosite etude: self etude) residuelle: true; yourself.
	radar := self instantiate: EbiosRMRadarPresenter.
	vue := self newDropList
		       items: #( 'Dangerosité résiduelle' 'Dangerosité initiale' );
		       yourself.
	filtreNature := self newDropList
		                items: #( 'Externes et internes' 'Externes' 'Internes' );
		                yourself.
	filtreCategorie := self newDropList
		                   items: #( 'Toutes les catégories' );
		                   yourself.
	critiquesSeulement := self newCheckBox
		                      label: 'Critiques seulement';
		                      yourself.
	noteRadar := self newLabel
]

{ #category : 'initialization' }
EbiosRMPageMesuresEcosysteme >> initializeCibles [

	| etude |
	etude := self etude.
	cibles := self instantiate: EbiosRMListe.
	cibles
		ajouterColonne: (self colonne: 'Réf.' texte: [ :p | p reference ] largeur: 45);
		ajouterColonne: (self colonne: 'Partie prenante' texte: [ :p | p libelle ifNil: [ '' ] ] largeur: 160);
		ajouterColonne: (self colonne: 'Critique' texte: [ :p | p estCritique ifTrue: [ 'Oui' ] ifFalse: [ 'Non' ] ] largeur: 65) filtrable: true.
	etude criteresDangerosite do: [ :critere | cibles ajouterColonne: (self colonneCible: critere) ].
	cibles
		ajouterColonne: ((EbiosRMColonne title: 'Initiale' evaluated: [ :p | etude dangerositeDe: p ])
				 formatted: [ :v | EbiosRMRegleSaisie texteDeNombre: v ];
				 width: 65;
				 yourself);
		ajouterColonne: ((EbiosRMColonne title: 'Résiduelle' evaluated: [ :p | etude dangerositeResiduelleDe: p ])
				 formatted: [ :v | EbiosRMRegleSaisie texteDeNombre: v ];
				 width: 75;
				 displayBold: [ :p | p aDesCibles ];
				 yourself);
		ajouterColonne: ((EbiosRMColonne title: 'Zone résiduelle' evaluated: [ :p | (etude zoneDe: (etude dangerositeResiduelleDe: p)) ifNil: [ '' ] ])
				 width: 100;
				 yourself)
		filtrable: true;
		ajouterColonne: (self colonne: 'Mesures' texte: [ :p | ', ' join: ((etude mesuresDe: p) collect: [ :m | m reference ]) ] largeur: nil).
	cibles cle: 'mesuresEcosysteme.cibles' masqueesParDefaut: #( 'Critique' )
]

{ #category : 'initialization' }
EbiosRMPageMesuresEcosysteme >> initializeMesures [

	| etude |
	etude := self etude.
	mesures := self instantiate: EbiosRMListe.
	mesures
		ajouterColonne: (self colonne: 'Réf.' texte: [ :m | m reference ] largeur: 50);
		ajouterColonne: ((self
				  colonne: 'Partie prenante'
				  texte: [ :m | m partiePrenante ifNil: [ '' ] ifNotNil: [ :p | p reference ] ]
				  largeur: 110
				  regle: (EbiosRMRegleSaisie reference: [ etude partiesPrenantes ] modele: 'F3')
				  action: 'Changer la partie prenante de la mesure'
				  faire: [ :m :p | m partiePrenante: p ])
				 valeursFiltre: [ :m | { (m partiePrenante ifNil: [ '' ] ifNotNil: [ :p | p reference , ' ' , (p libelle ifNil: [ '' ]) ]) } ];
				 yourself)
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Mesure de sécurité'
				 texte: [ :m | m libelle ifNil: [ '' ] ]
				 largeur: 300
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer la mesure de sécurité'
				 faire: [ :m :texte | m libelle: texte ]);
		ajouterColonne: ((self
				  colonne: 'Chemins d''attaque'
				  texte: [ :m | ', ' join: (m chemins collect: [ :c | c reference ]) ]
				  largeur: 120
				  regle: (EbiosRMRegleSaisie references: [ etude cheminsAttaque ] modele: 'CA1, CA2')
				  action: 'Changer les chemins d''attaque de la mesure'
				  faire: [ :m :desChemins | m chemins: desChemins ])
				 valeursFiltre: [ :m | m chemins collect: [ :c | c reference ] ];
				 yourself)
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :m | m description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire la mesure de sécurité'
				 faire: [ :m :texte | m description: texte ]).
	mesures cle: 'mesuresEcosysteme.mesures'.
	mesures whenSupprimerDo: [ :desMesures | self retirer: desMesures ].
	mesures whenSelectionDo: [ :m | retirerMesure enabled: mesures tableau selectedItems notEmpty ].
	ajouterMesure := self newButton
		                 label: 'Ajouter une mesure';
		                 help: 'Elle porte sur la partie prenante du filtre, ou sur celle de la mesure choisie.';
		                 action: [ self ajouterMesure ];
		                 yourself.
	retirerMesure := self newButton
		                 label: 'Retirer…';
		                 action: [ self retirer: mesures tableau selectedItems ];
		                 yourself
]

{ #category : 'initialization' }
EbiosRMPageMesuresEcosysteme >> initializePresenters [

	self initializeMesures.
	self initializeCibles.
	self initializeCartographie.
	controleMesures := self newText
		                   beNotEditable;
		                   yourself.
	controleCibles := self newText
		                  beNotEditable;
		                  yourself.
	onglets := self newNotebook.
	{
		('Mesures' -> [ self pageMesures ]).
		('Niveaux cibles' -> [ self pageCibles ]).
		('Cartographie' -> [ self pageCartographie ]) } do: [ :paire | onglets addPageTitle: paire key provider: paire value ].
	self clavierSuitOnglets: onglets
]

{ #category : 'accessing' }
EbiosRMPageMesuresEcosysteme >> mesures [

	^ mesures
]

{ #category : 'accessing' }
EbiosRMPageMesuresEcosysteme >> noteRadar [

	^ noteRadar
]

{ #category : 'accessing' }
EbiosRMPageMesuresEcosysteme >> onglets [

	^ onglets
]

{ #category : 'private' }
EbiosRMPageMesuresEcosysteme >> pageCartographie [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 8;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 12;
						    add: vue width: 200;
						    add: filtreNature width: 170;
						    add: filtreCategorie width: 180;
						    add: critiquesSeulement expand: false;
						    yourself)
				   expand: false;
				   add: noteRadar expand: false;
				   add: radar;
				   yourself);
		  yourself
]

{ #category : 'private' }
EbiosRMPageMesuresEcosysteme >> pageCibles [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (self newLabel
						    label: 'Niveau visé (« 3 → 2 ») ; le niveau initial retire la cible. Seule une mesure appliquée réduit la dangerosité.';
						    help: 'Guide, p. 53, note 26 : seule une mesure mise en œuvre avant la suite de l''analyse réduit la dangerosité.';
						    yourself)
				   expand: false;
				   add: cibles;
				   add: controleCibles height: 80;
				   yourself);
		  yourself
]

{ #category : 'private' }
EbiosRMPageMesuresEcosysteme >> pageMesures [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    add: ajouterMesure width: 170;
						    add: retirerMesure width: 100;
						    yourself)
				   expand: false;
				   add: mesures;
				   add: controleMesures height: 80;
				   yourself);
		  yourself
]

{ #category : 'private' }
EbiosRMPageMesuresEcosysteme >> partieDuFiltre [

	| colonne texte |
	colonne := mesures colonnesVisibles detect: [ :each | each title = 'Partie prenante' ] ifNone: [ ^ nil ].
	texte := (mesures critereDe: colonne) choix ifNil: [ ^ nil ].
	^ self etude partiesPrenantes detect: [ :p | p reference , ' ' , (p libelle ifNil: [ '' ]) = texte ] ifNone: [ nil ]
]

{ #category : 'accessing' }
EbiosRMPageMesuresEcosysteme >> radar [

	^ radar
]

{ #category : 'actions' }
EbiosRMPageMesuresEcosysteme >> rafraichir [

	mesures elements: self etude mesuresEcosysteme.
	cibles elements: self etude partiesPrenantes.
	retirerMesure enabled: mesures tableau selectedItems notEmpty.
	{ controleMesures. controleCibles } do: [ :controle | controle text: self texteControle ].
	self rafraichirRadar
]

{ #category : 'actions' }
EbiosRMPageMesuresEcosysteme >> rafraichirRadar [

	| choix |
	cartographie
		residuelle: vue selectedIndex ~= 2;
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

{ #category : 'private' }
EbiosRMPageMesuresEcosysteme >> texteCible: unePartie pour: unCritere [
	"« 3 », or « 3 → 2 » with a target."

	| initial cible |
	initial := (unePartie niveauPour: unCritere) ifNil: [ '–' ] ifNotNil: [ :n | n libelle ].
	cible := unePartie ciblePour: unCritere.
	^ cible
		  ifNil: [ initial ]
		  ifNotNil: [ initial , ' → ' , cible libelle ]
]

{ #category : 'accessing' }
EbiosRMPageMesuresEcosysteme >> vue [

	^ vue
]

{ #category : 'accessing' }
EbiosRMPageMesuresEcosysteme >> controleCibles [

	^ controleCibles
]

{ #category : 'accessing' }
EbiosRMPageMesuresEcosysteme >> controleMesures [

	^ controleMesures
]

{ #category : 'private' }
EbiosRMPageMesuresEcosysteme >> texteControle [
	"The same under the measures and under the targets: one often comes from the other."

	| lignes |
	lignes := (EbiosRMCoherenceEtude de: self etude) mesuresEcosysteme.
	^ lignes
		  ifEmpty: [ 'Contrôle : rien à signaler.' ]
		  ifNotEmpty: [ 'Contrôle des mesures :' , String cr , (String cr join: (lignes collect: [ :texte | '• ' , texte ])) ]
]

{ #category : 'importing' }
EbiosRMPageMesuresEcosysteme >> modeleImport [

	^ self importsParmi: { self modeleImportMesures. self modeleImportCibles }
]

{ #category : 'importing' }
EbiosRMPageMesuresEcosysteme >> modeleImportCibles [
	"The target levels of the stakeholders, from the summary table."

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer les niveaux cibles des parties prenantes' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Partie prenante' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :p | EbiosRMPageScenarios texteDeLien: p ] ecrire: [ :p :v |  ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Niveaux cibles'
			 regle: self regleCibles
			 lire: [ :p | (etude criteresDangerosite select: [ :c | (p ciblePour: c) notNil ] thenCollect: [ :c | c -> (p ciblePour: c) ]) asArray ]
			 ecrire: [ :p :v | v do: [ :paire | p cible: paire value pour: paire key ] ]).
	modele cle: 'Partie prenante'.
	modele ignorer: #( 'Chemins d''attaque stratégiques' 'Mesures de sécurité' 'Menace initiale' 'Menace résiduelle' ).
	modele existants: [ etude partiesPrenantes ] creer: [ nil ] ajouter: [ :p |  ].
	modele sansCreation: 'Cette partie prenante n''est pas dans l''étude, ou y porte un autre nom : les parties prenantes s''importent dans l''activité 3a.'.
	^ modele
]

{ #category : 'importing' }
EbiosRMPageMesuresEcosysteme >> modeleImportMesures [
	"The same measure may be asked to several stakeholders."

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des mesures sur l''écosystème' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Mesure de sécurité' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :m | m libelle ] ecrire: [ :m :v | m libelle: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Partie prenante' regle: (EbiosRMRegleSaisie designation: [ etude partiesPrenantes ] modele: 'F1') lire: [ :m | m partiePrenante ] ecrire: [ :m :v | m partiePrenante: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Chemins d''attaque' regle: (EbiosRMRegleSaisie references: [ etude cheminsAttaque ] modele: 'CA1, CA2') lire: [ :m | m chemins ] ecrire: [ :m :v | m chemins: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :m | m description ] ecrire: [ :m :v | m description: v ]).
	modele cle: 'Mesure de sécurité'; completerCle: #( 'Partie prenante' ).
	modele ignorer: #( 'Réf.' ).
	modele existants: [ etude mesuresEcosysteme ] creer: [ EbiosRMMesureEcosysteme new ] ajouter: [ :m | etude ajouter: m dans: #mesuresEcosysteme ].
	^ modele
]

{ #category : 'importing' }
EbiosRMPageMesuresEcosysteme >> regleCibles [
	"« Dépendance 3 → 2, Confiance 1 → 3 », as the export writes it: criterion -> target level, in the order of the criteria. A name may hold a comma: the text is read criterion after criterion."

	| invalide |
	invalide := [ :texte | EbiosRMSaisieInvalide signal: 'Niveaux attendus comme « Maturité cyber 1 → 2 » ; illisible : « ' , texte , ' ».' ].
	^ EbiosRMRegleSaisie new
		  setAnalyse: [ :texte |
			  | reste cibles criteres |
			  reste := texte trimBoth.
			  cibles := Dictionary new.
			  criteres := self etude criteresDangerosite.
			  [ reste isEmpty ] whileFalse: [
				  | critere fleche niveaux niveau |
				  critere := criteres detect: [ :c | reste beginsWith: c nom , ' ' ] ifNone: [ invalide value: reste ].
				  fleche := reste indexOf: $→ ifAbsent: [ invalide value: reste ].
				  reste := (reste allButFirst: fleche) trimLeft.
				  niveaux := critere niveaux select: [ :n |
					             (reste beginsWith: n libelle) and: [ reste size = n libelle size or: [ (reste at: n libelle size + 1) = $, ] ] ].
				  niveaux ifEmpty: [ invalide value: reste ].
				  niveau := niveaux detectMax: [ :n | n libelle size ].
				  cibles at: critere put: niveau.
				  reste := (reste allButFirst: (niveau libelle size + 1 min: reste size)) trimLeft ].
			  (criteres select: [ :c | cibles includesKey: c ] thenCollect: [ :c | c -> (cibles at: c) ]) asArray ]
		  affichage: [ :paires | ', ' join: (paires collect: [ :paire | paire key nom , ' → ' , paire value libelle ]) ]
		  modele: ''
		  vide: #(  )
]
