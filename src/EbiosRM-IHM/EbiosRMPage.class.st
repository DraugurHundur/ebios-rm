"
I am the page of one activity of the method, shown in the main window (EbiosRMFenetrePrincipale) for the open study.

A subclass answers its activity (#activite, a code of EbiosRMProcessus); each activity has its page since J53.
"
Class {
	#name : 'EbiosRMPage',
	#superclass : 'SpPresenter',
	#instVars : [
		'session',
		'code',
		'ongletsSuivis'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPage class >> activite [
	"Answer the code of my activity, or nil."

	^ nil
]

{ #category : 'instance creation' }
EbiosRMPage class >> pour: unCode session: uneSession [

	| classe |
	classe := self allSubclasses detect: [ :each | each activite = unCode ].
	^ classe on: unCode -> uneSession
]

{ #category : 'accessing' }
EbiosRMPage >> code [

	^ code
]

{ #category : 'accessing' }
EbiosRMPage >> etude [

	^ session etude
]

{ #category : 'actions' }
EbiosRMPage >> executer: unLibelle pendant: aBlock [
	"Change the study as one action of its journal."

	^ self etude journal executer: unLibelle pendant: aBlock
]

{ #category : 'accessing' }
EbiosRMPage >> session [

	^ session
]

{ #category : 'accessing - model' }
EbiosRMPage >> setModelBeforeInitialization: unePaire [
	"activity code -> session."

	code := unePaire key.
	session := unePaire value
]

{ #category : 'accessing' }
EbiosRMPage >> titre [

	^ EbiosRMProcessus libelleActivite: code
]

{ #category : 'accessing' }
EbiosRMPage >> champEnErreur [
	"Answer a field of mine holding an input that its rule refuses, or nil (J20)."

	^ self allPresenters
		  detect: [ :each | (each isKindOf: EbiosRMChampTexte) and: [ each erreur notNil ] ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
EbiosRMPage >> saisieRefusee [
	"Answer the text that a rule refuses in a field or a cell of mine, and its message: « « 31/02/2027 » (Date) : Ce jour n'existe pas… » ; or nil (decision 1 of the review of phase 2)."

	self champEnErreur ifNotNil: [ :champ |
		^ '« ' , champ text asString , ' » : ' , champ erreur ].
	self allPresenters do: [ :each |
		((each isKindOf: EbiosRMTableau) and: [ each aDesRefus ]) ifTrue: [
			| refus |
			refus := each premierRefus.
			^ '« ' , refus first , ' » (' , refus third title , ') : ' , refus second ] ].
	^ nil
]

{ #category : 'actions' }
EbiosRMPage >> liberer [
	"I am no longer shown: stop following the study, for me and my sub-presenters."

	| aVisiter |
	aVisiter := OrderedCollection with: self.
	[ aVisiter isEmpty ] whileFalse: [
		| courant |
		courant := aVisiter removeFirst.
		self etude journal oublierObservateur: courant.
		aVisiter addAll: courant presenters ]
]

{ #category : 'exporting' }
EbiosRMPage >> contenusExport [
	"The pieces of the page that « Exporter… » writes (EbiosRMContenuExport, J23); none by default."

	^ #(  )
]

{ #category : 'importing' }
EbiosRMPage >> modeleImport [
	"What « Importer dans la page… » fills (EbiosRMModeleImport, J24); nil by default."

	^ nil
]

{ #category : 'importing' }
EbiosRMPage >> raisonSansImport [
	"Answer why « Importer dans la page… » can do nothing now, when #modeleImport is nil."

	^ 'Cette page n''a rien à importer.'
]

{ #category : 'exporting' }
EbiosRMPage >> sujetExport [
	"What an export of the page is about, in its title and the name of its file: « Activité 1a – Définir le cadre de l'étude »."

	^ 'Activité ' , code , ' – ' , (EbiosRMProcessus activites at: code)
]

{ #category : 'private' }
EbiosRMPage >> clavierSuitOnglets: unNotebook [
	"When a tab is shown, a field of the hidden tab kept the keyboard: what was typed went there, unseen (J29). The keyboard goes to the first table or text of the shown tab, else to the first morph that takes it. Only when the keyboard was in the notebook: at the opening of the page it stays where the page puts it (the name of the study after Ctrl+N, W2)."

	ongletsSuivis := unNotebook.
	unNotebook whenSelectedPageChangedDo: [ :page |
		| main dansOnglets |
		main := unNotebook adapter ifNotNil: [ :a | a widget world ifNotNil: [ :w | w activeHand ] ].
		"In the notebook, or in a page it has just taken away."
		dansOnglets := main notNil and: [
			               main keyboardFocus notNil and: [ (main keyboardFocus hasOwner: unNotebook adapter widget) or: [ main keyboardFocus world isNil ] ] ].
		dansOnglets ifTrue: [
			UIManager default defer: [
				(page activePresenter ifNotNil: [ :presenter | presenter adapter ]) ifNotNil: [ :adapter |
					| morph cible |
					morph := adapter widget.
					(main keyboardFocus isNil or: [ (main keyboardFocus hasOwner: morph) not ]) ifTrue: [
						cible := morph allMorphs
							         detect: [ :each | (each isKindOf: FTTableMorph) or: [ each isKindOf: RubAbstractTextArea ] ]
							         ifNone: [ morph allMorphs detect: [ :each | each ~~ morph and: [ each takesKeyboardFocus ] ] ifNone: [ nil ] ].
						cible ifNotNil: [ cible takeKeyboardFocus ] ] ] ] ] ]
]

{ #category : 'widgets' }
EbiosRMPage >> newDropList [
	"A drop list of Spec has a text area, which keeps Ctrl+S, Ctrl+1… as the fields did before J19: the keyboard goes there when a tab of a map is shown (recette of workshop 3, J40). It hands them to the window."

	| liste |
	liste := super newDropList.
	liste whenBuiltDo: [ :annonce |
		annonce widget allMorphs do: [ :each |
			(each isKindOf: RubAbstractTextArea) ifTrue: [ EbiosRMRaccourcis relayerDans: each depuis: liste ] ] ].
	^ liste
]

{ #category : 'widgets' }
EbiosRMPage >> newText [
	"The texts of a page only show a check. Their editor kept Ctrl+Z and Ctrl+S: nothing happened after a click there, or with the mouse above when nothing has the keyboard (J74). They go to the window."

	| texte |
	texte := super newText.
	EbiosRMAnnulation brancher: self sur: texte.
	^ texte
]

{ #category : 'testing' }
EbiosRMPage >> enSaisie [
	"Asked by EbiosRMAnnulation for the read-only texts (#newText): nothing is being typed there."

	^ false
]

{ #category : 'private' }
EbiosRMPage >> retablirSaisie [

	^ false
]

{ #category : 'private' }
EbiosRMPage >> texteDeNiveau: unNiveau [

	^ unNiveau ifNil: [ '' ] ifNotNil: [ unNiveau texte , ' ' , unNiveau libelle ]
]

{ #category : 'private' }
EbiosRMPage >> colonneCote: unTitre lire: unBloc niveaux: unBlocNiveaux largeur: uneLargeur action: unLibelle faire: unBlocAction [
	"A level of a grid: « Pr3 Très élevée », typed as « 3 », « pr3 » or the start of its title."

	| colonne |
	colonne := self colonne: unTitre texte: [ :x | self texteDeNiveau: (unBloc value: x) ] largeur: uneLargeur.
	colonne
		beEditable;
		regle: (self regleNiveau: unBlocNiveaux);
		indication: 'À coter';
		onAcceptEdition: [ :x :niveau |
			niveau == (unBloc value: x) ifFalse: [ self executer: unLibelle pendant: [ unBlocAction value: x value: niveau ] ] ].
	^ colonne
]

{ #category : 'private' }
EbiosRMPage >> colonne: unTitre texte: unBloc largeur: uneLargeur [

	| colonne |
	colonne := EbiosRMColonne title: unTitre evaluated: unBloc.
	uneLargeur ifNotNil: [ colonne width: uneLargeur ].
	^ colonne
]

{ #category : 'private' }
EbiosRMPage >> colonne: unTitre texte: unBloc largeur: uneLargeur regle: uneRegle action: unLibelle faire: unBlocAction [
	"An edited column: unBlocAction receives the row and the value of uneRegle, inside an action named unLibelle, only when the text changes."

	| colonne |
	colonne := self colonne: unTitre texte: unBloc largeur: uneLargeur.
	colonne
		beEditable;
		regle: uneRegle;
		onAcceptEdition: [ :element :valeur |
			(uneRegle texteDe: valeur) = (unBloc value: element) asString ifFalse: [
					self executer: unLibelle pendant: [ unBlocAction value: element value: valeur ] ] ].
	^ colonne
]

{ #category : 'private' }
EbiosRMPage >> colorerGravite: uneColonne de: unBloc [
	"Colour the cells of uneColonne as the table of the guide (p. 27); unBloc answers the severity (EbiosRMNiveau) of a row, or nil."

	| couleur |
	couleur := [ :x | (unBloc value: x) ifNotNil: [ :n | n couleur ] ].
	uneColonne
		displayBackgroundColor: couleur;
		displayColor: [ :x | (couleur value: x) ifNotNil: [ Color black ] ].
	^ uneColonne
]

{ #category : 'actions' }
EbiosRMPage >> ajouter: unElement dans: nomAttribut liste: uneListe colonne: unTitre [
	"Add unElement to the study, show it and edit the cell of unTitre."

	uneListe effacerFiltres.
	self etude ajouter: unElement dans: nomAttribut.
	uneListe tableau selectItems: { unElement }.
	uneListe colonnesVisibles
		detect: [ :each | each title = unTitre ]
		ifFound: [ :colonne | uneListe tableau editerNouveau: unElement colonne: colonne ]
]

{ #category : 'actions' }
EbiosRMPage >> retirer: desElements [

	desElements ifEmpty: [ ^ self ].
	^ EbiosRMDemandeSuppression confirmer: (self etude suppressionDe: desElements asArray)
]

{ #category : 'exporting' }
EbiosRMPage >> listesExportees [
	"My lists (EbiosRMListe) that #contenusExport writes with the columns shown: the report of the study shows all of them (J54)."

	^ #(  )
]

{ #category : 'accessing' }
EbiosRMPage >> boutonsAjouter [
	"The buttons « Ajouter un… » now on the screen, in the order of reading. Found through the variables of the presenters: a new page has nothing to declare."

	| vus aVoir boutons |
	vus := IdentitySet new.
	boutons := OrderedCollection new.
	aVoir := OrderedCollection with: self.
	[ aVoir isEmpty ] whileFalse: [
		| presenter |
		presenter := aVoir removeFirst.
		(vus includes: presenter) ifFalse: [
			vus add: presenter.
			((presenter isKindOf: SpButtonPresenter) and: [ (presenter label ifNil: [ '' ]) asString beginsWith: 'Ajouter un' ]) ifTrue: [ boutons add: presenter ].
			(presenter class name beginsWith: 'EbiosRM') ifTrue: [
				presenter class allInstVarNames do: [ :nom |
					| valeur |
					valeur := presenter instVarNamed: nom.
					((valeur isKindOf: SpAbstractPresenter) and: [ valeur ~~ presenter owner ]) ifTrue: [ aVoir add: valeur ] ] ] ] ].
	^ ((boutons select: [ :b | b adapter notNil and: [ b adapter widget world notNil ] ]) asSortedCollection: [ :a :b |
		   | pa pb |
		   pa := a adapter widget bounds origin.
		   pb := b adapter widget bounds origin.
		   pa y = pb y ifTrue: [ pa x <= pb x ] ifFalse: [ pa y < pb y ] ]) asArray
]

{ #category : 'private' }
EbiosRMPage >> regleNiveau: unBlocNiveaux [
	"A level typed as it is shown (« V2 Vraisemblable », « (forcée) » or not), as its number, its code or the start of its title."

	^ EbiosRMRegleSaisie new
		  setAnalyse: [ :texte |
			  | niveaux mots |
			  niveaux := unBlocNiveaux value.
			  mots := (texte copyReplaceAll: '(forcée)' with: '') trimBoth.
			  niveaux detect: [ :n | (EbiosRMCleTexte de: (self texteDeNiveau: n)) = (EbiosRMCleTexte de: mots) ] ifNone: [ (EbiosRMRegleSaisie niveauParmi: [ niveaux ]) analyser: mots ] ]
		  affichage: [ :n | self texteDeNiveau: n ]
		  modele: ''
		  vide: nil;
		  propositions: [ unBlocNiveaux value collect: [ :n | (self texteDeNiveau: n) -> n texte ] ];
		  yourself
]

{ #category : 'private' }
EbiosRMPage >> avecBaseChoisie: unBloc [
	"Evaluate unBloc with the knowledge base of the new studies (page « Options »), or say why its file cannot be used."

	| base |
	base := [ EbiosRMBaseConnaissances choisie ]
		        on: EbiosRMFichierIllisible
		        do: [ :e | ^ EbiosRMMessage afficher: e messageText titre: 'Base de connaissances' ].
	^ unBloc value: base
]

{ #category : 'private' }
EbiosRMPage >> direAjoutsDe: uneBase nombre: unNombre [

	^ EbiosRMMessage
		  afficher: (unNombre = 0
				   ifTrue: [ 'Tout ce que contient « ' , uneBase nom , ' » est déjà dans l''étude : rien à ajouter.' ]
				   ifFalse: [
					   unNombre printString , (unNombre > 1 ifTrue: [ ' éléments ajoutés ou complétés' ] ifFalse: [ ' élément ajouté ou complété' ]) , ' depuis « ' , uneBase nom
					   , ' ». Ceux qui portaient déjà le même nom sont gardés ; une action sans techniques ATT&CK a pu recevoir celles de la base.' ])
		  titre: 'Ajouter une base'
]

{ #category : 'accessing' }
EbiosRMPage >> ongletAffiche [
	"The title of the tab shown, or nil without tabs: the export proposes its table first (W4)."

	^ ongletsSuivis ifNotNil: [ :onglets | onglets selectedPage ifNotNil: [ :page | page title ] ]
]

{ #category : 'importing' }
EbiosRMPage >> importsParmi: desModeles [
	"What « Importer dans la page… » fills when the page has several tables: the columns of the file choose (J67)."

	^ EbiosRMModelesImport titre: 'Importer dans l''activité ' , code modeles: desModeles
]

{ #category : 'importing' }
EbiosRMPage >> modeleImportCouples: unTitre [
	"The couples of the study, found by their references (« SR1 / OV1 »), to complete them; the names are checked."

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: unTitre racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Couple' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :c | c designationCourte ] ecrire: [ :c :v |  ]).
	modele colonne: (EbiosRMColonneImport verification: 'Source de risque' lire: [ :c | EbiosRMPageSources texteDeSource: c source ]).
	modele colonne: (EbiosRMColonneImport verification: 'Objectif visé' lire: [ :c | c libelle ]).
	modele cle: 'Couple'.
	modele existants: [ etude couples ] creer: [ nil ] ajouter: [ :c |  ].
	modele sansCreation: 'Ce couple n''est pas dans l''étude : les couples SR/OV s''importent dans l''activité 2a.'.
	^ modele
]

{ #category : 'importing' }
EbiosRMPage >> modeleImportReponse [
	"What the answer of a robot completes (J71), whatever the tab shown."

	^ self modeleImport
]

{ #category : 'exporting' }
EbiosRMPage >> contenusExportMarques [
	"#contenusExport, where what a robot proposed and the user has not validated yet is marked, then listed (J71)."

	| contenus aValider references |
	contenus := self contenusExport.
	self etude propositions ifEmpty: [ ^ contenus ].
	references := (self etude propositions collect: [ :p | p element ]) select: [ :e | (e respondsTo: #reference) and: [ e reference notNil ] ] thenCollect: [ :e | e reference ].
	contenus do: [ :c | (c isKindOf: EbiosRMContenuTableau) ifTrue: [ c aValider: references ] ].
	aValider := self etude propositionsDe: code.
	(contenus isEmpty or: [ aValider isEmpty ]) ifTrue: [ ^ contenus ].
	^ contenus asArray , { (EbiosRMContenuTableau
		   titre: 'Propositions à valider (' , code , ')'
		   entetes: #( 'Proposé par un robot, pas encore validé' )
		   lignes: (aValider collect: [ :p | { p element designation } ])) }
]

{ #category : 'actions' }
EbiosRMPage >> terminerSaisie [
	"Take what is being typed in a field or a cell of mine; what a rule refuses stays, framed in red."

	self allPresenters do: [ :each |
		((each isKindOf: EbiosRMTableau) or: [ each isKindOf: EbiosRMChampTexte ]) ifTrue: [ each terminerSaisie ] ]
]

{ #category : 'actions' }
EbiosRMPage >> montrerElement: unElement [
	"Select the row of unElement in the first table that shows it, in the tab shown, else in another. Answer whether there is one."

	| depart |
	ongletsSuivis ifNil: [ ^ self montrerElement: unElement dans: self ].
	depart := ongletsSuivis selectedPage.
	({ depart } , (ongletsSuivis pages reject: [ :each | each == depart ])) do: [ :onglet |
		onglet ifNotNil: [
			ongletsSuivis selectedPage == onglet ifFalse: [ ongletsSuivis selectPage: onglet ].
			(onglet activePresenter ifNotNil: [ :presenter | self montrerElement: unElement dans: presenter ]) == true ifTrue: [ ^ true ] ] ].
	depart ifNotNil: [ ongletsSuivis selectPage: depart ].
	^ self montrerElement: unElement dans: self
]

{ #category : 'private' }
EbiosRMPage >> montrerElement: unElement dans: unPresenter [

	({ unPresenter } , unPresenter allPresenters asArray) do: [ :each |
		((each isKindOf: EbiosRMTableau) and: [ each items includes: unElement ]) ifTrue: [
			each
				choisirLigne: unElement;
				montrer: unElement.
			^ true ] ].
	^ false
]
