"
I am the page of activity 3.b, « Élaborer des scénarios stratégiques » (EXI_M3_16, EXI_M3_18, EXI_M3_19, EXI_M3_21 to EXI_M3_23; J37, J38): three tabs, entered as tables (decision of J09: no drag and drop).

- « Scénarios »: each strategic scenario with its reference, its name, its couple risk origin / target objective (one of those kept in activity 2c: « OV2 » or « SR2 / OV2 » is enough), its attack paths, the feared events they reach, its severity and its likelihood (computed, or forced: orange and bold), and its description; filters on the couple, the feared events, the severity and the likelihood. Below the list, the severity and the likelihood of the selected scenario, which the user may force with a justification (EbiosRMChampEvalue). Below, the gaps with the links set a priori in activity 2c (J32): a feared event linked to a couple that no scenario of the couple reaches, and the reverse; and the paths less severe than their scenario, which the guide of the Club EBIOS advises to make scenarios of their own.
- « Graphe »: the graph of the chosen scenario (EbiosRMGrapheScenario), as the figures of the guide (p. 50-51).
- « Chemins d'attaque »: every path, with its scenario (changing it moves the path to another scenario), its name, its sequence of events (« F3 → ER3 ») and its description; under it, the events of the selected path, in their order: name, stakeholder (an intermediate event, « F3 ») or feared event (« ER3 »), with its business asset.

« Exporter la page… » writes the summary table of the guide (p. 52) with the severity and the likelihood, the graph of each scenario, then the paths and their events.
"
Class {
	#name : 'EbiosRMPageScenarios',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'onglets',
		'scenarios',
		'chemins',
		'evenements',
		'ajouterScenario',
		'retirerScenario',
		'ajouterChemin',
		'retirerChemin',
		'ajouterEvenement',
		'retirerEvenement',
		'monter',
		'descendre',
		'titreEvenements',
		'controle',
		'gravite',
		'vraisemblance',
		'titreDetail',
		'choixGraphe',
		'graphe',
		'noteGraphe'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageScenarios class >> activite [

	^ '3b'
]

{ #category : 'private' }
EbiosRMPageScenarios class >> texteDeCouple: unCouple [

	^ unCouple ifNil: [ '' ] ifNotNil: [ unCouple designationCourte ]
]

{ #category : 'private' }
EbiosRMPageScenarios class >> texteDeLien: unObjet [

	^ unObjet ifNil: [ '' ] ifNotNil: [ (unObjet reference ifNil: [ '' ]) , ' ' , (unObjet libelle ifNil: [ '' ]) ]
]

{ #category : 'actions' }
EbiosRMPageScenarios >> ajouterChemin [
	"Add a path to the scenario of the filter, else to that of the selected path, else to the last scenario; edit its name."

	| scenario chemin |
	scenario := self scenarioDuFiltre ifNil: [
		            chemins tableau selectedItems
			            ifEmpty: [ self etude scenariosStrategiques ifEmpty: [ nil ] ifNotEmpty: [ :tous | tous last ] ]
			            ifNotEmpty: [ :desChemins | self etude scenarioDe: desChemins first ] ].
	scenario ifNil: [ ^ EbiosRMMessage afficher: 'Ajoutez d''abord un scénario, dans l''onglet « Scénarios ».' titre: 'Ajouter un chemin d''attaque' ].
	chemins effacerFiltres.
	chemin := scenario ajouter: (EbiosRMCheminAttaque libelle: 'Nouveau chemin d''attaque') dans: #chemins.
	chemins tableau selectItems: { chemin }.
	chemins colonnesVisibles
		detect: [ :each | each title = 'Chemin d''attaque' ]
		ifFound: [ :colonne | chemins tableau editerNouveau: chemin colonne: colonne ]
]

{ #category : 'accessing' }
EbiosRMPageScenarios >> ajouterCheminBouton [

	^ ajouterChemin
]

{ #category : 'actions' }
EbiosRMPageScenarios >> ajouterEvenement [
	"Add an event after the selected one, else at the end of the selected path; edit its name."

	| chemin evenement apres |
	chemin := self cheminChoisi ifNil: [ ^ self ].
	apres := evenements selectedItem.
	evenement := EbiosRMEvenementStrategique libelle: 'Nouvel événement'.
	self executer: 'Ajouter un événement au chemin ' , chemin reference pendant: [
		chemin ajouter: evenement dans: #evenements.
		apres ifNotNil: [
			| liste |
			liste := (chemin evenements copyWithout: evenement) asOrderedCollection.
			liste add: evenement afterIndex: (liste identityIndexOf: apres).
			chemin evenements: liste asArray ] ].
	evenements selectItem: evenement.
	evenements editerNouveau: evenement colonne: (evenements columns detect: [ :each | each title = 'Événement' ])
]

{ #category : 'accessing' }
EbiosRMPageScenarios >> ajouterEvenementBouton [

	^ ajouterEvenement
]

{ #category : 'actions' }
EbiosRMPageScenarios >> ajouterScenario [

	| scenario |
	scenarios effacerFiltres.
	scenario := self etude ajouter: (EbiosRMScenarioStrategique libelle: 'Nouveau scénario stratégique') dans: #scenariosStrategiques.
	scenarios tableau selectItems: { scenario }.
	scenarios colonnesVisibles
		detect: [ :each | each title = 'Scénario stratégique' ]
		ifFound: [ :colonne | scenarios tableau editerNouveau: scenario colonne: colonne ]
]

{ #category : 'accessing' }
EbiosRMPageScenarios >> ajouterScenarioBouton [

	^ ajouterScenario
]

{ #category : 'accessing' }
EbiosRMPageScenarios >> cheminChoisi [

	^ chemins tableau selectedItems ifEmpty: [ nil ] ifNotEmpty: [ :desChemins | desChemins first ]
]

{ #category : 'accessing' }
EbiosRMPageScenarios >> chemins [

	^ chemins
]

{ #category : 'initialization' }
EbiosRMPageScenarios >> connectPresenters [

	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageScenarios >> contenusExport [
	"The summary table of the guide (p. 52), then every path with its events."

	| etude |
	etude := self etude.
	^ {
		  (EbiosRMContenuTableau
			   titre: 'Scénarios stratégiques'
			   entetes: #( 'Scénario' 'Source de risque' 'Objectif visé' 'Chemins d''attaque stratégiques' 'Événements redoutés' 'Gravité' 'Vraisemblance' 'Description' )
			   lignes: (etude scenariosStrategiques collect: [ :s |
					    {
						    (s reference , ' ' , (s libelle ifNil: [ '' ])).
						    (s couple ifNil: [ '' ] ifNotNil: [ :c | EbiosRMPageSources texteDeSource: c source ]).
						    (s couple ifNil: [ '' ] ifNotNil: [ :c | c reference , ' ' , (c libelle ifNil: [ '' ]) ]).
						    (String lf join: (s chemins withIndexCollect: [ :c :i | i printString , '. ' , (c libelle ifNil: [ '' ]) , ' (' , c suite , ')' ])).
						    (', ' join: (s evenementsRedoutes collect: [ :e | e reference ])).
						    (self class texteEvaluation: (s evaluation: #gravite)).
						    (self class texteEvaluation: (s evaluation: #vraisemblance)).
						    s description } ])) } , (etude scenariosStrategiques collect: [ :s |
			   (EbiosRMContenuDessin
				    titre: 'Scénario stratégique ' , s reference , ' ' , (s libelle ifNil: [ '' ])
				    dessin: (EbiosRMGrapheDessin graphe: (EbiosRMGrapheScenario scenario: s) graphe)
				    largeur: 900)
				   bePaysage;
				   yourself ]) , {
		  (EbiosRMContenuTableau
			   titre: 'Chemins d''attaque et événements'
			   entetes: #( 'Scénario' 'Chemin d''attaque' 'N°' 'Événement' 'Nature' 'Partie prenante ou événement redouté' 'Valeur métier' )
			   lignes: (etude cheminsAttaque flatCollect: [ :c |
					    | scenario |
					    scenario := self class texteDeLien: (etude scenarioDe: c).
					    c evenements isEmpty
						    ifTrue: [ { { scenario. (c reference , ' ' , (c libelle ifNil: [ '' ])). ''. ''. ''. ''. '' } } ]
						    ifFalse: [
							    c evenements withIndexCollect: [ :e :i |
								    {
									    scenario.
									    (c reference , ' ' , (c libelle ifNil: [ '' ])).
									    i printString.
									    (e libelle ifNil: [ '' ]).
									    e nature.
									    (self class texteDeLien: (e partiePrenante ifNil: [ e evenementRedoute ])).
									    (self class texteDeLien: e valeurMetier) } ] ] ])) }
]

{ #category : 'accessing' }
EbiosRMPageScenarios >> controle [

	^ controle
]

{ #category : 'layout' }
EbiosRMPageScenarios >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: onglets;
		  yourself
]

{ #category : 'actions' }
EbiosRMPageScenarios >> deplacerEvenement: unDecalage [

	| evenement |
	evenement := evenements selectedItem ifNil: [ ^ self ].
	(self cheminChoisi deplacer: evenement de: unDecalage) ifTrue: [ evenements selectItem: evenement ]
]

{ #category : 'accessing' }
EbiosRMPageScenarios >> evenements [

	^ evenements
]

{ #category : 'initialization' }
EbiosRMPageScenarios >> initializeChemins [

	chemins := self instantiate: EbiosRMListe.
	chemins
		ajouterColonne: (self colonne: 'Réf.' texte: [ :c | c reference ] largeur: 50);
		ajouterColonne: ((self
				  colonne: 'Scénario'
				  texte: [ :c | (self etude scenarioDe: c) ifNil: [ '' ] ifNotNil: [ :s | s reference ] ]
				  largeur: 80
				  regle: ((EbiosRMRegleSaisie reference: [ self etude scenariosStrategiques ] modele: 'SS1') obligatoire; yourself)
				  action: 'Déplacer le chemin d''attaque'
				  faire: [ :c :s | self etude deplacer: c vers: s ])
				 valeursFiltre: [ :c | { (self class texteDeLien: (self etude scenarioDe: c)) } ];
				 yourself)
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Chemin d''attaque'
				 texte: [ :c | c libelle ifNil: [ '' ] ]
				 largeur: 280
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer le chemin d''attaque'
				 faire: [ :c :texte | c libelle: texte ]);
		ajouterColonne: (self colonne: 'Suite d''événements' texte: [ :c | c suite ] largeur: 180);
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :c | c description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire le chemin d''attaque'
				 faire: [ :c :texte | c description: texte ]).
	chemins cle: 'scenarios.chemins'.
	chemins whenSupprimerDo: [ :desChemins | self retirer: desChemins ].
	chemins whenSelectionDo: [ :c | self rafraichirEvenements ].
	ajouterChemin := self newButton
		                 label: 'Ajouter un chemin d''attaque';
		                 help: 'Il est ajouté au scénario du filtre, ou à celui du chemin choisi.';
		                 action: [ self ajouterChemin ];
		                 yourself.
	retirerChemin := self newButton
		                 label: 'Retirer…';
		                 action: [ self retirer: chemins tableau selectedItems ];
		                 yourself
]

{ #category : 'initialization' }
EbiosRMPageScenarios >> initializeEvenements [

	| etude |
	etude := self etude.
	titreEvenements := self newLabel.
	evenements := self instantiate: EbiosRMTableau.
	evenements
		addColumn: (self colonne: 'N°' texte: [ :e | ((self etude cheminDe: e) ifNil: [ '' ] ifNotNil: [ :c | (c evenements identityIndexOf: e) printString ]) ] largeur: 35);
		addColumn: (self colonne: 'Réf.' texte: [ :e | e reference ] largeur: 50);
		addColumn: (self
				 colonne: 'Événement'
				 texte: [ :e | e libelle ifNil: [ '' ] ]
				 largeur: 250
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer l''événement'
				 faire: [ :e :texte | e libelle: texte ]);
		addColumn: ((self
				  colonne: 'Partie prenante'
				  texte: [ :e | self class texteDeLien: e partiePrenante ]
				  largeur: 170
				  regle: (EbiosRMRegleSaisie reference: [ etude partiesPrenantes ] modele: 'F3')
				  action: 'Lier l''événement à une partie prenante'
				  faire: [ :e :p | e partiePrenante: p ])
				 indication: 'Événement intermédiaire : F3…';
				 yourself);
		addColumn: ((self
				  colonne: 'Événement redouté'
				  texte: [ :e | self class texteDeLien: e evenementRedoute ]
				  largeur: 190
				  regle: (EbiosRMRegleSaisie reference: [ etude evenementsRedoutes ] modele: 'ER1')
				  action: 'Lier l''événement à un événement redouté'
				  faire: [ :e :er | e evenementRedoute: er ])
				 indication: 'Ou événement redouté : ER1…';
				 yourself);
		addColumn: (self colonne: 'Valeur métier' texte: [ :e | e valeurMetier ifNil: [ '' ] ifNotNil: [ :v | v reference ] ] largeur: nil).
	evenements whenSelectionChangedDo: [ self rafraichirBoutons ].
	evenements whenSupprimerDo: [ :desEvenements | self retirer: desEvenements ].
	ajouterEvenement := self newButton
		                    label: 'Ajouter un événement';
		                    help: 'Après l''événement choisi, sinon à la fin du chemin.';
		                    action: [ self ajouterEvenement ];
		                    yourself.
	monter := self newButton
		          label: 'Monter';
		          action: [ self deplacerEvenement: -1 ];
		          yourself.
	descendre := self newButton
		             label: 'Descendre';
		             action: [ self deplacerEvenement: 1 ];
		             yourself.
	retirerEvenement := self newButton
		                    label: 'Retirer l''événement';
		                    action: [ self retirer: evenements selectedItems ];
		                    yourself
]

{ #category : 'initialization' }
EbiosRMPageScenarios >> initializePresenters [

	self initializeScenarios.
	self initializeChemins.
	self initializeEvenements.
	self initializeGraphe.
	onglets := self newNotebook.
	{
		('Scénarios' -> [ self pageScenarios ]).
		('Chemins d''attaque' -> [ self pageChemins ]).
		('Graphe' -> [ self pageGraphe ]) } do: [ :paire | onglets addPageTitle: paire key provider: paire value ].
	self clavierSuitOnglets: onglets
]

{ #category : 'initialization' }
EbiosRMPageScenarios >> initializeScenarios [

	| etude regleCouple |
	etude := self etude.
	regleCouple := EbiosRMRegleSaisie new
		               setAnalyse: [ :texte | self coupleDe: texte ]
		               affichage: [ :c | self class texteDeCouple: c ]
		               modele: 'SR1 / OV1'
		               vide: nil;
		               propositions: [ (etude couples select: [ :c | c retenu ]) collect: [ :c | (c designationCourte , ' ' , (c libelle ifNil: [ '' ])) -> c reference ] ];
		               yourself.
	scenarios := self instantiate: EbiosRMListe.
	scenarios
		ajouterColonne: (self colonne: 'Réf.' texte: [ :s | s reference ] largeur: 50);
		ajouterColonne: (self
				 colonne: 'Scénario stratégique'
				 texte: [ :s | s libelle ifNil: [ '' ] ]
				 largeur: 230
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer le scénario stratégique'
				 faire: [ :s :texte | s libelle: texte ]);
		ajouterColonne: ((self
				  colonne: 'Couple SR/OV'
				  texte: [ :s | self class texteDeCouple: s couple ]
				  largeur: 100
				  regle: regleCouple
				  action: 'Changer le couple SR/OV du scénario'
				  faire: [ :s :c | s couple: c ])
				 indication: 'OV2…';
				 yourself)
		filtrable: true;
		ajouterColonne: (self colonne: 'Chemins d''attaque' texte: [ :s | ', ' join: (s chemins collect: [ :c | c reference ]) ] largeur: 110);
		ajouterColonne: ((self colonne: 'Événements redoutés' texte: [ :s | ', ' join: (s evenementsRedoutes collect: [ :e | e reference ]) ] largeur: 100)
				 valeursFiltre: [ :s | s evenementsRedoutes collect: [ :e | e reference ] ];
				 yourself)
		filtrable: true;
		ajouterColonne: ((self colorerGravite: (EbiosRMColonne title: 'Gravité' evaluation: #gravite) de: [ :s | s gravite ])
				 width: 90;
				 valeursFiltre: [ :s | { (s gravite ifNil: [ '' ] ifNotNil: [ :n | n texte ]) } ];
				 yourself)
		filtrable: true;
		ajouterColonne: ((EbiosRMColonne title: 'Vraisemblance' evaluation: #vraisemblance)
				 width: 100;
				 valeursFiltre: [ :s | { (s vraisemblance ifNil: [ '' ] ifNotNil: [ :n | n texte ]) } ];
				 yourself)
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Description'
				 texte: [ :s | s description ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Décrire le scénario stratégique'
				 faire: [ :s :texte | s description: texte ]).
	scenarios cle: 'scenarios.scenarios' masqueesParDefaut: #( 'Chemins d''attaque' ).
	scenarios whenSupprimerDo: [ :desScenarios | self retirer: desScenarios ].
	scenarios whenSelectionDo: [ :s | self rafraichirDetail. self rafraichirBoutons ].
	titreDetail := self newLabel.
	gravite := self instantiate: EbiosRMChampEvalue on: etude.
	vraisemblance := self instantiate: EbiosRMChampEvalue on: etude.
	ajouterScenario := self newButton
		                   label: 'Ajouter un scénario';
		                   action: [ self ajouterScenario ];
		                   yourself.
	retirerScenario := self newButton
		                   label: 'Retirer…';
		                   help: 'Le scénario est retiré avec ses chemins d''attaque.';
		                   action: [ self retirer: scenarios tableau selectedItems ];
		                   yourself.
	controle := self newText
		            beNotEditable;
		            yourself
]

{ #category : 'private' }
EbiosRMPageScenarios >> coupleDe: unTexte [
	"The couple kept in activity 2c named in unTexte: its reference « OV2 », or « SR2 / OV2 »."

	| mots retenus |
	retenus := self etude couples select: [ :c | c retenu ].
	mots := unTexte substrings: ' /,;'.
	mots ifEmpty: [ ^ nil ].
	^ (EbiosRMRegleSaisie
		   references: (mots detect: [ :m | m asUppercase beginsWith: 'OV' ] ifNone: [ mots first ])
		   parmi: (retenus ifEmpty: [ EbiosRMSaisieInvalide signal: 'Aucun couple SR/OV n''est retenu : ils se retiennent dans l''activité 2c.' ])) first
]

{ #category : 'accessing' }
EbiosRMPageScenarios >> onglets [

	^ onglets
]

{ #category : 'private' }
EbiosRMPageScenarios >> pageChemins [

	| barre barreEvenements |
	barre := SpBoxLayout newLeftToRight spacing: 8.
	barre add: ajouterChemin width: 210; add: retirerChemin width: 100.
	barreEvenements := SpBoxLayout newLeftToRight spacing: 8.
	barreEvenements
		add: ajouterEvenement width: 170;
		add: monter width: 80;
		add: descendre width: 90;
		add: retirerEvenement width: 150.
	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: barre expand: false;
				   add: chemins;
				   add: titreEvenements expand: false;
				   add: barreEvenements expand: false;
				   add: evenements;
				   yourself);
		  yourself
]

{ #category : 'private' }
EbiosRMPageScenarios >> pageScenarios [

	| barre |
	barre := SpBoxLayout newLeftToRight spacing: 8.
	barre add: ajouterScenario width: 170; add: retirerScenario width: 100.
	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: barre expand: false;
				   add: scenarios;
				   add: titreDetail expand: false;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 16;
						    add: gravite;
						    add: vraisemblance;
						    yourself)
				   height: 88;
				   add: controle height: 80;
				   yourself);
		  yourself
]

{ #category : 'actions' }
EbiosRMPageScenarios >> rafraichir [

	| etude |
	etude := self etude.
	scenarios elements: etude scenariosStrategiques.
	chemins elements: etude cheminsAttaque.
	controle text: self texteControle.
	self rafraichirEvenements.
	self rafraichirDetail.
	self rafraichirGraphe
]

{ #category : 'actions' }
EbiosRMPageScenarios >> rafraichirBoutons [

	| chemin evenement |
	chemin := self cheminChoisi.
	evenement := evenements selectedItem.
	retirerScenario enabled: scenarios tableau selectedItems notEmpty.
	retirerChemin enabled: chemin notNil.
	ajouterEvenement enabled: chemin notNil.
	retirerEvenement enabled: evenement notNil.
	monter enabled: (evenement notNil and: [ (chemin evenements identityIndexOf: evenement) > 1 ]).
	descendre enabled: (evenement notNil and: [ (chemin evenements identityIndexOf: evenement) between: 1 and: chemin evenements size - 1 ])
]

{ #category : 'actions' }
EbiosRMPageScenarios >> rafraichirEvenements [

	| chemin choisi |
	chemin := self cheminChoisi.
	choisi := evenements selectedItem.
	titreEvenements label: (chemin
			 ifNil: [ 'Choisissez un chemin d''attaque pour saisir sa suite d''événements.' ]
			 ifNotNil: [ 'Événements du chemin ' , chemin reference , ' « ' , (chemin libelle ifNil: [ '' ]) , ' », dans leur ordre' ]).
	evenements items: (chemin ifNil: [ #(  ) ] ifNotNil: [ chemin evenements ]).
	(choisi notNil and: [ evenements items identityIncludes: choisi ]) ifTrue: [ evenements selectItem: choisi ].
	self rafraichirBoutons
]

{ #category : 'private' }
EbiosRMPageScenarios >> scenarioDuFiltre [
	"Answer the scenario chosen in the criterion « Scénario » of the paths, or nil."

	| colonne texte |
	colonne := chemins colonnesVisibles detect: [ :each | each title = 'Scénario' ] ifNone: [ ^ nil ].
	texte := (chemins critereDe: colonne) choix ifNil: [ ^ nil ].
	^ self etude scenariosStrategiques detect: [ :s | (self class texteDeLien: s) = texte ] ifNone: [ nil ]
]

{ #category : 'accessing' }
EbiosRMPageScenarios >> scenarios [

	^ scenarios
]

{ #category : 'private' }
EbiosRMPageScenarios >> texteControle [
	"What is not consistent in the scenarios (EbiosRMCoherenceEtude), the gaps with the links set a priori in activity 2c (J32), and the scenarios on a couple no longer kept."

	| ecarts lignes |
	ecarts := self etude ecartsRapprochement.
	lignes := OrderedCollection new.
	(EbiosRMCoherenceEtude de: self etude) scenarios do: [ :texte | lignes add: '• ' , texte ].
	ecarts first do: [ :a |
		lignes add: '• ' , a key designationCourte , ' : lié a priori à ' , a value reference , ' (activité 2c), atteint par aucun de ses scénarios.' ].
	ecarts second do: [ :a |
		lignes add: '• ' , a key designationCourte , ' : un scénario atteint ' , a value reference , ', non lié a priori en 2c.' ].
	(self etude scenariosStrategiques select: [ :s | s couple notNil and: [ s couple retenu not ] ]) do: [ :s |
		lignes add: '• ' , s reference , ' : son couple ' , s couple designationCourte , ' n''est plus retenu (activité 2c).' ].
	(self etude scenariosStrategiques select: [ :s | s couple isNil ]) do: [ :s | lignes add: '• ' , s reference , ' : sans couple SR/OV.' ].
	self etude scenariosStrategiques do: [ :s |
		s cheminsMoinsGraves do: [ :c |
			lignes add: '• ' , c reference , ' : moins grave (' , (s graviteDe: c) texte , ') que son scénario ' , s reference , ' (' , s graviteCalculee texte
				, ') ; il peut former un scénario à part, avec la gravité de ses événements redoutés.' ] ].
	^ lignes
		  ifEmpty: [ 'Contrôle : chaque chemin mène à un événement redouté, et les scénarios concordent avec le rapprochement a priori de l''activité 2c.' ]
		  ifNotEmpty: [ 'Contrôle des scénarios :' , String cr , (String cr join: lignes) ]
]

{ #category : 'private' }
EbiosRMPageScenarios class >> texteEvaluation: uneEvaluation [
	"« G3 Grave », « V4 Quasi certain (forcée : pic d'épidémie) »."

	| texte |
	uneEvaluation valeur ifNil: [ ^ '' ].
	texte := uneEvaluation valeur texte , ' ' , uneEvaluation valeur libelle.
	uneEvaluation estForcee ifFalse: [ ^ texte ].
	^ texte , ' (forcée' , ((uneEvaluation justification ifNil: [ '' ]) ifEmpty: [ '' ] ifNotEmpty: [ :j | ' : ' , j ]) , ')'
]

{ #category : 'accessing' }
EbiosRMPageScenarios >> choixGraphe [

	^ choixGraphe
]

{ #category : 'accessing' }
EbiosRMPageScenarios >> graphe [

	^ graphe
]

{ #category : 'accessing' }
EbiosRMPageScenarios >> gravite [

	^ gravite
]

{ #category : 'initialization' }
EbiosRMPageScenarios >> initializeGraphe [

	choixGraphe := self instantiate: EbiosRMSelecteur.
	choixGraphe libelle: [ :s | self class texteDeLien: s ].
	graphe := self instantiate: EbiosRMGraphePresenter.
	noteGraphe := self newLabel.
	choixGraphe whenChoixDo: [ :s | self dessinerGraphe ]
]

{ #category : 'actions' }
EbiosRMPageScenarios >> dessinerGraphe [

	| scenario |
	scenario := choixGraphe choix.
	(scenario isNil or: [ scenario chemins allSatisfy: [ :c | c evenements isEmpty ] ])
		ifTrue: [
			graphe graphe: (EbiosRMGrapheAttaque titre: '' phases: #( 'Écosystème' 'Objet de l''étude' )).
			noteGraphe label: (scenario
					 ifNil: [ 'Aucun scénario : ils s''ajoutent dans l''onglet « Scénarios ».' ]
					 ifNotNil: [ 'Ce scénario n''a pas encore d''événement : ils se saisissent dans l''onglet « Chemins d''attaque ».' ]) ]
		ifFalse: [
			graphe graphe: (EbiosRMGrapheScenario scenario: scenario) graphe.
			noteGraphe label: 'Gravité ' , (self class texteEvaluation: (scenario evaluation: #gravite)) ]
]

{ #category : 'accessing' }
EbiosRMPageScenarios >> noteGraphe [

	^ noteGraphe
]

{ #category : 'private' }
EbiosRMPageScenarios >> pageGraphe [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    vAlignCenter;
						    add: 'Scénario' expand: false;
						    add: choixGraphe width: 400;
						    add: noteGraphe;
						    yourself)
				   expand: false;
				   add: graphe;
				   yourself);
		  yourself
]

{ #category : 'actions' }
EbiosRMPageScenarios >> rafraichirDetail [
	"The severity and likelihood of the selected scenario."

	| scenario echelleV |
	scenario := scenarios tableau selectedItems ifEmpty: [ nil ] ifNotEmpty: [ :desScenarios | desScenarios first ].
	scenario ifNil: [
		titreDetail label: 'Choisissez un scénario pour voir, ou forcer, sa gravité et sa vraisemblance.'.
		gravite enabled: false.
		vraisemblance enabled: false.
		^ self ].
	echelleV := self etude echelleDe: 'vraisemblance'.
	titreDetail label: 'Scénario ' , scenario reference , ' : gravité (de ses événements redoutés) et vraisemblance (selon le couple, sans atelier 4)'.
	gravite enabled: true.
	vraisemblance enabled: true.
	gravite element: scenario.
	vraisemblance element: scenario.
	gravite nom: #gravite choix: [ (self etude echelleDe: 'gravite') niveaux ].
	vraisemblance nom: #vraisemblance choix: [ echelleV ifNil: [ #(  ) ] ifNotNil: [ echelleV niveaux ] ]
]

{ #category : 'actions' }
EbiosRMPageScenarios >> rafraichirGraphe [
	"The scenarios to choose from follow the study; the one chosen stays when it is still there."

	| choisi |
	choisi := choixGraphe choix.
	choixGraphe valeurs: self etude scenariosStrategiques.
	(self etude scenariosStrategiques identityIncludes: choisi)
		ifTrue: [ choixGraphe choix: choisi ]
		ifFalse: [ choixGraphe choix: (self etude scenariosStrategiques ifEmpty: [ nil ] ifNotEmpty: [ :tous | tous first ]) ].
	self dessinerGraphe
]

{ #category : 'accessing' }
EbiosRMPageScenarios >> vraisemblance [

	^ vraisemblance
]

{ #category : 'importing' }
EbiosRMPageScenarios >> modeleImport [
	"The scenarios, then their paths: a path needs its scenario."

	^ self importsParmi: { self modeleImportScenarios. self modeleImportChemins }
]

{ #category : 'importing' }
EbiosRMPageScenarios >> forcage: unNom de: unScenario [
	"The forced level and its justification, or nil when it is computed."

	| evaluation |
	evaluation := unScenario evaluation: unNom.
	^ evaluation estForcee ifTrue: [ evaluation forcee -> (evaluation justification ifNil: [ '' ]) ] ifFalse: [ nil ]
]

{ #category : 'importing' }
EbiosRMPageScenarios >> regleEvaluationForcee: unCode [
	"« G4 Critique (forcée : pic d'épidémie) », as the export writes it; a level without this mark is computed: nil."

	| regle |
	regle := self regleNiveau: [ (self etude echelleDe: unCode) ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ].
	^ EbiosRMRegleSaisie new
		  setAnalyse: [ :texte |
			  | debut reste |
			  debut := texte findString: '(forcée'.
			  debut = 0
				  ifTrue: [
					  regle analyser: texte.
					  nil ]
				  ifFalse: [
					  reste := (texte allButFirst: debut + '(forcée' size - 1) trimBoth.
					  (reste endsWith: ')') ifTrue: [ reste := reste allButLast ].
					  (reste beginsWith: ':') ifTrue: [ reste := reste allButFirst ].
					  (regle analyser: (texte first: debut - 1)) -> reste trimBoth ] ]
		  affichage: [ :forcage | forcage key texte , ' (forcée)' ]
		  modele: ''
		  vide: nil
]

{ #category : 'importing' }
EbiosRMPageScenarios >> modeleImportScenarios [

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des scénarios stratégiques' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Scénario' regle: EbiosRMRegleSaisie nomSansReference obligatoire lire: [ :s | EbiosRMRegleSaisie nomDe: s ] ecrire: [ :s :v | s libelle: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Objectif visé' regle: (EbiosRMRegleSaisie designation: [ etude couples ] modele: 'OV1') lire: [ :s | s couple ] ecrire: [ :s :v | s couple: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Description' regle: EbiosRMRegleSaisie texte lire: [ :s | s description ] ecrire: [ :s :v | s description: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Gravité'
			 regle: (self regleEvaluationForcee: 'gravite')
			 lire: [ :s | self forcage: #gravite de: s ]
			 ecrire: [ :s :v | v ifNotNil: [ s forcer: #gravite a: v key justification: v value ] ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Vraisemblance'
			 regle: (self regleEvaluationForcee: 'vraisemblance')
			 lire: [ :s | self forcage: #vraisemblance de: s ]
			 ecrire: [ :s :v | v ifNotNil: [ s forcer: #vraisemblance a: v key justification: v value ] ]).
	modele cle: 'Scénario'; completerCle: #( 'Objectif visé' ).
	modele ignorer: #( 'Source de risque' 'Chemins d''attaque stratégiques' 'Événements redoutés' ).
	modele noter: 'Les chemins s''importent par l''autre tableau, « Chemins d''attaque et événements ». Une gravité ou une vraisemblance n''est importée que suivie de « (forcée) ».'.
	modele existants: [ etude scenariosStrategiques ] creer: [ EbiosRMScenarioStrategique new ] ajouter: [ :s | etude ajouter: s dans: #scenariosStrategiques ].
	^ modele
]

{ #category : 'importing' }
EbiosRMPageScenarios >> modeleImportChemins [
	"A row is an event of a path (EbiosRMLigneChemin); a path is created with its first row."

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des chemins d''attaque' racine: etude.
	modele colonne: ((EbiosRMColonneImport
			  nom: 'Chemin d''attaque'
			  regle: EbiosRMRegleSaisie nomSansReference obligatoire
			  lire: [ :l | l nomChemin ]
			  ecrire: [ :l :v | l nomChemin: v ])).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Scénario'
			 regle: ((EbiosRMRegleSaisie designation: [ etude scenariosStrategiques ] modele: 'SS1') obligatoire; yourself)
			 lire: [ :l | l scenario ]
			 ecrire: [ :l :v | l scenario: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'N°' regle: (EbiosRMRegleSaisie entierDe: 1 a: 1000) lire: [ :l | l numero ] ecrire: [ :l :v | l numero: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Événement' regle: EbiosRMRegleSaisie texte lire: [ :l | l libelle ] ecrire: [ :l :v | l libelle: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Partie prenante ou événement redouté'
			 regle: (EbiosRMRegleSaisie designation: [ etude partiesPrenantes asArray , etude evenementsRedoutes asArray ] modele: 'ER1')
			 lire: [ :l | l lien ]
			 ecrire: [ :l :v | l lien: v ]).
	modele cle: 'Chemin d''attaque'; completerCle: #( 'Scénario' 'N°' ).
	modele ignorer: #( 'Nature' 'Valeur métier' ).
	modele existants: [ EbiosRMLigneChemin toutesDe: etude ] creer: [ EbiosRMLigneChemin new ] ajouter: [ :l | l ajouter ].
	^ modele
]
