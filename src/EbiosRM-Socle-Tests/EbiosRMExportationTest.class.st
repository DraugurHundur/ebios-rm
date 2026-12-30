"
I test the export engine of J23: the three formats, each with the protection marking and the version.
"
Class {
	#name : 'EbiosRMExportationTest',
	#superclass : 'TestCase',
	#instVars : [
		'export',
		'tableau',
		'dossier'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'running' }
EbiosRMExportationTest >> setUp [

	super setUp.
	dossier := FileSystem memory / 'exports'.
	dossier ensureCreateDirectory.
	export := EbiosRMExportation titre: 'Biotech' mention: 'Diffusion restreinte' version: '1.2'.
	export date: (Date newDay: 16 month: 12 year: 2026).
	export sujet: 'Atelier 1 a'.
	tableau := EbiosRMContenuTableau titre: 'Échelle de gravité' entetes: #( 'Niveau' 'Description' ) lignes: { { 'G1'. #texte -> '**Aucun** impact' }. { 'G2'. nil } }.
	export ajouter: (EbiosRMContenuTexte titre: 'Périmètre' source: 'Le _site_ de Lyon').
	export ajouter: (EbiosRMContenuTexte titre: 'Hypothèses' source: '  ').
	export ajouter: tableau
]

{ #category : 'tests' }
EbiosRMExportationTest >> testAnnexesEnPaysage [
	"A wide table of the annexes is printed in landscape; a narrow one is not (W6)."

	#( 4 5 ) do: [ :n |
		| annexe html |
		annexe := EbiosRMContenuTableau titre: 'Base' entetes: ((1 to: n) collect: [ :i | i printString ]) lignes: { ((1 to: n) collect: [ :i | 'x' ]) }.
		annexe enAnnexe.
		html := EbiosRMExportHtml titre: 'Essai' mention: 'Public' version: '1.0'.
		annexe ajouterA: html.
		self assert: (html contenu includesSubstring: '<section class="paysage">') equals: n = 5 ]
]

{ #category : 'tests' }
EbiosRMExportationTest >> testCsvAvecEntete [

	| lignes |
	tableau note: 'recherche « G1 » – 1 sur 2 lignes'.
	export ecrireCsv: tableau dans: dossier / 'gravite.csv'.
	lignes := ((dossier / 'gravite.csv') binaryReadStream upToEnd allButFirst: 3) utf8Decoded lines.
	self assert: (lignes first: 8) asArray equals: #( 'Mention de protection;DIFFUSION RESTREINTE' 'Étude;Biotech' 'Version;1.2' 'Date;16/12/2026' 'Tableau;Échelle de gravité' 'Filtre;recherche « G1 » – 1 sur 2 lignes' '' 'Niveau;Description' ).
	self assert: (lignes at: 9) equals: 'G1;Aucun impact'.
	"A source or a mention is not a filter (J78)."
	tableau note: nil; remarque: 'Source : guide'.
	export ecrireCsv: tableau dans: dossier / 'gravite.csv'.
	lignes := ((dossier / 'gravite.csv') binaryReadStream upToEnd allButFirst: 3) utf8Decoded lines.
	self assert: (lignes at: 6) equals: 'Remarque;Source : guide'
]

{ #category : 'tests' }
EbiosRMExportationTest >> testFormats [

	self assert: export formats equals: #( #html #csv ).
	self assert: (export contenusAuFormat: #csv) asArray equals: { tableau }.
	export ajouter: (EbiosRMContenuDessin titre: 'Radar' dessin: Object new largeur: 600).
	self assert: export formats equals: #( #html #csv #png )
]

{ #category : 'tests' }
EbiosRMExportationTest >> testHtml [

	| html |
	html := export html contenu.
	self assert: (html includesSubstring: '<title>Biotech – Atelier 1 a</title>').
	self assert: (html includesSubstring: '<p class="mention">Diffusion restreinte – version 1.2 – 16/12/2026</p>').
	self assert: (html includesSubstring: '<h2>Périmètre</h2>').
	self assert: (html includesSubstring: '<em>site</em>').
	self assert: (html includesSubstring: '<h2>Hypothèses</h2>' , String lf , '<p class="note">(non renseigné)</p>').
	self assert: (html includesSubstring: '<th>Niveau</th><th>Description</th>').
	self assert: (html includesSubstring: '<strong>Aucun</strong> impact').
	tableau note: '1 sur 2 lignes'.
	self assert: (export html contenu includesSubstring: '<h2>Échelle de gravité</h2>' , String lf , '<p class="note">Filtre : 1 sur 2 lignes</p>').
	export ecrireHtmlDans: dossier / 'cadre.html'.
	self assert: (dossier / 'cadre.html') exists
]

{ #category : 'tests' }
EbiosRMExportationTest >> testPng [
	"The drawing receives the marking and the version, written above it."

	| dessin |
	dessin := EbiosRMEssaiDessinExport new.
	export ecrirePng: (EbiosRMContenuDessin titre: 'Radar' dessin: dessin largeur: 300) dans: dossier / 'radar.png'.
	self assert: dessin fichier equals: dossier / 'radar.png'.
	self assert: dessin largeur equals: 600.
	self assert: dessin entete equals: #( 'DIFFUSION RESTREINTE' 'Biotech – version 1.2 – 16/12/2026' )
]
