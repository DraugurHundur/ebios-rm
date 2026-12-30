"
I am the page of activity 5.c, « Évaluer et documenter les risques résiduels » (EXI_M5_08 to EXI_M5_12, J51, J52).

« Réévaluation »: the residual risk map, with the scales and the colours of the initial one, and the summary table of the risks. A risk is evaluated again by dragging it to another cell of the map, or by typing its residual severity or likelihood in the table: the map and the table show the same model, so they always agree. A risk that moved shows where it came from. A level that the treatment plan does not explain is « forcée », in orange, and calls for a justification. Both can be limited to the risks from a residual severity on, or with a category of impact.

Beside the map, a check: treated risks whose levels did not change, forced levels without justification, residual risks still high.

« Fiches »: the residual risks (« RR1 »), and the sheet of the selected one after the model of the guide (v1.5, p. 78): the texts are typed there, the rest comes from the study (EbiosRMFicheRisque).

« Étapes » (J77; guide, p. 79): the steps of the treatment plan (EbiosRMEtapePlan), « T0+6 mois », and the risk map at the selected one. The analyst places the risks there as on the residual map, by dragging or typing; the measures due by then are shown beside, and the check tells what does not agree. Without steps, nothing changes in the rest of the study.

In the three tabs, what is typed there has a pale yellow background, and a line above says so and where the rest comes from (#legende:, W6): mixed, they were hard to tell apart. In « Étapes », that line follows the chosen step (#texteLegendeEtapes, W6b).

« Exporter la page… » writes the initial map, that of each step and the residual one, the summary table, the steps and the path of each risk, the list of the residual risks and their sheets, all as filtered.
"
Class {
	#name : 'EbiosRMPageRisquesResiduels',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'onglets',
		'matrice',
		'risques',
		'seuil',
		'impact',
		'noteFiltre',
		'revenir',
		'controle',
		'enMiseAJour',
		'listeFiches',
		'fiche',
		'titreFiche',
		'etapes',
		'places',
		'matriceEtape',
		'controleEtapes',
		'debutPlan',
		'ajouterEtape',
		'reprendreEcheances',
		'retirerEtape',
		'legendeEtapes'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels class >> activite [

	^ '5c'
]

{ #category : 'private' }
EbiosRMPageRisquesResiduels >> cartographieResiduelle: aBoolean [

	^ (EbiosRMCartographieRisques etude: self etude risques: self risquesMontres)
		  residuelle: aBoolean;
		  yourself
]

{ #category : 'initialization' }
EbiosRMPageRisquesResiduels >> colonneNiveau: unTitre code: unCode lire: unBloc ecrire: unAutreBloc largeur: uneLargeur [
	"A residual level: « V2 Vraisemblable », with « (forcée) » in orange when the plan does not explain it."

	| niveaux colonne |
	niveaux := [ (self etude echelleDe: unCode) ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ].
	colonne := EbiosRMColonne title: unTitre evaluated: [ :r | self texteDeNiveau: (unBloc value: r) force: r residuelForce ].
	^ colonne
		  width: uneLargeur;
		  beEditable;
		  modifiableSi: [ :r | r gravite notNil and: [ r vraisemblance notNil ] ];
		  regle: (self regleNiveau: niveaux);
		  onAcceptEdition: [ :r :n | n == (unBloc value: r) ifFalse: [ unAutreBloc value: r value: n ] ];
		  triPar: [ :r | (unBloc value: r) ifNotNil: [ :n | n valeur ] ];
		  displayColor: [ :r | r residuelForce ifTrue: [ EbiosRMChampEvalue couleurForcee ] ifFalse: [ nil ] ];
		  displayBold: [ :r | r estReevalue ];
		  teinterSaisie;
		  yourself
]

{ #category : 'initialization' }
EbiosRMPageRisquesResiduels >> connectPresenters [

	debutPlan whenValideDo: [ :date | date = self etude debutPlan ifFalse: [ self executer: 'Changer le début du plan de traitement' pendant: [ self etude debutPlan: date ] ] ].
	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageRisquesResiduels >> contenuSynthese [
	"EXI_M5_11: the summary table that goes with the residual map."

	| lignes synthese |
	lignes := EbiosRMExportEcran lignesAffichees: risques.
	synthese := EbiosRMContenuTableau
		            titre: 'Synthèse des risques résiduels'
		            entetes: #( 'Réf.' 'Risque' 'Gravité initiale' 'Vraisemblance initiale' 'Niveau initial' 'Mesures' 'Gravité résiduelle' 'Vraisemblance résiduelle' 'Niveau résiduel' 'Justification' )
		            lignes: (lignes collect: [ :r |
				             {
					             r reference.
					             (r libelle ifNil: [ '' ]).
					             (self texteDeNiveau: r gravite).
					             (self texteDeNiveau: r vraisemblance).
					             r niveauDeRisque.
					             (self texteMesures: r).
					             (self texteDeNiveau: r graviteResiduelle force: r residuelForce).
					             (self texteDeNiveau: r vraisemblanceResiduelle force: r residuelForce).
					             r niveauResiduel.
					             r justificationResiduelle } ]).
	^ synthese
		  note: self noteDeFiltre;
		  enPaysage;
		  yourself
]

{ #category : 'exporting' }
EbiosRMPageRisquesResiduels >> contenusExport [

	| suffixe |
	self etude risques ifEmpty: [ ^ #(  ) ].
	suffixe := self noteDeFiltre ifNil: [ '' ] ifNotNil: [ :note | ' (' , note , ')' ].
	"The maps first: a document that begins with a landscape table leaves its title alone on the first page."
	^ ((self cartographieResiduelle: false) contenusExport: 'Cartographie du risque initial' , suffixe)
	  , (self etude etapesDuPlan asArray flatCollect: [ :e | | carte | carte := self cartographieA: e. carte contenusExport: carte titre , suffixe ])
	  , ((self cartographieResiduelle: true) contenusExport: 'Cartographie du risque résiduel' , suffixe) , self contenusEtapes , {
		  self contenuSynthese.
		  self contenuListe } , (self risquesMontres collect: [ :r | (EbiosRMFicheRisque de: r) contenuExport ]) asArray
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> controle [

	^ controle
]

{ #category : 'layout' }
EbiosRMPageRisquesResiduels >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: self barreFiltres expand: false;
		  add: onglets;
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> impact [

	^ impact
]

{ #category : 'initialization' }
EbiosRMPageRisquesResiduels >> initializeFiltres [

	seuil := self instantiate: EbiosRMSelecteur.
	seuil
		libelle: [ :n | n titre ];
		accepteVide: true;
		indication: 'Toutes les gravités';
		whenChoixDo: [ :n | self filtrer ].
	impact := self instantiate: EbiosRMSelecteur.
	impact
		accepteVide: true;
		indication: 'Tous les impacts';
		whenChoixDo: [ :texte | self filtrer ].
	noteFiltre := self newLabel
]

{ #category : 'initialization' }
EbiosRMPageRisquesResiduels >> initializePresenters [

	self initializeFiltres.
	self initializeReevaluation.
	onglets := self newNotebook.
	self initializeFiches.
	self initializeEtapes.
	{
		('Réévaluation' -> [ self pageReevaluation ]).
		('Fiches' -> [ self pageFiches ]).
		('Étapes' -> [ self pageEtapes ]) } do: [ :paire | onglets addPageTitle: paire key provider: paire value ].
	self clavierSuitOnglets: onglets
]

{ #category : 'initialization' }
EbiosRMPageRisquesResiduels >> initializeReevaluation [

	| fond |
	matrice := self instantiate: EbiosRMMatricePresenter.
	matrice
		whenClicDo: [ :point | self choisir: point objet ];
		whenDeplacerDo: [ :point :g :v | self reevaluer: point objet gravite: g vraisemblance: v ].
	fond := [ :r | EbiosRMCartographieRisques couleurDe: r strategieResiduelle ].
	risques := self instantiate: EbiosRMTableau.
	risques
		addColumn: (self colonne: 'Réf.' texte: [ :r | r reference ] largeur: 38);
		addColumn: ((self colonne: 'Risque' texte: [ :r | r libelle ifNil: [ '' ] ] largeur: nil)
				 largeurLibre: 200;
				 yourself);
		addColumn: ((self colonne: 'Initial' texte: [ :r | self texteInitial: r ] largeur: 50)
				 aide: 'niveaux du risque avant les mesures (5a)';
				 yourself);
		addColumn: ((self colonne: 'Mesures' texte: [ :r | self texteMesures: r ] largeur: 85)
				 aide: 'mesures du plan de traitement (5b)';
				 yourself);
		addColumn: (self
				 colonneNiveau: 'Gravité résiduelle'
				 code: 'gravite'
				 lire: [ :r | r graviteResiduelle ]
				 ecrire: [ :r :n | r reevaluerGravite: n vraisemblance: r vraisemblanceResiduelle ]
				 largeur: 115);
		addColumn: (self
				 colonneNiveau: 'Vraisemblance résiduelle'
				 code: 'vraisemblance'
				 lire: [ :r | r vraisemblanceResiduelle ]
				 ecrire: [ :r :n | r reevaluerGravite: r graviteResiduelle vraisemblance: n ]
				 largeur: 170);
		addColumn: ((self colonne: 'Niveau' texte: [ :r | r niveauResiduel ] largeur: 60)
				 displayBackgroundColor: fond;
				 displayColor: [ :r | (fond value: r) ifNotNil: [ Color black ] ];
				 yourself);
		addColumn: ((self
				  colonne: 'Justification'
				  texte: [ :r | r justificationResiduelle ]
				  largeur: 135
				  regle: EbiosRMRegleSaisie texte
				  action: 'Justifier le niveau de risque résiduel'
				  faire: [ :r :texte | r justificationResiduelle: texte ])
				 lignesMaximum: 3;
				 teinterSaisie;
				 yourself).
	risques whenSelectionChangedDo: [
		matrice selectionner: risques selectedItem.
		self rafraichirBoutons ].
	revenir := self newButton
		           label: 'Revenir au risque initial';
		           help: 'Le risque choisi reprend ses niveaux initiaux.';
		           action: [ self revenirAuRisqueInitial ];
		           yourself.
	controle := self newText
		            beNotEditable;
		            yourself
]

{ #category : 'actions' }
EbiosRMPageRisquesResiduels >> choisir: unRisque [
	"The risk clicked on the map."

	risques selectItem: unRisque.
	risques montrer: unRisque
]

{ #category : 'actions' }
EbiosRMPageRisquesResiduels >> filtrer [

	enMiseAJour = true ifFalse: [ self rafraichirRisques ]
]

{ #category : 'layout' }
EbiosRMPageRisquesResiduels >> legende: unTexte [
	"« Fond jaune : à remplir ici », then unTexte."

	^ SpBoxLayout newLeftToRight
		  spacing: 8;
		  vAlignCenter;
		  add: (self newLabel
				   label: ' Fond jaune : à remplir ici ';
				   displayBackgroundColor: [ :x | EbiosRMColonne couleurDeSaisie ];
				   displayColor: [ :x | Color black ];
				   yourself)
		  expand: false;
		  add: (self newLabel label: unTexte; yourself);
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> legendeEtapes [

	^ legendeEtapes
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> matrice [

	^ matrice
]

{ #category : 'private' }
EbiosRMPageRisquesResiduels >> noteDeFiltre [
	"The filters in words, with the count of risks, or nil when every risk is shown."

	| parties montres |
	montres := self risquesMontres.
	montres size = self etude risques size ifTrue: [ ^ nil ].
	parties := OrderedCollection new.
	seuil choix ifNotNil: [ :niveau | parties add: 'gravité résiduelle ' , niveau texte , ' ou plus' ].
	impact choix ifNotNil: [ :texte | parties add: 'impact « ' , texte , ' »' ].
	^ (', ' join: parties) , ' : ' , montres size printString , ' sur ' , self etude risques size printString , ' risques'
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> onglets [

	^ onglets
]

{ #category : 'layout' }
EbiosRMPageRisquesResiduels >> barreFiltres [

	^ SpBoxLayout newLeftToRight
		  spacing: 8;
		  vAlignCenter;
		  add: 'Gravité à partir de' expand: false;
		  add: seuil width: 165;
		  add: impact width: 170;
		  add: noteFiltre;
		  yourself
]

{ #category : 'layout' }
EbiosRMPageRisquesResiduels >> pageReevaluation [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: ((self legende: 'ou glissez un risque vers une autre case de la carte.')
						    add: revenir width: 165;
						    yourself)
				   expand: false;
				   add: (SpPanedLayout newTopToBottom
						    positionOfSlider: 0.6;
						    add: (SpPanedLayout newLeftToRight
								     positionOfSlider: 0.62;
								     add: matrice;
								     add: controle;
								     yourself);
						    add: risques;
						    yourself);
				   yourself);
		  yourself
]

{ #category : 'actions' }
EbiosRMPageRisquesResiduels >> rafraichir [

	enMiseAJour := true.
	[
	seuil valeurs: ((self etude echelleDe: 'gravite') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ]).
	impact valeurs: ((self etude risques flatCollect: [ :r | r impacts ]) asSet asArray) ] ensure: [ enMiseAJour := false ].
	self rafraichirRisques.
	controle text: self texteControle
]

{ #category : 'actions' }
EbiosRMPageRisquesResiduels >> rafraichirBoutons [

	revenir enabled: (risques selectedItem notNil and: [ risques selectedItem estReevalue ])
]

{ #category : 'actions' }
EbiosRMPageRisquesResiduels >> rafraichirRisques [

	| choisi montres |
	choisi := risques selectedItem.
	montres := self risquesMontres.
	risques items: montres.
	(choisi notNil and: [ montres identityIncludes: choisi ]) ifTrue: [ risques selectItem: choisi ].
	(self cartographieResiduelle: true) matrice ifNotNil: [ :m | matrice matrice: m ].
	noteFiltre label: (self etude risques
			 ifEmpty: [ 'Aucun risque : ils se rassemblent dans l''activité 5a.' ]
			 ifNotEmpty: [ self noteDeFiltre ifNil: [ '' ] ifNotNil: [ montres size printString , ' sur ' , self etude risques size printString ] ]).
	self rafraichirFiches.
	self rafraichirEtapes.
	self rafraichirBoutons
]

{ #category : 'actions' }
EbiosRMPageRisquesResiduels >> reevaluer: unRisque gravite: g vraisemblance: v [
	"A risk dropped in another cell of the map (EXI_M5_08)."

	unRisque reevaluerGravite: ((self etude echelleDe: 'gravite') niveau: g) vraisemblance: ((self etude echelleDe: 'vraisemblance') niveau: v).
	self choisir: unRisque
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> revenirBouton [

	^ revenir
]

{ #category : 'actions' }
EbiosRMPageRisquesResiduels >> revenirAuRisqueInitial [

	risques selectedItem ifNotNil: [ :r | r reevaluerGravite: nil vraisemblance: nil ]
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> risques [

	^ risques
]

{ #category : 'private' }
EbiosRMPageRisquesResiduels >> risquesMontres [
	"The risks that the filters keep."

	^ self etude risques select: [ :r |
		  (seuil choix isNil or: [ r graviteResiduelle notNil and: [ r graviteResiduelle valeur >= seuil choix valeur ] ])
			  and: [ impact choix isNil or: [ r impacts includes: impact choix ] ] ]
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> seuil [

	^ seuil
]

{ #category : 'private' }
EbiosRMPageRisquesResiduels >> texteControle [

	| etude lignes citer |
	etude := self etude.
	etude risques ifEmpty: [ ^ 'Aucun risque : ils se rassemblent dans l''activité 5a.' ].
	lignes := OrderedCollection new.
	citer := [ :debut :desRisques :fin | desRisques ifNotEmpty: [ lignes add: '• ' , debut , (', ' join: (desRisques collect: [ :r | r reference ])) , fin ] ].
	citer
		value: 'Niveau forcé, sans mesure ou plus haut que l''initial, à justifier : '
		value: (etude risques select: [ :r | r residuelForce and: [ r justificationResiduelle trimBoth isEmpty ] ])
		value: '.'.
	citer
		value: 'Toujours inacceptables : '
		value: (etude risques select: [ :r | r strategieResiduelle = EbiosRMStrategie inacceptable ])
		value: ' ; d''autres mesures, ou une décision de la direction (guide, p. 80).'.
	citer value: 'Traités, mais leur niveau ne change pas : ' value: (etude risques select: [ :r | r estReevalue not and: [ r mesures notEmpty ] ]) value: '.'.
	citer value: 'À traiter, mais sans mesure ni réévaluation : ' value: (etude risquesSansMesure reject: [ :r | r estReevalue ]) value: ' (activité 5b).'.
	citer value: 'Sans place sur la carte : ' value: (self cartographieResiduelle: true) nonPlaces value: ' (activité 5a).'.
	citer
		value: 'Fiche à compléter, description ou gestion du risque : '
		value: (etude risques select: [ :r | r strategieResiduelle notNil and: [ r strategieResiduelle ~= EbiosRMStrategie acceptable and: [ r descriptionResiduelle trimBoth isEmpty or: [ r suiviResiduel trimBoth isEmpty ] ] ] ])
		value: '.'.
	^ lignes
		  ifEmpty: [ 'Contrôle : chaque risque traité est réévalué, et aucun ne reste inacceptable.' ]
		  ifNotEmpty: [ 'Contrôle des risques résiduels :' , String cr , (String cr join: lignes) ]
]

{ #category : 'private' }
EbiosRMPageRisquesResiduels >> texteDeNiveau: unNiveau force: aBoolean [

	^ (self texteDeNiveau: unNiveau) , ((aBoolean and: [ unNiveau notNil ]) ifTrue: [ ' (forcée)' ] ifFalse: [ '' ])
]

{ #category : 'private' }
EbiosRMPageRisquesResiduels >> texteInitial: unRisque [
	"« G3 V4 »."

	^ self texteDeNiveaux: unRisque gravite avec: unRisque vraisemblance
]

{ #category : 'private' }
EbiosRMPageRisquesResiduels >> texteMesures: unRisque [

	^ ', ' join: (unRisque mesures collect: [ :m | m reference ])
]

{ #category : 'exporting' }
EbiosRMPageRisquesResiduels >> contenuListe [
	"EXI_M5_12: the list of the residual risks, one row each, for a spreadsheet too."

	^ (EbiosRMContenuTableau
		   titre: 'Liste des risques résiduels'
		   entetes: #( 'Réf.' 'Risque résiduel' 'Gravité' 'Vraisemblance' 'Niveau' 'Description' 'Vulnérabilités résiduelles' 'Facteurs aggravants' 'Événements redoutés' 'Mesures' 'Gestion du risque résiduel' )
		   lignes: (self risquesMontres collect: [ :r |
				    {
					    r referenceResiduelle.
					    r libelleResiduel.
					    (self texteDeNiveau: r graviteResiduelle force: r residuelForce).
					    (self texteDeNiveau: r vraisemblanceResiduelle force: r residuelForce).
					    r niveauResiduel.
					    r descriptionResiduelle.
					    r vulnerabilitesResiduelles.
					    r facteursAggravants.
					    (', ' join: (r evenementsRedoutes collect: [ :e | e reference ])).
					    (self texteMesures: r).
					    r suiviResiduel } ]))
		  note: self noteDeFiltre;
		  enPaysage;
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> fiche [

	^ fiche
]

{ #category : 'initialization' }
EbiosRMPageRisquesResiduels >> initializeFiches [

	| fond |
	fond := [ :r | EbiosRMCartographieRisques couleurDe: r strategieResiduelle ].
	listeFiches := self instantiate: EbiosRMTableau.
	listeFiches
		addColumn: (self colonne: 'Réf.' texte: [ :r | r referenceResiduelle ] largeur: 42);
		addColumn: (self colonne: 'Risque résiduel' texte: [ :r | r libelleResiduel ] largeur: nil);
		addColumn: ((self colonne: 'Niveau' texte: [ :r | r niveauResiduel ] largeur: 60)
				 displayBackgroundColor: fond;
				 displayColor: [ :r | (fond value: r) ifNotNil: [ Color black ] ];
				 yourself).
	listeFiches whenSelectionChangedDo: [ self rafraichirFiche ].
	titreFiche := self newLabel
		              displayBold: [ :x | true ];
		              yourself.
	fiche := self instantiate: EbiosRMTableau.
	fiche
		addColumn: ((self colonne: 'Rubrique' texte: [ :rubrique | rubrique titre ] largeur: 175)
				 displayBold: [ :rubrique | rubrique estPartie ];
				 sansTri;
				 yourself);
		addColumn: ((EbiosRMColonne title: 'Contenu' evaluated: [ :rubrique | rubrique lire: self risqueDeLaFiche ])
				 beEditable;
				 modifiableSi: [ :rubrique | rubrique estModifiable and: [ self risqueDeLaFiche notNil ] ];
				 regle: EbiosRMRegleSaisie texte;
				 indicationPar: [ :rubrique | rubrique aide ];
				 teinterSaisie;
				 onAcceptEdition: [ :rubrique :texte |
					 (self risqueDeLaFiche notNil and: [ texte ~= (rubrique lire: self risqueDeLaFiche) ]) ifTrue: [
							 self executer: rubrique action pendant: [ rubrique ecrire: texte dans: self risqueDeLaFiche ] ] ];
				 sansTri;
				 yourself).
	fiche items: EbiosRMFicheRisque rubriques
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> listeFiches [

	^ listeFiches
]

{ #category : 'layout' }
EbiosRMPageRisquesResiduels >> pageFiches [

	^ SpPresenter new
		  layout: (SpPanedLayout newLeftToRight
				   positionOfSlider: 0.32;
				   add: listeFiches;
				   add: (SpBoxLayout newTopToBottom
						    spacing: 6;
						    add: titreFiche expand: false;
						    add: (self legende: 'Le reste vient d''autres pages.') expand: false;
						    add: fiche;
						    yourself);
				   yourself);
		  yourself
]

{ #category : 'actions' }
EbiosRMPageRisquesResiduels >> rafraichirFiche [

	titreFiche label: (self risqueDeLaFiche
			 ifNil: [ 'Aucun risque résiduel choisi.' ]
			 ifNotNil: [ :r | (EbiosRMFicheRisque de: r) titre ]).
	fiche items: fiche items
]

{ #category : 'actions' }
EbiosRMPageRisquesResiduels >> rafraichirFiches [

	| choisi montres |
	choisi := listeFiches selectedItem.
	montres := self risquesMontres.
	listeFiches items: montres.
	montres ifNotEmpty: [
		listeFiches selectItem: ((choisi notNil and: [ montres identityIncludes: choisi ]) ifTrue: [ choisi ] ifFalse: [ montres first ]) ].
	self rafraichirFiche
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> risqueDeLaFiche [

	^ listeFiches selectedItem ifNotNil: [ :r | (self etude risques identityIncludes: r) ifTrue: [ r ] ifFalse: [ nil ] ]
]

{ #category : 'importing' }
EbiosRMPageRisquesResiduels >> modeleImport [

	^ self importsParmi: { self modeleImportNiveaux. self modeleImportFiches }
]

{ #category : 'importing' }
EbiosRMPageRisquesResiduels >> modeleImportNiveaux [
	"The residual levels (EXI_M5_08), from the summary."

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer les niveaux résiduels des risques' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Réf.' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :r | r reference ] ecrire: [ :r :v |  ]).
	modele colonne: (EbiosRMColonneImport verification: 'Risque' lire: [ :r | r libelle ifNil: [ '' ] ]).
	modele colonne: ((EbiosRMColonneImport
			  nom: 'Gravité résiduelle'
			  regle: (self regleNiveau: [ (etude echelleDe: 'gravite') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ])
			  lire: [ :r | r graviteResiduelle ]
			  ecrire: [ :r :v | v ifNotNil: [ r reevaluerGravite: v vraisemblance: r vraisemblanceResiduelle ] ])
			 modifiableSi: [ :r | r gravite notNil and: [ r vraisemblance notNil ] ];
			 yourself).
	modele colonne: ((EbiosRMColonneImport
			  nom: 'Vraisemblance résiduelle'
			  regle: (self regleNiveau: [ (etude echelleDe: 'vraisemblance') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ])
			  lire: [ :r | r vraisemblanceResiduelle ]
			  ecrire: [ :r :v | v ifNotNil: [ r reevaluerGravite: r graviteResiduelle vraisemblance: v ] ])
			 modifiableSi: [ :r | r gravite notNil and: [ r vraisemblance notNil ] ];
			 yourself).
	modele colonne: (EbiosRMColonneImport nom: 'Justification' regle: EbiosRMRegleSaisie texte lire: [ :r | r justificationResiduelle ] ecrire: [ :r :v | r justificationResiduelle: v ]).
	modele cle: 'Réf.'.
	modele ignorer: #( 'Gravité initiale' 'Vraisemblance initiale' 'Niveau initial' 'Mesures' 'Niveau résiduel' ).
	modele existants: [ etude risques ] creer: [ nil ] ajouter: [ :r |  ].
	modele sansCreation: 'Ce risque n''est pas dans l''étude : les risques s''importent dans l''activité 5a.'.
	^ modele
]

{ #category : 'importing' }
EbiosRMPageRisquesResiduels >> modeleImportFiches [
	"The texts of the sheets (EXI_M5_12), from the list of the residual risks."

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer les fiches des risques résiduels' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Réf.' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :r | r referenceResiduelle ] ecrire: [ :r :v |  ]).
	modele colonne: (EbiosRMColonneImport nom: 'Risque résiduel' regle: EbiosRMRegleSaisie texte lire: [ :r | r libelleResiduel ] ecrire: [ :r :v | r libelleResiduel: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :r | r descriptionResiduelle ] ecrire: [ :r :v | r descriptionResiduelle: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Vulnérabilités résiduelles' regle: EbiosRMRegleSaisie texte lire: [ :r | r vulnerabilitesResiduelles ] ecrire: [ :r :v | r vulnerabilitesResiduelles: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Facteurs aggravants' regle: EbiosRMRegleSaisie texte lire: [ :r | r facteursAggravants ] ecrire: [ :r :v | r facteursAggravants: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Gestion du risque résiduel' regle: EbiosRMRegleSaisie texte lire: [ :r | r suiviResiduel ] ecrire: [ :r :v | r suiviResiduel: v ]).
	modele cle: 'Réf.'.
	modele ignorer: #( 'Gravité' 'Vraisemblance' 'Niveau' 'Événements redoutés' 'Mesures' ).
	modele existants: [ etude risques ] creer: [ nil ] ajouter: [ :r |  ].
	modele sansCreation: 'Ce risque n''est pas dans l''étude : les risques s''importent dans l''activité 5a.'.
	^ modele
]

{ #category : 'actions' }
EbiosRMPageRisquesResiduels >> ajouterEtape [
	"Three months after the last one; the number is typed over."

	| etape existantes |
	existantes := self etude etapesDuPlan.
	etape := self etude ajouter: (EbiosRMEtapePlan mois: (existantes ifEmpty: [ 3 ] ifNotEmpty: [ existantes last mois + 3 min: 240 ])) dans: #etapesPlan.
	etapes selectItem: etape.
	etapes editerNouveau: etape colonne: etapes columns first
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> ajouterEtapeBouton [

	^ ajouterEtape
]

{ #category : 'private' }
EbiosRMPageRisquesResiduels >> cartographieA: uneEtape [

	^ (EbiosRMCartographieRisques etude: self etude risques: self risquesMontres)
		  etape: uneEtape;
		  yourself
]

{ #category : 'initialization' }
EbiosRMPageRisquesResiduels >> colonnePlace: unTitre code: unCode lire: unSelecteur ecrire: unBloc largeur: uneLargeur [
	"A level at the selected step, in bold where the risk moves."

	| lire niveaux |
	lire := [ :r | self etapeChoisie ifNotNil: [ :e | e perform: unSelecteur with: r ] ].
	niveaux := [ (self etude echelleDe: unCode) ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ].
	^ (EbiosRMColonne title: unTitre evaluated: [ :r | self texteDeNiveau: (lire value: r) ])
		  width: uneLargeur;
		  beEditable;
		  modifiableSi: [ :r | self etapeChoisie notNil and: [ r gravite notNil and: [ r vraisemblance notNil ] ] ];
		  regle: (self regleNiveau: niveaux);
		  onAcceptEdition: [ :r :n | n == (lire value: r) ifFalse: [ unBloc value: r value: n ] ];
		  triPar: [ :r | (lire value: r) ifNotNil: [ :n | n valeur ] ];
		  displayBold: [ :r | self etapeChoisie notNil and: [ self etapeChoisie estDeplace: r ] ];
		  teinterSaisie;
		  yourself
]

{ #category : 'exporting' }
EbiosRMPageRisquesResiduels >> contenusEtapes [
	"J77: the steps, then the path of each risk from the initial level to the residual one. Nothing without steps."

	| liste texte |
	liste := self etude etapesDuPlan asArray.
	liste ifEmpty: [ ^ #(  ) ].
	texte := [ :g :v :niveau | (self texteDeNiveaux: g avec: v) , (niveau ifEmpty: [ '' ] ifNotEmpty: [ ' (' , niveau , ')' ]) ].
	^ {
		  (EbiosRMContenuTableau
			   titre: 'Étapes du plan de traitement'
			   entetes: #( 'Étape' 'Date' 'Intitulé' 'Mesures échues' )
			   lignes: (liste collect: [ :e |
					    {
						    e nom.
						    (e date ifNil: [ '' ] ifNotNil: [ :d | EbiosRMRegleSaisie texteDeDate: d ]).
						    e intitule.
						    (', ' join: (e mesuresEchues collect: [ :m | m reference ])) } ])).
		  ((EbiosRMContenuTableau
			    titre: 'Évolution des risques'
			    entetes: #( 'Réf.' 'Risque' 'Initial' ) , (liste collect: [ :e | e nom ]) , #( 'Résiduel' )
			    lignes: (self risquesMontres collect: [ :r |
					     { r reference. (r libelle ifNil: [ '' ]). (texte value: r gravite value: r vraisemblance value: r niveauDeRisque) }
					     , (liste collect: [ :e | texte value: (e graviteDe: r) value: (e vraisemblanceDe: r) value: (e niveauDe: r) ])
					     , { (texte value: r graviteResiduelle value: r vraisemblanceResiduelle value: r niveauResiduel) } ]))
			   note: self noteDeFiltre;
			   enPaysage;
			   yourself) }
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> controleEtapes [

	^ controleEtapes
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> debutPlan [

	^ debutPlan
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> etapeChoisie [

	^ etapes selectedItem ifNotNil: [ :e | (self etude etapesPlan identityIncludes: e) ifTrue: [ e ] ifFalse: [ nil ] ]
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> etapes [

	^ etapes
]

{ #category : 'initialization' }
EbiosRMPageRisquesResiduels >> initializeEtapes [

	legendeEtapes := self newPresenter.
	debutPlan := self instantiate: EbiosRMChampControle.
	debutPlan regle: EbiosRMRegleSaisie date.
	etapes := self instantiate: EbiosRMTableau.
	etapes
		addColumn: ((self
				  colonne: 'Étape'
				  texte: [ :e | e nom ]
				  largeur: 90
				  regle: EbiosRMRegleSaisie etapeDuPlan obligatoire
				  action: 'Déplacer l''étape du plan'
				  faire: [ :e :n | e mois: n ])
				 triPar: [ :e | e mois ]; "not tinted: the colour would hide which step is chosen"
				 yourself);
		addColumn: (self colonne: 'Date' texte: [ :e | e date ifNil: [ '' ] ifNotNil: [ :d | EbiosRMRegleSaisie texteDeDate: d ] ] largeur: 80);
		addColumn: ((self
				  colonne: 'Intitulé'
				  texte: [ :e | e intitule ]
				  largeur: nil
				  regle: EbiosRMRegleSaisie texte
				  action: 'Nommer l''étape du plan'
				  faire: [ :e :texte | e intitule: texte ])
				 indication: 'Homologation…';
				 teinterSaisie;
				 yourself).
	etapes whenSelectionChangedDo: [ self rafraichirEtape ].
	etapes whenSupprimerDo: [ :desEtapes | self retirer: desEtapes ].
	ajouterEtape := self newButton
		                label: 'Ajouter une étape';
		                help: 'Un jalon du plan de traitement, en mois depuis son début.';
		                action: [ self ajouterEtape ];
		                yourself.
	reprendreEcheances := self newButton
		                      label: 'Reprendre les échéances';
		                      help: 'Une étape pour chaque échéance des mesures (5b) qui n''en a pas.';
		                      action: [ self etude ajouterEtapesDesEcheances ];
		                      yourself.
	retirerEtape := self newButton
		                label: 'Retirer…';
		                action: [ etapes supprimerSelection ];
		                yourself.
	controleEtapes := self newText
		                  beNotEditable;
		                  yourself.
	matriceEtape := self instantiate: EbiosRMMatricePresenter.
	matriceEtape
		whenClicDo: [ :point |
			places selectItem: point objet.
			places montrer: point objet ];
		whenDeplacerDo: [ :point :g :v | self placer: point objet gravite: g vraisemblance: v ].
	self initializePlaces
]

{ #category : 'initialization' }
EbiosRMPageRisquesResiduels >> initializePlaces [

	| fond |
	fond := [ :r | self etapeChoisie ifNotNil: [ :e | EbiosRMCartographieRisques couleurDe: (e strategieDe: r) ] ].
	places := self instantiate: EbiosRMTableau.
	places
		addColumn: (self colonne: 'Réf.' texte: [ :r | r reference ] largeur: 38);
		addColumn: ((self colonne: 'Risque' texte: [ :r | r libelle ifNil: [ '' ] ] largeur: nil)
				 largeurLibre: 200;
				 yourself);
		addColumn: ((self colonne: 'Avant' texte: [ :r | self etapeChoisie ifNil: [ self texteInitial: r ] ifNotNil: [ :e | self texteDeNiveaux: (e graviteAvant: r) avec: (e vraisemblanceAvant: r) ] ] largeur: 55)
				 aide: 'niveaux à l''étape précédente, ou risque initial';
				 yourself);
		addColumn: ((self
				 colonne: 'Mesures échues'
				 texte: [ :r | self etapeChoisie ifNil: [ '' ] ifNotNil: [ :e | ', ' join: ((e mesuresEchuesPour: r) collect: [ :m | m reference ]) ] ]
				 largeur: 122)
				 aide: 'mesures de ce risque dont l''échéance (5b) est atteinte à cette étape';
				 yourself);
		addColumn: (self
				 colonnePlace: 'Gravité'
				 code: 'gravite'
				 lire: #graviteDe:
				 ecrire: [ :r :n | self etapeChoisie placer: r gravite: n vraisemblance: (self etapeChoisie vraisemblanceDe: r) ]
				 largeur: 95);
		addColumn: (self
				 colonnePlace: 'Vraisemblance'
				 code: 'vraisemblance'
				 lire: #vraisemblanceDe:
				 ecrire: [ :r :n | self etapeChoisie placer: r gravite: (self etapeChoisie graviteDe: r) vraisemblance: n ]
				 largeur: 135);
		addColumn: ((self colonne: 'Niveau' texte: [ :r | self etapeChoisie ifNil: [ '' ] ifNotNil: [ :e | e niveauDe: r ] ] largeur: 60)
				 displayBackgroundColor: fond;
				 displayColor: [ :r | (fond value: r) ifNotNil: [ Color black ] ];
				 yourself);
		addColumn: ((self colonne: 'Résiduel' texte: [ :r | self texteDeNiveaux: r graviteResiduelle avec: r vraisemblanceResiduelle ] largeur: 80)
				 aide: 'niveaux à la fin du plan (onglet Réévaluation)';
				 yourself).
	places whenSelectionChangedDo: [ matriceEtape selectionner: places selectedItem ]
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> matriceEtape [

	^ matriceEtape
]

{ #category : 'layout' }
EbiosRMPageRisquesResiduels >> pageEtapes [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    vAlignCenter;
						    add: ajouterEtape width: 130;
						    add: reprendreEcheances width: 175;
						    add: retirerEtape width: 80;
						    add: 'Début du plan (T0)' width: 125;
						    add: debutPlan;
						    yourself)
				   expand: false;
				   add: (SpBoxLayout newLeftToRight
						    add: legendeEtapes;
						    yourself)
				   height: 24; "the line is replaced (#rafraichirLegendeEtapes): alone, it would then take a share of the height"
				   add: (SpPanedLayout newTopToBottom
						    positionOfSlider: 0.6;
						    add: (SpPanedLayout newLeftToRight
								     positionOfSlider: 0.38;
								     add: (SpPanedLayout newTopToBottom
										      positionOfSlider: 0.5;
										      add: etapes;
										      add: controleEtapes;
										      yourself);
								     add: matriceEtape;
								     yourself);
						    add: places;
						    yourself);
				   yourself);
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> places [

	^ places
]

{ #category : 'actions' }
EbiosRMPageRisquesResiduels >> placer: unRisque gravite: g vraisemblance: v [
	"A risk dropped in another cell of the map of the step. Without a step, it goes back to its place."

	self etapeChoisie
		ifNil: [ self rafraichirEtape ]
		ifNotNil: [ :e |
			e placer: unRisque gravite: ((self etude echelleDe: 'gravite') niveau: g) vraisemblance: ((self etude echelleDe: 'vraisemblance') niveau: v).
			places selectItem: unRisque.
			places montrer: unRisque ]
]

{ #category : 'actions' }
EbiosRMPageRisquesResiduels >> rafraichirEtape [
	"The map and the table at the selected step."

	| choisi montres |
	choisi := places selectedItem.
	montres := self risquesMontres.
	places items: montres.
	(choisi notNil and: [ montres identityIncludes: choisi ]) ifTrue: [ places selectItem: choisi ].
	matriceEtape deplacable: self etapeChoisie notNil.
	(self cartographieA: self etapeChoisie) matrice ifNotNil: [ :m | matriceEtape matrice: m ].
	retirerEtape enabled: self etapeChoisie notNil.
	self rafraichirLegendeEtapes
]

{ #category : 'actions' }
EbiosRMPageRisquesResiduels >> rafraichirLegendeEtapes [
	"The gesture and what it does, only when it works: before the first step, the user did not know whether dragging worked (W6b). The whole line is replaced: a label hidden, then shown again, stays squeezed."

	legendeEtapes layout: (self etapeChoisie
			 ifNil: [
				 SpBoxLayout newLeftToRight
					 vAlignCenter;
					 add: (self newLabel label: self texteLegendeEtapes; yourself);
					 yourself ]
			 ifNotNil: [ self legende: self texteLegendeEtapes ])
]

{ #category : 'actions' }
EbiosRMPageRisquesResiduels >> rafraichirEtapes [

	| choisie liste |
	debutPlan valeur: self etude debutPlan.
	choisie := etapes selectedItem.
	liste := self etude etapesDuPlan asArray.
	etapes items: liste.
	liste ifNotEmpty: [ etapes selectItem: ((choisie notNil and: [ liste identityIncludes: choisie ]) ifTrue: [ choisie ] ifFalse: [ liste first ]) ].
	reprendreEcheances enabled: self etude mesures notEmpty.
	controleEtapes text: self texteControleEtapes.
	self rafraichirEtape
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> reprendreEcheancesBouton [

	^ reprendreEcheances
]

{ #category : 'accessing' }
EbiosRMPageRisquesResiduels >> retirerEtapeBouton [

	^ retirerEtape
]

{ #category : 'private' }
EbiosRMPageRisquesResiduels >> texteControleEtapes [

	| lignes absents |
	self etude etapesPlan ifEmpty: [ ^ 'Facultatif : une carte des risques par jalon du plan (T0+3 mois, T0+6 mois…), pour montrer leur évolution (guide, p. 79). Pour commencer : « Reprendre les échéances », ou « Ajouter une étape ».' ].
	lignes := (EbiosRMCoherenceEtude de: self etude) etapesDuPlan.
	absents := (self cartographieA: self etude etapesDuPlan first) nonPlaces.
	absents ifNotEmpty: [ lignes := { ('Sans place sur la carte : ' , (', ' join: (absents collect: [ :r | r reference ])) , ' (activité 5a).') } , lignes ].
	^ lignes
		  ifEmpty: [ 'Contrôle : les étapes suivent les échéances du plan et mènent au risque résiduel.' ]
		  ifNotEmpty: [ 'Contrôle des étapes :' , String cr , (String cr join: (lignes collect: [ :l | '• ' , l ])) ]
]

{ #category : 'private' }
EbiosRMPageRisquesResiduels >> texteLegendeEtapes [

	self etude etapesPlan ifEmpty: [ ^ 'Aucune étape : la carte montre le risque initial.' ].
	^ self etapeChoisie
		  ifNil: [ 'Choisissez une étape pour y placer les risques.' ]
		  ifNotNil: [ :e | 'ou glissez un risque vers une autre case : ce sera son niveau à ' , e nom , '.' ]
]

{ #category : 'private' }
EbiosRMPageRisquesResiduels >> texteDeNiveaux: g avec: v [
	"« G3 V4 »."

	^ ' ' join: ({ g. v } collect: [ :n | n ifNil: [ '–' ] ifNotNil: [ n texte ] ])
]
