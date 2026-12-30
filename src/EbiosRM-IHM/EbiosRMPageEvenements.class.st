"
I am the page of activity 1.c, « Identifier les événements redoutés et évaluer leur gravité » (EXI_M1_09 to EXI_M1_16): one filterable list of the feared events (EbiosRMListe, J21), in the order of the table of the guide (p. 27), by business asset.

Columns: the business asset, typed as its reference (« VM1 »), or nothing for an event linked to none (EXI_M1_15); the feared event; the impacts, separated by semicolons, completed from the types of the guide (« financ » gives « Impacts financiers »); the severity, a level of the scale of the study (« 3 », « G3 » or « grave »); the justification of the impacts (EXI_M1_14).

« Retenu » is a box: an event can be left out of the rest of the study, with its reason (J74); it is then in grey, and stays in the list and in the report. A check under the list names those left out without a reason, or still used further.

The severity scale is recalled above the list; it is edited on the page of the frame (1a, tab « Échelles », J22). Every change is one action of the journal. « Exporter la page… » writes the table of the guide and the scale; « Importer dans la page… » fills the list.
"
Class {
	#name : 'EbiosRMPageEvenements',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'liste',
		'echelle',
		'ajouter',
		'retirer',
		'controle'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageEvenements class >> activite [

	^ '1c'
]

{ #category : 'private' }
EbiosRMPageEvenements class >> texteDeValeur: uneValeurMetier [

	^ uneValeurMetier
		  ifNil: [ '' ]
		  ifNotNil: [ uneValeurMetier reference , ' ' , (uneValeurMetier libelle ifNil: [ '' ]) ]
]

{ #category : 'actions' }
EbiosRMPageEvenements >> ajouter [
	"Add a feared event, linked to the business asset chosen in the filter if there is one, and edit it."

	| valeur evenement colonne |
	valeur := self valeurDuFiltre.
	liste effacerFiltres.
	evenement := self etude ajouter: (EbiosRMEvenementRedoute libelle: 'Nouvel événement redouté' valeurMetier: valeur) dans: #evenementsRedoutes.
	liste tableau selectItems: { evenement }.
	colonne := liste colonnesVisibles detect: [ :each | each title = 'Événement redouté' ] ifNone: [ nil ].
	colonne ifNotNil: [ liste tableau editerNouveau: evenement colonne: colonne ]
]

{ #category : 'accessing' }
EbiosRMPageEvenements >> ajouterBouton [

	^ ajouter
]

{ #category : 'initialization' }
EbiosRMPageEvenements >> connectPresenters [

	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageEvenements >> contenusExport [
	"The table of the guide (p. 27), whole, then the severity scale (EXI_M1_16)."

	| etude gravite |
	etude := self etude.
	gravite := etude echelleDe: 'gravite'.
	^ {
		  (EbiosRMContenuTableau
			   titre: 'Événements redoutés'
			   entetes: #( 'Réf.' 'Valeur métier' 'Événement redouté' 'Impacts' 'Gravité' 'Justification des impacts' 'Retenu' 'Motif si non retenu' )
			   lignes: (etude evenementsParValeurMetier collect: [ :e |
					    {
						    e reference.
						    (e valeurMetier ifNil: [ '(aucune valeur métier)' ] ifNotNil: [ :v | self class texteDeValeur: v ]).
						    e libelle.
						    ('; ' join: e impacts).
						    (e gravite ifNotNil: [ :n | n titre ] ifNil: [ '' ]).
						    e justification.
						    (e retenu ifTrue: [ 'Oui' ] ifFalse: [ 'Non' ]).
						    e motifNonRetenu } ])).
		  (EbiosRMContenuTableau
			   titre: 'Échelle de gravité'
			   entetes: #( 'Niveau' 'Intitulé' 'Description' )
			   lignes: ((gravite ifNil: [ #(  ) ] ifNotNil: [ gravite niveaux ]) collect: [ :n | { n texte. n libelle. n description } ])) }
]

{ #category : 'layout' }
EbiosRMPageEvenements >> defaultLayout [

	| barre |
	barre := SpBoxLayout newLeftToRight spacing: 8.
	barre
		add: ajouter width: 240;
		add: retirer width: 100.
	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: barre expand: false;
		  add: echelle expand: false;
		  add: liste;
		  add: controle height: 64;
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageEvenements >> echelle [

	^ echelle
]

{ #category : 'initialization' }
EbiosRMPageEvenements >> initializePresenters [

	| niveaux |
	niveaux := [ (self etude echelleDe: 'gravite') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ].
	liste := self instantiate: EbiosRMListe.
	liste
		ajouterColonne: ((EbiosRMColonne title: 'Réf.' evaluated: [ :e | e reference ])
				 width: 50;
				 yourself);
		ajouterColonne: (self
				 colonne: 'Valeur métier'
				 texte: [ :e | self class texteDeValeur: e valeurMetier ]
				 largeur: 120
				 regle: (EbiosRMRegleSaisie reference: [ self etude valeursMetier ] modele: 'VM1, ou vide')
				 action: 'Changer la valeur métier de l''événement redouté'
				 faire: [ :e :v | e valeurMetier: v ])
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Événement redouté'
				 texte: [ :e | e libelle ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte obligatoire
				 action: 'Renommer l''événement redouté'
				 faire: [ :e :texte | e libelle: texte ]);
		ajouterColonne: ((self
				  colonne: 'Impacts'
				  texte: [ :e | '; ' join: e impacts ]
				  largeur: nil
				  regle: (EbiosRMRegleSaisie listeParmi: EbiosRMEvenementRedoute typesImpacts)
				  action: 'Changer les impacts de l''événement redouté'
				  faire: [ :e :desImpacts | e impacts: desImpacts ])
				 indication: 'Impacts financiers; Impacts juridiques…';
				 valeursFiltre: [ :e | e impacts ];
				 yourself)
		filtrable: true;
		ajouterColonne: (self
				 colorerGravite: (self
						  colonne: 'Gravité'
						  texte: [ :e | e gravite ifNil: [ '' ] ifNotNil: [ :n | n texte ] ]
						  largeur: 70
						  regle: (EbiosRMRegleSaisie niveauParmi: niveaux)
						  action: 'Évaluer la gravité de l''événement redouté'
						  faire: [ :e :n | e gravite: n ])
				 de: [ :e | e gravite ])
		filtrable: true;
		ajouterColonne: (self
				 colonne: 'Justification des impacts'
				 texte: [ :e | e justification ]
				 largeur: nil
				 regle: EbiosRMRegleSaisie texte
				 action: 'Justifier les impacts de l''événement redouté'
				 faire: [ :e :texte | e justification: texte ]);
		ajouterColonne: ((EbiosRMColonne title: 'Retenu' evaluated: [ :e | e retenu ifTrue: [ 'Oui' ] ifFalse: [ 'Non' ] ])
				 width: 75;
				 icone: [ :e | EbiosRMPageSocle iconeCase: e retenu ];
				 auClic: [ :e | self basculerRetenu: e ];
				 aussiParEspace;
				 yourself)
		filtrable: true;
		ajouterColonne: ((self
				  colonne: 'Motif si non retenu'
				  texte: [ :e | e motifNonRetenu ]
				  largeur: nil
				  regle: EbiosRMRegleSaisie texte
				  action: 'Dire pourquoi l''événement redouté n''est pas retenu'
				  faire: [ :e :texte | e motifNonRetenu: texte ])
				 modifiableSi: [ :e | e retenu not ];
				 indication: 'À justifier';
				 yourself).
	liste tableau columns do: [ :c | c title = 'Gravité' ifFalse: [ c displayColor: [ :e | e retenu ifTrue: [ nil ] ifFalse: [ Color gray ] ] ] ].
	liste cle: 'evenementsRedoutes'.
	liste whenSupprimerDo: [ :desEvenements | self retirer: desEvenements ].
	liste whenSelectionDo: [ :e | self rafraichirBoutons ].
	ajouter := self newButton
		           label: 'Ajouter un événement redouté';
		           action: [ self ajouter ];
		           yourself.
	retirer := self newButton
		           label: 'Retirer…';
		           action: [ self retirer: liste tableau selectedItems ];
		           yourself.
	echelle := self newLabel.
	controle := self newText
		            beNotEditable;
		            yourself
]

{ #category : 'accessing' }
EbiosRMPageEvenements >> liste [

	^ liste
]

{ #category : 'importing' }
EbiosRMPageEvenements >> modeleImport [

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des événements redoutés' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Événement redouté' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :e | e libelle ] ecrire: [ :e :v | e libelle: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Valeur métier'
			 regle: (EbiosRMRegleSaisie reference: [ etude valeursMetier ] modele: 'VM1')
			 lire: [ :e | e valeurMetier ]
			 ecrire: [ :e :v | e valeurMetier: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Impacts'
			 regle: (EbiosRMRegleSaisie listeParmi: EbiosRMEvenementRedoute typesImpacts)
			 lire: [ :e | e impacts ]
			 ecrire: [ :e :v | e impacts: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Gravité'
			 regle: (EbiosRMRegleSaisie niveauParmi: [ (etude echelleDe: 'gravite') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ] ])
			 lire: [ :e | e gravite ]
			 ecrire: [ :e :v | e gravite: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Justification des impacts' regle: EbiosRMRegleSaisie texte lire: [ :e | e justification ] ecrire: [ :e :v | e justification: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Retenu' regle: EbiosRMRegleSaisie ouiNon lire: [ :e | e retenu ] ecrire: [ :e :v | e retenu: v ~~ false ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Motif si non retenu'
			 regle: EbiosRMRegleSaisie texte
			 lire: [ :e | e motifNonRetenu ]
			 ecrire: [ :e :v | e retenu ifFalse: [ e motifNonRetenu: v ] ]).
	modele cle: 'Événement redouté'.
	modele ignorer: #( 'Réf.' ).
	modele existants: [ etude evenementsRedoutes ] creer: [ EbiosRMEvenementRedoute new ] ajouter: [ :e | etude ajouter: e dans: #evenementsRedoutes ].
	^ modele
]

{ #category : 'actions' }
EbiosRMPageEvenements >> rafraichir [

	| gravite |
	liste elements: self etude evenementsParValeurMetier.
	gravite := self etude echelleDe: 'gravite'.
	echelle label: (gravite
			 ifNil: [ '' ]
			 ifNotNil: [ 'Gravité : ' , (' · ' join: (gravite niveaux collect: [ :n | n texte , ' ' , n libelle ])) , ' (échelle modifiable en 1a)' ]).
	controle text: self texteControle.
	self rafraichirBoutons
]

{ #category : 'actions' }
EbiosRMPageEvenements >> rafraichirBoutons [

	retirer enabled: liste tableau selectedItems notEmpty
]

{ #category : 'private' }
EbiosRMPageEvenements >> valeurDuFiltre [
	"Answer the business asset chosen in the criterion « Valeur métier », or nil."

	| colonne texte |
	colonne := liste colonnesVisibles detect: [ :each | each title = 'Valeur métier' ] ifNone: [ ^ nil ].
	texte := (liste critereDe: colonne) choix ifNil: [ ^ nil ].
	^ self etude valeursMetier detect: [ :v | (self class texteDeValeur: v) = texte ] ifNone: [ nil ]
]

{ #category : 'actions' }
EbiosRMPageEvenements >> basculerRetenu: unEvenement [

	self
		executer: (unEvenement retenu
				 ifTrue: [ 'Ne pas retenir l''événement redouté' ]
				 ifFalse: [ 'Retenir l''événement redouté' ])
		pendant: [ unEvenement basculerRetenu ]
]

{ #category : 'accessing' }
EbiosRMPageEvenements >> controle [

	^ controle
]

{ #category : 'private' }
EbiosRMPageEvenements >> texteControle [

	| tous retenus lignes |
	tous := self etude evenementsRedoutes size.
	tous = 0 ifTrue: [ ^ '' ].
	retenus := self etude evenementsRetenus size.
	retenus = tous ifTrue: [ ^ 'Tous les événements redoutés sont retenus pour la suite. Décochez « Retenu » pour en écarter un, avec son motif.' ].
	lignes := (EbiosRMCoherenceEtude de: self etude) evenementsRedoutes.
	^ String cr join: { (retenus printString , ' événement(s) redouté(s) retenu(s) sur ' , tous printString , ' ; les autres ne comptent pas dans la suite de l''étude.') } , (lignes collect: [ :l | '• ' , l ])
]
