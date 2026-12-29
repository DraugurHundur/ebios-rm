"
I am the page of activity 5.b, « Définir la stratégie de traitement du risque et les mesures de sécurité ». Three tabs:

- « Stratégie » (J49, EXI_M5_04): the initial risk map with the colour of each cell (guide v1.5, p. 75). A click on a cell gives it the next class of acceptance; « Revenir à la stratégie du guide » forgets these changes. Below, the risks with their level and their strategy, that of their cell unless the user decides another one in the table, with its justification: the risk then has its own colour on the map.
- « Plan de traitement » (J50, EXI_M5_05 to EXI_M5_07): the security measures (EbiosRMMesure), with the columns of the table of the guide (p. 77), the elements they apply to, their progress and comments. « Reprendre les mesures de 3c » puts those of the ecosystem into the plan. Below, a check: the risks to treat without measure, the measures incomplete or late.
- « Classes d'acceptation »: the three classes that the guide advises (p. 74), for reading.

The export writes the measures shown, by category as in the guide, in the order of the screen inside a category.
"
Class {
	#name : 'EbiosRMPageTraitement',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'onglets',
		'matrice',
		'risques',
		'revenir',
		'note',
		'classes',
		'mesures',
		'ajouterMesure',
		'reprendre',
		'retirerMesure',
		'controle'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageTraitement class >> activite [

	^ '5b'
]

{ #category : 'private' }
EbiosRMPageTraitement >> cartographie [

	^ EbiosRMCartographieRisques etude: self etude risques: self etude risques
]

{ #category : 'actions' }
EbiosRMPageTraitement >> changerCaseGravite: g vraisemblance: v [
	"A click on a cell: its next strategy (EXI_M5_04, « directement, par clic »)."

	| gravite vraisemblance |
	gravite := (self etude echelleDe: 'gravite') niveau: g.
	vraisemblance := (self etude echelleDe: 'vraisemblance') niveau: v.
	self etude
		donner: (EbiosRMStrategie suivante: (self etude strategieGravite: gravite vraisemblance: vraisemblance))
		aLaCaseGravite: gravite
		vraisemblance: vraisemblance
]

{ #category : 'accessing' }
EbiosRMPageTraitement >> classes [

	^ classes
]

{ #category : 'initialization' }
EbiosRMPageTraitement >> colonneStrategie [
	"The strategy of a risk, that of its cell unless another one is typed; an empty cell, or the strategy of the cell, goes back to it."

	| parmi couleur |
	parmi := EbiosRMRegleSaisie parmi: EbiosRMStrategie toutes.
	couleur := [ :r | EbiosRMCartographieRisques couleurDe: r strategie ].
	^ (EbiosRMColonne title: 'Stratégie' evaluation: #strategie)
		  width: 160;
		  beEditable;
		  modifiableSi: [ :r | r strategieCalculee notNil ];
		  regle: (EbiosRMRegleSaisie new
				   setAnalyse: [ :texte | parmi analyser: (texte copyReplaceAll: '(forcée)' with: '') trimBoth ]
				   affichage: [ :s | s ]
				   modele: ''
				   vide: nil;
				   propositions: [ EbiosRMStrategie toutes collect: [ :s | s -> s ] ];
				   yourself);
		  onAcceptEdition: [ :r :strategie | self decider: strategie pour: r ];
		  displayBackgroundColor: couleur;
		  displayColor: [ :r | (couleur value: r) ifNotNil: [ Color black ] ];
		  yourself
]

{ #category : 'initialization' }
EbiosRMPageTraitement >> connectPresenters [

	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageTraitement >> contenusExport [

	^ (self cartographie contenusExport: 'Stratégie de traitement du risque') , {
		  (EbiosRMContenuTableau
			   titre: 'Stratégie de traitement de chaque risque'
			   entetes: #( 'Réf.' 'Risque' 'Gravité' 'Vraisemblance' 'Niveau de risque' 'Stratégie' 'Justification' 'Mesures' )
			   lignes: (self etude risques collect: [ :r |
					    {
						    r reference.
						    (r libelle ifNil: [ '' ]).
						    (self texteDeNiveau: r gravite).
						    (self texteDeNiveau: r vraisemblance).
						    r niveauDeRisque.
						    (r evaluation: #strategie) texte.
						    ((r evaluation: #strategie) justification ifNil: [ '' ]).
						    (', ' join: ((self etude mesuresDuRisque: r) collect: [ :m | m reference ])) } ])).
		  (EbiosRMContenuTableau
			   titre: 'Classes d''acceptation du risque'
			   entetes: #( 'Niveau de risque' 'Acceptabilité du risque' 'Intitulé des décisions et des actions' )
			   lignes: (EbiosRMStrategie toutes collect: [ :s |
					    {
						    (EbiosRMStrategie niveauDeRisque: s).
						    s.
						    (EbiosRMStrategie decisionPour: s) } ])) } , self contenusPlan
]

{ #category : 'actions' }
EbiosRMPageTraitement >> decider: uneStrategie pour: unRisque [

	| evaluation |
	evaluation := unRisque evaluation: #strategie.
	(uneStrategie isNil or: [ uneStrategie = evaluation calculee ]) ifTrue: [
		evaluation estForcee ifTrue: [ unRisque revenirAuCalcul: #strategie ].
		^ self ].
	uneStrategie = evaluation forcee ifTrue: [ ^ self ].
	unRisque forcer: #strategie a: uneStrategie justification: (evaluation justification ifNil: [ '' ])
]

{ #category : 'layout' }
EbiosRMPageTraitement >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: onglets;
		  yourself
]

{ #category : 'initialization' }
EbiosRMPageTraitement >> initializePresenters [

	| fond |
	matrice := self instantiate: EbiosRMMatricePresenter.
	matrice
		whenClicDo: [ :point |
			risques selectItem: point objet.
			risques montrer: point objet ];
		whenCaseDo: [ :g :v | self changerCaseGravite: g vraisemblance: v ].
	revenir := self newButton
		           label: 'Revenir à la stratégie du guide';
		           help: 'Oublie les couleurs de cases changées ; les décisions propres à un risque restent.';
		           action: [ self etude revenirAuxStrategiesDuGuide ];
		           yourself.
	note := self newLabel.
	risques := self instantiate: EbiosRMTableau.
	risques
		addColumn: (self colonne: 'Réf.' texte: [ :r | r reference ] largeur: 40);
		addColumn: (self colonne: 'Risque' texte: [ :r | r libelle ifNil: [ '' ] ] largeur: 250);
		addColumn: (self colorerGravite: (self colonne: 'Gravité' texte: [ :r | self texteDeNiveau: r gravite ] largeur: 85) de: [ :r | r gravite ]);
		addColumn: (self colonne: 'Vraisemblance' texte: [ :r | self texteDeNiveau: r vraisemblance ] largeur: 125);
		addColumn: (self colonne: 'Niveau' texte: [ :r | r niveauDeRisque ] largeur: 60);
		addColumn: self colonneStrategie;
		addColumn: ((self
				  colonne: 'Justification'
				  texte: [ :r | (r evaluation: #strategie) justification ifNil: [ '' ] ]
				  largeur: nil
				  regle: EbiosRMRegleSaisie texte
				  action: 'Justifier la stratégie de traitement'
				  faire: [ :r :texte | r justifier: #strategie par: texte ])
				 modifiableSi: [ :r | (r evaluation: #strategie) estForcee ];
				 indication: 'Pourquoi ce choix';
				 yourself).
	risques whenSelectionChangedDo: [ matrice selectionner: risques selectedItem ].
	classes := self instantiate: EbiosRMTableau.
	fond := [ :s | EbiosRMCartographieRisques couleurDe: s ].
	classes
		addColumn: ((self colonne: 'Niveau de risque' texte: [ :s | EbiosRMStrategie niveauDeRisque: s ] largeur: 120)
				 displayBackgroundColor: fond;
				 displayColor: [ :s | Color black ];
				 yourself);
		addColumn: (self colonne: 'Acceptabilité du risque' texte: [ :s | s ] largeur: 170);
		addColumn: (self colonne: 'Intitulé des décisions et des actions' texte: [ :s | EbiosRMStrategie decisionPour: s ] largeur: nil).
	classes columns do: [ :c | c sansTri ].
	classes items: EbiosRMStrategie toutes.
	self initializeMesures.
	onglets := self newNotebook.
	{
		('Stratégie' -> [ self pageStrategie ]).
		('Plan de traitement' -> [ self pagePlan ]).
		('Classes d''acceptation' -> [ self pageClasses ]) } do: [ :paire | onglets addPageTitle: paire key provider: paire value ].
	self clavierSuitOnglets: onglets
]

{ #category : 'accessing' }
EbiosRMPageTraitement >> matrice [

	^ matrice
]

{ #category : 'accessing' }
EbiosRMPageTraitement >> note [

	^ note
]

{ #category : 'accessing' }
EbiosRMPageTraitement >> onglets [

	^ onglets
]

{ #category : 'layout' }
EbiosRMPageTraitement >> pageClasses [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (self newLabel
						    label: 'Les classes d''acceptation conseillées par le guide (p. 74).';
						    yourself)
				   expand: false;
				   add: classes;
				   yourself);
		  yourself
]

{ #category : 'layout' }
EbiosRMPageTraitement >> pageStrategie [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    vAlignCenter;
						    add: revenir width: 220;
						    add: note;
						    yourself)
				   expand: false;
				   add: (SpPanedLayout newTopToBottom
						    positionOfSlider: 0.62;
						    add: matrice;
						    add: risques;
						    yourself);
				   yourself);
		  yourself
]

{ #category : 'actions' }
EbiosRMPageTraitement >> rafraichir [

	| carte choisi |
	carte := self cartographie.
	choisi := risques selectedItem.
	risques items: self etude risques.
	(choisi notNil and: [ self etude risques identityIncludes: choisi ]) ifTrue: [ risques selectItem: choisi ].
	carte matrice ifNotNil: [ :m | matrice matrice: m ].
	revenir enabled: self etude casesStrategie notEmpty.
	note label: (' ' join: { self texteNote } , (EbiosRMCoherenceEtude de: self etude) strategies).
	mesures elements: self etude mesures.
	reprendre enabled: self etude mesuresEcosystemeNonReprises notEmpty.
	retirerMesure enabled: mesures tableau selectedItems notEmpty.
	controle text: self texteControle
]

{ #category : 'accessing' }
EbiosRMPageTraitement >> revenirBouton [

	^ revenir
]

{ #category : 'accessing' }
EbiosRMPageTraitement >> risques [

	^ risques
]

{ #category : 'private' }
EbiosRMPageTraitement >> texteNote [

	| tous nombre |
	tous := self etude risques.
	tous ifEmpty: [ ^ 'Aucun risque : ils se rassemblent dans l''activité 5a.' ].
	nombre := (tous select: [ :r | r strategie = EbiosRMStrategie inacceptable ]) size.
	^ nombre printString , ' sur ' , tous size printString , ' risques inacceptables.' , self cartographie texteCourtNonPlaces
]

{ #category : 'actions' }
EbiosRMPageTraitement >> ajouterMesure [
	"A measure of the category and of the risk of the filters, if any."

	| mesure choix |
	choix := [ :titre | mesures choixDuCritere: titre ].
	mesure := EbiosRMMesure libelle: 'Nouvelle mesure de sécurité'.
	(EbiosRMMesure categories includes: (choix value: 'Catégorie')) ifTrue: [ mesure categorie: (choix value: 'Catégorie') ].
	mesure risques: (self etude risques select: [ :r | r reference = (choix value: 'Risques') ]).
	self ajouter: mesure dans: #mesures liste: mesures colonne: 'Mesure de sécurité'
]

{ #category : 'accessing' }
EbiosRMPageTraitement >> ajouterMesureBouton [

	^ ajouterMesure
]

{ #category : 'initialization' }
EbiosRMPageTraitement >> colonnesDuSuivi [
	"Who, how much, when: title -> column."

	| texte |
	texte := EbiosRMRegleSaisie texte.
	^ {
		  ((self
			    colonne: 'Responsable'
			    texte: [ :m | m responsable ]
			    largeur: 95
			    regle: (EbiosRMRegleSaisie texte
					     propositions: [ self responsablesConnus collect: [ :nom | nom -> nom ] ] separateurs: '/;,';
					     yourself)
			    action: 'Changer le responsable de la mesure'
			    faire: [ :m :nom | m responsable: nom ])
			   valeursFiltre: [ :m | m responsables ];
			   yourself).
		  (self
			   colonne: 'Freins et difficultés'
			   texte: [ :m | m freins ]
			   largeur: 130
			   regle: texte
			   action: 'Décrire les freins de la mesure'
			   faire: [ :m :t | m freins: t ]).
		  ((self
			    colonne: 'Coût'
			    texte: [ :m | m cout ]
			    largeur: 50
			    regle: (EbiosRMRegleSaisie texte
					     propositions: [ EbiosRMMesure couts collect: [ :c | c -> c ] ];
					     yourself)
			    action: 'Changer le coût de la mesure'
			    faire: [ :m :t | m cout: t trimBoth ])
			   indication: '+ à +++';
			   triPar: [ :m |
				   | rang |
				   rang := EbiosRMMesure couts indexOf: m cout.
				   rang > 0 ifTrue: [ rang ] ifFalse: [ m cout ifEmpty: [ nil ] ] ];
			   yourself).
		  ((self colonneSuivi: 'Charge' regle: EbiosRMRegleSaisie chargeEnJours lire: [ :m | m charge ] ecrire: [ :m :v | m charge: v ] action: 'Estimer la charge de la mesure')
			   indication: 'À estimer';
			   yourself).
		  ((self colonneSuivi: 'Échéance' regle: EbiosRMRegleSaisie echeance lire: [ :m | m echeance ] ecrire: [ :m :v | m echeance: v ] action: 'Changer l''échéance de la mesure')
			   width: 88;
			   beInsecable;
			   indication: 'À fixer';
			   triPar: [ :m | m echeance ifNotNil: [ :e | e isInteger ifTrue: [ e ] ifFalse: [ 100000 + e julianDayNumber ] ] ];
			   displayColor: [ :m | m estEnRetard ifTrue: [ EbiosRMChampEvalue couleurForcee ] ifFalse: [ nil ] ];
			   displayBold: [ :m | m estEnRetard ];
			   yourself).
		  (self colonneSuivi: 'Priorité' regle: (EbiosRMRegleSaisie parmi: EbiosRMMesure priorites) lire: [ :m | m priorite ] ecrire: [ :m :v | m priorite: v ] action: 'Changer la priorité de la mesure').
		  ((self
			    colonne: 'Statut'
			    texte: [ :m | m texteStatut ]
			    largeur: 85
			    regle: self regleStatut
			    action: 'Changer l''avancement de la mesure'
			    faire: [ :m :v | v isInteger ifTrue: [ m avancement: v ] ifFalse: [ m statut: v ] ])
			   triPar: [ :m | m avancement ifNil: [ 1 ] ];
			   valeursFiltre: [ :m | { m statut } ];
			   yourself) }
]

{ #category : 'initialization' }
EbiosRMPageTraitement >> colonneSuivi: unTitre regle: uneRegle lire: unBloc ecrire: unAutreBloc action: unLibelle [
	"A column whose value is shown and typed through uneRegle, and sorted as it is."

	^ (self
		   colonne: unTitre
		   texte: [ :m | uneRegle texteDe: (unBloc value: m) ]
		   largeur: 62
		   regle: uneRegle
		   action: unLibelle
		   faire: unAutreBloc)
		  triPar: unBloc;
		  yourself
]

{ #category : 'exporting' }
EbiosRMPageTraitement >> contenusPlan [
	"The table of the guide (p. 77): the measures shown, category after category. The columns hidden from the start, for want of room on the screen, are written too when they hold something; once the user has chosen the columns, only the visible ones are, and the document says which ones are missing."

	| colonnes lignes nomDe masquees remplies plan |
	self etude mesures ifEmpty: [ ^ #(  ) ].
	nomDe := [ :m | (EbiosRMMesure categories includes: m categorie) ifTrue: [ m categorie ] ifFalse: [ 'Sans catégorie' ] ].
	lignes := EbiosRMExportEcran lignesAffichees: mesures tableau.
	remplies := mesures colonnesMasquees select: [ :c | lignes anySatisfy: [ :m | (c texteDe: m) notEmpty ] ].
	masquees := mesures masquageParDefaut ifTrue: [ #(  ) ] ifFalse: [ remplies reject: [ :c | c title = 'Catégorie' ] ].
	colonnes := mesures colonnes select: [ :c |
		            c title ~= 'Catégorie' and: [ (mesures colonnesVisibles includes: c) or: [ mesures masquageParDefaut and: [ remplies includes: c ] ] ] ].
	"By the heading, which each measure has: none is left out."
	lignes := (EbiosRMMesure categories copyWith: 'Sans catégorie') flatCollect: [ :categorie | lignes select: [ :m | (nomDe value: m) = categorie ] ].
	plan := EbiosRMContenuTableau
		        titre: 'Plan de traitement du risque'
		        entetes: #( 'Catégorie' ) , (colonnes collect: [ :c | c title ]) asArray
		        lignes: (lignes collect: [ :m | { (nomDe value: m) } , (colonnes collect: [ :c | c texteDe: m ]) asArray ]).
	masquees ifNotEmpty: [ plan remarque: 'Colonnes masquées à l''écran, absentes de ce tableau : ' , (', ' join: (masquees collect: [ :c | c title ])) , '.' ].
	plan
		note: mesures noteDeFiltre;
		grouperParPremiereColonne;
		enPaysage.
	^ { plan }
]

{ #category : 'accessing' }
EbiosRMPageTraitement >> controle [

	^ controle
]

{ #category : 'private' }
EbiosRMPageTraitement >> elementsPossibles [
	"What a measure may apply to (EXI_M5_05): the study itself or its ecosystem."

	^ self etude valeursMetier asArray , self etude biensSupports asArray , self etude partiesPrenantes asArray
]

{ #category : 'initialization' }
EbiosRMPageTraitement >> initializeMesures [

	| etude parmi |
	etude := self etude.
	parmi := EbiosRMRegleSaisie parmi: EbiosRMMesure categories.
	parmi propositions: [ EbiosRMMesure categories collect: [ :c | c , ' : ' , (EbiosRMMesure contenuDeCategorie: c) -> c ] ].
	mesures := self instantiate: EbiosRMListe.
	mesures
		ajouterColonne: (self colonne: 'Réf.' texte: [ :m | m reference ] largeur: 45);
		ajouterColonne: ((self
				  colonne: 'Mesure de sécurité'
				  texte: [ :m | m libelle ifNil: [ '' ] ]
				  largeur: nil
				  regle: EbiosRMRegleSaisie texte obligatoire
				  action: 'Renommer la mesure de sécurité'
				  faire: [ :m :texte | m libelle: texte ])
				 largeurLibre: 260;
				 yourself);
		ajouterColonne: ((self colonneSuivi: 'Catégorie' regle: parmi lire: [ :m | m categorie ] ecrire: [ :m :v | m categorie: v ] action: 'Changer la catégorie de la mesure')
				 width: 95;
				 triPar: [ :m | m categorie ifNotNil: [ :c | EbiosRMMesure categories indexOf: c ] ];
				 yourself)
		filtrable: true;
		ajouterColonne: ((self
				  colonne: 'Risques'
				  texte: [ :m | ', ' join: (m risques collect: [ :r | r reference ]) ]
				  largeur: 65
				  regle: (EbiosRMRegleSaisie references: [ etude risques ] modele: 'R1, R2')
				  action: 'Changer les risques traités par la mesure'
				  faire: [ :m :desRisques | m risques: desRisques ])
				 valeursFiltre: [ :m | m risques collect: [ :r | r reference ] ];
				 yourself)
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Élément concerné'
				 texte: [ :m | ', ' join: (m elements collect: [ :e | e reference ]) ]
				 largeur: 80
				 regle: (EbiosRMRegleSaisie references: [ self elementsPossibles ] modele: 'VM1, BS2, F3')
				 action: 'Changer les éléments concernés par la mesure'
				 faire: [ :m :desElements | m elements: desElements ]).
	self colonnesDuSuivi do: [ :c | mesures ajouterColonne: c filtrable: (#( 'Responsable' 'Coût' 'Échéance' 'Priorité' 'Statut' ) includes: c title) ].
	mesures ajouterColonne: (self
			 colonne: 'Commentaires'
			 texte: [ :m | m commentaires ]
			 largeur: 150
			 regle: EbiosRMRegleSaisie texte
			 action: 'Commenter la mesure'
			 faire: [ :m :texte | m commentaires: texte ]).
	mesures cle: 'traitement.mesures' masqueesParDefaut: #( 'Élément concerné' 'Freins et difficultés' 'Commentaires' ).
	mesures whenSupprimerDo: [ :desMesures | self retirer: desMesures ].
	mesures whenSelectionDo: [ :m | retirerMesure enabled: mesures tableau selectedItems notEmpty ].
	ajouterMesure := self newButton
		                 label: 'Ajouter une mesure';
		                 help: 'Elle prend la catégorie et le risque des filtres.';
		                 action: [ self ajouterMesure ];
		                 yourself.
	reprendre := self newButton
		             label: 'Reprendre les mesures de 3c';
		             help: 'Ajoute au plan les mesures sur l''écosystème qui n''y sont pas, avec les risques de leurs chemins d''attaque.';
		             action: [ self etude reprendreMesuresEcosysteme ];
		             yourself.
	retirerMesure := self newButton
		                 label: 'Retirer…';
		                 action: [ self retirer: mesures tableau selectedItems ];
		                 yourself.
	controle := self newText
		            beNotEditable;
		            yourself
]

{ #category : 'accessing' }
EbiosRMPageTraitement >> mesures [

	^ mesures
]

{ #category : 'layout' }
EbiosRMPageTraitement >> pagePlan [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    add: ajouterMesure width: 160;
						    add: reprendre width: 220;
						    add: retirerMesure width: 90;
						    yourself)
				   expand: false;
				   add: mesures;
				   add: controle height: 60;
				   yourself);
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageTraitement >> reprendreBouton [

	^ reprendre
]

{ #category : 'private' }
EbiosRMPageTraitement >> responsablesConnus [
	"The participants of the study, then those already named in the plan."

	| noms |
	noms := OrderedCollection new.
	noms addAll: (self etude participants collect: [ :p | p nom ifNil: [ '' ] ]).
	self etude mesures do: [ :m | noms addAll: m responsables ].
	^ (noms reject: [ :nom | nom isEmpty ]) asOrderedCollection
		  removeDuplicates;
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageTraitement >> retirerMesureBouton [

	^ retirerMesure
]

{ #category : 'private' }
EbiosRMPageTraitement >> texteControle [
	"The risks to treat without measure (guide, p. 74), then what the measures miss: the fiche méthode n° 9 asks at least for an owner, a complexity and a deadline."

	| etude lignes citer |
	etude := self etude.
	lignes := OrderedCollection new.
	citer := [ :debut :desObjets | desObjets ifNotEmpty: [ lignes add: '• ' , debut , (', ' join: (desObjets collect: [ :x | x reference ])) , '.' ] ].
	citer value: 'Risques à traiter sans mesure : ' value: etude risquesSansMesure.
	citer value: 'Échéance dépassée : ' value: (etude mesures select: [ :m | m estEnRetard ]).
	citer value: 'Mesures de l''activité 3c absentes du plan : ' value: etude mesuresEcosystemeNonReprises.
	citer value: 'Sans risque associé : ' value: (etude mesures select: [ :m | m risques isEmpty ]).
	{
		('catégorie' -> [ :m | m categorie isNil ]).
		('responsable' -> [ :m | m responsable trimBoth isEmpty ]).
		('coût ni complexité' -> [ :m | m cout isEmpty ]).
		('échéance' -> [ :m | m echeance isNil ]) } do: [ :paire | citer value: 'Sans ' , paire key , ' : ' value: (etude mesures select: paire value) ].
	lignes ifEmpty: [
		^ etude mesures ifEmpty: [ 'Aucune mesure, et aucun risque à traiter.' ] ifNotEmpty: [ 'Contrôle : chaque risque à traiter a une mesure, et chaque mesure est complète.' ] ].
	^ 'Contrôle du plan de traitement :' , String cr , (String cr join: lignes)
]

{ #category : 'initialization' }
EbiosRMPageTraitement >> regleStatut [

	^ self regleStatutOuVide
		  obligatoire;
		  yourself
]

{ #category : 'private' }
EbiosRMPageTraitement >> regleStatutOuVide [
	"« En cours », or a percentage: « 40 % » (EXI_M5_06). « En cours (40 %) », the text of the cell, is understood too."

	| parmi |
	parmi := EbiosRMRegleSaisie parmi: EbiosRMMesure statuts.
	^ EbiosRMRegleSaisie new
		  setAnalyse: [ :texte |
			  | nombre |
			  nombre := (texte includes: $() ifTrue: [ (texte copyAfter: $() copyUpTo: $) ] ifFalse: [ texte ].
			  (nombre anySatisfy: [ :c | c isDigit ])
				  ifTrue: [ EbiosRMRegleSaisie pourcentage analyser: nombre ]
				  ifFalse: [
					  (parmi erreurDe: texte) ifNotNil: [
						  EbiosRMSaisieInvalide signal: 'Statut attendu : À lancer, En cours, Terminé, ou un avancement de 0 à 100 %.' ].
					  parmi analyser: texte ] ]
		  affichage: [ :valeur | valeur asString ]
		  modele: ''
		  vide: nil;
		  propositions: [ EbiosRMMesure statuts collect: [ :s | s -> s ] ];
		  yourself
]

{ #category : 'exporting' }
EbiosRMPageTraitement >> listesExportees [

	^ { mesures }
]

{ #category : 'importing' }
EbiosRMPageTraitement >> modeleImport [

	^ self importsParmi: { self modeleImportPlan. self modeleImportStrategie }
]

{ #category : 'importing' }
EbiosRMPageTraitement >> modeleImportPlan [
	"The treatment plan (EXI_M5_05, EXI_M5_06), often kept in a spreadsheet."

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des mesures de sécurité' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Mesure de sécurité' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :m | m libelle ] ecrire: [ :m :v | m libelle: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Catégorie' regle: self regleCategorieImportee lire: [ :m | m categorie ] ecrire: [ :m :v | m categorie: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Risques' regle: (EbiosRMRegleSaisie references: [ etude risques ] modele: 'R1, R2') lire: [ :m | m risques ] ecrire: [ :m :v | m risques: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Élément concerné' regle: (EbiosRMRegleSaisie references: [ self elementsPossibles ] modele: 'VM1, BS2, F3') lire: [ :m | m elements ] ecrire: [ :m :v | m elements: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Responsable' regle: EbiosRMRegleSaisie texte lire: [ :m | m responsable ] ecrire: [ :m :v | m responsable: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Freins et difficultés' regle: EbiosRMRegleSaisie texte lire: [ :m | m freins ] ecrire: [ :m :v | m freins: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Coût' regle: EbiosRMRegleSaisie texte lire: [ :m | m cout ] ecrire: [ :m :v | m cout: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Charge' regle: EbiosRMRegleSaisie chargeEnJours lire: [ :m | m charge ] ecrire: [ :m :v | m charge: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Échéance' regle: EbiosRMRegleSaisie echeance lire: [ :m | m echeance ] ecrire: [ :m :v | m echeance: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Priorité' regle: (EbiosRMRegleSaisie parmi: EbiosRMMesure priorites) lire: [ :m | m priorite ] ecrire: [ :m :v | m priorite: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Statut'
			 regle: self regleStatutOuVide
			 lire: [ :m | (m statut = 'En cours' ifTrue: [ m avancement ]) ifNil: [ m statut ] ]
			 ecrire: [ :m :v | v ifNotNil: [ v isInteger ifTrue: [ m avancement: v ] ifFalse: [ m statut: v ] ] ]).
	modele colonne: (EbiosRMColonneImport nom: 'Commentaires' regle: EbiosRMRegleSaisie texte lire: [ :m | m commentaires ] ecrire: [ :m :v | m commentaires: v ]).
	modele cle: 'Mesure de sécurité'.
	modele ignorer: #( 'Réf.' ).
	modele existants: [ etude mesures ] creer: [ EbiosRMMesure new ] ajouter: [ :m | etude ajouter: m dans: #mesures ].
	^ modele
]

{ #category : 'importing' }
EbiosRMPageTraitement >> modeleImportStrategie [

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer la stratégie de traitement des risques' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Réf.' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :r | r reference ] ecrire: [ :r :v |  ]).
	modele colonne: (EbiosRMColonneImport verification: 'Risque' lire: [ :r | r libelle ifNil: [ '' ] ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Stratégie'
			 regle: self regleStrategieForcee
			 lire: [ :r | (r evaluation: #strategie) forcee ]
			 ecrire: [ :r :v | v ifNotNil: [ self decider: v pour: r ] ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Justification'
			 regle: EbiosRMRegleSaisie texte
			 lire: [ :r | (r evaluation: #strategie) justification ifNil: [ '' ] ]
			 ecrire: [ :r :v | (r evaluation: #strategie) estForcee ifTrue: [ r justifier: #strategie par: v ] ]).
	modele cle: 'Réf.'.
	modele ignorer: #( 'Gravité' 'Vraisemblance' 'Niveau de risque' 'Mesures' ).
	modele noter: 'La stratégie est celle de la case du risque ; seule celle suivie de « (forcée) » est importée, avec sa justification.'.
	modele existants: [ etude risques ] creer: [ nil ] ajouter: [ :r |  ].
	modele sansCreation: 'Ce risque n''est pas dans l''étude : les risques s''importent dans l''activité 5a.'.
	^ modele
]

{ #category : 'importing' }
EbiosRMPageTraitement >> regleCategorieImportee [
	"« Sans catégorie » is how the export writes none."

	| parmi |
	parmi := EbiosRMRegleSaisie parmi: EbiosRMMesure categories.
	^ EbiosRMRegleSaisie new
		  setAnalyse: [ :texte | (EbiosRMCleTexte de: texte) = (EbiosRMCleTexte de: 'Sans catégorie') ifTrue: [ nil ] ifFalse: [ parmi analyser: texte ] ]
		  affichage: [ :c | c ]
		  modele: ''
		  vide: nil
]

{ #category : 'importing' }
EbiosRMPageTraitement >> regleStrategieForcee [
	"A strategy without the mark « (forcée) » is that of the cell: nil."

	| parmi |
	parmi := EbiosRMRegleSaisie parmi: EbiosRMStrategie toutes.
	^ EbiosRMRegleSaisie new
		  setAnalyse: [ :texte |
			  | valeur |
			  valeur := parmi analyser: (texte copyReplaceAll: '(forcée)' with: '') trimBoth.
			  (texte includesSubstring: '(forcée)') ifTrue: [ valeur ] ifFalse: [ nil ] ]
		  affichage: [ :s | s , ' (forcée)' ]
		  modele: ''
		  vide: nil
]
