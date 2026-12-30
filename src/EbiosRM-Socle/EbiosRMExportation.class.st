"
I am the export engine (J23, §3.1 and §3.2): I write what a screen shows in the three formats of decision D7, each with the protection marking and the version of the study.

- HTML: all the pieces (EbiosRMContenuExport) in one file (EbiosRMExportHtml): marking and version at the top on screen, and on each printed page.
- CSV: one table (EbiosRMExportCsv). The first lines name the marking, the study, its version, the date, the table and its filter, then an empty line, then the table; the import of J24 skips them.
- PNG: one drawing, the marking and the version written above it.

	(EbiosRMExportation titre: 'Biotech' mention: 'Diffusion restreinte' version: '1.2')
		ajouter: (EbiosRMContenuTableau titre: 'Échelle de gravité' entetes: #( 'Niveau' ) lignes: #( #( 'G1' ) ));
		ecrireHtmlDans: aFileReference.
"
Class {
	#name : 'EbiosRMExportation',
	#superclass : 'Object',
	#instVars : [
		'titre',
		'mention',
		'version',
		'date',
		'sujet',
		'contenus',
		'onglet'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMExportation class >> titre: unTitre mention: uneMention version: uneVersion [

	^ self new setTitre: unTitre mention: uneMention version: uneVersion
]

{ #category : 'building' }
EbiosRMExportation >> ajouter: unContenu [

	contenus add: unContenu.
	^ unContenu
]

{ #category : 'building' }
EbiosRMExportation >> ajouterTous: desContenus [

	desContenus do: [ :each | self ajouter: each ]
]

{ #category : 'accessing' }
EbiosRMExportation >> contenus [

	^ contenus
]

{ #category : 'accessing' }
EbiosRMExportation >> contenusAuFormat: unFormat [
	"The pieces that can be exported alone to unFormat (#csv or #png)."

	^ contenus select: [ :each | each formats includes: unFormat ]
]

{ #category : 'accessing' }
EbiosRMExportation >> date [

	^ date
]

{ #category : 'accessing' }
EbiosRMExportation >> date: aDate [

	date := aDate
]

{ #category : 'writing' }
EbiosRMExportation >> ecrireCsv: unTableau dans: aFileReference [

	| entete |
	entete := OrderedCollection new.
	entete
		add: { 'Mention de protection'. mention asUppercase };
		add: { 'Étude'. titre };
		add: { 'Version'. version };
		add: { 'Date'. self texteDate };
		add: { 'Tableau'. unTableau titre }.
	unTableau note ifNotNil: [ :texte | entete add: { 'Filtre'. texte } ].
	unTableau remarque ifNotNil: [ :texte | entete add: { 'Remarque'. texte } ].
	unTableau referencesAValider ifNotEmpty: [ :references | entete add: { 'Proposé par un robot, à valider'. ', ' join: references } ].
	entete add: #(  ).
	EbiosRMExportCsv ecrire: entete , unTableau lignesCsv dans: aFileReference
]

{ #category : 'writing' }
EbiosRMExportation >> ecrireHtmlDans: aFileReference [

	self html ecrireDans: aFileReference
]

{ #category : 'writing' }
EbiosRMExportation >> ecrirePng: unContenuDessin dans: aFileReference [
	"Answer the extent of the image."

	^ unContenuDessin dessin exporterPng: aFileReference largeur: unContenuDessin largeurPng entete: self entetePng
]

{ #category : 'accessing' }
EbiosRMExportation >> entetePng [
	"The two lines written above an exported drawing."

	^ {
		  mention asUppercase.
		  (titre , ' – version ' , version , ' – ' , self texteDate) }
]

{ #category : 'accessing' }
EbiosRMExportation >> formats [
	"The formats this export offers: always #html, then #csv and #png if it holds a table or a drawing."

	^ #( #html #csv #png ) select: [ :format | format = #html or: [ (self contenusAuFormat: format) notEmpty ] ]
]

{ #category : 'accessing' }
EbiosRMExportation >> html [
	"The HTML document of all the pieces, under the title of the subject."

	| html |
	html := EbiosRMExportHtml titre: self titreDocument mention: mention version: version.
	html date: date.
	contenus do: [ :each | each ajouterA: html ].
	^ html
]

{ #category : 'initialization' }
EbiosRMExportation >> initialize [

	super initialize.
	contenus := OrderedCollection new.
	date := Date today
]

{ #category : 'accessing' }
EbiosRMExportation >> mention [

	^ mention
]

{ #category : 'initialization' }
EbiosRMExportation >> setTitre: unTitre mention: uneMention version: uneVersion [

	titre := unTitre.
	mention := uneMention.
	version := uneVersion
]

{ #category : 'accessing' }
EbiosRMExportation >> sujet [

	^ sujet
]

{ #category : 'accessing' }
EbiosRMExportation >> sujet: unTexte [
	"What is exported, such as « Atelier 1 a – Définir le cadre de l'étude »: it follows the title of the study in the title of the document."

	sujet := unTexte
]

{ #category : 'private' }
EbiosRMExportation >> texteDate [

	^ date printFormat: #( 1 2 3 $/ 1 1 2 )
]

{ #category : 'accessing' }
EbiosRMExportation >> titre [

	^ titre
]

{ #category : 'accessing' }
EbiosRMExportation >> titreDocument [

	^ sujet
		  ifNil: [ titre ]
		  ifNotNil: [ titre , ' – ' , sujet ]
]

{ #category : 'accessing' }
EbiosRMExportation >> version [

	^ version
]

{ #category : 'accessing' }
EbiosRMExportation >> onglet: unTitre [
	"The title of the tab shown, or nil: see #proposeAuFormat:."

	onglet := unTitre
]

{ #category : 'accessing' }
EbiosRMExportation >> proposeAuFormat: unFormat [
	"The piece to propose first for unFormat: that of the tab shown, or the first one (W4). A tab and its piece have close titles (« Scénarios », « Scénarios opérationnels »): every word of the tab, singular or plural, is in the title of the piece; one that begins with them is better, then the shortest."

	| possibles mots candidats |
	possibles := self contenusAuFormat: unFormat.
	onglet ifNil: [ ^ possibles first ].
	mots := self motsDe: onglet.
	candidats := possibles select: [ :c | (self motsDe: c titre) includesAll: mots ].
	candidats ifEmpty: [ ^ possibles first ].
	(candidats select: [ :c | (self motsDe: c titre) beginsWith: mots ]) ifNotEmpty: [ :meilleurs | candidats := meilleurs ].
	^ candidats detectMin: [ :c | c titre size ]
]

{ #category : 'private' }
EbiosRMExportation >> motsDe: unTitre [

	^ ((EbiosRMCleTexte de: unTitre) substrings collect: [ :mot | (mot endsWith: 's') ifTrue: [ mot allButLast ] ifFalse: [ mot ] ]) asArray
]
