"
I am the page of the options (J58), in three parts, because they do not go to the same place:
- of the study, written in its file: how the risks are cut, the method of the likelihood and its computation. Also changed in the activities 5a and 4b; each change can be undone;
- of this study on this computer (EbiosRMPreferences): the folder of its backup. A path means nothing elsewhere, and would tell the readers of the study about the computer;
- of this computer: the interval between two backups, the display, the knowledge base of the new studies.

« Ajouter une base… » merges the lists of a knowledge base (EbiosRMBaseConnaissances) into the study; « Écrire une base… » writes one from the study (J72).
"
Class {
	#name : 'EbiosRMPageOptions',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'decoupage',
		'methode',
		'algorithme',
		'dossier',
		'choisirDossier',
		'dossierEtude',
		'noteCopie',
		'intervalle',
		'affichage',
		'ajouterBase',
		'ecrireBase',
		'base',
		'choisirBase',
		'baseFournie'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageOptions class >> activite [

	^ 'options'
]

{ #category : 'accessing' }
EbiosRMPageOptions class >> affichages [

	^ {
		  (false -> 'Net (recommandé)').
		  (true -> 'Rapide (texte moins net à 125 % ou 150 %)') }
]

{ #category : 'accessing' }
EbiosRMPageOptions class >> intervalles [

	^ {
		  (15 -> '15 secondes').
		  (30 -> '30 secondes').
		  (60 -> '1 minute').
		  (120 -> '2 minutes').
		  (300 -> '5 minutes').
		  (600 -> '10 minutes') }
]

{ #category : 'accessing' }
EbiosRMPageOptions >> affichage [

	^ affichage
]

{ #category : 'accessing' }
EbiosRMPageOptions >> algorithme [

	^ algorithme
]

{ #category : 'actions' }
EbiosRMPageOptions >> changerDossier: unDossier [
	"nil: the folder of the study."

	[ session dossierCopie: unDossier ]
		on: EbiosRMEcritureImpossible
		do: [ :e | EbiosRMMessage afficher: e messageText titre: 'Copie de secours' ].
	self rafraichir
]

{ #category : 'actions' }
EbiosRMPageOptions >> choisirDossier [

	^ EbiosRMChoixFichier dossier: session dossierCopie titre: 'Dossier de la copie de secours' puis: [ :choisi | self changerDossier: choisi ]
]

{ #category : 'initialization' }
EbiosRMPageOptions >> connectPresenters [

	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'accessing' }
EbiosRMPageOptions >> decoupage [

	^ decoupage
]

{ #category : 'layout' }
EbiosRMPageOptions >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 3;
		  spacing: 8;
		  add: (self sousTitre: self titre) expand: false;
		  add: (self sousTitre: 'Cette étude – enregistré dans son fichier') expand: false;
		  add: (self ligne: 'Risques à ajouter (5a)' avec: decoupage) expand: false;
		  add: (self ligne: 'Évaluation de la vraisemblance (4b)' avec: methode) expand: false;
		  add: (self ligne: 'Calcul de la méthode avancée (4b)' avec: algorithme) expand: false;
		  add: (self ligne: 'Listes : catégories, actions, aides' avec: (SpBoxLayout newLeftToRight spacing: 8; add: ajouterBase; add: ecrireBase; yourself)) expand: false;
		  add: (self sousTitre: 'Cette étude, sur ce poste – jamais écrit dans l''étude') expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   vAlignCenter;
				   add: 'Copie de secours' width: 230;
				   add: dossier;
				   yourself) expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   add: '' width: 230;
				   add: choisirDossier width: 190;
				   add: dossierEtude width: 190;
				   yourself) expand: false;
		  add: noteCopie height: 66;
		  add: (self sousTitre: 'Ce poste – pour toutes les études') expand: false;
		  add: (self ligne: 'Une copie de secours toutes les' avec: intervalle) expand: false;
		  add: (self ligne: 'Affichage' avec: affichage) expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   vAlignCenter;
				   add: 'Base des nouvelles études' width: 230;
				   add: base;
				   yourself) expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   add: '' width: 230;
				   add: choisirBase width: 190;
				   add: baseFournie width: 190;
				   yourself) expand: false;
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageOptions >> dossier [

	^ dossier
]

{ #category : 'accessing' }
EbiosRMPageOptions >> dossierEtude [

	^ dossierEtude
]

{ #category : 'initialization' }
EbiosRMPageOptions >> initializePresenters [

	decoupage := self selecteur: EbiosRMEtude decoupagesRisques faire: [ :code | self etude changerDecoupageRisques: code ].
	methode := self selecteur: EbiosRMEtude methodesVraisemblance faire: [ :code | self etude changerMethodeVraisemblance: code ].
	algorithme := self selecteur: EbiosRMEtude algorithmesVraisemblance faire: [ :code | self etude changerAlgorithmeVraisemblance: code ].
	dossier := self newLabel.
	choisirDossier := self newButton
		                  label: 'Choisir un dossier…';
		                  action: [ self choisirDossier ];
		                  yourself.
	dossierEtude := self newButton
		                label: 'Dossier de l''étude';
		                help: 'Remet la copie de secours à côté de l''étude';
		                action: [ self changerDossier: nil ];
		                yourself.
	noteCopie := self newText
		             beNotEditable;
		             beWrapWord;
		             yourself.
	EbiosRMMenuChamp installerSur: noteCopie.
	intervalle := self selecteur: self class intervalles faire: [ :secondes |
		              EbiosRMPreferences courantes sauvegardeAuto: secondes.
		              session demarrerSauvegardeAuto: secondes ].
	affichage := self selecteur: self class affichages faire: [ :rapide |
		             EbiosRMPreferences courantes affichageRapide: rapide.
		             EbiosRMRendu rapide: rapide ].
	ajouterBase := self newButton
		               label: 'Ajouter une base…';
		               help: 'Ajoute à l''étude les éléments d''un fichier de base (JSON) qui manquent, par leur nom. Les critères et les grilles de l''étude ne changent pas.';
		               action: [ self ajouterBase ];
		               yourself.
	ecrireBase := self newButton
		              label: 'Écrire une base…';
		              help: 'Écrit les listes, les critères et les grilles de l''étude dans un fichier de base (JSON), pour d''autres études';
		              action: [ self ecrireBase ];
		              yourself.
	base := self newLabel.
	choisirBase := self newButton
		               label: 'Choisir une base…';
		               help: 'Un fichier de base (JSON) : il sert aux nouvelles études, et à « Compléter la base » en 4a et 4b.';
		               action: [ self choisirBase ];
		               yourself.
	baseFournie := self newButton
		               label: 'Base fournie';
		               action: [ self changerBase: nil ];
		               yourself
]

{ #category : 'accessing' }
EbiosRMPageOptions >> intervalle [

	^ intervalle
]

{ #category : 'layout' }
EbiosRMPageOptions >> ligne: unTexte avec: unPresenter [

	^ SpBoxLayout newLeftToRight
		  spacing: 8;
		  vAlignCenter;
		  add: unTexte width: 230;
		  add: unPresenter width: 400;
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageOptions >> methode [

	^ methode
]

{ #category : 'accessing' }
EbiosRMPageOptions >> noteCopie [

	^ noteCopie
]

{ #category : 'actions' }
EbiosRMPageOptions >> rafraichir [

	| preferences secondes |
	preferences := EbiosRMPreferences courantes.
	self montrer: self etude decoupageRisques dans: decoupage parmi: EbiosRMEtude decoupagesRisques.
	self montrer: self etude methodeVraisemblance dans: methode parmi: EbiosRMEtude methodesVraisemblance.
	self montrer: self etude algorithmeVraisemblance dans: algorithme parmi: EbiosRMEtude algorithmesVraisemblance.
	algorithme enabled: self etude methodeVraisemblance = 'avancee'.
	self rafraichirCopie.
	secondes := preferences sauvegardeAuto.
	self montrer: secondes dans: intervalle parmi: self class intervalles.
	self montrer: preferences affichageRapide dans: affichage parmi: self class affichages.
	base label: (preferences baseConnaissances ifNil: [ 'Fournie avec l''application' ] ifNotNil: [ :fichier | fichier fullName ]).
	baseFournie enabled: preferences baseConnaissances notNil
]

{ #category : 'private' }
EbiosRMPageOptions >> montrer: unCode dans: unSelecteur parmi: desPaires [
	"A value set by hand in the preferences is in no list: show nothing chosen."

	unSelecteur choix: (desPaires detect: [ :paire | paire key = unCode ] ifNone: [ nil ])
]

{ #category : 'initialization' }
EbiosRMPageOptions >> selecteur: desPaires faire: unBloc [

	^ (self instantiate: EbiosRMSelecteur)
		  libelle: [ :paire | paire value ];
		  valeursOrdonnees: desPaires;
		  whenChoixDo: [ :paire | paire ifNotNil: [ unBloc value: paire key ] ];
		  yourself
]

{ #category : 'layout' }
EbiosRMPageOptions >> sousTitre: unTexte [

	^ self newLabel
		  label: unTexte;
		  displayBold: [ :x | true ];
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageOptions >> titre [

	^ 'Options'
]

{ #category : 'actions' }
EbiosRMPageOptions >> rafraichirCopie [
	"Apart from the rest: also called after a saving or a backup, while something may be typed in a field."

	| prevu |
	prevu := session dossierCopie.
	dossier label: (prevu ifNil: [ 'Aucune : l''étude n''a pas encore de fichier' ] ifNotNil: [ prevu fullName ]).
	dossier help: (prevu ifNotNil: [ prevu fullName ]).
	choisirDossier enabled: prevu notNil.
	dossierEtude enabled: (prevu notNil and: [ prevu ~= session fichier parent ]).
	noteCopie text: (prevu
			 ifNil: [ 'Enregistrez l''étude (Ctrl+S) : la copie de secours commencera, à côté d''elle.' ]
			 ifNotNil: [
				 'La copie contient toute l''étude, sans chiffrement : choisissez un dossier aussi protégé que celui de l''étude. Si l''écriture y échoue, aucune copie n''est faite ailleurs, et le bas de la fenêtre le dit en rouge. La copie disparaît à l''enregistrement et à la fermeture.' ])
]

{ #category : 'actions' }
EbiosRMPageOptions >> ajouterBase [

	^ self demanderBase: 'Ajouter une base à l''étude' puis: [ :lue :fichier |
		  | ajoutes |
		  ajoutes := 0.
		  self executer: 'Ajouter la base « ' , lue nom , ' »' pendant: [ ajoutes := self etude ajouterBase: lue ].
		  self direAjoutsDe: lue nombre: ajoutes ]
]

{ #category : 'accessing' }
EbiosRMPageOptions >> base [

	^ base
]

{ #category : 'actions' }
EbiosRMPageOptions >> changerBase: unFichier [
	"nil: the base of the application. The studies already made do not change."

	EbiosRMPreferences courantes baseConnaissances: unFichier.
	self rafraichir
]

{ #category : 'actions' }
EbiosRMPageOptions >> choisirBase [

	^ self demanderBase: 'Base des nouvelles études' puis: [ :lue :fichier | self changerBase: fichier ]
]

{ #category : 'private' }
EbiosRMPageOptions >> demanderBase: unTitre puis: unBloc [
	"unBloc receives the base and its file; a wrong file is refused with the reason."

	^ EbiosRMChoixFichier importer: #( 'json' ) titre: unTitre puis: [ :fichier |
		  ([ EbiosRMBaseConnaissances lire: fichier ]
			   on: EbiosRMFichierIllisible
			   do: [ :e |
				   EbiosRMMessage afficher: e messageText titre: unTitre.
				   nil ]) ifNotNil: [ :lue | unBloc value: lue value: fichier ] ]
]

{ #category : 'actions' }
EbiosRMPageOptions >> ecrireBase [
	"A base has no marks: what a robot proposed is validated before."

	| attente |
	attente := self etude propositionsDeBase size.
	attente > 0 ifTrue: [
		^ EbiosRMMessage
			  afficher: 'Un robot a proposé ' , attente printString , (attente = 1 ifTrue: [ ' élément' ] ifFalse: [ ' éléments' ])
				  , ' de ces listes, pas encore validé(s). Validez-les ou retirez-les d''abord : menu Étude > « Propositions à valider… ».'
			  titre: 'Écrire une base' ].
	^ EbiosRMChoixFichier exporter: 'Base de connaissances' extension: 'json' titre: 'Écrire une base de connaissances' puis: [ :fichier | self ecrireBaseDans: fichier ]
]

{ #category : 'actions' }
EbiosRMPageOptions >> ecrireBaseDans: unFichier [

	| ecrite |
	ecrite := EbiosRMBaseConnaissances deEtude: self etude nom: unFichier basenameWithoutExtension.
	^ EbiosRMMessage
		  afficher: ([
			   ecrite ecrireDans: unFichier.
			   'Base « ' , ecrite nom , ' » écrite. Elle contient les catégories, les actions élémentaires, l''aide à la cotation, les critères et les grilles de l''étude, sans son nom ni sa mention de protection.' , String cr
			   , 'Relisez-la avant de la diffuser : vos textes peuvent parler de l''organisation, et ceux d''une base que vous avez ajoutée gardent leurs conditions d''utilisation.' ]
				   on: EbiosRMEcritureImpossible
				   do: [ :e | e messageText ])
		  titre: 'Écrire une base'
]

{ #category : 'accessing' }
EbiosRMPageOptions >> ecrireBaseBouton [

	^ ecrireBase
]
