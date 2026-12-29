"
I am the page of activity 2.c, « Sélectionner les couples SR/OV prioritaires » (EXI_M2_08): one filterable list of the couples, with their priority, the relevance assessed in 2b, the categories, and the reason of the choice, optional (« Motif du choix »).

A couple is kept when it has a priority, « P1 » (the highest) to « P4 », typed in its cell (« p2 », or « 2 »); an empty cell leaves it out. The column sorts by priority, the couples left out last. « Retenir les pertinences moyennes et élevées » puts the couples left out of high relevance in P1 and those of medium relevance in P2, as the guide keeps them (v1.5, p. 40), in one action; a couple already kept keeps its priority. A line counts the couples kept: the guide finds 3 to 6 usually enough (p. 38). The criterion « Priorité » shows one priority, or the couples left out.

Tab « Cartographie » (EXI_M2_09, J32): the radar of the couples (EbiosRMCartographieCouples), seen by risk sources or by targeted objectives, filtered on the couples kept or on one category.
Tab « Rapprochement » (EXI_M2_10, J32): the a priori link of the guide (v1.5, p. 40), a grid of the feared events of workshop 1 (rows) and the couples kept (columns, by priority): a click on a cell says the couple may cause the event, or not. The header of a couple gives its presumed severity, the highest of its events. A line gives the check of the guide: the feared events without couple, the couples kept without feared event. The strategic scenarios of workshop 3 establish the links (J37-J38).

« Exporter la page… » writes the couples kept, by priority, then the others, the radar by risk sources and the grid.
"
Class {
	#name : 'EbiosRMPageSelection',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'liste',
		'retenirPertinents',
		'resume',
		'onglets',
		'cartographie',
		'radar',
		'vision',
		'retenusSeulement',
		'filtreCategorie',
		'noteRadar',
		'grille',
		'noteGrille',
		'controleGrille',
		'enMiseAJour'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageSelection class >> activite [

	^ '2c'
]

{ #category : 'private' }
EbiosRMPageSelection class >> textePriorite: unCouple [

	^ unCouple priorite ifNil: [ 'Non retenu' ]
]

{ #category : 'initialization' }
EbiosRMPageSelection >> connectPresenters [

	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	vision whenSelectedItemChangedDo: [ :x | self rafraichirRadar ].
	filtreCategorie whenSelectedItemChangedDo: [ :x | enMiseAJour == true ifFalse: [ self dessinerRadar ] ].
	retenusSeulement whenChangedDo: [ :x | self rafraichirRadar ].
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageSelection >> contenusExport [

	| entetes ligne |
	entetes := #( 'Priorité' 'Couple' 'Source de risque' 'Objectif visé' 'Pertinence' 'Catégorie de source' 'Catégorie d''objectif' 'Motif du choix' ).
	ligne := [ :c |
	         {
		         (self class textePriorite: c).
		         c designationCourte.
		         (EbiosRMPageSources texteDeSource: c source).
		         c libelle.
		         (c pertinence ifNil: [ '' ]).
		         (EbiosRMPageSources nomDe: (c source ifNotNil: [ :s | s categorie ])).
		         (EbiosRMPageSources nomDe: c categorie).
		         c motifChoix } ].
	^ {
		  (EbiosRMContenuTableau titre: 'Couples SR/OV retenus' entetes: entetes lignes: (((self etude couples select: [ :c | c retenu ]) asSortedCollection: [ :a :b | a rangPriorite <= b rangPriorite ]) asArray collect: ligne)).
		  (EbiosRMContenuTableau titre: 'Couples SR/OV non retenus' entetes: entetes lignes: (self etude couples reject: [ :c | c retenu ] thenCollect: ligne)) } , self contenusCartographie , {
		  self contenuRapprochement.
		  (EbiosRMContenuTexte titre: 'Contrôle du rapprochement' source: self texteControle) }
]

{ #category : 'exporting' }
EbiosRMPageSelection >> contenuRapprochement [
	"The grid of EXI_M2_10: one row per feared event, one column per couple kept."

	| retenus |
	retenus := self couplesRetenus.
	^ EbiosRMContenuTableau
		  titre: 'Rapprochement a priori des événements redoutés et des couples SR/OV retenus'
		  entetes: #( 'Événement redouté' 'Gravité' ) , (retenus collect: [ :c | self enteteDe: c ])
		  lignes: (self etude evenementsParValeurMetier collect: [ :e |
				   {
					   (self texteEvenement: e).
					   (e gravite ifNil: [ '' ] ifNotNil: [ :g | g texte ]) } , (retenus collect: [ :c |
					    (c evenements identityIncludes: e)
						    ifTrue: [ 'X' ]
						    ifFalse: [ '' ] ]) ])
]

{ #category : 'exporting' }
EbiosRMPageSelection >> contenusCartographie [

	| carte |
	carte := (EbiosRMCartographieCouples etude: self etude) radar.
	carte ifNil: [ ^ #(  ) ].
	^ { (EbiosRMContenuDessin titre: carte titre dessin: (EbiosRMRadarDessin radar: carte) largeur: 600) }
]

{ #category : 'accessing' }
EbiosRMPageSelection >> cartographie [

	^ cartographie
]

{ #category : 'private' }
EbiosRMPageSelection >> couplesRetenus [

	^ ((self etude couples select: [ :c | c retenu ]) asSortedCollection: [ :a :b | a rangPriorite <= b rangPriorite ]) asArray
]

{ #category : 'private' }
EbiosRMPageSelection >> enteteDe: unCouple [
	"« P1 SR2 / OV2 (G3 pressentie) »."

	^ unCouple priorite , ' ' , unCouple designationCourte , (unCouple gravitePressentie
		   ifNil: [ '' ]
		   ifNotNil: [ :g | ' (' , g texte , ' pressentie)' ])
]

{ #category : 'accessing' }
EbiosRMPageSelection >> filtreCategorie [

	^ filtreCategorie
]

{ #category : 'accessing' }
EbiosRMPageSelection >> grille [

	^ grille
]

{ #category : 'accessing' }
EbiosRMPageSelection >> noteGrille [

	^ noteGrille
]

{ #category : 'accessing' }
EbiosRMPageSelection >> noteRadar [

	^ noteRadar
]

{ #category : 'accessing' }
EbiosRMPageSelection >> onglets [

	^ onglets
]

{ #category : 'accessing' }
EbiosRMPageSelection >> radar [

	^ radar
]

{ #category : 'actions' }
EbiosRMPageSelection >> rafraichirGrille [
	"One column per couple kept, rebuilt with the couples."

	| retenus evenements |
	retenus := self couplesRetenus.
	evenements := self etude evenementsParValeurMetier.
	grille columns: {
			((EbiosRMColonne title: 'Événement redouté' evaluated: [ :e | self texteEvenement: e ]) width: 330; yourself).
			((EbiosRMColonne title: 'Gravité' evaluated: [ :e | e gravite ifNil: [ '' ] ifNotNil: [ :g | g texte ] ]) width: 60; yourself) }
		, (retenus collect: [ :c |
				 (EbiosRMColonne title: (self enteteDe: c) evaluated: [ :e | '' ])
					 width: 190;
					 icone: [ :e | EbiosRMPageSocle iconeCase: (c evenements identityIncludes: e) ];
					 auClic: [ :e | c basculerEvenement: e ];
					 yourself ]).
	grille items: evenements.
	noteGrille label: (retenus
			 ifEmpty: [ 'Aucun couple SR/OV retenu : ils se retiennent dans l''onglet « Sélection ».' ]
			 ifNotEmpty: [
				 evenements
					 ifEmpty: [ 'Aucun événement redouté : ils s''identifient dans l''activité 1c.' ]
					 ifNotEmpty: [ 'Rapprochement a priori (guide, p. 40) : cochez les événements redoutés que chaque couple retenu peut provoquer ; l''atelier 3 l''établira.' ] ]).
	controleGrille text: ((retenus isEmpty or: [ evenements isEmpty ])
			 ifTrue: [ '' ]
			 ifFalse: [ self texteControle ])
]

{ #category : 'accessing' }
EbiosRMPageSelection >> controleGrille [

	^ controleGrille
]

{ #category : 'private' }
EbiosRMPageSelection >> texteControle [
	"The check of the guide (p. 40): each feared event linked to a couple kept, and the reverse."

	| sansCouple sansEvenement |
	sansCouple := self etude evenementsSansCouple.
	sansEvenement := self etude couplesRetenusSansEvenement.
	(sansCouple isEmpty and: [ sansEvenement isEmpty ]) ifTrue: [
		^ 'Contrôle : chaque événement redouté est lié à un couple retenu, et chaque couple retenu à un événement redouté.' ].
	^ String streamContents: [ :flux |
		  flux nextPutAll: 'Contrôle (guide, p. 40) : '.
		  sansCouple ifNotEmpty: [
			  flux
				  nextPutAll: 'événement(s) redouté(s) sans couple retenu : ';
				  nextPutAll: (', ' join: (sansCouple collect: [ :e | e reference ifNil: [ '?' ] ])) ].
		  (sansCouple notEmpty and: [ sansEvenement notEmpty ]) ifTrue: [ flux nextPutAll: ' ; ' ].
		  sansEvenement ifNotEmpty: [
			  flux
				  nextPutAll: 'couple(s) retenu(s) sans événement redouté : ';
				  nextPutAll: (', ' join: (sansEvenement collect: [ :c | c designationCourte ])) ].
		  flux nextPut: $. ]
]

{ #category : 'actions' }
EbiosRMPageSelection >> dessinerRadar [
	"Draw the radar again, with the category chosen."

	| carte |
	cartographie categorie: (filtreCategorie selectedIndex > 1
			 ifTrue: [ filtreCategorie selectedItem ]
			 ifFalse: [ nil ]).
	carte := cartographie radar.
	carte ifNil: [ radar effacer ] ifNotNil: [ radar radar: carte ].
	noteRadar label: (carte
			 ifNil: [ 'Aucun couple SR/OV à placer : la pertinence se cote dans l''activité 2b.' ]
			 ifNotNil: [
				 cartographie nonPlaces = 0
					 ifTrue: [ '' ]
					 ifFalse: [ cartographie nonPlaces printString , ' couple(s) sans pertinence, non placé(s).' ] ])
]

{ #category : 'actions' }
EbiosRMPageSelection >> rafraichirRadar [
	"The categories of the filter follow the vision and the couples; the one chosen stays when it is still there."

	| choix |
	cartographie
		vision: (vision selectedIndex = 2 ifTrue: [ #objectifs ] ifFalse: [ #sources ]);
		retenusSeulement: retenusSeulement state.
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
EbiosRMPageSelection >> texteEvenement: unEvenement [

	^ (unEvenement reference ifNil: [ '' ]) , ' ' , (unEvenement libelle ifNil: [ '' ])
]

{ #category : 'accessing' }
EbiosRMPageSelection >> vision [

	^ vision
]

{ #category : 'accessing' }
EbiosRMPageSelection >> retenusSeulement [

	^ retenusSeulement
]

{ #category : 'layout' }
EbiosRMPageSelection >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: onglets;
		  yourself
]

{ #category : 'layout' }
EbiosRMPageSelection >> pageCartographie [

	| barre |
	barre := SpBoxLayout newLeftToRight spacing: 12.
	barre
		add: vision width: 220;
		add: filtreCategorie width: 260;
		add: retenusSeulement width: 180;
		add: noteRadar.
	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 8;
				   add: barre expand: false;
				   add: radar;
				   yourself);
		  yourself
]

{ #category : 'layout' }
EbiosRMPageSelection >> pageRapprochement [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 8;
				   add: noteGrille expand: false;
				   add: controleGrille height: 45;
				   add: grille;
				   yourself);
		  yourself
]

{ #category : 'layout' }
EbiosRMPageSelection >> pageSelection [

	| barre |
	barre := SpBoxLayout newLeftToRight spacing: 12.
	barre
		add: retenirPertinents width: 340;
		add: resume.
	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 8;
				   add: barre expand: false;
				   add: liste;
				   yourself);
		  yourself
]

{ #category : 'initialization' }
EbiosRMPageSelection >> initializePresenters [

	liste := self instantiate: EbiosRMListe.
	liste
		ajouterColonne: ((EbiosRMColonne title: 'Priorité' evaluated: [ :c | c rangPriorite ])
				 formatted: [ :rang | rang > 4 ifTrue: [ '' ] ifFalse: [ EbiosRMCouple priorites at: rang ] ];
				 width: 80;
				 beEditable;
				 regle: (EbiosRMRegleSaisie parmi: EbiosRMCouple priorites);
				 indication: 'Non retenu';
				 onAcceptEdition: [ :c :p |
					 p = c priorite ifFalse: [
							 self
								 executer: (p ifNil: [ 'Ne plus retenir le couple SR/OV' ] ifNotNil: [ 'Changer la priorité du couple SR/OV' ])
								 pendant: [ c priorite: p ] ] ];
				 valeursFiltre: [ :c | { (self class textePriorite: c) } ];
				 yourself)
		filtrable: true;
		ajouterColonne: ((EbiosRMColonne title: 'Couple' evaluated: [ :c | c designationCourte ]) width: 85; yourself);
		ajouterColonne: ((EbiosRMColonne title: 'Source de risque' evaluated: [ :c | EbiosRMPageSources texteDeSource: c source ]) width: 150; yourself)
		filtrable: true;
		ajouterColonne: (EbiosRMColonne title: 'Objectif visé' evaluated: [ :c | c libelle ]);
		ajouterColonne: ((EbiosRMColonne title: 'Pertinence' evaluated: [ :c | c rangPertinence = 0 ifTrue: [ nil ] ifFalse: [ c rangPertinence ] ])
				 formatted: [ :rang | rang ifNil: [ '' ] ifNotNil: [ EbiosRMCouple pertinences at: rang ] ];
				 width: 95;
				 displayBold: [ :c | c estForce ];
				 yourself)
		filtrable: true;
		ajouterColonne: ((EbiosRMColonne title: 'Catégorie de source' evaluated: [ :c | EbiosRMPageSources nomDe: (c source ifNotNil: [ :s | s categorie ]) ])
				 width: 150;
				 yourself)
		filtrable: true;
		ajouterColonne: ((EbiosRMColonne title: 'Catégorie d''objectif' evaluated: [ :c | EbiosRMPageSources nomDe: c categorie ]) width: 150; yourself)
		filtrable: true;
		ajouterColonne: ((EbiosRMColonne title: 'Motif du choix' evaluated: [ :c | c motifChoix ])
				 beEditable;
				 regle: EbiosRMRegleSaisie texte;
				 indication: 'Facultatif';
				 onAcceptEdition: [ :c :texte |
					 texte = c motifChoix ifFalse: [ self executer: 'Motiver le choix du couple SR/OV' pendant: [ c motifChoix: texte ] ] ];
				 yourself).
	liste cle: 'selection.couples' masqueesParDefaut: #( 'Catégorie de source' 'Catégorie d''objectif' ).
	retenirPertinents := self newButton
		                     label: 'Retenir les pertinences moyennes et élevées';
		                     help: 'Comme le guide (p. 40) : pertinence élevée en P1, moyenne en P2 ; un couple déjà retenu garde sa priorité.';
		                     action: [ self retenirPertinents ];
		                     yourself.
	resume := self newLabel.
	cartographie := EbiosRMCartographieCouples etude: self etude.
	radar := self instantiate: EbiosRMRadarPresenter.
	vision := self newDropList
		          items: #( 'Vision par sources de risque' 'Vision par objectifs visés' );
		          yourself.
	filtreCategorie := self newDropList
		                   items: #( 'Toutes les catégories' );
		                   help: 'Ne montrer qu''une catégorie (de source ou d''objectif, selon la vision)';
		                   yourself.
	retenusSeulement := self newCheckBox
		                    label: 'Retenus seulement';
		                    yourself.
	noteRadar := self newLabel.
	grille := self instantiate: EbiosRMTableau.
	noteGrille := self newLabel.
	controleGrille := self newText
		                  beNotEditable;
		                  yourself.
	onglets := self newNotebook.
	{
		('Sélection' -> [ self pageSelection ]).
		('Cartographie' -> [ self pageCartographie ]).
		('Rapprochement' -> [ self pageRapprochement ]) } do: [ :paire | onglets addPageTitle: paire key provider: paire value ].
	self clavierSuitOnglets: onglets
]

{ #category : 'accessing' }
EbiosRMPageSelection >> liste [

	^ liste
]

{ #category : 'actions' }
EbiosRMPageSelection >> rafraichir [

	| couples retenus |
	couples := self etude couples.
	retenus := (couples select: [ :c | c retenu ]) size.
	liste elements: couples.
	resume label: (couples
			 ifEmpty: [ 'Aucun couple SR/OV : ils se saisissent dans l''activité 2a.' ]
			 ifNotEmpty: [
				 retenus printString , ' couple(s) retenu(s) sur ' , couples size printString
				 , ' (guide : 3 à 6 en général).' ]).
	retenirPertinents enabled: (couples anySatisfy: [ :c | c retenu not and: [ c rangPertinence >= 2 ] ]).
	self rafraichirRadar.
	self rafraichirGrille
]

{ #category : 'accessing' }
EbiosRMPageSelection >> resume [

	^ resume
]

{ #category : 'actions' }
EbiosRMPageSelection >> retenirPertinents [
	"Keep the couples of high relevance in P1, of medium relevance in P2, in one action (EXI_M2_08)."

	| aRetenir |
	aRetenir := self etude couples select: [ :c | c retenu not and: [ c rangPertinence >= 2 ] ].
	aRetenir ifEmpty: [ ^ self ].
	self executer: 'Retenir les couples pertinents' pendant: [ aRetenir do: [ :c | c priorite: (c rangPertinence = 3 ifTrue: [ 'P1' ] ifFalse: [ 'P2' ]) ] ]
]

{ #category : 'accessing' }
EbiosRMPageSelection >> retenirPertinentsBouton [

	^ retenirPertinents
]

{ #category : 'importing' }
EbiosRMPageSelection >> modeleImport [

	^ self importsParmi: { self modeleImportSelection. self modeleImportRapprochement }
]

{ #category : 'importing' }
EbiosRMPageSelection >> modeleImportSelection [

	| modele nonRetenu |
	nonRetenu := 'Non retenu'.
	modele := self modeleImportCouples: 'Importer la sélection des couples SR/OV'.
	modele colonne: (EbiosRMColonneImport
			 nom: 'Priorité'
			 regle: (EbiosRMRegleSaisie parmi: (EbiosRMCouple priorites copyWith: nonRetenu))
			 lire: [ :c | self class textePriorite: c ]
			 ecrire: [ :c :v | v ifNotNil: [ c priorite: (v = nonRetenu ifTrue: [ nil ] ifFalse: [ v ]) ] ]).
	modele colonne: (EbiosRMColonneImport nom: 'Motif du choix' regle: EbiosRMRegleSaisie texte lire: [ :c | c motifChoix ] ecrire: [ :c :v | c motifChoix: v ]).
	modele ignorer: #( 'Pertinence' 'Catégorie de source' 'Catégorie d''objectif' ).
	^ modele
]

{ #category : 'importing' }
EbiosRMPageSelection >> modeleImportRapprochement [
	"The grid: a cross links the feared event of the row to the couple of the column; an empty cell changes nothing. The heading of a couple tells its priority and its severity, that may have changed: only its references count."

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer le rapprochement des événements et des couples' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Événement redouté' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :e | self texteEvenement: e ] ecrire: [ :e :v |  ]).
	self couplesRetenus do: [ :couple |
		| designation |
		designation := EbiosRMColonneImport normaliser: couple designationCourte.
		modele colonne: ((EbiosRMColonneImport
				  nom: couple designationCourte
				  regle: (EbiosRMRegleSaisie parmi: #( 'X' ))
				  lire: [ :e | (couple evenements identityIncludes: e) ifTrue: [ 'X' ] ifFalse: [ nil ] ]
				  ecrire: [ :e :v |
					  (v notNil and: [ (couple evenements identityIncludes: e) not ]) ifTrue: [ couple evenements: (couple evenements copyWith: e) ] ])
				 reconnaitreSi: [ :nom |
					 | debut suivant |
					 debut := nom findString: designation.
					 suivant := nom at: debut + designation size ifAbsent: [ Character space ].
					 debut > 0 and: [ suivant isDigit not ] ];
				 yourself) ].
	modele cle: 'Événement redouté'.
	modele ignorer: #( 'Gravité' ).
	modele existants: [ etude evenementsRedoutes ] creer: [ nil ] ajouter: [ :e |  ].
	modele sansCreation: 'Cet événement n''est pas dans l''étude, ou y porte un autre nom : les événements redoutés s''importent dans l''activité 1c.'.
	^ modele
]
