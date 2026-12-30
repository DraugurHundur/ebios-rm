"
I am the page of activity 5.a, « Réaliser la synthèse des scénarios de risque » (J49, EXI_M5_01 to EXI_M5_03). Three tabs:

- « Risques »: the list of the risks (EbiosRMRisque). « Ajouter les risques des scénarios » makes one risk for each strategic scenario (guide v1.5, p. 71; T62) and for each feared event without business asset (EXI_M1_15) that has none; « Un risque par chemin d'attaque », off at first, details the scenarios instead, as R1 to R5 in the guide (p. 72). « Ajouter un risque » is for the non-intentional ones (p. 71, note 35): only these have a severity and a likelihood typed here; the others come from workshops 3 and 4, « D'après » says from which scenario. Only the risks from a severity on may be shown, besides the filters of any list (by risk origin, by its category…).
- « Cartographie »: the initial risk map of the rows shown in the first tab, without colour as in the guide (p. 72), or with those of the treatment strategy (activity 5b).
- « Couverture »: the feared events of workshop 1 (rows) and the risks (columns); the feared events and the business assets that no risk covers are brought out.

« Exporter la page… » writes the list and the map as filtered, then the coverage.
"
Class {
	#name : 'EbiosRMPageRisques',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'risquesEnColonnes',
		'onglets',
		'risques',
		'seuil',
		'noteSeuil',
		'ajouterManquants',
		'parChemin',
		'ajouterRisque',
		'retirerRisque',
		'controle',
		'matrice',
		'avecStrategies',
		'noteCarte',
		'listeCarte',
		'couverture',
		'controleCouverture'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageRisques class >> activite [

	^ '5a'
]

{ #category : 'accessing' }
EbiosRMPageRisques class >> colonnesMaximum [
	"With more risks, the coverage on the screen only lists them: a column each would be too narrow. The export keeps the columns."

	^ 15
]

{ #category : 'private' }
EbiosRMPageRisques class >> texteOrigine: unRisque [
	"« SS1 … », « CA1 Canal d'exfiltration direct », or the feared event of a non-intentional risk."

	^ EbiosRMPageScenarios texteDeLien: unRisque origine
]

{ #category : 'actions' }
EbiosRMPageRisques >> ajouterManquants [

	| nouveaux |
	seuil choix: nil.
	risques effacerFiltres.
	nouveaux := self etude ajouterRisquesManquants.
	nouveaux ifNotEmpty: [ risques tableau selectItems: { nouveaux first } ]
]

{ #category : 'accessing' }
EbiosRMPageRisques >> ajouterManquantsBouton [

	^ ajouterManquants
]

{ #category : 'actions' }
EbiosRMPageRisques >> ajouterRisque [

	seuil choix: nil.
	self
		ajouter: (EbiosRMRisque libelle: 'Nouveau risque')
		dans: #risques
		liste: risques
		colonne: 'Risque'
]

{ #category : 'accessing' }
EbiosRMPageRisques >> ajouterRisqueBouton [

	^ ajouterRisque
]

{ #category : 'accessing' }
EbiosRMPageRisques >> avecStrategies [

	^ avecStrategies
]

{ #category : 'private' }
EbiosRMPageRisques >> cartographie [
	"The map of the rows shown."

	^ (EbiosRMCartographieRisques etude: self etude risques: risques tableau items)
		  avecStrategies: avecStrategies state;
		  yourself
]

{ #category : 'initialization' }
EbiosRMPageRisques >> connectPresenters [

	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageRisques >> contenuCouverture [
	"EXI_M5_03: one row per feared event, one column per risk."

	| tous |
	tous := self etude risques.
	^ EbiosRMContenuTableau
		  titre: 'Couverture des événements redoutés par les risques'
		  entetes: #( 'Valeur métier' 'Événement redouté' 'Gravité' ) , (tous collect: [ :r | r reference ]) asArray , #( 'Risques' )
		  lignes: (self etude evenementsRetenus collect: [ :e |
				   {
					   (EbiosRMPageScenarios texteDeLien: e valeurMetier).
					   (EbiosRMPageScenarios texteDeLien: e).
					   (self texteDeNiveau: e gravite) } , (tous collect: [ :r |
					    (r evenementsRedoutes identityIncludes: e)
						    ifTrue: [ 'X' ]
						    ifFalse: [ '' ] ]) asArray , { (self texteRisquesDe: e) } ])
]

{ #category : 'exporting' }
EbiosRMPageRisques >> contenusExport [

	| liste note |
	self etude risques ifEmpty: [
		^ self etude evenementsRetenus ifEmpty: [ #(  ) ] ifNotEmpty: [ { self contenuCouverture } ] ].
	liste := risques contenuExport: 'Synthèse des scénarios de risque'.
	note := self noteDeFiltre.
	liste note: note.
	^ { liste } , (self cartographie contenusExport: 'Cartographie du risque initial' , (note ifNil: [ '' ] ifNotNil: [ ' (' , note , ')' ])) , {
		  self contenuCouverture.
		  (EbiosRMContenuTexte titre: 'Contrôle de la couverture' source: self texteCouverture) }
]

{ #category : 'accessing' }
EbiosRMPageRisques >> controle [

	^ controle
]

{ #category : 'accessing' }
EbiosRMPageRisques >> controleCouverture [

	^ controleCouverture
]

{ #category : 'accessing' }
EbiosRMPageRisques >> couverture [

	^ couverture
]

{ #category : 'layout' }
EbiosRMPageRisques >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: onglets;
		  yourself
]

{ #category : 'actions' }
EbiosRMPageRisques >> dessinerCarte [

	| carte |
	carte := self cartographie.
	carte matrice ifNotNil: [ :m | matrice matrice: m ].
	noteCarte text: (String cr join: ({
				 (self noteDeFiltre ifNil: [ '' ] ifNotNil: [ :note | 'Filtre : ' , note , '.' ]).
				 carte texteNonPlaces.
				 (avecStrategies state ifTrue: [ '' ] ifFalse: [ 'Carte sans couleur : la stratégie de traitement se décide ensuite, en 5b (guide, p. 72). Cochez la case pour la voir déjà.' ]) } reject: [ :texte | texte isEmpty ])).
	listeCarte items: carte places
]

{ #category : 'initialization' }
EbiosRMPageRisques >> initializeCarte [

	matrice := self instantiate: EbiosRMMatricePresenter.
	matrice whenClicDo: [ :point | self choisir: point objet ].
	avecStrategies := self newCheckBox
		                  label: 'Couleurs de la stratégie (activité 5b)';
		                  yourself.
	avecStrategies whenChangedDo: [ :x | self dessinerCarte ].
	noteCarte := self newText
		             beNotEditable;
		             yourself.
	listeCarte := self instantiate: EbiosRMTableau.
	listeCarte
		addColumn: (self colonne: 'Réf.' texte: [ :r | r reference ] largeur: 40);
		addColumn: (self colonne: 'Scénario de risque' texte: [ :r | r libelle ifNil: [ '' ] ] largeur: nil);
		addColumn: (self colonne: 'Niveaux' texte: [ :r | r gravite texte , ' ' , r vraisemblance texte ] largeur: 60).
	listeCarte whenSelectionChangedDo: [ matrice selectionner: listeCarte selectedItem ]
]

{ #category : 'actions' }
EbiosRMPageRisques >> choisir: unRisque [
	"The risk clicked on the map."

	listeCarte selectItem: unRisque.
	listeCarte montrer: unRisque
]

{ #category : 'initialization' }
EbiosRMPageRisques >> initializePresenters [

	self initializeRisques.
	self initializeCarte.
	couverture := self instantiate: EbiosRMTableau.
	controleCouverture := self newText
		                      beNotEditable;
		                      yourself.
	onglets := self newNotebook.
	{
		('Risques' -> [ self pageRisques ]).
		('Cartographie' -> [ self pageCarte ]).
		('Couverture' -> [ self pageCouverture ]) } do: [ :paire | onglets addPageTitle: paire key provider: paire value ].
	self clavierSuitOnglets: onglets
]

{ #category : 'initialization' }
EbiosRMPageRisques >> initializeRisques [

	| etude niveaux |
	etude := self etude.
	niveaux := [ :code | [ (etude echelleDe: code) ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ] ].
	seuil := self instantiate: EbiosRMSelecteur.
	seuil
		libelle: [ :n | n titre ];
		accepteVide: true;
		indication: 'Toutes les gravités';
		whenChoixDo: [ :n | self rafraichirRisques ].
	noteSeuil := self newLabel.
	risques := self instantiate: EbiosRMListe.
	risques
		ajouterColonne: (self colonne: 'Réf.' texte: [ :r | r reference ] largeur: 45);
		ajouterColonne: (self
				 colonne: 'Risque'
				 texte: [ :r | r libelle ifNil: [ '' ] ]
				 largeur: 260
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer le risque'
				 faire: [ :r :texte | r libelle: texte ]);
		ajouterColonne: ((self
				  colonne: 'Scénario ou événement'
				  texte: [ :r | self class texteOrigine: r ]
				  largeur: 150
				  regle: (EbiosRMRegleSaisie reference: [ etude evenementsRedoutes ] modele: 'ER1')
				  action: 'Changer l''événement redouté du risque'
				  faire: [ :r :e | r evenement: e ])
				 modifiableSi: [ :r | r estIntentionnel not ];
				 indication: 'ER1… (facultatif)';
				 yourself);
		ajouterColonne: (self colonne: 'Source de risque' texte: [ :r | r estIntentionnel ifTrue: [ EbiosRMPageSources texteDeSource: r source ] ifFalse: [ 'Non intentionnel' ] ] largeur: 120)
		filtrable: true;
		ajouterColonne: (self colonne: 'Catégorie de source' texte: [ :r | EbiosRMPageSources nomDe: (r source ifNotNil: [ :s | s categorie ]) ] largeur: 130) filtrable: true;
		ajouterColonne: (self
				 colorerGravite: ((self
						   colonneCote: 'Gravité'
						   lire: [ :r | r gravite ]
						   niveaux: (niveaux value: 'gravite')
						   largeur: 95
						   action: 'Donner la gravité du risque'
						   faire: [ :r :n | r graviteDirecte: n ])
						  modifiableSi: [ :r | r graviteSaisie ];
						  yourself)
				 de: [ :r | r gravite ])
		filtrable: true;
		ajouterColonne: ((self
				  colonneCote: 'Vraisemblance'
				  lire: [ :r | r vraisemblance ]
				  niveaux: (niveaux value: 'vraisemblance')
				  largeur: 125
				  action: 'Donner la vraisemblance du risque'
				  faire: [ :r :n | r vraisemblanceDirecte: n ])
				 modifiableSi: [ :r | r estIntentionnel not ];
				 yourself)
		filtrable: true;
		ajouterColonne: (self colonne: 'D''après' texte: [ :r | self texteDApres: r ] largeur: 60);
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :r | r description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire le risque'
				 faire: [ :r :texte | r description: texte ]).
	risques cle: 'risques.synthese' masqueesParDefaut: #( 'Catégorie de source' 'Description' ).
	risques whenSupprimerDo: [ :desRisques | self retirer: desRisques ].
	risques whenSelectionDo: [ :r | retirerRisque enabled: risques tableau selectedItems notEmpty ].
	ajouterManquants := self newButton
		                    label: 'Ajouter les risques des scénarios';
		                    help: 'Un risque par scénario stratégique, et par événement redouté sans valeur métier, qui n''en a pas encore.';
		                    action: [ self ajouterManquants ];
		                    yourself.
	parChemin := self newCheckBox
		             label: 'Un risque par chemin d''attaque';
		             help: 'Détaille chaque scénario stratégique, comme l''exemple du guide (p. 72), quand ses chemins n''ont ni la même vraisemblance ni les mêmes mesures. Ce choix est enregistré avec l''étude ; il vaut pour les risques à ajouter.';
		             whenChangedDo: [ :coche | self etude changerDecoupageRisques: (coche ifTrue: [ 'chemin' ] ifFalse: [ 'scenario' ]) ];
		             yourself.
	ajouterRisque := self newButton
		                 label: 'Ajouter un risque';
		                 help: 'Un risque non intentionnel ou non ciblé : sa gravité et sa vraisemblance se saisissent ici.';
		                 action: [ self ajouterRisque ];
		                 yourself.
	retirerRisque := self newButton
		                 label: 'Retirer…';
		                 action: [ self retirer: risques tableau selectedItems ];
		                 yourself.
	controle := self newText
		            beNotEditable;
		            yourself
]

{ #category : 'accessing' }
EbiosRMPageRisques >> listeCarte [

	^ listeCarte
]

{ #category : 'accessing' }
EbiosRMPageRisques >> matrice [

	^ matrice
]

{ #category : 'accessing' }
EbiosRMPageRisques >> noteCarte [

	^ noteCarte
]

{ #category : 'private' }
EbiosRMPageRisques >> noteDeFiltre [
	"The threshold and the filters in words, with the count of risks, or nil when every risk is shown."

	| parties montres tous |
	montres := risques tableau items size.
	tous := self etude risques size.
	montres = tous ifTrue: [ ^ nil ].
	parties := OrderedCollection new.
	seuil choix ifNotNil: [ :niveau | parties add: 'gravité ' , niveau texte , ' ou plus' ].
	risques noteDeFiltre ifNotNil: [ :note | parties add: (note copyUpToLast: $–) trimBoth ].
	^ (', ' join: parties) , ' : ' , montres printString , ' sur ' , tous printString , ' risques'
]

{ #category : 'accessing' }
EbiosRMPageRisques >> onglets [

	^ onglets
]

{ #category : 'layout' }
EbiosRMPageRisques >> pageCarte [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    add: avecStrategies; "half of the row: with expand: false, 200 pixels whatever its label (docs/bugs-amont/028)"
						    add: self newLabel;
						    yourself)
				   expand: false;
				   add: (SpPanedLayout newLeftToRight
						    positionOfSlider: 0.62;
						    add: matrice;
						    add: listeCarte;
						    yourself);
				   add: noteCarte height: 45;
				   yourself);
		  yourself
]

{ #category : 'layout' }
EbiosRMPageRisques >> pageCouverture [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (self newLabel
						    label: 'Les événements redoutés de l''atelier 1 et les risques qui les couvrent (guide, p. 73).';
						    yourself)
				   expand: false;
				   add: couverture;
				   add: controleCouverture height: 90;
				   yourself);
		  yourself
]

{ #category : 'layout' }
EbiosRMPageRisques >> pageRisques [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    vAlignCenter;
						    add: ajouterManquants width: 200;
						    add: parChemin expand: false;
						    add: ajouterRisque width: 140;
						    add: retirerRisque width: 90;
						    yourself)
				   expand: false;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    vAlignCenter;
						    add: 'Gravité à partir de' expand: false;
						    add: seuil width: 220;
						    add: noteSeuil;
						    yourself)
				   expand: false;
				   add: risques;
				   add: controle height: 90;
				   yourself);
		  yourself
]

{ #category : 'actions' }
EbiosRMPageRisques >> rafraichir [

	seuil valeurs: ((self etude echelleDe: 'gravite') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ]).
	self rafraichirRisques.
	parChemin state: self etude decoupageRisques = 'chemin'.
	ajouterManquants enabled: self etude originesSansRisque notEmpty.
	retirerRisque enabled: risques tableau selectedItems notEmpty.
	controle text: self texteControle.
	self rafraichirCouverture
]

{ #category : 'actions' }
EbiosRMPageRisques >> rafraichirCouverture [

	| tous colonnes |
	tous := self etude risques.
	tous size > self class colonnesMaximum ifTrue: [ tous := #(  ) ].
	colonnes := {
		            (self colonne: 'Valeur métier' texte: [ :e | EbiosRMPageScenarios texteDeLien: e valeurMetier ] largeur: 150).
		            (self colonne: 'Événement redouté' texte: [ :e | EbiosRMPageScenarios texteDeLien: e ] largeur: 280).
		            (self
			             colorerGravite: (self colonne: 'Gravité' texte: [ :e | e gravite ifNil: [ '' ] ifNotNil: [ :g | g texte ] ] largeur: 60)
			             de: [ :e | e gravite ]) } , (tous collect: [ :r |
			             self colonne: r reference texte: [ :e | (r evenementsRedoutes identityIncludes: e) ifTrue: [ 'X' ] ifFalse: [ '' ] ] largeur: 40 ]) asArray , { ((self colonne: 'Risques' texte: [ :e |
			              | texte |
			              texte := self texteRisquesDe: e.
			              texte ifEmpty: [ 'Aucun' ] ] largeur: nil)
			             displayColor: [ :e | (self texteRisquesDe: e) isEmpty ifTrue: [ EbiosRMChampEvalue couleurForcee ] ifFalse: [ nil ] ];
			             displayBold: [ :e | (self texteRisquesDe: e) isEmpty ];
			             yourself) }.
	"The risks themselves, not their references: a new risk takes that of a deleted one."
	(couverture columns isEmpty or: [ risquesEnColonnes ~= tous asArray ]) ifTrue: [
		couverture columns: colonnes.
		risquesEnColonnes := tous asArray ].
	couverture items: self etude evenementsRetenus.
	controleCouverture text: self texteCouverture
]

{ #category : 'actions' }
EbiosRMPageRisques >> rafraichirRisques [
	"The risks from the threshold on; the map follows the rows shown."

	| tous retenus |
	tous := self etude risques.
	retenus := tous.
	seuil choix ifNotNil: [ :niveau | retenus := tous select: [ :r | r gravite notNil and: [ r gravite valeur >= niveau valeur ] ] ].
	risques whenLignesDo: [ :lignes |  ].
	risques elements: retenus.
	noteSeuil label: (seuil choix
			 ifNil: [ '' ]
			 ifNotNil: [ retenus size printString , ' sur ' , tous size printString , ' risques' ]).
	self dessinerCarte.
	risques whenLignesDo: [ :lignes | self dessinerCarte ]
]

{ #category : 'accessing' }
EbiosRMPageRisques >> retirerRisqueBouton [

	^ retirerRisque
]

{ #category : 'accessing' }
EbiosRMPageRisques >> risques [

	^ risques
]

{ #category : 'accessing' }
EbiosRMPageRisques >> seuil [

	^ seuil
]

{ #category : 'private' }
EbiosRMPageRisques >> texteControle [
	"What is missing: scenarios or attack paths without risk, levels to give, likelihoods that workshop 4 does not give yet."

	| etude lignes manquants atelier3 entiers |
	etude := self etude.
	lignes := OrderedCollection new.
	manquants := etude originesSansRisque.
	manquants ifNotEmpty: [
		lignes add: '• Sans risque : ' , (', ' join: (manquants collect: [ :x | x reference ])) , ' (bouton « Ajouter les risques des scénarios »).' ].
	"Said when the box adds nothing: the button stays grey and nothing told why (W4)."
	entiers := etude decoupageRisques = 'chemin'
		           ifTrue: [ etude risques select: [ :r | r chemin isNil and: [ r scenarioStrategique notNil and: [ r scenarioStrategique chemins notEmpty ] ] ] ]
		           ifFalse: [ #(  ) ].
	entiers ifNotEmpty: [
		lignes add: '• Un risque par chemin d''attaque : ' , (', ' join: (entiers collect: [ :r | r reference ]))
			, (entiers size = 1
				   ifTrue: [ ' couvre déjà un scénario entier, et le bouton n''y ajoute rien. Pour détailler ce scénario, retirez d''abord ce risque, avec ce que vous y avez saisi.' ]
				   ifFalse: [ ' couvrent déjà des scénarios entiers, et le bouton n''y ajoute rien. Pour détailler ces scénarios, retirez d''abord ces risques, avec ce que vous y avez saisi.' ]) ].
	etude risques do: [ :r |
		(r evenement notNil and: [ r estIntentionnel not and: [ r evenement retenu not ] ]) ifTrue: [
			lignes add: '• ' , r reference , ' : ' , r evenement reference , ' n''est pas retenu en 1c ; il ne donne plus la gravité de ce risque.' ].
		r gravite ifNil: [
			lignes add: '• ' , r reference , ' : gravité à donner' , (r estIntentionnel ifTrue: [ ', par les événements redoutés de son scénario stratégique (atelier 3)' , (self texteEcartesDe: r) , '.' ] ifFalse: [ '.' ]) ].
		r vraisemblance ifNil: [
			lignes add: '• ' , r reference , ' : vraisemblance à donner' , (r estIntentionnel ifTrue: [ ', dans l''atelier 4, ou en 3b sans atelier 4.' ] ifFalse: [ '.' ]) ] ].
	atelier3 := etude risques select: [ :r | r origineVraisemblance notNil and: [ r scenarioOperationnelRetenu isNil ] ].
	atelier3 ifNotEmpty: [
		lignes add: '• ' , (', ' join: (atelier3 collect: [ :r | r reference ])) , ' : vraisemblance proposée par l''atelier 3 ; l''atelier 4 n''en calcule pas encore (voir 4b).' ].
	etude risques do: [ :r |
		r cheminsSansVraisemblance ifNotEmpty: [ :chemins |
			lignes add: '• ' , r reference , ' : l''atelier 4 ne donne pas de vraisemblance à ' , (', ' join: (chemins collect: [ :c | c reference ])) , ' ; celle du risque pourrait être plus haute.' ] ].
	etude risques ifEmpty: [
		manquants ifEmpty: [ ^ 'Aucun risque : ils viennent des scénarios stratégiques de l''activité 3b.' ] ].
	^ lignes
		  ifEmpty: [ 'Contrôle : chaque scénario stratégique a son risque, placé sur la cartographie.' ]
		  ifNotEmpty: [ 'Contrôle des risques :' , String cr , (String cr join: lignes) ]
]

{ #category : 'private' }
EbiosRMPageRisques >> texteCouverture [
	"EXI_M5_03: the feared events, then the business assets, that no risk covers."

	| evenements valeurs lignes |
	self etude evenementsRetenus ifEmpty: [ ^ 'Aucun événement redouté retenu : ils s''identifient dans l''activité 1c.' ].
	evenements := self etude evenementsNonCouverts.
	valeurs := self etude valeursMetierNonCouvertes.
	(evenements isEmpty and: [ valeurs isEmpty ]) ifTrue: [ ^ 'Contrôle : chaque événement redouté est couvert par au moins un risque.' ].
	lignes := OrderedCollection new.
	evenements ifNotEmpty: [
		lignes add: '• Événements redoutés sans risque, les plus graves d''abord : ' , (', ' join: (evenements collect: [ :e |
					    | details |
					    details := { e gravite. e valeurMetier } reject: [ :x | x isNil ] thenCollect: [ :x | (x isKindOf: EbiosRMNiveau) ifTrue: [ x texte ] ifFalse: [ x reference ] ].
					    e reference , (details ifEmpty: [ '' ] ifNotEmpty: [ ' (' , (', ' join: details) , ')' ]) ])) , '.' ].
	valeurs ifNotEmpty: [ lignes add: '• Valeurs métier qu''aucun risque ne touche : ' , (', ' join: (valeurs collect: [ :v | EbiosRMPageScenarios texteDeLien: v ])) , '.' ].
	^ 'Contrôle de la couverture (angles morts possibles) :' , String cr , (String cr join: lignes)
]

{ #category : 'private' }
EbiosRMPageRisques >> texteEcartesDe: unRisque [
	"« ; ER3 n'est pas retenu en 1c »: why the severity went away (W6)."

	| ecartes |
	ecartes := unRisque evenementsRedoutes reject: [ :e | e retenu ].
	ecartes ifEmpty: [ ^ '' ].
	^ ' ; ' , (', ' join: (ecartes collect: [ :e | e reference ])) , (ecartes size = 1 ifTrue: [ ' n''est pas retenu en 1c' ] ifFalse: [ ' ne sont pas retenus en 1c' ])
]

{ #category : 'private' }
EbiosRMPageRisques >> texteDApres: unRisque [
	"Where the likelihood comes from: SO1, SS1, or « Saisie »."

	unRisque estIntentionnel ifFalse: [ ^ unRisque vraisemblance ifNil: [ '' ] ifNotNil: [ 'Saisie' ] ].
	^ unRisque origineVraisemblance ifNil: [ '' ] ifNotNil: [ :s | s reference ]
]

{ #category : 'private' }
EbiosRMPageRisques >> texteRisquesDe: unEvenement [

	^ ', ' join: ((self etude risques select: [ :r | r evenementsRedoutes identityIncludes: unEvenement ]) collect: [ :r | r reference ])
]

{ #category : 'accessing' }
EbiosRMPageRisques >> parChemin [

	^ parChemin
]

{ #category : 'exporting' }
EbiosRMPageRisques >> listesExportees [

	^ { risques }
]

{ #category : 'importing' }
EbiosRMPageRisques >> modeleImport [
	"The origin comes first: it tells whether the levels are typed or computed."

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des risques' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Risque' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :r | r libelle ] ecrire: [ :r :v | r libelle: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Scénario ou événement'
			 regle: (EbiosRMRegleSaisie designation: [ etude scenariosStrategiques asArray , etude cheminsAttaque asArray , etude evenementsRedoutes asArray ] modele: 'SS1')
			 lire: [ :r | r origine ]
			 ecrire: [ :r :v | self donnerOrigine: v a: r ]).
	modele colonne: ((EbiosRMColonneImport
			  nom: 'Gravité'
			  regle: (self regleNiveau: [ (etude echelleDe: 'gravite') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ])
			  lire: [ :r | r gravite ]
			  ecrire: [ :r :v | r graviteDirecte: v ])
			 modifiableSi: [ :r | r graviteSaisie ];
			 yourself).
	modele colonne: ((EbiosRMColonneImport
			  nom: 'Vraisemblance'
			  regle: (self regleNiveau: [ (etude echelleDe: 'vraisemblance') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ])
			  lire: [ :r | r vraisemblance ]
			  ecrire: [ :r :v | r vraisemblanceDirecte: v ])
			 modifiableSi: [ :r | r estIntentionnel not ];
			 yourself).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :r | r description ] ecrire: [ :r :v | r description: v ]).
	modele cle: 'Risque'; completerCle: #( 'Scénario ou événement' ).
	modele ignorer: #( 'Réf.' 'Source de risque' 'Catégorie de source' 'D''après' ).
	modele noter: 'La gravité et la vraisemblance d''un risque tiré d''un scénario sont calculées : elles ne sont pas importées.'.
	modele refuserNouvelleSi: [ :valeurs | self raisonDeRefuser: (valeurs at: 'Scénario ou événement' ifAbsent: [ nil ]) ].
	modele existants: [ etude risques ] creer: [ EbiosRMRisque new ] ajouter: [ :r | etude ajouter: r dans: #risques ].
	^ modele
]

{ #category : 'importing' }
EbiosRMPageRisques >> donnerOrigine: unElement a: unRisque [

	(unElement isKindOf: EbiosRMScenarioStrategique) ifTrue: [ ^ unRisque setScenario: unElement ].
	(unElement isKindOf: EbiosRMCheminAttaque) ifTrue: [ ^ unRisque setChemin: unElement ].
	unRisque evenement: unElement
]

{ #category : 'importing' }
EbiosRMPageRisques >> raisonDeRefuser: uneOrigine [
	"A scenario or a path has only one risk: a second one, under another name, would count it twice."

	(uneOrigine isNil or: [ uneOrigine isKindOf: EbiosRMEvenementRedoute ]) ifTrue: [ ^ nil ].
	^ (self etude risques detect: [ :r | r origine == uneOrigine ] ifNone: [ ^ nil ]) in: [ :r |
		  uneOrigine reference , ' a déjà un risque dans l''étude, ' , (EbiosRMPageScenarios texteDeLien: r) , ' : donnez-lui le même nom dans le fichier pour le mettre à jour.' ]
]
