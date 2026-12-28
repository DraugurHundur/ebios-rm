"
I am the trial screen of J23 (criterion: export a screen in the three formats). I hold a formatted text, the table of the actions of method sheet 8 (filterable by phase), the radar of the guide and the attack graph of sheet 8. « Exporter… » or Ctrl+E opens EbiosRMDemandeExport on what I show: the filtered and sorted table, the visible columns.

`EbiosRMEssaiEcranExport ecrireDans: aDirectory` writes, for outils/tout.sh, the HTML document, the CSV of the table filtered on the phase « Rentrer », the PNG of the radar and of the graph, and the HTML document as Firefox prints it.
"
Class {
	#name : 'EbiosRMEssaiEcranExport',
	#superclass : 'SpPresenter',
	#instVars : [
		'texte',
		'liste',
		'radar',
		'bouton'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'writing' }
EbiosRMEssaiEcranExport class >> ecrireDans: aDirectory [
	"Write the trial screen in the three formats, the table filtered on one phase. Answer the files."

	| ecran exportation html fichiers |
	aDirectory ensureCreateDirectory.
	ecran := self new.
	(ecran liste critereDe: (ecran liste colonnesVisibles detect: [ :c | c title = 'Phase' ])) choix: 'Rentrer'.
	ecran liste rafraichir.
	exportation := ecran exportation.
	fichiers := OrderedCollection new.
	exportation ecrireHtmlDans: (fichiers add: aDirectory / 'ecran.html').
	exportation ecrireCsv: (exportation contenusAuFormat: #csv) first dans: (fichiers add: aDirectory / 'ecran-actions.csv').
	exportation ecrirePng: (exportation contenusAuFormat: #png) first dans: (fichiers add: aDirectory / 'ecran-radar.png').
	exportation ecrirePng: (exportation contenusAuFormat: #png) last dans: (fichiers add: aDirectory / 'ecran-graphe.png').
	html := exportation html.
	html simulerFirefox.
	html ecrireDans: (fichiers add: aDirectory / 'ecran-firefox.html').
	^ fichiers
]

{ #category : 'exporting' }
EbiosRMEssaiEcranExport >> contenusExport [

	^ {
		  (EbiosRMContenuTexte titre: '1. Périmètre' source: EbiosRMEcranTexte exemple).
		  (liste contenuExport: '2. Actions élémentaires du scénario opérationnel').
		  (EbiosRMContenuDessin titre: '3. Cartographie de la menace' dessin: radar dessin largeur: 600).
		  (EbiosRMContenuDessin titre: '4. Graphe d''attaque de la fiche méthode 8' dessin: (EbiosRMGrapheDessin graphe: EbiosRMExemplesGraphe fiche8) largeur: 1400)
			  bePaysage;
			  yourself }
]

{ #category : 'layout' }
EbiosRMEssaiEcranExport >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 8;
		  spacing: 8;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   add: (SpBoxLayout newTopToBottom
						    spacing: 6;
						    add: texte height: 120;
						    add: liste;
						    yourself);
				   add: radar width: 420;
				   yourself);
		  add: (SpBoxLayout newLeftToRight addLast: bouton expand: false fill: false padding: 0; yourself) height: 30;
		  yourself
]

{ #category : 'exporting' }
EbiosRMEssaiEcranExport >> exportation [

	^ (EbiosRMExportation titre: 'Étude d''essai' mention: 'Diffusion restreinte' version: '1.0')
		  sujet: 'écran d''essai des exports';
		  ajouterTous: self contenusExport;
		  yourself
]

{ #category : 'actions' }
EbiosRMEssaiEcranExport >> exporter [

	^ EbiosRMDemandeExport ouvrirPour: self exportation
]

{ #category : 'initialization' }
EbiosRMEssaiEcranExport >> initializePresenters [

	| entetes |
	texte := self newText
		         text: EbiosRMEcranTexte exemple;
		         beNotEditable;
		         yourself.
	liste := self instantiate: EbiosRMListe.
	entetes := EbiosRMRapportEssai entetesActions.
	entetes doWithIndex: [ :entete :i |
		liste ajouterColonne: (EbiosRMColonne title: entete evaluated: [ :ligne | ligne at: i ]) filtrable: entete = 'Phase' ].
	liste elements: EbiosRMRapportEssai actions.
	radar := self instantiate: EbiosRMRadarPresenter.
	radar radar: EbiosRMExemplesRadar dangerositeInitiale.
	bouton := self newButton
		          label: 'Exporter…';
		          help: 'Exporter cet écran en HTML, CSV ou PNG (Ctrl+E)';
		          action: [ self exporter ];
		          yourself
]

{ #category : 'initialization' }
EbiosRMEssaiEcranExport >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Exports (essai J23)';
		initialExtent: 1080 @ 610.
	EbiosRMRaccourcis installer: { $e ctrl -> [ self exporter ] } sur: aWindowPresenter
]

{ #category : 'accessing' }
EbiosRMEssaiEcranExport >> liste [

	^ liste
]
