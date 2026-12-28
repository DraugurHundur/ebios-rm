"
I am the page of activity 5.d, « Mettre en place le cadre de suivi des risques » (J53). The cahier des charges asks nothing here; the guide (v1.5, p. 81) wants indicators, then a governance: who follows the plan and the risks, in which committee, how often.

- « Indicateurs »: those that the study knows, computed each time (progress of the treatment plan, estimated work, deadlines, gaps of the security baseline, residual risks by level), after the examples of the guide (note 41).
- « Cadre de suivi »: a formatted text of the study (EbiosRMEtude>>#cadreSuivi). « Insérer la trame du guide » fills it when it is empty, or follows what is being typed.
"
Class {
	#name : 'EbiosRMPageSuivi',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'onglets',
		'indicateurs',
		'cadre',
		'inserer'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageSuivi class >> activite [

	^ '5d'
]

{ #category : 'accessing' }
EbiosRMPageSuivi class >> trame [
	"What the guide advises (p. 81 and its note 41), to be completed."

	^ '**Gouvernance**
- Comité de pilotage : tous les six mois pendant la montée en puissance, puis tous les douze mois. Participants : …
- Rôles et responsabilités : …

**Indicateurs de pilotage**
- Les comités de pilotage et de suivi ont bien lieu aux échéances prévues.
- Les participants souhaités étaient tous présents.
- Pourcentage de mesures passées à « En cours » ou « Terminé ».
- Budget et jours consommés par les mesures.
- Nombre d''écarts du socle réduits.

**Amélioration continue**
- Prochaine revue de l''étude : …' withUnixLineEndings
]

{ #category : 'accessing' }
EbiosRMPageSuivi >> cadre [

	^ cadre
]

{ #category : 'initialization' }
EbiosRMPageSuivi >> connectPresenters [

	cadre whenValideDo: [ :texte | self ecrireCadre: texte ].
	self etude journal whenModifieeDo: [ :annonce | self rafraichir ] for: self.
	self rafraichir
]

{ #category : 'exporting' }
EbiosRMPageSuivi >> contenusExport [

	^ {
		  (EbiosRMContenuTableau titre: 'Indicateurs de suivi' entetes: #( 'Indicateur' 'Valeur' 'Détail' ) lignes: self lignesIndicateurs).
		  (EbiosRMContenuTexte titre: 'Cadre de suivi des risques' source: self etude cadreSuivi) }
]

{ #category : 'layout' }
EbiosRMPageSuivi >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: onglets;
		  yourself
]

{ #category : 'actions' }
EbiosRMPageSuivi >> ecrireCadre: unTexte [

	unTexte = self etude cadreSuivi ifFalse: [ self executer: 'Modifier le cadre de suivi des risques' pendant: [ self etude cadreSuivi: unTexte ] ]
]

{ #category : 'accessing' }
EbiosRMPageSuivi >> indicateurs [

	^ indicateurs
]

{ #category : 'initialization' }
EbiosRMPageSuivi >> initializePresenters [

	indicateurs := self instantiate: EbiosRMTableau.
	indicateurs
		addColumn: (self colonne: 'Indicateur' texte: [ :ligne | ligne first ] largeur: 270);
		addColumn: (self colonne: 'Valeur' texte: [ :ligne | ligne second ] largeur: 110);
		addColumn: (self colonne: 'Détail' texte: [ :ligne | ligne third ] largeur: nil).
	indicateurs columns do: [ :c | c sansTri ].
	cadre := self instantiate: EbiosRMChampMicrodown.
	inserer := self newButton
		           label: 'Insérer la trame du guide';
		           help: 'Gouvernance, indicateurs de pilotage et amélioration continue, d''après le guide (p. 81) ; à compléter.';
		           action: [ self insererTrame ];
		           yourself.
	onglets := self newNotebook.
	{
		('Indicateurs' -> [ self pageIndicateurs ]).
		('Cadre de suivi' -> [ self pageCadre ]) } do: [ :paire | onglets addPageTitle: paire key provider: paire value ].
	self clavierSuitOnglets: onglets
]

{ #category : 'accessing' }
EbiosRMPageSuivi >> insererBouton [

	^ inserer
]

{ #category : 'private' }
EbiosRMPageSuivi >> lignesIndicateurs [
	"Rows: indicator, value, details."

	| etude mesures part compter retard charge exigences ecarts niveaux |
	etude := self etude.
	mesures := etude mesures.
	part := [ :n :total | total = 0 ifTrue: [ '–' ] ifFalse: [ n printString , ' sur ' , total printString , ' (' , (100 * n / total) rounded printString , ' %)' ] ].
	compter := [ :statut | (mesures select: [ :m | m statut = statut ]) size ].
	retard := mesures select: [ :m | m estEnRetard ].
	charge := [ :desMesures | EbiosRMRegleSaisie chargeEnJours texteDe: ((desMesures collect: [ :m | m charge ifNil: [ 0 ] ]) inject: 0 into: [ :somme :c | somme + c ]) ].
	exigences := etude referentiels flatCollect: [ :r | r exigences ].
	ecarts := exigences reject: [ :e | e respectee ].
	niveaux := EbiosRMStrategie toutes collect: [ :s |
		           | desRisques |
		           desRisques := etude risques select: [ :r | r strategieResiduelle = s ].
		           {
			           ('Risques résiduels de niveau ' , (EbiosRMStrategie niveauDeRisque: s) asLowercase).
			           (part value: desRisques size value: etude risques size).
			           (', ' join: (desRisques collect: [ :r | r referenceResiduelle ])) } ].
	^ {
		  { 'Mesures lancées (en cours ou terminées)'. (part value: (compter value: 'En cours') + (compter value: 'Terminé') value: mesures size). (', ' join: (EbiosRMMesure statuts collect: [ :s | s , ' : ' , (compter value: s) printString ])) }.
		  { 'Mesures terminées'. (part value: (compter value: 'Terminé') value: mesures size). '' }.
		  { 'Mesures en retard'. retard size printString. (', ' join: (retard collect: [ :m | m reference ])) }.
		  { 'Charge estimée du plan'. (charge value: mesures). 'dont mesures terminées : ' , (charge value: (mesures select: [ :m | m statut = 'Terminé' ])) , ' ; sans estimation : ' , (mesures select: [ :m | m charge isNil ]) size printString }.
		  { 'Écarts du socle de sécurité'. (part value: ecarts size value: exigences size). (', ' join: (etude referentiels collect: [ :r | r reference , ' : ' , (r exigences reject: [ :e | e respectee ]) size printString ])) } } , niveaux
]

{ #category : 'accessing' }
EbiosRMPageSuivi >> onglets [

	^ onglets
]

{ #category : 'layout' }
EbiosRMPageSuivi >> pageCadre [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpBoxLayout newLeftToRight
						    spacing: 8;
						    vAlignCenter;
						    add: inserer width: 200;
						    add: (self newLabel
								     label: 'Indicateurs, rôles, comités et échéances de la revue des risques (guide, p. 81).';
								     yourself);
						    yourself)
				   expand: false;
				   add: cadre;
				   yourself);
		  yourself
]

{ #category : 'layout' }
EbiosRMPageSuivi >> pageIndicateurs [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (self newLabel
						    label: 'Calculés d''après l''étude, à la date du jour.';
						    yourself)
				   expand: false;
				   add: indicateurs;
				   yourself);
		  yourself
]

{ #category : 'actions' }
EbiosRMPageSuivi >> rafraichir [

	indicateurs items: self lignesIndicateurs.
	cadre valeur = self etude cadreSuivi ifFalse: [ cadre valeur: self etude cadreSuivi ].
	inserer enabled: self etude cadreSuivi trimBoth isEmpty
]

{ #category : 'importing' }
EbiosRMPageSuivi >> raisonSansImport [

	^ 'Les indicateurs sont calculés ; le cadre de suivi se saisit dans l''application.'
]

{ #category : 'actions' }
EbiosRMPageSuivi >> insererTrame [
	"After the text being typed, which the study does not have yet: never in its place."

	| saisi |
	saisi := cadre texte trimBoth.
	self ecrireCadre: (saisi ifEmpty: [ self class trame ] ifNotEmpty: [ saisi , String lf , String lf , self class trame ])
]
