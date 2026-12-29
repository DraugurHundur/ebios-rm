"
I am the page of activity 1.a, « Définir le cadre de l'étude » (EXI_M1_01 to EXI_M1_03). At the top, the name of the study, which cannot be empty, its protection marking (cahier des charges §3.2), which is required, and the durations of the strategic and operational cycles, in months. Below, one tab for each part of the frame:
- « Objectifs »: the objectives, a formatted text;
- « Participants »: who takes part, with their role in each workshop as in a RACI matrix;
- « Contraintes et hypothèses »: a formatted text;
- « Planning »: the steps of the project, by date;
- « Échelles »: the scales of the study (EbiosRMEditeurEchelles, J22).

Every change is one action of the journal (Ctrl+Z). « Exporter la page… » (Ctrl+E) writes the whole frame (EXI_M1_03).
"
Class {
	#name : 'EbiosRMPageCadre',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'champNom',
		'mention',
		'alerte',
		'echelles',
		'onglets',
		'objectifs',
		'cycleStrategique',
		'cycleOperationnel',
		'contraintes',
		'participants',
		'planning',
		'ajouterParticipant',
		'retirerParticipant',
		'ajouterEtape',
		'retirerEtape'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageCadre class >> activite [

	^ '1a'
]

{ #category : 'accessing' }
EbiosRMPageCadre class >> mentions [
	"The usual protection markings (cahier des charges §3.2: « non protégée, sensible, restreinte ou confidentielle »)."

	^ #( 'Non protégée' 'Sensible' 'Diffusion restreinte' 'Confidentielle' )
]

{ #category : 'private' }
EbiosRMPageCadre class >> texteDuCycle: unNombreDeMois [

	^ unNombreDeMois
		  ifNil: [ 'non renseigné' ]
		  ifNotNil: [ unNombreDeMois printString , ' mois' ]
]

{ #category : 'actions' }
EbiosRMPageCadre >> ajouterEtape [

	| etape |
	etape := self etude ajouter: (EbiosRMEtapePlanning intitule: 'Nouvelle étape' date: nil atelier: nil) dans: #planning.
	planning selectItem: etape.
	planning editerNouveau: etape colonne: planning columns first
]

{ #category : 'accessing' }
EbiosRMPageCadre >> ajouterEtapeBouton [

	^ ajouterEtape
]

{ #category : 'actions' }
EbiosRMPageCadre >> ajouterParticipant [

	| participant |
	participant := self etude ajouter: (EbiosRMParticipant nom: 'Nouveau participant' fonction: '') dans: #participants.
	participants selectItem: participant.
	participants editerNouveau: participant colonne: participants columns first
]

{ #category : 'accessing' }
EbiosRMPageCadre >> ajouterParticipantBouton [

	^ ajouterParticipant
]

{ #category : 'accessing' }
EbiosRMPageCadre >> alerte [

	^ alerte
]

{ #category : 'accessing' }
EbiosRMPageCadre >> champNom [

	^ champNom
]

{ #category : 'initialization' }
EbiosRMPageCadre >> connectPresenters [

	champNom whenValideDo: [ :texte | self executer: 'Renommer l''étude' pendant: [ self etude nom: texte ] ].
	mention whenChoixDo: [ :each | each = self etude mention ifFalse: [ self executer: 'Changer la mention de protection' pendant: [ self etude mention: each ] ] ].
	objectifs whenValideDo: [ :texte | texte = self etude objectifs ifFalse: [ self executer: 'Modifier les objectifs de l''étude' pendant: [ self etude objectifs: texte ] ] ].
	contraintes whenValideDo: [ :texte |
		texte = self etude contraintes ifFalse: [ self executer: 'Modifier les contraintes et hypothèses' pendant: [ self etude contraintes: texte ] ] ].
	cycleStrategique whenValideDo: [ :mois | self executer: 'Changer la durée du cycle stratégique' pendant: [ self etude cycleStrategique: mois ] ].
	cycleOperationnel whenValideDo: [ :mois | self executer: 'Changer la durée du cycle opérationnel' pendant: [ self etude cycleOperationnel: mois ] ].
	participants whenSelectionChangedDo: [ self rafraichirBoutons ].
	participants whenSupprimerDo: [ :desParticipants | self retirer: desParticipants ].
	planning whenSelectionChangedDo: [ self rafraichirBoutons ].
	planning whenSupprimerDo: [ :desEtapes | self retirer: desEtapes ].
	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageCadre >> contenusExport [
	"The whole frame (EXI_M1_03), then the scales."

	| etude |
	etude := self etude.
	^ {
		  (EbiosRMContenuTableau
			   titre: 'Cadre de l''étude'
			   entetes: #( 'Élément' 'Valeur' )
			   lignes: {
					   { 'Nom de l''étude'. etude nom }.
					   { 'Mention de protection'. etude mention }.
					   { 'Version'. etude version }.
					   { 'Cycle stratégique'. self class texteDuCycle: etude cycleStrategique }.
					   { 'Cycle opérationnel'. self class texteDuCycle: etude cycleOperationnel } }).
		  (EbiosRMContenuTexte titre: 'Objectifs de l''étude' source: etude objectifs).
		  (EbiosRMContenuTableau
			   titre: 'Participants (R : réalise, A : approuve, C : est consulté, I : est informé)'
			   entetes: #( 'Participant' 'Fonction' ) , ((1 to: 5) collect: [ :n | 'Atelier ' , n printString ])
			   lignes: (etude participants collect: [ :p | { p nom. p fonction } , p roles ])).
		  (EbiosRMContenuTexte titre: 'Contraintes et hypothèses' source: etude contraintes).
		  (EbiosRMContenuTableau
			   titre: 'Planning'
			   entetes: #( 'Date' 'Étape' 'Atelier' 'Commentaire' )
			   lignes: (etude planningParDate collect: [ :e |
					    { (e date ifNotNil: [ :d | EbiosRMRegleSaisie texteDeDate: d ]). e intitule. e atelier. e commentaire } ])) } , echelles contenusExport
]

{ #category : 'accessing' }
EbiosRMPageCadre >> contraintes [

	^ contraintes
]

{ #category : 'accessing' }
EbiosRMPageCadre >> cycleOperationnel [

	^ cycleOperationnel
]

{ #category : 'accessing' }
EbiosRMPageCadre >> cycleStrategique [

	^ cycleStrategique
]

{ #category : 'layout' }
EbiosRMPageCadre >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: (self rangee: 'Nom de l''étude' avec: champNom) expand: false;
		  add: (self rangee: 'Mention de protection' avec: mention) expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 10;
				   add: 'Cycle stratégique (mois)' width: 180;
				   add: cycleStrategique;
				   add: 'Cycle opérationnel (mois)' width: 180;
				   add: cycleOperationnel;
				   yourself)
		  expand: false;
		  add: alerte expand: false;
		  add: onglets;
		  yourself
]

{ #category : 'accessing' }
EbiosRMPageCadre >> echelles [

	^ echelles
]

{ #category : 'initialization' }
EbiosRMPageCadre >> initializeParticipants [

	participants := self instantiate: EbiosRMTableau.
	participants
		addColumn: ((EbiosRMColonne title: 'Participant' evaluated: [ :p | p nom ])
				 width: 200;
				 beEditable;
				 regle: EbiosRMRegleSaisie texte obligatoire;
				 onAcceptEdition: [ :p :texte | self executer: 'Renommer le participant' pendant: [ p nom: texte ] ];
				 yourself);
		addColumn: ((EbiosRMColonne title: 'Fonction' evaluated: [ :p | p fonction ])
				 beEditable;
				 indication: 'Fonction, service ou organisme';
				 onAcceptEdition: [ :p :texte | self executer: 'Changer la fonction du participant' pendant: [ p fonction: texte ] ];
				 yourself).
	1 to: 5 do: [ :n |
		participants addColumn: ((EbiosRMColonne title: 'Atelier ' , n printString evaluated: [ :p | p role: n ])
				 width: 80;
				 beEditable;
				 regle: (EbiosRMRegleSaisie parmi: EbiosRMParticipant roles keys asArray);
				 onAcceptEdition: [ :p :lettre | (p role: n) = lettre ifFalse: [ self executer: 'Changer le rôle du participant' pendant: [ p role: n est: lettre ] ] ];
				 yourself) ].
	participants actions: (SpActionGroup new
			 add: (SpAction new
					  name: 'Retirer le participant (Suppr)';
					  action: [ participants supprimerSelection ];
					  yourself);
			 yourself).
	ajouterParticipant := self newButton
		                      label: 'Ajouter un participant';
		                      action: [ self ajouterParticipant ];
		                      yourself.
	retirerParticipant := self newButton
		                      label: 'Retirer le participant';
		                      action: [ participants supprimerSelection ];
		                      yourself
]

{ #category : 'initialization' }
EbiosRMPageCadre >> initializePlanning [

	planning := self instantiate: EbiosRMTableau.
	planning
		addColumn: ((EbiosRMColonne title: 'Étape' evaluated: [ :e | e intitule ])
				 width: 260;
				 beEditable;
				 regle: EbiosRMRegleSaisie texte obligatoire;
				 onAcceptEdition: [ :e :texte | self executer: 'Renommer l''étape du planning' pendant: [ e intitule: texte ] ];
				 yourself);
		addColumn: ((EbiosRMColonne title: 'Date' evaluated: [ :e | e date ifNotNil: [ :d | EbiosRMRegleSaisie texteDeDate: d ] ])
				 width: 110;
				 beEditable;
				 regle: EbiosRMRegleSaisie date;
				 onAcceptEdition: [ :e :uneDate | uneDate = e date ifFalse: [ self executer: 'Dater l''étape du planning' pendant: [ e date: uneDate ] ] ];
				 yourself);
		addColumn: ((EbiosRMColonne title: 'Atelier' evaluated: [ :e | e atelier ])
				 width: 80;
				 beEditable;
				 regle: (EbiosRMRegleSaisie entierDe: 1 a: 5);
				 onAcceptEdition: [ :e :n | n = e atelier ifFalse: [ self executer: 'Changer l''atelier de l''étape' pendant: [ e atelier: n ] ] ];
				 yourself);
		addColumn: ((EbiosRMColonne title: 'Commentaire' evaluated: [ :e | e commentaire ])
				 beEditable;
				 indication: 'Lieu, contrainte du projet…';
				 onAcceptEdition: [ :e :texte | self executer: 'Commenter l''étape du planning' pendant: [ e commentaire: texte ] ];
				 yourself).
	planning actions: (SpActionGroup new
			 add: (SpAction new
					  name: 'Retirer l''étape (Suppr)';
					  action: [ planning supprimerSelection ];
					  yourself);
			 yourself).
	ajouterEtape := self newButton
		                label: 'Ajouter une étape';
		                action: [ self ajouterEtape ];
		                yourself.
	retirerEtape := self newButton
		                label: 'Retirer l''étape';
		                action: [ planning supprimerSelection ];
		                yourself
]

{ #category : 'initialization' }
EbiosRMPageCadre >> initializePresenters [

	champNom := self instantiate: EbiosRMChampControle.
	champNom regle: EbiosRMRegleSaisie texte obligatoire.
	mention := self instantiate: EbiosRMSelecteur.
	mention valeurs: self class mentions.
	alerte := self newLabel.
	objectifs := self instantiate: EbiosRMChampMicrodown.
	contraintes := self instantiate: EbiosRMChampMicrodown.
	cycleStrategique := self instantiate: EbiosRMChampControle.
	cycleStrategique regle: (EbiosRMRegleSaisie entierDe: 1 a: 240).
	cycleOperationnel := self instantiate: EbiosRMChampControle.
	cycleOperationnel regle: (EbiosRMRegleSaisie entierDe: 1 a: 240).
	echelles := self instantiate: EbiosRMEditeurEchelles on: self etude.
	self initializeParticipants.
	self initializePlanning.
	onglets := self newNotebook.
	{
		('Objectifs' -> [ self pageObjectifs ]).
		('Participants' -> [ self pageListe: participants boutons: { ajouterParticipant. retirerParticipant } legende: self legendeRaci ]).
		('Contraintes et hypothèses' -> [ contraintes ]).
		('Planning' -> [ self pageListe: planning boutons: { ajouterEtape. retirerEtape } legende: 'Les étapes sont rangées par date ; une étape sans date vient à la fin.' ]).
		('Échelles' -> [ echelles ]) } do: [ :paire | onglets addPageTitle: paire key provider: paire value ].
	self clavierSuitOnglets: onglets
]

{ #category : 'private' }
EbiosRMPageCadre >> legendeRaci [

	^ 'Rôle dans chaque atelier : ' , (' · ' join: (EbiosRMParticipant roles associations collect: [ :each | each key , ' ' , each value ]))
	  , '. Laissez vide si le participant n''y prend pas part.'
]

{ #category : 'accessing' }
EbiosRMPageCadre >> mention [

	^ mention
]

{ #category : 'accessing' }
EbiosRMPageCadre >> nom [
	"Answer the text field of the name."

	^ champNom champ
]

{ #category : 'accessing' }
EbiosRMPageCadre >> objectifs [

	^ objectifs
]

{ #category : 'accessing' }
EbiosRMPageCadre >> onglets [

	^ onglets
]

{ #category : 'private' }
EbiosRMPageCadre >> pageListe: unTableau boutons: desBoutons legende: unTexte [

	| barre |
	barre := SpBoxLayout newLeftToRight spacing: 8.
	"A width from the label, as on page 1b: at their natural width, the buttons were cut at 1 280 pixels (« Ajouter un partici », J29)."
	desBoutons do: [ :each | barre add: each width: (each label size * 8 + 30 max: 100) ].
	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: barre expand: false;
				   add: unTableau;
				   add: (SpLabelPresenter new label: unTexte; yourself) expand: false;
				   yourself);
		  yourself
]

{ #category : 'private' }
EbiosRMPageCadre >> pageObjectifs [
	"Only the formatted text: fields in rows of their own inside a tab cost seconds of layout at each arrival on the page (Spec boxes of natural height nested in a notebook, J25). The cycles are above the tabs."

	^ objectifs
]

{ #category : 'accessing' }
EbiosRMPageCadre >> participants [

	^ participants
]

{ #category : 'accessing' }
EbiosRMPageCadre >> planning [

	^ planning
]

{ #category : 'actions' }
EbiosRMPageCadre >> rafraichir [

	| etude |
	etude := self etude.
	champNom valeur: etude nom.
	mention choix: etude mention.
	alerte label: (etude mention
			 ifNil: [ 'Choisissez la mention de protection : elle est obligatoire, et figure sur chaque écran et chaque document exporté.' ]
			 ifNotNil: [ ' ' join: (EbiosRMCoherenceEtude de: etude) cadre ]).
	objectifs valeur = etude objectifs ifFalse: [ objectifs valeur: etude objectifs ].
	contraintes valeur = etude contraintes ifFalse: [ contraintes valeur: etude contraintes ].
	cycleStrategique valeur: etude cycleStrategique.
	cycleOperationnel valeur: etude cycleOperationnel.
	self rafraichir: participants avec: etude participants.
	self rafraichir: planning avec: etude planningParDate.
	self rafraichirBoutons
]

{ #category : 'private' }
EbiosRMPageCadre >> rafraichir: unTableau avec: desElements [

	| choisi |
	choisi := unTableau selectedItem.
	unTableau items: desElements asArray.
	(choisi notNil and: [ desElements identityIncludes: choisi ]) ifTrue: [ unTableau selectItem: choisi ]
]

{ #category : 'actions' }
EbiosRMPageCadre >> rafraichirBoutons [

	retirerParticipant enabled: participants selectedItem notNil.
	retirerEtape enabled: planning selectedItem notNil
]

{ #category : 'private' }
EbiosRMPageCadre >> rangee: unLibelle avec: unPresenter [

	^ SpBoxLayout newLeftToRight
		  spacing: 10;
		  add: unLibelle width: 180;
		  add: unPresenter;
		  yourself
]

{ #category : 'importing' }
EbiosRMPageCadre >> modeleImport [

	^ self importsParmi: { self modeleImportParticipants. self modeleImportPlanning }
]

{ #category : 'importing' }
EbiosRMPageCadre >> modeleImportParticipants [

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer des participants' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Participant' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :p | p nom ] ecrire: [ :p :v | p nom: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Fonction' regle: EbiosRMRegleSaisie texte lire: [ :p | p fonction ] ecrire: [ :p :v | p fonction: v ]).
	1 to: 5 do: [ :n |
		modele colonne: (EbiosRMColonneImport
				 nom: 'Atelier ' , n printString
				 regle: (EbiosRMRegleSaisie parmi: EbiosRMParticipant roles keys asArray)
				 lire: [ :p | p role: n ]
				 ecrire: [ :p :v | p role: n est: v ]) ].
	modele cle: 'Participant'.
	modele existants: [ etude participants ] creer: [ EbiosRMParticipant new ] ajouter: [ :p | etude ajouter: p dans: #participants ].
	^ modele
]

{ #category : 'importing' }
EbiosRMPageCadre >> modeleImportPlanning [
	"Two steps of two workshops may have the same name; a step whose date changed is the same one."

	| etude modele |
	etude := self etude.
	modele := EbiosRMModeleImport titre: 'Importer le planning' racine: etude.
	modele colonne: (EbiosRMColonneImport nom: 'Étape' regle: EbiosRMRegleSaisie texte obligatoire lire: [ :e | e intitule ] ecrire: [ :e :v | e intitule: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Date' regle: EbiosRMRegleSaisie date lire: [ :e | e date ] ecrire: [ :e :v | e date: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Atelier' regle: (EbiosRMRegleSaisie entierDe: 1 a: 5) lire: [ :e | e atelier ] ecrire: [ :e :v | e atelier: v ]).
	modele colonne: (EbiosRMColonneImport nom: 'Commentaire' regle: EbiosRMRegleSaisie texte lire: [ :e | e commentaire ] ecrire: [ :e :v | e commentaire: v ]).
	modele cle: 'Étape'; completerCle: #( 'Atelier' ).
	modele existants: [ etude planning ] creer: [ EbiosRMEtapePlanning new ] ajouter: [ :e | etude ajouter: e dans: #planning ].
	^ modele
]
