"
I test the single-file HTML deliverable: marking and version on screen and in each page margin, escaping, formatted texts, tables and embedded images.
"
Class {
	#name : 'EbiosRMExportHtmlTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'private' }
EbiosRMExportHtmlTest >> export [

	^ (EbiosRMExportHtml titre: 'Étude <A&B>' mention: 'Diffusion "restreinte"' version: '2.1')
		  date: (Date newDay: 5 month: 3 year: 2026);
		  yourself
]

{ #category : 'tests' }
EbiosRMExportHtmlTest >> testContenus [

	| export html |
	export := self export.
	export ajouterTitre: 'Contexte & enjeux'.
	export ajouterTexte: 'Un **mot** et % de texte'.
	export ajouterTableau: #( 'Nom' 'Coût' ) lignes: { { 'a<b'. 1.5 }. { #texte -> '- un'. nil } }.
	export ajouterImage: #[ 1 2 3 ] largeur: 300 legende: 'Figure 1'.
	export ajouterImagePaysage: #[ 4 5 6 ] legende: 'Graphe'.
	html := export contenu.
	self assert: (html includesSubstring: '<h2>Contexte &amp; enjeux</h2>').
	self assert: (html includesSubstring: '<p>Un <strong>mot</strong> et % de texte</p>').
	self assert: (html includesSubstring: '<table class="donnees"><thead><tr><th>Nom</th><th>Coût</th></tr></thead>').
	self assert: (html includesSubstring: '<td>a&lt;b</td><td class="nombre">1,5</td>').
	self assert: (html includesSubstring: '<td><ul><li>un</li></ul></td><td></td>').
	self assert: (html includesSubstring: 'style="width: 300px" src="data:image/png;base64,' , #[ 1 2 3 ] base64Encoded , '"').
	self assert: (html includesSubstring: '<section class="paysage"><figure class="paysage">')
]

{ #category : 'tests' }
EbiosRMExportHtmlTest >> testTitreAvecLaPagePaysage [
	"A title written just before a landscape image goes on its page (essai W1: alone on a page in Edge)."

	| export html |
	export := EbiosRMExportHtml titre: 'Essai' mention: 'Diffusion restreinte' version: '1.0'.
	export ajouterTitre: 'Avant'.
	export ajouterTexte: 'Un texte.'.
	export ajouterTitre: '3. Scénario opérationnel'.
	export ajouterImagePaysage: #[ 4 5 6 ] legende: 'Graphe'.
	export ajouterTitre: 'Après'.
	html := export contenu.
	self assert: (html includesSubstring: '<section class="paysage"><h2>3. Scénario opérationnel</h2>' , String lf , '<figure class="paysage">').
	self assert: (html allRangesOfSubstring: '3. Scénario opérationnel') size equals: 1.
	self assert: (html includesSubstring: '<h2>Avant</h2>').
	self assert: (html indexOfSubCollection: '<h2>Après</h2>') > (html indexOfSubCollection: '</section>')
]

{ #category : 'tests' }
EbiosRMExportHtmlTest >> testFichierUtf8 [

	| fichier |
	fichier := FileSystem memory / 'rapport é.html'.
	self export ecrireDans: fichier.
	self assert: (fichier binaryReadStream upToEnd utf8Decoded includesSubstring: '<title>Étude &lt;A&amp;B&gt;</title>').
	self deny: (fichier parent / 'rapport é.html.partiel') exists
]

{ #category : 'tests' }
EbiosRMExportHtmlTest >> testMentionEtVersion [
	"On screen at the top; printed, in the margins of every page, with the page number."

	| html |
	html := self export contenu.
	self assert: (html includesSubstring: '<p class="mention">Diffusion &quot;restreinte&quot; – version 2.1 – 05/03/2026</p>').
	self assert: (html includesSubstring: '@top-left { content: "DIFFUSION \"RESTREINTE\""').
	self assert: (html includesSubstring: '@bottom-left { content: "DIFFUSION \"RESTREINTE\""').
	self assert: (html includesSubstring: '@top-right { content: "Étude <A&B> – version 2.1"').
	self assert: (html includesSubstring: 'counter(page) " / " counter(pages)')
]

{ #category : 'tests' }
EbiosRMExportHtmlTest >> testEnteteDeSecoursPourFirefox [
	"Firefox ignores the page margin boxes: each block of the page is a table whose header (marking, version) it prints on each page. The others show the blocks as they are and hide the header."

	| export html |
	export := self export.
	export ajouterTitre: 'Avant'.
	export ajouterTexte: 'Un texte.'.
	export ajouterImagePaysage: #[ 4 5 6 ] legende: 'Graphe'.
	export ajouterTitre: 'Après'.
	html := export contenu.
	self assert: (html allRangesOfSubstring: '<table class="cadre-page') size equals: 3.
	self assert: (html includesSubstring: '<table class="cadre-page paysage">').
	self assert: (html allRangesOfSubstring: '<p class="entete-secours"><b>DIFFUSION &quot;RESTREINTE&quot;</b> – Étude &lt;A&amp;B&gt; – version 2.1</p>') size equals: 3.
	self assert: (html includesSubstring: '.cadre-page > thead { display: none; }').
	self assert: (html includesSubstring: '@media print { @supports (-moz-appearance: none) {').
	self assert: (html includesSubstring: '@top-left').
	export simulerFirefox.
	html := export contenu.
	self deny: (html includesSubstring: '@top-left').
	self deny: (html includesSubstring: '@supports').
	self assert: (html includesSubstring: '.cadre-page > thead { display: table-header-group; }')
]

{ #category : 'tests' }
EbiosRMExportHtmlTest >> testTableauGroupeEnPaysage [
	"J50: the first column becomes headings; the table, its title and its notes are on landscape pages; the CSV file keeps the column."

	| export html contenu |
	contenu := EbiosRMContenuTableau titre: 'Plan' entetes: #( 'Catégorie' 'Mesure' ) lignes: #( #( 'Défense' 'A' ) #( 'Défense' 'B' ) #( 'Résilience' 'C' ) ).
	contenu
		grouperParPremiereColonne;
		enPaysage;
		note: '3 sur 4';
		remarque: 'Colonnes masquées'.
	export := EbiosRMExportHtml titre: 'Rapport' mention: 'Public' version: '1.0'.
	export ajouterTitre: 'Avant'.
	contenu ajouterA: export.
	export ajouterTitre: 'Après'.
	html := export contenu.
	self assert: (html includesSubstring: '<thead><tr><th>Mesure</th></tr></thead>').
	self assert: ('<tr class="groupe">' split: html) size equals: 3.
	self assert: (html includesSubstring: '<tr class="groupe"><th colspan="1">Défense</th></tr>').
	self assert: (html includesSubstring: '<h2>Plan</h2>').
	self assert: (html includesSubstring: '<p class="note">Colonnes masquées</p>').
	self assert: ('<section class="paysage">' split: html) size equals: 2.
	self assert: (html indexOfSubCollection: '</section>') < (html indexOfSubCollection: '<h2>Après</h2>').
	self assert: contenu lignesCsv first equals: #( 'Catégorie' 'Mesure' ).
	self assert: contenu lignesCsv second equals: #( 'Défense' 'A' )
]

{ #category : 'tests' }
EbiosRMExportHtmlTest >> testFiche [
	"J52: a paragraph, a list, a table, an empty block."

	| export html |
	export := EbiosRMExportHtml titre: 'Rapport' mention: 'Public' version: '1.0'.
	(EbiosRMContenuFiche titre: 'RR1 — Vol <R&D>' sections: {
			 ('Description' -> 'Un texte').
			 ('Mesures' -> #( 'MS1' 'MS2' )).
			 ('Estimation' -> (#tableau -> #( #( 'Initial' 'G3' ) ))).
			 ('Gestion' -> '') }) ajouterA: export.
	html := export contenu.
	self assert: (html includesSubstring: '<section class="fiche"><h2>RR1 — Vol &lt;R&amp;D&gt;</h2>').
	self assert: (html includesSubstring: '<div><h3>Description</h3><p>Un texte</p></div>').
	self assert: (html includesSubstring: '<ul><li>MS1</li><li>MS2</li></ul>').
	self assert: (html includesSubstring: '<table class="donnees"><tbody><tr><td>Initial</td><td>G3</td></tr>').
	self assert: (html includesSubstring: '<h3>Gestion</h3><p class="note">(non renseigné)</p>')
]

{ #category : 'tests' }
EbiosRMExportHtmlTest >> testPartiesEtSommaire [
	"J54: a table of contents with links, workshops that begin a page, titles that go together on a landscape page, no legend that repeats a title."

	| export html |
	export := EbiosRMExportHtml titre: 'Rapport' mention: 'Public' version: '1.0'.
	export avecSommaire: #( 'Méthode <EBIOS>' ).
	export ajouterPartie: 'Atelier 1' niveau: 2 nouvellePage: false.
	export ajouterPartie: '1a. Cadre' niveau: 3 nouvellePage: false.
	export niveauTitres: 4.
	export ajouterTitre: 'Objectifs'.
	export ajouterTexte: 'Un texte.'.
	export ajouterPartie: 'Atelier 2' niveau: 2 nouvellePage: true.
	export ajouterPartie: '2a. Sources' niveau: 3 nouvellePage: false.
	export ajouterTitre: 'Graphe'.
	export ajouterImagePaysage: #[ 4 5 6 ] legende: 'Graphe'.
	export ajouterPartie: 'Annexes' niveau: 2 nouvellePage: true.
	export ajouterTexte: 'Fin.'.
	html := export contenu.
	self assert: (html includesSubstring: '<p class="presentation">Méthode &lt;EBIOS&gt;</p>').
	self assert: (html includesSubstring: '<ul><li><a href="#partie1">Atelier 1</a><ul><li><a href="#partie2">1a. Cadre</a></li></ul></li>').
	self assert: (html includesSubstring: '<li><a href="#partie5">Annexes</a></li></ul></nav>').
	self assert: (html includesSubstring: '<h3 id="partie2" class="partie">1a. Cadre</h3>').
	self assert: (html includesSubstring: '<h4>Objectifs</h4>').
	self assert: (html allRangesOfSubstring: '<table class="cadre-page nouvelle-page">') size equals: 1.
	"What follows the table of contents on its page is in its block: Firefox prints one header there."
	self assert: (html allRangesOfSubstring: '<table class="cadre-page') size equals: 3.
	self assert: (html indexOfSubCollection: '<section class="paysage"><h2 id="partie3"') > 0.
	self assert: (html allRangesOfSubstring: 'id="partie3"') size equals: 1.
	self deny: (html includesSubstring: '<figcaption>').
	self assert: (html allRangesOfSubstring: '<h1>') size equals: 1
]
