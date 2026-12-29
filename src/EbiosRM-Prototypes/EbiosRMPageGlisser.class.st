"
I am page 4.a with an attack graph edited with the mouse (prototype of J63, EXI_M4_02): the table of the actions stays as it is, and both change the same study, each gesture being one action of the journal.

On the left of the graph, a palette: « Nouvelle action », then the elementary actions of the base; one of them dropped on a phase gives an action with its name and its phase.

EbiosRMPageGlisser class>>#ouvrirPourEssai: opens me in the main window on the biotech example without its operational scenario, for the trial with a real mouse (outils/essai-glisser.sh).
"
Class {
	#name : 'EbiosRMPageGlisser',
	#superclass : 'EbiosRMPageScenariosOperationnels',
	#instVars : [
		'palette',
		'aide',
		'toutVoir'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'accessing' }
EbiosRMPageGlisser class >> activite [
	"nil: EbiosRMPage class>>#pour:session: must keep finding the real page."

	^ nil
]

{ #category : 'examples' }
EbiosRMPageGlisser class >> etudeSansActions [
	"The biotech example with its scenario emptied: only its name, its path and its objective stay."

	| etude scenario |
	etude := EbiosRMExempleBiotech atelier4a.
	scenario := etude scenariosOperationnels first.
	etude journal executer: 'Vider le scénario' pendant: [
		scenario modes copy do: [ :m | scenario retirer: m de: #modes ].
		scenario actions copy reverseDo: [ :a |
			scenario mener: a aLObjectif: false.
			scenario actions do: [ :b | (b predecesseurs identityIncludes: a) ifTrue: [ scenario predecesseursDe: b sont: (b predecesseurs copyWithout: a) ] ].
			scenario retirer: a de: #actions ] ].
	^ etude
]

{ #category : 'examples' }
EbiosRMPageGlisser class >> ouvrirPourEssai: unFichier [
	"Open the main window on the example, on the tab of the actions, and write in unFichier, five times a second, where things are on the screen. Answer the window."

	| principale fenetre |
	EbiosRMFenetre executerDansInterface: [
		principale := EbiosRMFenetrePrincipale new.
		fenetre := principale open.
		principale adopter: (EbiosRMSession etude: self etudeSansActions format: EbiosRMFormatEtude new fichier: nil).
		principale aller: '4a'.
		principale page choisirScenario: principale page etude scenariosOperationnels first.
		principale page onglets selectPageIndex: 2 ].
	[
	[
	200 milliSeconds wait.
	UIManager default defer: [ principale page ecrirePositionsDans: unFichier ] ] repeat ] fork.
	^ fenetre
]

{ #category : 'accessing' }
EbiosRMPageGlisser >> aide [

	^ aide
]

{ #category : 'private' }
EbiosRMPageGlisser >> annoncer: unTexte [

	aide label: unTexte
]

{ #category : 'editing' }
EbiosRMPageGlisser >> delier: uneAction de: laSuite [
	"Remove the link from uneAction to laSuite, an action, or the scenario for its objective."

	laSuite == scenarioChoisi ifTrue: [
		^ self executer: 'Retirer un lien vers l''objectif visé' pendant: [ scenarioChoisi mener: uneAction aLObjectif: false ] ].
	self executer: 'Retirer un lien' pendant: [ scenarioChoisi predecesseursDe: laSuite sont: (laSuite predecesseurs copyWithout: uneAction) ]
]

{ #category : 'editing' }
EbiosRMPageGlisser >> deplacer: uneAction colonne: unNumero [

	self executer: 'Changer la phase de l''action' pendant: [ uneAction phase: (self etude phasesAttaque at: unNumero) ].
	self annoncer: 'Phase de l''action ' , (scenarioChoisi numeroDe: uneAction) printString , ' : ' , uneAction phase libelle , '.'
]

{ #category : 'editing' }
EbiosRMPageGlisser >> deposer: desElements colonne: unNumero [
	"One action for each element of the palette dropped on the band unNumero."

	| nouvelle |
	scenarioChoisi ifNil: [ ^ self annoncer: 'Choisissez d''abord un scénario opérationnel.' ].
	self executer: 'Déposer une action' pendant: [
		desElements do: [ :element |
			nouvelle := EbiosRMActionScenario libelle: 'Nouvelle action'.
			element isString ifFalse: [
				nouvelle
					libelle: element libelle;
					actionElementaire: element ].
			nouvelle phase: (self etude phasesAttaque at: unNumero).
			scenarioChoisi ajouterAction: nouvelle apres: nil ] ].
	etapes selectItem: nouvelle.
	etapes montrer: nouvelle.
	self annoncer: 'Action ' , (scenarioChoisi numeroDe: nouvelle) printString , ' créée. Tirez le point bleu d''une action vers une autre pour les relier.'
]

{ #category : 'examples' }
EbiosRMPageGlisser >> ecrirePositionsDans: unFichier [
	"For outils/essai-glisser.sh: a line « name=x y » for each thing on the screen, and the state of the scenario. The file is replaced once complete: a reader finds it whole, or absent for an instant."

	| flux ligne liste s |
	s := scenarioChoisi.
	flux := String new writeStream.
	ligne := [ :nom :valeur | flux nextPutAll: nom , '=' , valeur; lf ].
	ligne value: 'actions' value: s actions size printString.
	ligne value: 'liens' value: ((s actions inject: 0 into: [ :n :a | n + a predecesseurs size ]) + s versObjectif size) printString.
	ligne value: 'precedents' value: (String streamContents: [ :f | f nextPut: $|. s actions do: [ :a | f nextPut: $|; nextPutAll: (s texteNumeros: a predecesseurs) ] ]) allButFirst.
	ligne value: 'phases' value: (',' join: (s actions collect: [ :a | (self etude phasesAttaque indexOf: a phase) printString ])).
	ligne value: 'aide' value: aide label.
	graphe positions: [ :nom :point | ligne value: nom value: point x rounded printString , ' ' , point y rounded printString ] numeros: [ :objet | (self nomDe: objet) copyReplaceAll: 'objectif visé' with: 'objectif' ].
	palette withAdapterDo: [ :a |
		a widgetDo: [ :w |
			liste := w container.
			ligne value: 'palette' value: liste center x printString , ' ' , liste center y printString.
			liste top rounded + 5 to: liste bottom - 8 by: 8 do: [ :y |
				(liste rowIndexContainingPoint: liste center x @ y) ifNotNil: [ :i |
					| e |
					e := palette items at: i.
					e isString ifFalse: [ ligne value: 'palette-' , e reference value: liste center x printString , ' ' , y rounded printString ] ] ] ] ].
	(unFichier , '.nouveau') asFileReference ensureDelete; writeStreamDo: [ :f | f nextPutAll: flux contents ].
	unFichier asFileReference ensureDelete.
	(unFichier , '.nouveau') asFileReference renameTo: unFichier asFileReference basename
]

{ #category : 'initialization' }
EbiosRMPageGlisser >> initializeEtapes [

	super initializeEtapes.
	aide := self newLabel.
	self annoncer: 'Déposez une action de la liste sur une phase, puis tirez son point bleu vers l''action qui suit.'.
	toutVoir := self newCheckBox
		            label: 'Voir tout le graphe';
		            state: true;
		            whenChangedDo: [ :oui | oui ifTrue: [ graphe voirTout ] ifFalse: [ graphe voirLisible ] ];
		            yourself.
	palette := self newList.
	palette
		display: [ :element | element isString ifTrue: [ element ] ifFalse: [ element reference , ' ' , (element libelle ifNil: [ '' ]) ] ];
		dragEnabled: true;
		whenDragStartDo: [ :annonce |
			annonce transfer description: (', ' join: (annonce transfer passenger collect: palette display)).
			"Pharo waits for a mouse up that the drag never gives when the row was already selected, and ignores the next press (bugs-amont/027)."
			palette withAdapterDo: [ :a | a widgetDo: [ :w | w instVarNamed: #needToggleAtMouseUp put: false ] ] ].
	graphe := self instantiate: EbiosRMGrapheEditable.
	graphe
		cible: self;
		voirTout;
		differer;
		attendreTantQue: [ etapes estEnSaisie ];
		whenClicDo: [ :noeud |
			(etapes items identityIncludes: noeud objet) ifTrue: [
				etapes selectItem: noeud objet.
				etapes montrer: noeud objet ] ]
]

{ #category : 'editing' }
EbiosRMPageGlisser >> lienChoisi: unArc [

	self annoncer: (unArc
			 ifNil: [ '' ]
			 ifNotNil: [ 'Lien ' , (self nomDe: unArc key objet) , ' → ' , (self nomDe: unArc value objet) , ' choisi : Suppr le retire.' ])
]

{ #category : 'editing' }
EbiosRMPageGlisser >> lier: uneAction a: laSuite [

	(self raisonDeRefuser: uneAction vers: laSuite) ifNotNil: [ :raison | ^ self annoncer: raison ].
	self executer: 'Relier l''action' pendant: [
		laSuite == scenarioChoisi
			ifTrue: [ scenarioChoisi mener: uneAction aLObjectif: true ]
			ifFalse: [ scenarioChoisi predecesseursDe: laSuite sont: (laSuite predecesseurs copyWith: uneAction) ] ].
	self annoncer: 'Relié : ' , (self nomDe: uneAction) , ' → ' , (self nomDe: laSuite) , '.'
]

{ #category : 'private' }
EbiosRMPageGlisser >> nomDe: unObjet [

	^ unObjet == scenarioChoisi
		  ifTrue: [ 'objectif visé' ]
		  ifFalse: [ (scenarioChoisi numeroDe: unObjet) printString ]
]

{ #category : 'private' }
EbiosRMPageGlisser >> pageEtapes [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (self barreChoix: choixEtapes) expand: false;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    add: ajouterEtape width: 160;
						    add: monter width: 80;
						    add: descendre width: 90;
						    add: retirerEtape width: 140;
						    add: toutVoir width: 160;
						    yourself)
				   expand: false;
				   add: (SpPanedLayout newTopToBottom
						    positionOfSlider: 0.35;
						    add: etapes;
						    add: (SpBoxLayout newLeftToRight
								     spacing: 6;
								     add: palette width: 230;
								     add: graphe;
								     yourself);
						    yourself);
				   add: aide expand: false;
				   yourself);
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageGlisser >> palette [

	^ palette
]

{ #category : 'updating' }
EbiosRMPageGlisser >> rafraichir [

	super rafraichir.
	(palette items allButFirst: (1 min: palette items size)) asArray = self etude actionsElementaires asArray ifFalse: [
		palette items: { 'Nouvelle action' } , self etude actionsElementaires ]
]

{ #category : 'editing' }
EbiosRMPageGlisser >> raisonDeRefuser: uneAction vers: laSuite [
	"Why these two cannot be linked, or nil."

	laSuite == scenarioChoisi ifTrue: [ ^ (scenarioChoisi versObjectif identityIncludes: uneAction) ifTrue: [ 'Ces deux actions sont déjà reliées.' ] ifFalse: [ nil ] ].
	(laSuite predecesseurs identityIncludes: uneAction) ifTrue: [ ^ 'Ces deux actions sont déjà reliées.' ].
	^ [
	  scenarioChoisi verifierPredecesseursDe: laSuite parmi: { uneAction }.
	  nil ]
		  on: EbiosRMSaisieInvalide
		  do: [ :e | e return: e messageText ]
]

{ #category : 'editing' }
EbiosRMPageGlisser >> supprimerChoix [

	etapes selectedItem ifNotNil: [ self retirer: etapes selectedItems ]
]
