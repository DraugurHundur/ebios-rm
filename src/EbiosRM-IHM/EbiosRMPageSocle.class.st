"
I am the page of activity 1.d, « Déterminer le socle de sécurité » (EXI_M1_17 to EXI_M1_23): one table of the security baselines (EbiosRMReferentiel), each followed by its requirements (EbiosRMExigence).

- the triangle of a baseline shows or hides its requirements with one click (EXI_M1_19); « Tout déplier » and « Tout replier » do it for all;
- the check box of a requirement says whether it is met; the one of a baseline ticks or unticks all its requirements, and is half ticked when only some are met (EXI_M1_18). The space bar does the same on the selected rows;
- the state of application of a baseline is computed from its requirements and shown in the colour of the guide (green, orange, red, EXI_M1_20); the user may choose another one in the cell, and empty it to follow the computation again (EXI_M1_22);
- « Commentaire ou justification »: of the gap, for a requirement (EXI_M1_21); of the state, for a baseline;
- « Écarts seulement » keeps the requirements not met, the « écarts » of the guide, and their baselines (EXI_M1_23, optional).

« Exporter la page… » writes the table of the guide (p. 28-29: one row per gap), then the requirements. « Importer dans la page… » fills the selected baseline with requirements (EXI_M1_17, optional).
"
Class {
	#name : 'EbiosRMPageSocle',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'tableau',
		'replies',
		'nonRespectees',
		'resume',
		'ajouterReferentiel',
		'ajouterExigence',
		'retirer',
		'deplier',
		'replier'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageSocle class >> activite [

	^ '1d'
]

{ #category : 'private' }
EbiosRMPageSocle class >> iconeCase: unEtat [
	"unEtat: true, false or #partiel."

	^ Smalltalk ui icons iconNamed: (unEtat = #partiel
			   ifTrue: [ #partialCheckedBox ]
			   ifFalse: [
				   unEtat
					   ifTrue: [ #checkedBox ]
					   ifFalse: [ #uncheckedBox ] ])
]

{ #category : 'private' }
EbiosRMPageSocle class >> nombre: unNombre de: unNom [
	"« 1 écart », « 3 écarts », « 0 écart »."

	^ unNombre printString , ' ' , unNom , (unNombre > 1
		   ifTrue: [ 's' ]
		   ifFalse: [ '' ])
]

{ #category : 'private' }
EbiosRMPageSocle class >> texteEtat: unReferentiel [
	"The state for an export: « Appliqué avec restrictions (choisi) » when the user chose it."

	^ (unReferentiel etat ifNil: [ '' ]) , (unReferentiel estForce
		   ifTrue: [ ' (choisi)' ]
		   ifFalse: [ '' ])
]

{ #category : 'actions' }
EbiosRMPageSocle >> ajouterExigence [
	"Add a requirement to the baseline of the selection, show it and edit its title."

	| referentiel exigence |
	referentiel := self referentielSelectionne ifNil: [ ^ nil ].
	exigence := referentiel ajouterExigence: 'Nouvelle exigence'.
	replies remove: referentiel ifAbsent: [  ].
	nonRespectees state: false.
	self rafraichir.
	self editer: exigence titre: 'Référentiel / exigence'.
	^ exigence
]

{ #category : 'accessing' }
EbiosRMPageSocle >> ajouterExigenceBouton [

	^ ajouterExigence
]

{ #category : 'actions' }
EbiosRMPageSocle >> ajouterReferentiel [

	| referentiel |
	nonRespectees state: false.
	referentiel := self etude ajouter: (EbiosRMReferentiel libelle: 'Nouveau référentiel' type: '') dans: #referentiels.
	self editer: referentiel titre: 'Référentiel / exigence'.
	^ referentiel
]

{ #category : 'accessing' }
EbiosRMPageSocle >> ajouterReferentielBouton [

	^ ajouterReferentiel
]

{ #category : 'actions' }
EbiosRMPageSocle >> basculerReplie: unReferentiel [
	"Show or hide the requirements of unReferentiel (EXI_M1_19). Not an action of the study."

	(replies includes: unReferentiel)
		ifTrue: [ replies remove: unReferentiel ]
		ifFalse: [ replies add: unReferentiel ].
	self rafraichir
]

{ #category : 'actions' }
EbiosRMPageSocle >> cocher: uneLigne [
	"The check box of a row (EXI_M1_18)."

	(uneLigne isKindOf: EbiosRMReferentiel)
		ifTrue: [ uneLigne exigences ifNotEmpty: [ uneLigne cocherTout ] ]
		ifFalse: [ uneLigne basculer ]
]

{ #category : 'private' }
EbiosRMPageSocle >> colonne: unTitre texte: unBloc largeur: uneLargeur si: unTest regle: uneRegle action: unLibelle faire: unBlocAction [
	"A column edited on the rows for which unTest answers true; unBlocAction receives the row and the value of uneRegle, inside an action named unLibelle, only when the text changes."

	| colonne |
	colonne := self colonne: unTitre texte: unBloc largeur: uneLargeur.
	colonne
		beEditable;
		modifiableSi: unTest;
		regle: uneRegle;
		onAcceptEdition: [ :element :valeur |
			(uneRegle texteDe: valeur) = (unBloc value: element) asString ifFalse: [
					self executer: unLibelle pendant: [ unBlocAction value: element value: valeur ] ] ].
	^ colonne
]

{ #category : 'initialization' }
EbiosRMPageSocle >> connectPresenters [

	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	tableau whenSelectionChangedDo: [ self rafraichirBoutons ].
	tableau whenSupprimerDo: [ :desLignes | self retirer: desLignes ].
	nonRespectees whenChangedDo: [ self rafraichir ].
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageSocle >> contenusExport [
	"The table of the guide (p. 28-29), one row per gap, then the requirements (EXI_M1_23); with the filter on, only those not met."

	| guide detail exigences |
	guide := EbiosRMContenuTableau
		         titre: 'Socle de sécurité'
		         entetes: #( 'Type de référentiel' 'Nom du référentiel' 'État d''application' 'Écarts' 'Justification des écarts' )
		         lignes: (Array streamContents: [ :flux |
				          self etude referentiels do: [ :r |
					          r nonRespectees
						          ifEmpty: [ flux nextPut: { r type. r libelle. self class texteEtat: r. ''. r justification } ]
						          ifNotEmpty: [ :ecarts | ecarts do: [ :e | flux nextPut: { r type. r libelle. self class texteEtat: r. e libelle. e justification } ] ] ] ]).
	exigences := self etude referentiels flatCollect: [ :r |
		             nonRespectees state
			             ifTrue: [ r nonRespectees ]
			             ifFalse: [ r exigences ] ].
	detail := EbiosRMContenuTableau
		          titre: 'Exigences des référentiels'
		          entetes: #( 'Référentiel' 'Exigence' 'Appliquée' 'Commentaire ou justification' )
		          lignes: (exigences collect: [ :e |
				           { e referentiel libelle. e libelle. (e respectee ifTrue: [ 'oui' ] ifFalse: [ 'non' ]). e justification } ]).
	nonRespectees state ifTrue: [ detail note: 'Exigences non respectées seulement – ' , (self class nombre: exigences size de: 'exigence') ].
	^ { guide. detail enAnnexe }
]

{ #category : 'layout' }
EbiosRMPageSocle >> defaultLayout [

	| boutons affichage |
	boutons := SpBoxLayout newLeftToRight
		           spacing: 8;
		           vAlignCenter;
		           yourself.
	boutons
		add: ajouterReferentiel width: 170;
		add: ajouterExigence width: 160;
		add: retirer width: 90;
		add: resume.
	affichage := SpBoxLayout newLeftToRight
		             spacing: 8;
		             vAlignCenter;
		             yourself.
	affichage
		add: deplier width: 100;
		add: replier width: 100;
		add: nonRespectees.
	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: boutons expand: false;
		  add: affichage expand: false;
		  add: tableau;
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageSocle >> deplierBouton [

	^ deplier
]

{ #category : 'private' }
EbiosRMPageSocle >> editer: uneLigne titre: unTitre [

	self rafraichir.
	"The table allows several rows to be chosen: selectItem: would add the new row to those chosen before, and the space bar act on all of them (J29)."
	tableau selectItems: { uneLigne }.
	tableau columns detect: [ :each | each title = unTitre ] ifFound: [ :colonne | tableau editerNouveau: uneLigne colonne: colonne ]
]

{ #category : 'initialization' }
EbiosRMPageSocle >> initializePresenters [

	| estReferentiel estExigence |
	replies := IdentitySet new.
	estReferentiel := [ :x | x isKindOf: EbiosRMReferentiel ].
	estExigence := [ :x | x isKindOf: EbiosRMExigence ].
	tableau := self instantiate: EbiosRMTableau.
	tableau beMultipleSelection.
	tableau
		addColumn: ((self colonne: '' texte: [ :x | '' ] largeur: 22)
				 icone: [ :x |
					 ((estReferentiel value: x) and: [ x exigences notEmpty ]) ifTrue: [
							 (replies includes: x)
								 ifTrue: [ Smalltalk ui theme treeUnexpandedForm ]
								 ifFalse: [ Smalltalk ui theme treeExpandedForm ] ] ];
				 auClic: [ :x | (estReferentiel value: x) ifTrue: [ self basculerReplie: x ] ];
				 yourself);
		addColumn: ((self colonne: 'Appliqué' texte: [ :x | '' ] largeur: 62)
				 icone: [ :x | self iconeCaseDe: x ];
				 auClic: [ :x | self cocher: x ];
				 aussiParEspace;
				 yourself);
		addColumn: (self colonne: 'Réf.' texte: [ :x | (estReferentiel value: x) ifTrue: [ x reference ] ifFalse: [ '' ] ] largeur: 40);
		addColumn: (self
				 colonne: 'Type'
				 texte: [ :x | (estReferentiel value: x) ifTrue: [ x type ] ifFalse: [ '' ] ]
				 largeur: nil
				 si: estReferentiel
				 regle: (EbiosRMRegleSaisie texteParmi: EbiosRMReferentiel types)
				 action: 'Changer le type du référentiel'
				 faire: [ :r :texte | r type: texte ]);
		addColumn: ((self
				  colonne: 'Référentiel / exigence'
				  texte: [ :x | x libelle ]
				  largeur: nil
				  si: [ :x | true ]
				  regle: EbiosRMRegleSaisie texte obligatoire
				  action: 'Renommer'
				  faire: [ :x :texte | x libelle: texte ])
				 displayBold: estReferentiel;
				 yourself);
		addColumn: ((self
				  colonne: 'État d''application'
				  texte: [ :x | (estReferentiel value: x) ifTrue: [ x etat ifNil: [ '' ] ] ifFalse: [ '' ] ]
				  largeur: 150
				  si: estReferentiel
				  regle: (EbiosRMRegleSaisie parmi: EbiosRMReferentiel etats)
				  action: 'Choisir l''état d''application du référentiel'
				  faire: [ :r :etat | r etatForce: (etat = r etatCalcule ifTrue: [ nil ] ifFalse: [ etat ]) ])
				 indication: 'Choisir un état';
				 displayBackgroundColor: [ :x | (estReferentiel value: x) ifTrue: [ EbiosRMReferentiel couleurDe: x etat ] ifFalse: [ nil ] ];
				 displayColor: [ :x | ((estReferentiel value: x) and: [ x etat notNil ]) ifTrue: [ Color black ] ifFalse: [ nil ] ];
				 displayBold: [ :x | (estReferentiel value: x) and: [ x estForce ] ];
				 yourself);
		addColumn: (self
				 colonne: 'Commentaire ou justification'
				 texte: [ :x | x justification ]
				 largeur: nil
				 si: [ :x | true ]
				 regle: EbiosRMRegleSaisie texte
				 action: 'Justifier'
				 faire: [ :x :texte | x justification: texte ]).
	tableau columns do: [ :each | each sansTri ].
	nonRespectees := self newCheckBox label: 'Écarts seulement'; help: 'Seulement les exigences non respectées, et leurs référentiels'; yourself.
	resume := self newLabel.
	ajouterReferentiel := self newButton
		                      label: 'Ajouter un référentiel';
		                      action: [ self ajouterReferentiel ];
		                      yourself.
	ajouterExigence := self newButton
		                   label: 'Ajouter une exigence';
		                   action: [ self ajouterExigence ];
		                   yourself.
	retirer := self newButton
		           label: 'Retirer…';
		           action: [ self retirer: tableau selectedItems ];
		           yourself.
	deplier := self newButton
		           label: 'Tout déplier';
		           action: [ self toutDeplier ];
		           yourself.
	replier := self newButton
		           label: 'Tout replier';
		           action: [ self toutReplier ];
		           yourself
]

{ #category : 'private' }
EbiosRMPageSocle >> iconeCaseDe: uneLigne [

	(uneLigne isKindOf: EbiosRMExigence) ifTrue: [ ^ self class iconeCase: uneLigne respectee ].
	uneLigne exigences ifEmpty: [ ^ nil ].
	uneLigne toutRespecte ifTrue: [ ^ self class iconeCase: true ].
	uneLigne nonRespectees size = uneLigne exigences size ifTrue: [ ^ self class iconeCase: false ].
	^ self class iconeCase: #partiel
]

{ #category : 'accessing' }
EbiosRMPageSocle >> lignes [
	"Each baseline, followed by its requirements unless it is folded; with the filter, only the requirements not met, and their baselines."

	^ Array streamContents: [ :flux |
		  self etude referentiels do: [ :r |
			  | exigences |
			  exigences := nonRespectees state
				               ifTrue: [ r nonRespectees ]
				               ifFalse: [ r exigences ].
			  (nonRespectees state and: [ exigences isEmpty ]) ifFalse: [
				  flux nextPut: r.
				  (replies includes: r) ifFalse: [ flux nextPutAll: exigences ] ] ] ]
]

{ #category : 'importing' }
EbiosRMPageSocle >> modeleImport [
	"Requirements, into the baseline of the selection (EXI_M1_17)."

	| referentiel modele |
	referentiel := self referentielSelectionne ifNil: [ ^ nil ].
	modele := EbiosRMModeleImport titre: 'Importer des exigences dans le référentiel « ' , referentiel libelle , ' »' racine: self etude.
	modele colonne: (EbiosRMColonneImport nom: 'Exigence' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :e | e libelle ] ecrire: [ :e :v | e libelle: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Appliquée' regle: EbiosRMRegleSaisie ouiNon lire: [ :e | e respectee ] ecrire: [ :e :v | e respectee: v ]).
	modele colonne: (EbiosRMColonneImport
			 nom: 'Commentaire ou justification'
			 regle: EbiosRMRegleSaisie texte
			 lire: [ :e | e justification ]
			 ecrire: [ :e :v | e justification: v ]).
	modele cle: 'Exigence'.
	modele ignorer: #( 'Référentiel' ).
	modele
		existants: [ referentiel exigences ]
		creer: [ EbiosRMExigence new setReferentiel: referentiel; yourself ]
		ajouter: [ :e | referentiel ajouter: e dans: #exigences ].
	^ modele
]

{ #category : 'accessing' }
EbiosRMPageSocle >> nonRespectees [

	^ nonRespectees
]

{ #category : 'actions' }
EbiosRMPageSocle >> rafraichir [

	| choisis referentiels exigences |
	choisis := tableau selectedItems.
	tableau items: self lignes.
	choisis := choisis select: [ :each | tableau items identityIncludes: each ].
	choisis ifNotEmpty: [ tableau selectItems: choisis ].
	referentiels := self etude referentiels.
	exigences := referentiels flatCollect: [ :r | r exigences ].
	resume label: (self class nombre: exigences size de: 'exigence') , ' · ' , (self class nombre: (exigences reject: [ :e | e respectee ]) size de: 'écart').
	resume help: (self class nombre: referentiels size de: 'référentiel').
	self rafraichirBoutons
]

{ #category : 'actions' }
EbiosRMPageSocle >> rafraichirBoutons [

	retirer enabled: tableau selectedItems notEmpty.
	ajouterExigence enabled: self referentielSelectionne notNil
]

{ #category : 'importing' }
EbiosRMPageSocle >> raisonSansImport [

	^ 'Sélectionnez d''abord le référentiel, ou l''une de ses exigences : l''import y ajoute des exigences. Pour un nouveau référentiel, ajoutez-le et nommez-le, puis importez.'
]

{ #category : 'accessing' }
EbiosRMPageSocle >> referentielSelectionne [
	"Answer the baseline of the selection: the baseline selected, or the one of the requirement selected."

	| ligne |
	ligne := tableau selectedItems ifEmpty: [ ^ nil ] ifNotEmpty: [ :choisis | choisis first ].
	^ (ligne isKindOf: EbiosRMReferentiel)
		  ifTrue: [ ligne ]
		  ifFalse: [ ligne referentiel ]
]

{ #category : 'accessing' }
EbiosRMPageSocle >> replierBouton [

	^ replier
]

{ #category : 'accessing' }
EbiosRMPageSocle >> resume [

	^ resume
]

{ #category : 'accessing' }
EbiosRMPageSocle >> tableau [

	^ tableau
]

{ #category : 'actions' }
EbiosRMPageSocle >> toutDeplier [

	replies removeAll.
	self rafraichir
]

{ #category : 'actions' }
EbiosRMPageSocle >> toutReplier [

	replies addAll: self etude referentiels.
	self rafraichir
]

{ #category : 'importing' }
EbiosRMPageSocle >> modeleImportReponse [
	"The only baseline needs no selection."

	(self referentielSelectionne isNil and: [ self etude referentiels size = 1 ]) ifTrue: [ tableau selectItems: self etude referentiels ].
	^ self modeleImport
]
