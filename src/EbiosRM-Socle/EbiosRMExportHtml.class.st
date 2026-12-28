"
I build a deliverable as a single HTML file: title, protection marking, version, sections with formatted texts (EbiosRMTexteEnrichi), tables and PNG images. The images are inside the file (data URLs): the file can be mailed or archived alone.

Printed (or saved as PDF) from a browser, each page carries the protection marking and the version in its top margin, and its number in the bottom margin (CSS page margin boxes). On screen, the same marking heads the page.

Firefox ignores the page margin boxes (essai W1). For it alone, the content is cut into blocks, each one a table whose header row holds the marking and the version: a browser prints the header of a table again on each page the table spans. Elsewhere, these tables are shown as plain blocks and their header is hidden, so that Chromium and Edge do not print the marking twice. Firefox gets no page number. #simulerFirefox writes the page as Firefox prints it, without margin boxes, to check this header in Chromium (outils/tout.sh).

A long document (the report of a study, J54) has parts: #ajouterPartie:niveau:nouvellePage: writes a heading of level 2 (a workshop, which may begin a page) or 3 (an activity), and #avecSommaire: puts a table of contents with links after the title, made of these parts; the titles of the pieces (#ajouterTitre:) go one level below (#niveauTitres:).

Images are given twice as many pixels as their displayed width, so that they stay sharp when printed or zoomed. A wide image (#ajouterImagePaysage:legende:) is printed alone on a landscape page.

	(EbiosRMExportHtml titre: 'Rapport' mention: 'Diffusion restreinte' version: '1.0')
		ajouterTitre: 'Contexte';
		ajouterTexte: 'Un **mot**';
		ecrireDans: aFileReference
"
Class {
	#name : 'EbiosRMExportHtml',
	#superclass : 'Object',
	#instVars : [
		'titre',
		'mention',
		'version',
		'date',
		'corps',
		'titreEnAttente',
		'morceaux',
		'simulation',
		'niveauTitres',
		'sommaire',
		'presentation',
		'classeMorceau',
		'dernierTitre'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMExportHtml class >> titre: unTitre mention: uneMention version: uneVersion [

	^ self new titre: unTitre mention: uneMention version: uneVersion
]

{ #category : 'building' }
EbiosRMExportHtml >> ajouterImage: desOctetsPng largeur: uneLargeur legende: uneLegende [
	"Add a PNG image shown uneLargeur CSS pixels wide (at most the width of the page)."

	corps
		nextPutAll: '<figure><img alt="' , (self echapper: uneLegende) , '" style="width: ' , uneLargeur printString , 'px" src="data:image/png;base64,';
		nextPutAll: desOctetsPng base64Encoded;
		nextPutAll: '">' , (self legende: uneLegende) , '</figure>';
		lf
]

{ #category : 'building' }
EbiosRMExportHtml >> ajouterImagePaysage: desOctetsPng legende: uneLegende [
	"Add a wide PNG image (an attack graph). Printed, it takes a landscape page of its own, at the full width of the page; on screen, the width of the text. A title written just before goes on that page too: left on the portrait page, it was printed alone at the bottom of a page, or on a page of its own (essai W1, Edge)."

	self enPaysage: [
		corps
			nextPutAll: '<figure class="paysage"><img alt="' , (self echapper: uneLegende) , '" src="data:image/png;base64,';
			nextPutAll: desOctetsPng base64Encoded;
			nextPutAll: '">' , (self legende: uneLegende) , '</figure>' ]
]

{ #category : 'building' }
EbiosRMExportHtml >> ajouterTableau: desEntetes lignes: desLignes [
	"Add a table. Each cell is a value (string, number, boolean or nil) or the text typed in a formatted field, given as an association #texte -> source."

	self ecrireEntetes: desEntetes.
	desLignes do: [ :ligne | self ecrireLigne: ligne ].
	corps nextPutAll: '</tbody></table>'; lf
]

{ #category : 'building' }
EbiosRMExportHtml >> ajouterNote: unTexte [
	"Add a plain paragraph in small type, such as the filter of a partial table."

	corps nextPutAll: '<p class="note">' , (self echapper: unTexte) , '</p>'; lf
]

{ #category : 'building' }
EbiosRMExportHtml >> ajouterTexte: uneSource [
	"Add a text typed in a formatted field."

	corps nextPutAll: '<div class="texte">' , (EbiosRMTexteEnrichi htmlDe: uneSource) , '</div>'; lf
]

{ #category : 'building' }
EbiosRMExportHtml >> ajouterTitre: unTitre [
	"The title of a piece, at the level #niveauTitres."

	dernierTitre := unTitre.
	self ecrireTitre: '<h' , niveauTitres printString , '>' , (self echapper: unTitre) , '</h' , niveauTitres printString , '>'
]

{ #category : 'private' }
EbiosRMExportHtml >> ecrireTitre: unHtml [
	"Titles that follow each other stay together: a landscape page takes them all (#enPaysage:)."

	| debut |
	debut := (titreEnAttente notNil and: [ titreEnAttente value = corps position ])
		         ifTrue: [ titreEnAttente key ]
		         ifFalse: [ corps position ].
	corps nextPutAll: unHtml; lf.
	titreEnAttente := debut -> corps position
]

{ #category : 'building' }
EbiosRMExportHtml >> ajouterPartie: unTitre niveau: unNiveau nouvellePage: aBoolean [
	"A heading that the table of contents lists: level 2 or 3. aBoolean: it begins a printed page."

	| ancre |
	aBoolean ifTrue: [
		self couper.
		classeMorceau := 'nouvelle-page' ].
	ancre := 'partie' , (sommaire size + 1) printString.
	sommaire add: { unNiveau. unTitre. ancre }.
	self ecrireTitre: '<h' , unNiveau printString , ' id="' , ancre , '" class="partie">' , (self echapper: unTitre)
		, ((unNiveau = 2 and: [ presentation notNil ]) ifTrue: [ '<a class="retour" href="#sommaire">Sommaire</a>' ] ifFalse: [ '' ]) , '</h' , unNiveau printString , '>'
]

{ #category : 'building' }
EbiosRMExportHtml >> avecSommaire: desLignes [
	"Put after the title the lines given, then the table of contents. To be called before the parts."

	presentation := desLignes
]

{ #category : 'accessing' }
EbiosRMExportHtml >> niveauTitres: unNiveau [
	"The level of the titles of the pieces: 2 by default, 3 or 4 inside parts."

	niveauTitres := unNiveau
]

{ #category : 'private' }
EbiosRMExportHtml >> htmlSommaire [
	"Nested lists: the parts of level 2, and theirs of level 3."

	^ String streamContents: [ :s |
		  | ouvert |
		  presentation do: [ :ligne | s nextPutAll: '<p class="presentation">' , (self echapper: ligne) , '</p>'; lf ].
		  s nextPutAll: '<nav id="sommaire"><h2>Sommaire</h2>'; lf; nextPutAll: '<ul>'.
		  ouvert := false.
		  sommaire doWithIndex: [ :partie :i |
			  | lien |
			  lien := '<a href="#' , partie third , '">' , (self echapper: partie second) , '</a>'.
			  partie first = 2
				  ifTrue: [
					  ouvert ifTrue: [ s nextPutAll: '</ul>' ].
					  ouvert := false.
					  i > 1 ifTrue: [ s nextPutAll: '</li>'; lf ].
					  s nextPutAll: '<li>' , lien ]
				  ifFalse: [
					  ouvert ifFalse: [ s nextPutAll: '<ul>' ].
					  ouvert := true.
					  s nextPutAll: '<li>' , lien , '</li>' ] ].
		  ouvert ifTrue: [ s nextPutAll: '</ul>' ].
		  sommaire ifNotEmpty: [ s nextPutAll: '</li>' ].
		  s nextPutAll: '</ul></nav>'; lf ]
]

{ #category : 'private' }
EbiosRMExportHtml >> cellule: valeur [

	valeur ifNil: [ ^ '' ].
	(valeur isKindOf: Association) ifTrue: [ ^ EbiosRMTexteEnrichi htmlDe: valeur value ].
	valeur isNumber ifTrue: [ ^ EbiosRMExportCsv nombre: valeur ].
	valeur == true ifTrue: [ ^ 'oui' ].
	valeur == false ifTrue: [ ^ 'non' ].
	^ (self echapper: valeur asString) copyReplaceAll: String lf with: '<br>'
]

{ #category : 'accessing' }
EbiosRMExportHtml >> contenu [
	"Answer the whole HTML page."

	^ String empty join: self morceauxDeLaPage
]

{ #category : 'private' }
EbiosRMExportHtml >> morceauxDeLaPage [
	"The page as a list of strings: a report with many images takes tens of megabytes, and one long dash makes each character of a string take four bytes (J56)."

	| premier suite tete |
	tete := String streamContents: [ :s |
		        s
			        nextPutAll: '<!DOCTYPE html>'; lf;
			        nextPutAll: '<html lang="fr">'; lf;
			        nextPutAll: '<head>'; lf;
			        nextPutAll: '<meta charset="utf-8">'; lf;
			        nextPutAll: '<title>' , (self echapper: titre) , '</title>'; lf;
			        nextPutAll: '<style>'; lf;
			        nextPutAll: self feuilleDeStyle; lf;
			        nextPutAll: '</style>'; lf;
			        nextPutAll: '</head>'; lf;
			        nextPutAll: '<body>'; lf;
			        nextPutAll: '<p class="mention">' , (self echapper: self ligneMention) , '</p>'; lf ].
	self couper.
	"The title goes in the first block, under the header Firefox prints, with the table of contents and what follows on the same page: a second block there would print a second header."
	premier := presentation ifNil: [ '' ] ifNotNil: [ self htmlSommaire ].
	suite := morceaux.
	(morceaux notEmpty and: [ morceaux first key isEmpty ]) ifTrue: [
		premier := premier , morceaux first value.
		suite := morceaux allButFirst ].
	^ { tete. (String streamContents: [ :s | self ecrireMorceau: '' -> premier sur: s avecTitre: true ]) }
	  , (suite collect: [ :morceau | String streamContents: [ :s | self ecrireMorceau: morceau sur: s avecTitre: false ] ]) asArray
	  , { ('</body>' , String lf , '</html>' , String lf) }
]

{ #category : 'private' }
EbiosRMExportHtml >> couper [
	"End the current block of the page, if it holds anything."

	corps position = 0 ifTrue: [ ^ self ].
	morceaux add: classeMorceau -> corps contents.
	classeMorceau := ''.
	corps := String new writeStream.
	titreEnAttente := nil
]

{ #category : 'accessing' }
EbiosRMExportHtml >> date: aDate [

	date := aDate
]

{ #category : 'writing' }
EbiosRMExportHtml >> ecrireDans: aFileReference [
	"Write the page in UTF-8, beside the target first, then in its place."

	| temporaire |
	temporaire := aFileReference parent / (aFileReference basename , '.partiel').
	temporaire ensureDelete.
	temporaire binaryWriteStreamDo: [ :s | self morceauxDeLaPage do: [ :morceau | s nextPutAll: morceau utf8Encoded ] ].
	aFileReference ensureDelete.
	temporaire renameTo: aFileReference basename
]

{ #category : 'private' }
EbiosRMExportHtml >> ecrireMorceau: uneAssociation sur: aStream avecTitre: avecTitre [
	"A block of the page (its CSS class: '', 'paysage' or 'nouvelle-page' -> html), in its table whose header is printed on each page by Firefox. The first block holds the title of the document."

	aStream
		nextPutAll: '<table class="cadre-page' , (uneAssociation key ifEmpty: [ '' ] ifNotEmpty: [ :classe | ' ' , classe ]) , '">';
		nextPutAll: '<thead><tr><td><p class="entete-secours"><b>' , (self echapper: mention asUppercase) , '</b> – ' , (self echapper: titre , ' – version ' , version) , '</p></td></tr></thead>';
		nextPutAll: '<tbody><tr><td>'; lf.
	avecTitre ifTrue: [ aStream nextPutAll: '<h1>' , (self echapper: titre) , '</h1>'; lf ].
	aStream
		nextPutAll: uneAssociation value;
		nextPutAll: '</td></tr></tbody></table>'; lf
]

{ #category : 'private' }
EbiosRMExportHtml >> echapper: aString [

	^ EbiosRMTexteHtml echapper: aString asString
]

{ #category : 'private' }
EbiosRMExportHtml >> echapperCss: aString [
	"Answer aString as a CSS string literal."

	^ String streamContents: [ :s |
		  s nextPut: $".
		  aString do: [ :c |
			  ('"\' includes: c)
				  ifTrue: [ s nextPut: $\; nextPut: c ]
				  ifFalse: [
					  c isSeparator
						  ifTrue: [ s nextPut: $  ]
						  ifFalse: [ s nextPut: c ] ] ].
		  s nextPut: $" ]
]

{ #category : 'private' }
EbiosRMExportHtml >> feuilleDeStyle [

	^ String streamContents: [ :s |
		  s
			  nextPutAll: 'body { font-family: "Source Sans Pro", "Source Sans 3", "Segoe UI", sans-serif; font-size: 11pt; color: #1a1a1a; max-width: 980px; margin: 1em auto; padding: 0 1em; }'; lf;
			  nextPutAll: 'h1 { font-size: 20pt; margin: 0.2em 0 0.6em; }'; lf;
			  nextPutAll: 'h2 { font-size: 14pt; margin: 1.2em 0 0.4em; break-after: avoid; }'; lf;
			  nextPutAll: 'h3 { font-size: 12pt; margin: 1em 0 0.3em; break-after: avoid; }'; lf;
			  nextPutAll: 'h4 { font-size: 11pt; margin: 1em 0 0.3em; break-after: avoid; }'; lf;
			  nextPutAll: 'h2.partie { font-size: 17pt; border-bottom: 2px solid #35507a; color: #35507a; }'; lf;
			  nextPutAll: 'h3.partie { font-size: 14pt; color: #35507a; }'; lf;
			  nextPutAll: 'a.retour { float: right; font-size: 9pt; font-weight: normal; }'; lf;
			  nextPutAll: 'p.presentation { margin: 0.2em 0; }'; lf;
			  nextPutAll: '#sommaire ul { list-style: none; margin: 0; padding: 0; }'; lf;
			  nextPutAll: '#sommaire li { margin: 0.5em 0 0; font-weight: bold; }'; lf;
			  nextPutAll: '#sommaire li li { margin: 0.1em 0 0 1.5em; font-weight: normal; }'; lf;
			  nextPutAll: '#sommaire a { text-decoration: none; }'; lf;
			  nextPutAll: '.mention { font-weight: bold; text-transform: uppercase; letter-spacing: 0.05em; color: #b00020; margin: 0; }'; lf;
			  nextPutAll: 'table.donnees { border-collapse: collapse; width: calc(100% - 2px); margin: 0.5em 1px; }'; lf;
			  nextPutAll: '.donnees th, .donnees td { border: 1px solid #999; padding: 3px 6px; vertical-align: top; text-align: left; }'; lf;
			  nextPutAll: '.donnees th { background: #e8ecf2; }'; lf;
			  nextPutAll: '.donnees td.nombre { text-align: right; }'; lf;
			  nextPutAll: '.donnees tr.groupe th { background: #cfd8e6; text-align: center; text-transform: uppercase; }'; lf;
			  nextPutAll: '.donnees tr.groupe { break-after: avoid; }'; lf;
			  nextPutAll: '.donnees td p { margin: 0; }'; lf;
			  nextPutAll: '.donnees tr, figure { break-inside: avoid; }'; lf;
			  nextPutAll: '.fiche { border: 1px solid #999; margin: 1em 0; break-inside: avoid; }'; lf;
			  nextPutAll: '.fiche > h2, .fiche > h3, .fiche > h4 { font-size: 13pt; margin: 0; padding: 4px 8px; background: #cfd8e6; }'; lf;
			  nextPutAll: '.fiche div { padding: 4px 8px; border-top: 1px solid #ccc; }'; lf;
			  nextPutAll: '.fiche div > h3, .fiche div > h4, .fiche div > h5 { font-size: 11pt; margin: 0 0 2px; }'; lf;
			  nextPutAll: '.fiche p, .fiche ul { margin: 0; }'; lf;
			  nextPutAll: '.fiche table.donnees { margin: 2px 0; }'; lf;
			  nextPutAll: 'p.note { font-size: 9pt; color: #555; margin: 0.2em 0; }'; lf;
			  nextPutAll: 'table.cadre-page, .cadre-page > thead, .cadre-page > tbody, .cadre-page > * > tr, .cadre-page > * > tr > td { display: block; margin: 0; padding: 0; border: none; }'; lf;
			  nextPutAll: '.cadre-page > thead { display: none; }'; lf;
			  nextPutAll: 'figure { margin: 0.8em 0; }'; lf;
			  nextPutAll: 'img { max-width: 100%; height: auto; }'; lf;
			  nextPutAll: 'figcaption { font-style: italic; font-size: 10pt; }'; lf;
			  nextPutAll: EbiosRMTexteHtml feuilleDeStyle; lf;
			  nextPutAll: '@page { size: A4; margin: 20mm 15mm;'; lf.
		  simulation ifFalse: [
			  s
				  nextPutAll: '  @top-left { content: ' , (self echapperCss: mention asUppercase) , '; font: bold 9pt sans-serif; color: #b00020; white-space: nowrap; }'; lf;
				  nextPutAll: '  @top-right { content: ' , (self echapperCss: titre , ' – version ' , version) , '; font: 8pt sans-serif; }'; lf;
				  nextPutAll: '  @bottom-left { content: ' , (self echapperCss: mention asUppercase) , '; font: bold 9pt sans-serif; color: #b00020; }'; lf;
				  nextPutAll: '  @bottom-right { content: "Page " counter(page) " / " counter(pages); font: 9pt sans-serif; }'; lf ].
		  s
			  nextPutAll: '}'; lf;
			  nextPutAll: '@page paysage { size: A4 landscape; }'; lf;
			  nextPutAll: 'figure.paysage img { width: 100%; }'; lf;
			  nextPutAll: '@media print { body { max-width: none; margin: 0; padding: 0; } .mention, a.retour { display: none; } #sommaire a { color: inherit; } table.cadre-page.nouvelle-page { break-before: page; } section.paysage { page: paysage; } }'; lf.
		  "Firefox alone answers to -moz-appearance; the simulation applies its rules everywhere."
		  simulation
			  ifTrue: [ s nextPutAll: '@media print {'; lf; nextPutAll: self reglesSecours; nextPutAll: '}'; lf ]
			  ifFalse: [ s nextPutAll: '@media print { @supports (-moz-appearance: none) {'; lf; nextPutAll: self reglesSecours; nextPutAll: '} }'; lf ] ]
]

{ #category : 'initialization' }
EbiosRMExportHtml >> initialize [

	super initialize.
	corps := String new writeStream.
	morceaux := OrderedCollection new.
	simulation := false.
	niveauTitres := 2.
	sommaire := OrderedCollection new.
	classeMorceau := ''.
	date := Date today
]

{ #category : 'accessing' }
EbiosRMExportHtml >> ligneMention [

	^ mention , ' – version ' , version , ' – ' , (date printFormat: #( 1 2 3 $/ 1 1 2 ))
]

{ #category : 'initialization' }
EbiosRMExportHtml >> titre: unTitre mention: uneMention version: uneVersion [

	titre := unTitre.
	mention := uneMention.
	version := uneVersion
]

{ #category : 'private' }
EbiosRMExportHtml >> reglesSecours [
	"The rules of the header printed on each page by Firefox: the blocks become tables again, with their header."

	^ String streamContents: [ :s |
		  s
			  nextPutAll: '  table.cadre-page { display: table; width: 100%; border-collapse: collapse; }'; lf;
			  nextPutAll: '  .cadre-page > thead { display: table-header-group; }'; lf;
			  nextPutAll: '  .cadre-page > tbody { display: table-row-group; }'; lf;
			  nextPutAll: '  .cadre-page > * > tr { display: table-row; }'; lf;
			  nextPutAll: '  .cadre-page > * > tr > td { display: table-cell; }'; lf;
			  nextPutAll: '  table.cadre-page.paysage { page: paysage; }'; lf;
			  "Firefox does not change page for the named page: the landscape block began in the middle of a page, its header with it (W2). It begins a page, and so does the block after it."
			  nextPutAll: '  table.cadre-page.paysage, table.cadre-page.paysage + table.cadre-page { break-before: page; }'; lf;
			  nextPutAll: '  p.entete-secours { font: 9pt sans-serif; margin: 0 0 4mm; padding-bottom: 1mm; border-bottom: 1px solid #999; }'; lf;
			  nextPutAll: '  p.entete-secours b { color: #b00020; }'; lf ]
]

{ #category : 'testing' }
EbiosRMExportHtml >> simulerFirefox [
	"Write the page as Firefox prints it: no page margin boxes, the header of the blocks on each page. For the checks of outils/tout.sh."

	simulation := true
]

{ #category : 'building' }
EbiosRMExportHtml >> ajouterTableauGroupe: desEntetes lignes: desLignes [
	"Add a table whose first column is written as a heading above the rows that have the same one (the treatment plan of the guide, v1.5, p. 77)."

	| groupe |
	self ecrireEntetes: desEntetes allButFirst.
	desLignes do: [ :ligne |
		ligne first = groupe ifFalse: [
			groupe := ligne first.
			corps nextPutAll: '<tr class="groupe"><th colspan="' , (desEntetes size - 1) printString , '">' , (self cellule: groupe) , '</th></tr>'; lf ].
		self ecrireLigne: ligne allButFirst ].
	corps nextPutAll: '</tbody></table>'; lf
]

{ #category : 'private' }
EbiosRMExportHtml >> ecrireEntetes: desEntetes [

	corps nextPutAll: '<table class="donnees"><thead><tr>'.
	desEntetes do: [ :e | corps nextPutAll: '<th>' , (self echapper: e) , '</th>' ].
	corps nextPutAll: '</tr></thead><tbody>'; lf
]

{ #category : 'private' }
EbiosRMExportHtml >> ecrireLigne: uneLigne [

	corps nextPutAll: '<tr>'.
	uneLigne do: [ :valeur | corps nextPutAll: '<td' , (valeur isNumber ifTrue: [ ' class="nombre"' ] ifFalse: [ '' ]) , '>' , (self cellule: valeur) , '</td>' ].
	corps nextPutAll: '</tr>'; lf
]

{ #category : 'building' }
EbiosRMExportHtml >> enPaysage: aBlock [
	"What aBlock adds is printed on landscape pages of its own, with the title written just before, if any."

	| titreHtml |
	titreHtml := (titreEnAttente notNil and: [ titreEnAttente value = corps position ])
		             ifTrue: [
			             | html |
			             html := corps contents copyFrom: titreEnAttente key + 1 to: titreEnAttente value.
			             corps position: titreEnAttente key.
			             html ]
		             ifFalse: [ '' ].
	titreEnAttente := nil.
	self couper.
	corps
		nextPutAll: '<section class="paysage">';
		nextPutAll: titreHtml.
	aBlock value.
	corps nextPutAll: '</section>'; lf.
	titreEnAttente := nil.
	morceaux add: 'paysage' -> corps contents.
	"The titles of a new page were just before: the landscape page is this page."
	classeMorceau := ''.
	corps := String new writeStream
]

{ #category : 'building' }
EbiosRMExportHtml >> ajouterFiche: unTitre sections: desAssociations [
	"See EbiosRMContenuFiche."

	corps nextPutAll: '<section class="fiche"><h' , niveauTitres printString , '>' , (self echapper: unTitre) , '</h' , niveauTitres printString , '>'; lf.
	desAssociations do: [ :paire |
		corps nextPutAll: '<div><h' , (niveauTitres + 1) printString , '>' , (self echapper: paire key) , '</h' , (niveauTitres + 1) printString , '>'.
		self ecrireBloc: paire value.
		corps nextPutAll: '</div>'; lf ].
	corps nextPutAll: '</section>'; lf
]

{ #category : 'private' }
EbiosRMExportHtml >> ecrireBloc: unContenu [
	"A paragraph, a list, or #tableau -> rows."

	(unContenu isKindOf: Association) ifTrue: [
		corps nextPutAll: '<table class="donnees"><tbody>'.
		unContenu value do: [ :ligne | self ecrireLigne: ligne ].
		corps nextPutAll: '</tbody></table>'.
		^ self ].
	unContenu isEmpty ifTrue: [ ^ corps nextPutAll: '<p class="note">(non renseigné)</p>' ].
	unContenu isString ifTrue: [ ^ corps nextPutAll: '<p>' , (self cellule: unContenu) , '</p>' ].
	corps nextPutAll: '<ul>'.
	unContenu do: [ :texte | corps nextPutAll: '<li>' , (self cellule: texte) , '</li>' ].
	corps nextPutAll: '</ul>'
]

{ #category : 'private' }
EbiosRMExportHtml >> legende: uneLegende [
	"Not under an image that already has it as its title."

	^ uneLegende = dernierTitre
		  ifTrue: [ '' ]
		  ifFalse: [ '<figcaption>' , (self echapper: uneLegende) , '</figcaption>' ]
]
