"
I build a deliverable as a Word document (.docx), with the same messages as EbiosRMExportHtml, so that the report and the pieces of the pages (EbiosRMContenuExport) go into either (prototype of J64). I need no other program: a .docx is a zip of XML files, and I write them.

- Each page has the marking and the version in its header, its number and the number of pages in its footer.
- What #enPaysage: adds makes a section of its own, in landscape; it has its own header, as wide as the page.
- The table of contents is a field of Word already filled in, with links but without page numbers: numbers need a layout, that only Word does, and asking Word to compute them at the opening shows a warning. In Word, the user can update it.
- The headings are real ones (Titre 1 to Titre 4): navigation pane, table of contents, accessibility. A table repeats its header row on each page, and does not cut a row between two pages.
- The images are PNG, with their legend as alternative text.

The parts whose order matters follow the schema of ECMA-376: Word refuses a file that does not.
"
Class {
	#name : 'EbiosRMExportDocx',
	#superclass : 'Object',
	#instVars : [
		'titre',
		'mention',
		'version',
		'date',
		'corps',
		'titreEnAttente',
		'niveauTitres',
		'sommaire',
		'presentation',
		'dernierTitre',
		'relations',
		'images',
		'listes',
		'paysage',
		'signets',
		'finSection',
		'separation'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'instance creation' }
EbiosRMExportDocx class >> titre: unTitre mention: uneMention version: uneVersion [

	^ self new titre: unTitre mention: uneMention version: uneVersion
]

{ #category : 'converting' }
EbiosRMExportDocx class >> echapper: aString [
	"XML has no way to write most control characters: they are left out."

	^ EbiosRMTexteHtml echapper: (aString reject: [ :c | c asInteger < 32 and: [ (c = Character tab or: [ c = Character lf or: [ c = Character cr ] ]) not ] ])
]

{ #category : 'converting' }
EbiosRMExportDocx class >> texte: aString proprietes: desProprietes [
	"A run, its line breaks kept."

	^ String streamContents: [ :s |
		  s nextPutAll: '<w:r>'.
		  desProprietes ifNotEmpty: [ s nextPutAll: '<w:rPr>' , desProprietes , '</w:rPr>' ].
		  (self lignesDe: aString)
			  do: [ :ligne | s nextPutAll: '<w:t xml:space="preserve">' , (self echapper: ligne) , '</w:t>' ]
			  separatedBy: [ s nextPutAll: '<w:br/>' ].
		  s nextPutAll: '</w:r>' ]
]

{ #category : 'converting' }
EbiosRMExportDocx class >> lignesDe: aString [
	"The lines, with an empty one after a last line break: #lines leaves it out."

	(aString notEmpty and: [ aString last = Character lf or: [ aString last = Character cr ] ]) ifTrue: [ ^ aString lines copyWith: '' ].
	^ aString lines
]

{ #category : 'building' }
EbiosRMExportDocx >> ajouterFiche: unTitre sections: desAssociations [
	"See EbiosRMContenuFiche."

	self ecrireTitre: unTitre niveau: niveauTitres.
	desAssociations do: [ :paire |
		self ecrireTitre: paire key niveau: niveauTitres + 1.
		self ecrireBloc: paire value ]
]

{ #category : 'building' }
EbiosRMExportDocx >> ajouterImage: desOctetsPng largeur: uneLargeur legende: uneLegende [
	"Add a PNG image shown uneLargeur CSS pixels wide (1/96 inch), at most the width of the page."

	self image: desOctetsPng largeur: (uneLargeur * 9525 min: self largeurTexte * 635) legende: uneLegende
]

{ #category : 'building' }
EbiosRMExportDocx >> ajouterImagePaysage: desOctetsPng legende: uneLegende [

	self enPaysage: [ self image: desOctetsPng largeur: self largeurTexte * 635 legende: uneLegende ]
]

{ #category : 'building' }
EbiosRMExportDocx >> ajouterNote: unTexte [

	self paragraphe: unTexte style: 'Note'
]

{ #category : 'building' }
EbiosRMExportDocx >> ajouterPartie: unTitre niveau: unNiveau nouvellePage: aBoolean [
	"A heading that the table of contents lists: level 2 or 3."

	| signet |
	signet := '_Toc' , (100000 + sommaire size + 1) printString.
	sommaire add: { unNiveau. unTitre. signet }.
	self ecrireTitre: unTitre niveau: unNiveau signet: signet nouvellePage: aBoolean
]

{ #category : 'building' }
EbiosRMExportDocx >> ajouterTableau: desEntetes lignes: desLignes [

	self tableau: desEntetes lignes: (desLignes collect: [ :l | #ligne -> l ])
]

{ #category : 'building' }
EbiosRMExportDocx >> ajouterTableauGroupe: desEntetes lignes: desLignes [
	"The first column is written as a heading above the rows that have the same one."

	| groupe |
	self tableau: desEntetes allButFirst lignes: (Array streamContents: [ :s |
			 desLignes do: [ :ligne |
				 ligne first = groupe ifFalse: [
					 groupe := ligne first.
					 s nextPut: #groupe -> groupe ].
				 s nextPut: #ligne -> ligne allButFirst ] ])
]

{ #category : 'building' }
EbiosRMExportDocx >> ajouterTexte: uneSource [
	"Add a text typed in a formatted field."

	titreEnAttente := nil.
	corps nextPutAll: (EbiosRMTexteDocx de: uneSource export: self style: nil)
]

{ #category : 'building' }
EbiosRMExportDocx >> ajouterTitre: unTitre [

	dernierTitre := unTitre.
	self ecrireTitre: unTitre niveau: niveauTitres
]

{ #category : 'building' }
EbiosRMExportDocx >> avecSommaire: desLignes [

	presentation := desLignes
]

{ #category : 'private' }
EbiosRMExportDocx >> cellule: valeur largeur: uneLargeur fond: uneCouleur colonnes: unNombre gras: aBoolean [

	| centre |
	corps nextPutAll: '<w:tc><w:tcPr><w:tcW w:w="' , uneLargeur printString , '" w:type="dxa"/>'.
	unNombre > 1 ifTrue: [ corps nextPutAll: '<w:gridSpan w:val="' , unNombre printString , '"/>' ].
	uneCouleur ifNotNil: [ corps nextPutAll: '<w:shd w:val="clear" w:color="auto" w:fill="' , uneCouleur , '"/>' ].
	corps nextPutAll: '</w:tcPr>'.
	centre := (valeur isKindOf: Association) ifTrue: [ EbiosRMTexteDocx de: valeur value export: self style: 'Cellule' ] ifFalse: [ '' ].
	centre ifEmpty: [
		centre := '<w:p><w:pPr><w:pStyle w:val="Cellule"/>' , (valeur isNumber ifTrue: [ '<w:jc w:val="right"/>' ] ifFalse: [ '' ]) , '</w:pPr>'
		          , (self class texte: (self texteDe: valeur) proprietes: (aBoolean ifTrue: [ '<w:b/>' ] ifFalse: [ '' ])) , '</w:p>' ].
	corps nextPutAll: centre; nextPutAll: '</w:tc>'
]

{ #category : 'private' }
EbiosRMExportDocx >> texteDe: valeur [
	"As in the HTML tables."

	valeur ifNil: [ ^ '' ].
	(valeur isKindOf: Association) ifTrue: [ ^ EbiosRMTexteEnrichi texteBrutDe: valeur value ].
	valeur isNumber ifTrue: [ ^ EbiosRMExportCsv nombre: valeur ].
	valeur == true ifTrue: [ ^ 'oui' ].
	valeur == false ifTrue: [ ^ 'non' ].
	^ valeur asString
]

{ #category : 'accessing' }
EbiosRMExportDocx >> date: aDate [

	date := aDate
]

{ #category : 'writing' }
EbiosRMExportDocx >> ecrireDans: aFileReference [
	"Beside the target first, then in its place."

	| temporaire archive |
	archive := ZipArchive new.
	self fichiers do: [ :paire | archive addDeflateString: paire value utf8Encoded as: paire key ].
	images doWithIndex: [ :octets :i | archive addString: octets as: 'word/media/image' , i printString , '.png' ].
	temporaire := aFileReference parent / (aFileReference basename , '.partiel').
	temporaire ensureDelete.
	archive writeToFile: temporaire.
	aFileReference ensureDelete.
	temporaire renameTo: aFileReference basename
]

{ #category : 'private' }
EbiosRMExportDocx >> ecrireBloc: unContenu [
	"A paragraph, a list, or #tableau -> rows."

	(unContenu isKindOf: Association) ifTrue: [ ^ self tableau: nil lignes: (unContenu value collect: [ :l | #ligne -> l ]) ].
	unContenu isEmpty ifTrue: [ ^ self ajouterNote: '(non renseigné)' ].
	unContenu isString ifTrue: [ ^ self paragraphe: unContenu style: nil ].
	self listeDe: unContenu
]

{ #category : 'private' }
EbiosRMExportDocx >> ecrireTitre: unTitre niveau: unNiveau [

	self ecrireTitre: unTitre niveau: unNiveau signet: nil nouvellePage: false
]

{ #category : 'private' }
EbiosRMExportDocx >> ecrireTitre: unTitre niveau: unNiveau signet: unSignet nouvellePage: aBoolean [
	"Level 2 of the HTML page is Titre 1 of Word: the title of the document has its own style. Titles that follow each other stay together: a landscape section takes them all."

	| debut |
	debut := (titreEnAttente notNil and: [ titreEnAttente value = corps position ]) ifTrue: [ titreEnAttente key ] ifFalse: [ corps position ].
	corps nextPutAll: '<w:p><w:pPr><w:pStyle w:val="Titre' , (unNiveau - 1 min: 4) printString , '"/>'.
	aBoolean ifTrue: [ corps nextPutAll: '<w:pageBreakBefore/>' ].
	corps nextPutAll: '</w:pPr>'.
	unSignet ifNotNil: [
		signets := signets + 1.
		corps nextPutAll: '<w:bookmarkStart w:id="' , signets printString , '" w:name="' , unSignet , '"/>' ].
	corps nextPutAll: (self class texte: unTitre proprietes: '').
	unSignet ifNotNil: [ corps nextPutAll: '<w:bookmarkEnd w:id="' , signets printString , '"/>' ].
	corps nextPutAll: '</w:p>'; lf.
	titreEnAttente := debut -> corps position
]

{ #category : 'building' }
EbiosRMExportDocx >> enPaysage: aBlock [
	"What aBlock adds makes a landscape section, with the titles written just before."

	| titres |
	titres := ''.
	(titreEnAttente notNil and: [ titreEnAttente value = corps position ]) ifTrue: [
		titres := corps contents copyFrom: titreEnAttente key + 1 to: titreEnAttente value.
		corps position: titreEnAttente key ].
	titreEnAttente := nil.
	"Nothing since the last landscape section: ending one more would give an empty page."
	(corps position > finSection or: [ finSection = 0 and: [ presentation notNil ] ]) ifTrue: [ self finDeSection: false ].
	corps nextPutAll: titres.
	paysage := true.
	[ aBlock value ] ensure: [ paysage := false ].
	self finDeSection: true.
	titreEnAttente := nil
]

{ #category : 'private' }
EbiosRMExportDocx >> finDeSection: aBoolean [
	"The properties of a section are in its last paragraph: a very small one, so that it does not go to a page of its own after a table or an image that fills the page."

	"It takes the place of the space after a table: that space went alone to a new page after a table that filled the page."
	(separation notNil and: [ separation value = corps position ]) ifTrue: [ corps position: separation key ].
	corps nextPutAll: '<w:p><w:pPr><w:spacing w:before="0" w:after="0" w:line="20" w:lineRule="exact"/><w:rPr><w:sz w:val="2"/></w:rPr>' , (self section: aBoolean) , '</w:pPr></w:p>'; lf.
	finSection := corps position
]

{ #category : 'private' }
EbiosRMExportDocx >> fichiers [
	"The XML files, name -> text, the list of types first."

	| rels |
	rels := Array streamContents: [ :s |
		        s nextPut: { 'rIdS'. 'styles'. 'styles.xml'. false }; nextPut: { 'rIdN'. 'numbering'. 'numbering.xml'. false };
			        nextPut: { 'rIdP'. 'settings'. 'settings.xml'. false }; nextPut: { 'rIdH'. 'header'. 'header1.xml'. false }; nextPut: { 'rIdG'. 'header'. 'header2.xml'. false };
			        nextPut: { 'rIdF'. 'footer'. 'footer1.xml'. false }.
		        images doWithIndex: [ :o :i | s nextPut: { 'rIdI' , i printString. 'image'. 'media/image' , i printString , '.png'. false } ].
		        relations doWithIndex: [ :url :i | s nextPut: { 'rIdL' , i printString. 'hyperlink'. url. true } ] ].
	^ {
		  ('[Content_Types].xml' -> self xmlTypes).
		  ('_rels/.rels' -> self xmlRacine).
		  ('docProps/core.xml' -> self xmlProprietes).
		  ('word/document.xml' -> self xmlDocument).
		  ('word/_rels/document.xml.rels' -> (self xmlRelations: rels)).
		  ('word/styles.xml' -> self xmlStyles).
		  ('word/numbering.xml' -> self xmlListes).
		  ('word/settings.xml' -> self xmlReglages).
		  ('word/header1.xml' -> (self xmlEntete: 11906 - 2268)).
		  ('word/header2.xml' -> (self xmlEntete: 16838 - 2268)).
		  ('word/footer1.xml' -> self xmlPied) }
]

{ #category : 'private' }
EbiosRMExportDocx >> image: desOctets largeur: uneLargeur legende: uneLegende [
	"uneLargeur in EMU (914 400 to the inch). The height is limited too, so that the title and the legend stay on the page of the image."

	| dimensions l h id |
	dimensions := { 17. 21 } collect: [ :i | (desOctets copyFrom: i to: i + 3) inject: 0 into: [ :n :o | n * 256 + o asInteger ] ].
	l := uneLargeur.
	h := l * dimensions second / dimensions first.
	h > (self hauteurImage * 635) ifTrue: [
		h := self hauteurImage * 635.
		l := h * dimensions first / dimensions second ].
	l := l rounded printString.
	h := h rounded printString.
	images add: desOctets.
	"srcRect leaves out the last row of pixels, transparent (EbiosRMDessin): it showed as a grey line."
	id := images size printString.
	corps nextPutAll: '<w:p><w:pPr><w:pStyle w:val="Image"/>' , (uneLegende = dernierTitre ifTrue: [ '' ] ifFalse: [ '<w:keepNext/>' ])
		, '</w:pPr><w:r><w:drawing><wp:inline distT="0" distB="0" distL="0" distR="0"><wp:extent cx="' , l , '" cy="' , h , '"/><wp:docPr id="' , id
		, '" name="Image ' , id , '" descr="' , (self class echapper: uneLegende)
		, '"/><wp:cNvGraphicFramePr><a:graphicFrameLocks noChangeAspect="1"/></wp:cNvGraphicFramePr><a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:pic><pic:nvPicPr><pic:cNvPr id="'
		, id , '" name="image' , id , '.png"/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill><a:blip r:embed="rIdI' , id
		, '"/><a:srcRect b="' , (100000 / dimensions second) ceiling printString , '"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill><pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="' , l , '" cy="' , h
		, '"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>'; lf.
	uneLegende = dernierTitre ifFalse: [ self paragraphe: uneLegende style: 'Lgende' ]
]

{ #category : 'private' }
EbiosRMExportDocx >> hauteurImage [
	"In twentieths of a point, for the orientation of the current section."

	^ paysage ifTrue: [ 7600 ] ifFalse: [ 11500 ]
]

{ #category : 'private' }
EbiosRMExportDocx >> largeurTexte [
	"The width between the margins (2 cm), in twentieths of a point; A4."

	^ paysage ifTrue: [ 16838 - 2268 ] ifFalse: [ 11906 - 2268 ]
]

{ #category : 'initialization' }
EbiosRMExportDocx >> initialize [

	super initialize.
	corps := String new writeStream.
	niveauTitres := 2.
	sommaire := OrderedCollection new.
	relations := OrderedCollection new.
	images := OrderedCollection new.
	listes := OrderedCollection new.
	paysage := false.
	signets := 0.
	finSection := 0.
	date := Date today
]

{ #category : 'private' }
EbiosRMExportDocx >> largeurs: desColonnes [
	"Widths for columns of texts, that add up to the width of the page: room for the longest word of each one, then what is left to those whose texts need several lines, more to the longest ones."

	| minimums poids reste total largeurs |
	minimums := self minimums: desColonnes.
	total := minimums inject: 0 into: [ :a :b | a + b ].
	total > self largeurTexte ifTrue: [ minimums := minimums collect: [ :m | m * self largeurTexte / total ] ].
	reste := self largeurTexte - total max: 0.
	poids := desColonnes with: minimums collect: [ :textes :minimum |
		         | long |
		         long := textes inject: '' into: [ :a :b | a size > b size ifTrue: [ a ] ifFalse: [ b ] ].
		         (self largeurDe: long) + 200 <= minimum ifTrue: [ 0 ] ifFalse: [ long size raisedTo: 0.8 ] ].
	total := poids inject: 0 into: [ :a :b | a + b ].
	total = 0 ifTrue: [
		poids := minimums.
		total := minimums inject: 0 into: [ :a :b | a + b ] ].
	largeurs := (minimums with: poids collect: [ :m :p | (m + (p / total * reste)) truncated ]) asArray.
	largeurs at: largeurs size put: largeurs last + self largeurTexte - (largeurs inject: 0 into: [ :a :b | a + b ]).
	^ largeurs
]

{ #category : 'private' }
EbiosRMExportDocx >> minimums: desColonnes [
	"For each column, the width that does not cut its longest word."

	^ desColonnes collect: [ :textes |
		            | large |
		            large := 250.
		            textes do: [ :t | (t substrings: ' -' , String cr , String lf) do: [ :m | large := large max: (self largeurDe: m) ] ].
		            (large min: 2200) + 200 ]
]

{ #category : 'private' }
EbiosRMExportDocx >> largeurDe: aString [
	"About the width of aString in bold Calibri 9 points, in twentieths of a point; rather too much than too little: a word that does not fit is cut."

	^ aString inject: 0 into: [ :somme :c |
		  somme + (('iljtfrI.,;:''()’ ' includes: c)
			   ifTrue: [ 56 ]
			   ifFalse: [
				   ('mwMW%' includes: c)
					   ifTrue: [ 150 ]
					   ifFalse: [ c isUppercase ifTrue: [ 112 ] ifFalse: [ 94 ] ] ]) ]
]

{ #category : 'private' }
EbiosRMExportDocx >> listeDe: desTextes [

	| numero |
	numero := self numeroDeListe: false.
	desTextes do: [ :texte |
		corps nextPutAll: '<w:p><w:pPr><w:pStyle w:val="Paragraphedeliste"/><w:numPr><w:ilvl w:val="0"/><w:numId w:val="' , numero printString , '"/></w:numPr></w:pPr>'
			, (self class texte: (self texteDe: texte) proprietes: '') , '</w:p>'; lf ]
]

{ #category : 'accessing' }
EbiosRMExportDocx >> niveauTitres: unNiveau [

	niveauTitres := unNiveau
]

{ #category : 'private' }
EbiosRMExportDocx >> numeroDeListe: aBoolean [
	"The number of a new list, numbered or not: each one begins again at 1."

	listes add: aBoolean.
	^ listes size
]

{ #category : 'private' }
EbiosRMExportDocx >> paragraphe: unTexte style: unStyle [

	titreEnAttente := nil.
	corps nextPutAll: '<w:p>' , (unStyle ifNil: [ '' ] ifNotNil: [ '<w:pPr><w:pStyle w:val="' , unStyle , '"/></w:pPr>' ]) , (self class texte: unTexte proprietes: '') , '</w:p>'; lf
]

{ #category : 'private' }
EbiosRMExportDocx >> relationVers: uneUrl [
	"The identifier of the link to uneUrl."

	| i |
	i := relations indexOf: uneUrl.
	i = 0 ifTrue: [
		relations add: uneUrl.
		i := relations size ].
	^ 'rIdL' , i printString
]

{ #category : 'private' }
EbiosRMExportDocx >> section: aBoolean [
	"aBoolean: landscape."

	^ '<w:sectPr><w:headerReference w:type="default" r:id="' , (aBoolean ifTrue: [ 'rIdG' ] ifFalse: [ 'rIdH' ]) , '"/><w:footerReference w:type="default" r:id="rIdF"/><w:type w:val="nextPage"/>'
	  , (aBoolean ifTrue: [ '<w:pgSz w:w="16838" w:h="11906" w:orient="landscape"/>' ] ifFalse: [ '<w:pgSz w:w="11906" w:h="16838"/>' ])
	  , '<w:pgMar w:top="1418" w:right="1134" w:bottom="1134" w:left="1134" w:header="567" w:footer="567" w:gutter="0"/></w:sectPr>'
]

{ #category : 'private' }
EbiosRMExportDocx >> tableau: desEntetes lignes: desLignes [
	"desLignes: #ligne -> cells or #groupe -> a value over the whole width. desEntetes: nil without header row. A table whose words would be cut on a portrait page goes to a landscape one."

	| colonnes textes largeurs debut |
	colonnes := desEntetes
		            ifNil: [ (desLignes collect: [ :l | l value size ]) max ]
		            ifNotNil: [ desEntetes size ].
	textes := (1 to: colonnes) collect: [ :i |
			             (desLignes select: [ :l | l key = #ligne and: [ l value size >= i ] ] thenCollect: [ :l | self texteDe: (l value at: i) ])
			             , (desEntetes ifNil: [ #(  ) ] ifNotNil: [ { (desEntetes at: i) } ]) ].
	(paysage not and: [ ((self minimums: textes) inject: 0 into: [ :a :b | a + b ]) > self largeurTexte ]) ifTrue: [
		^ self enPaysage: [ self tableau: desEntetes lignes: desLignes ] ].
	titreEnAttente := nil.
	largeurs := self largeurs: textes.
	corps nextPutAll: '<w:tbl><w:tblPr><w:tblStyle w:val="Grille"/><w:tblW w:w="' , self largeurTexte printString , '" w:type="dxa"/><w:tblLayout w:type="fixed"/>'
		, '<w:tblLook w:val="0420" w:firstRow="1" w:lastRow="0" w:firstColumn="0" w:lastColumn="0" w:noHBand="0" w:noVBand="1"/></w:tblPr><w:tblGrid>'.
	largeurs do: [ :l | corps nextPutAll: '<w:gridCol w:w="' , l printString , '"/>' ].
	corps nextPutAll: '</w:tblGrid>'; lf.
	desEntetes ifNotNil: [
		corps nextPutAll: '<w:tr><w:trPr><w:cantSplit/><w:tblHeader/></w:trPr>'.
		desEntetes with: largeurs do: [ :e :l | self cellule: e largeur: l fond: 'DCE4F0' colonnes: 1 gras: true ].
		corps nextPutAll: '</w:tr>'; lf ].
	desLignes do: [ :ligne |
		corps nextPutAll: '<w:tr><w:trPr><w:cantSplit/></w:trPr>'.
		ligne key = #groupe
			ifTrue: [ self cellule: ligne value largeur: self largeurTexte fond: 'F0F3F8' colonnes: colonnes gras: true ]
			ifFalse: [ 1 to: colonnes do: [ :i | self cellule: (ligne value at: i ifAbsent: [ nil ]) largeur: (largeurs at: i) fond: nil colonnes: 1 gras: false ] ].
		corps nextPutAll: '</w:tr>'; lf ].
	"Word joins two tables that nothing separates."
	corps nextPutAll: '</w:tbl>'.
	debut := corps position.
	corps nextPutAll: '<w:p><w:pPr><w:pStyle w:val="Separation"/></w:pPr></w:p>'; lf.
	separation := debut -> corps position
]

{ #category : 'initialization' }
EbiosRMExportDocx >> titre: unTitre mention: uneMention version: uneVersion [

	titre := unTitre.
	mention := uneMention.
	version := uneVersion
]

{ #category : 'xml' }
EbiosRMExportDocx >> espaces [

	^ 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"'
]

{ #category : 'xml' }
EbiosRMExportDocx >> xml: unTexte [

	^ '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' , String lf , unTexte
]

{ #category : 'xml' }
EbiosRMExportDocx >> xmlDocument [

	^ self xml: (String streamContents: [ :s |
			   s nextPutAll: '<w:document ' , self espaces , '><w:body><w:p><w:pPr><w:pStyle w:val="Titre"/></w:pPr>' , (self class texte: titre proprietes: '') , '</w:p>'; lf.
			   presentation ifNotNil: [
				   presentation do: [ :ligne | s nextPutAll: '<w:p>' , (self class texte: ligne proprietes: '') , '</w:p>'; lf ].
				   sommaire ifNotEmpty: [ s nextPutAll: self xmlSommaire ] ].
			   s nextPutAll: corps contents; nextPutAll: (self section: false); nextPutAll: '</w:body></w:document>' ])
]

{ #category : 'xml' }
EbiosRMExportDocx >> xmlSommaire [
	"The field TOC, filled in: levels 1 and 2 (\o), links (\h), no page numbers (\n)."

	^ String streamContents: [ :s |
		  s nextPutAll: '<w:p><w:pPr><w:pStyle w:val="TitreSommaire"/></w:pPr>' , (self class texte: 'Sommaire' proprietes: '') , '</w:p>'; lf.
		  sommaire doWithIndex: [ :partie :i |
			  s nextPutAll: '<w:p><w:pPr><w:pStyle w:val="TM' , (partie first - 1) printString , '"/></w:pPr>'.
			  i = 1 ifTrue: [
				  s nextPutAll: '<w:r><w:fldChar w:fldCharType="begin"/></w:r><w:r><w:instrText xml:space="preserve"> TOC \o "1-2" \n \h \z \u </w:instrText></w:r><w:r><w:fldChar w:fldCharType="separate"/></w:r>' ].
			  s nextPutAll: '<w:hyperlink w:anchor="' , partie third , '" w:history="1">' , (self class texte: partie second proprietes: '') , '</w:hyperlink>'.
			  i = sommaire size ifTrue: [ s nextPutAll: '<w:r><w:fldChar w:fldCharType="end"/></w:r>' ].
			  s nextPutAll: '</w:p>'; lf ] ]
]

{ #category : 'xml' }
EbiosRMExportDocx >> xmlEntete: uneLargeur [
	"One header for each orientation: the version is at a tab on the right margin. « ptab », which would follow the margins alone, is ignored by LibreOffice."

	^ self xml: '<w:hdr ' , self espaces , '><w:p><w:pPr><w:pStyle w:val="Entte"/><w:tabs><w:tab w:val="right" w:pos="' , uneLargeur printString , '"/></w:tabs></w:pPr>' , (self class texte: titre proprietes: '')
		  , '<w:r><w:tab/></w:r>' , (self class texte: 'Version ' , version proprietes: '')
		  , '</w:p><w:p><w:pPr><w:pStyle w:val="Mention"/></w:pPr>' , (self class texte: mention proprietes: '') , '</w:p></w:hdr>'
]

{ #category : 'xml' }
EbiosRMExportDocx >> xmlPied [

	| champ |
	champ := [ :code | '<w:fldSimple w:instr=" ' , code , ' "><w:r><w:t>1</w:t></w:r></w:fldSimple>' ].
	^ self xml: '<w:ftr ' , self espaces , '><w:p><w:pPr><w:pStyle w:val="Pieddepage"/></w:pPr>' , (self class texte: 'Page ' proprietes: '') , (champ value: 'PAGE')
		  , (self class texte: ' sur ' proprietes: '') , (champ value: 'NUMPAGES') , '</w:p></w:ftr>'
]

{ #category : 'xml' }
EbiosRMExportDocx >> xmlListes [
	"Two models, bulleted and numbered as in the preview, then one list for each list of the document."

	| niveaux |
	niveaux := [ :desNiveaux |
	           String streamContents: [ :s |
		           desNiveaux doWithIndex: [ :n :i |
			           s nextPutAll: '<w:lvl w:ilvl="' , (i - 1) printString , '"><w:start w:val="1"/><w:numFmt w:val="' , n first , '"/><w:lvlText w:val="' , n second
				           , '"/><w:lvlJc w:val="left"/><w:pPr><w:ind w:left="' , (i * 360) printString , '" w:hanging="360"/></w:pPr></w:lvl>' ] ] ].
	^ self xml: (String streamContents: [ :s |
			   s nextPutAll: '<w:numbering ' , self espaces , '>'.
			   s nextPutAll: '<w:abstractNum w:abstractNumId="0"><w:multiLevelType w:val="hybridMultilevel"/>' , (niveaux value: { { 'bullet'. '•' }. { 'bullet'. '◦' }. { 'bullet'. '▪' }. { 'bullet'. '•' } }) , '</w:abstractNum>'.
			   s nextPutAll: '<w:abstractNum w:abstractNumId="1"><w:multiLevelType w:val="hybridMultilevel"/>'
				   , (niveaux value: { { 'decimal'. '%1.' }. { 'lowerLetter'. '%2.' }. { 'lowerRoman'. '%3.' }. { 'decimal'. '%4.' } }) , '</w:abstractNum>'.
			   listes doWithIndex: [ :numerotee :i |
				   s nextPutAll: '<w:num w:numId="' , i printString , '"><w:abstractNumId w:val="' , (numerotee ifTrue: [ '1' ] ifFalse: [ '0' ]) , '"/>'.
				   numerotee ifTrue: [ 0 to: 3 do: [ :n | s nextPutAll: '<w:lvlOverride w:ilvl="' , n printString , '"><w:startOverride w:val="1"/></w:lvlOverride>' ] ].
				   s nextPutAll: '</w:num>' ].
			   s nextPutAll: '</w:numbering>' ])
]

{ #category : 'xml' }
EbiosRMExportDocx >> xmlProprietes [

	| instant |
	instant := date yyyymmdd , 'T00:00:00Z'.
	^ self xml: '<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><dc:title>'
		  , (self class echapper: titre) , '</dc:title><dc:language>fr-FR</dc:language><dcterms:created xsi:type="dcterms:W3CDTF">' , instant , '</dcterms:created></cp:coreProperties>'
]

{ #category : 'xml' }
EbiosRMExportDocx >> xmlRacine [

	^ self xml: '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/></Relationships>'
]

{ #category : 'xml' }
EbiosRMExportDocx >> xmlReglages [
	"Without the compatibility mode 15, Word opens the document in « mode de compatibilité »."

	^ self xml: '<w:settings ' , self espaces , '><w:zoom w:percent="100"/><w:defaultTabStop w:val="708"/><w:characterSpacingControl w:val="doNotCompress"/><w:compat><w:compatSetting w:name="compatibilityMode" w:uri="http://schemas.microsoft.com/office/word" w:val="15"/></w:compat><w:themeFontLang w:val="fr-FR"/><w:decimalSymbol w:val=","/><w:listSeparator w:val=";"/></w:settings>'
]

{ #category : 'xml' }
EbiosRMExportDocx >> xmlRelations: desRelations [

	^ self xml: (String streamContents: [ :s |
			   s nextPutAll: '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'.
			   desRelations do: [ :r |
				   s nextPutAll: '<Relationship Id="' , r first , '" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/' , r second , '" Target="' , (self class echapper: r third) , '"'
					   , (r fourth ifTrue: [ ' TargetMode="External"' ] ifFalse: [ '' ]) , '/>' ].
			   s nextPutAll: '</Relationships>' ])
]

{ #category : 'xml' }
EbiosRMExportDocx >> xmlTypes [

	| base |
	base := 'application/vnd.openxmlformats-officedocument.wordprocessingml.'.
	^ self xml: (String streamContents: [ :s |
			   s nextPutAll: '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Default Extension="png" ContentType="image/png"/>'.
			   { ('document' -> 'document.main'). ('styles' -> 'styles'). ('numbering' -> 'numbering'). ('settings' -> 'settings'). ('header1' -> 'header'). ('header2' -> 'header'). ('footer1' -> 'footer') } do: [ :p |
				   s nextPutAll: '<Override PartName="/word/' , p key , '.xml" ContentType="' , base , p value , '+xml"/>' ].
			   s nextPutAll: '<Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/></Types>' ])
]

{ #category : 'xml' }
EbiosRMExportDocx >> xmlStyles [
	"The identifiers of the French Word (Titre1, Entte…), with the English names that Word knows them by: it shows its own names, in the language of the user."

	| style |
	style := [ :type :id :nom :base :suite | '<w:style w:type="' , type , '" w:styleId="' , id , '"><w:name w:val="' , nom , '"/>' , (base ifNil: [ '' ] ifNotNil: [ '<w:basedOn w:val="' , base , '"/>' ]) , suite , '</w:style>' ].
	^ self xml: (String streamContents: [ :s |
			   s nextPutAll: '<w:styles ' , self espaces , '><w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:eastAsia="Calibri" w:cs="Calibri"/><w:sz w:val="22"/><w:szCs w:val="22"/><w:lang w:val="fr-FR" w:eastAsia="fr-FR" w:bidi="ar-SA"/></w:rPr></w:rPrDefault><w:pPrDefault><w:pPr><w:spacing w:after="120" w:line="259" w:lineRule="auto"/></w:pPr></w:pPrDefault></w:docDefaults>'.
			   s nextPutAll: '<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:qFormat/></w:style>'.
			   s nextPutAll: '<w:style w:type="character" w:default="1" w:styleId="Policepardfaut"><w:name w:val="Default Paragraph Font"/><w:uiPriority w:val="1"/><w:semiHidden/></w:style>'.
			   s nextPutAll: '<w:style w:type="table" w:default="1" w:styleId="TableauNormal"><w:name w:val="Normal Table"/><w:uiPriority w:val="99"/><w:semiHidden/><w:tblPr><w:tblInd w:w="0" w:type="dxa"/><w:tblCellMar><w:top w:w="0" w:type="dxa"/><w:left w:w="85" w:type="dxa"/><w:bottom w:w="0" w:type="dxa"/><w:right w:w="85" w:type="dxa"/></w:tblCellMar></w:tblPr></w:style>'.
			   #( ( 1 32 360 120 ) ( 2 26 280 80 ) ( 3 23 220 60 ) ( 4 22 160 40 ) ) do: [ :t |
				   s nextPutAll: '<w:style w:type="paragraph" w:styleId="Titre' , t first printString , '"><w:name w:val="heading ' , t first printString , '"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:keepLines/><w:spacing w:before="' , t third printString
					   , '" w:after="' , t fourth printString , '"/><w:outlineLvl w:val="' , (t first - 1) printString , '"/></w:pPr><w:rPr><w:b/><w:color w:val="1F3864"/><w:sz w:val="' , t second printString , '"/></w:rPr></w:style>' ].
			   {
				   { 'Titre'. 'Title'. '<w:pPr><w:spacing w:before="0" w:after="240"/></w:pPr><w:rPr><w:b/><w:color w:val="1F3864"/><w:sz w:val="44"/></w:rPr>' }.
				   { 'TitreSommaire'. 'TOC Heading'. '<w:pPr><w:keepNext/><w:spacing w:before="360" w:after="120"/></w:pPr><w:rPr><w:b/><w:color w:val="1F3864"/><w:sz w:val="32"/></w:rPr>' }.
				   { 'TM1'. 'toc 1'. '<w:pPr><w:spacing w:before="80" w:after="40"/></w:pPr>' }.
				   { 'TM2'. 'toc 2'. '<w:pPr><w:spacing w:after="20"/><w:ind w:left="360"/></w:pPr>' }.
				   { 'Entte'. 'header'. '<w:pPr><w:spacing w:after="0" w:line="240" w:lineRule="auto"/></w:pPr><w:rPr><w:color w:val="595959"/><w:sz w:val="17"/></w:rPr>' }.
				   { 'Mention'. 'Mention de protection'. '<w:pPr><w:spacing w:after="0" w:line="240" w:lineRule="auto"/><w:jc w:val="center"/></w:pPr><w:rPr><w:b/><w:color w:val="B00020"/><w:sz w:val="20"/></w:rPr>' }.
				   { 'Pieddepage'. 'footer'. '<w:pPr><w:spacing w:after="0" w:line="240" w:lineRule="auto"/><w:jc w:val="center"/></w:pPr><w:rPr><w:color w:val="595959"/><w:sz w:val="17"/></w:rPr>' }.
				   { 'Image'. 'Image'. '<w:pPr><w:spacing w:before="60" w:after="60" w:line="240" w:lineRule="auto"/><w:jc w:val="center"/></w:pPr>' }.
				   { 'Lgende'. 'caption'. '<w:pPr><w:jc w:val="center"/></w:pPr><w:rPr><w:i/><w:color w:val="404040"/><w:sz w:val="19"/></w:rPr>' }.
				   { 'Note'. 'Note'. '<w:rPr><w:i/><w:color w:val="595959"/><w:sz w:val="19"/></w:rPr>' }.
				   { 'Cellule'. 'Cellule'. '<w:pPr><w:spacing w:before="20" w:after="20" w:line="240" w:lineRule="auto"/></w:pPr><w:rPr><w:sz w:val="18"/></w:rPr>' }.
				   { 'Separation'. 'Separation'. '<w:pPr><w:spacing w:after="0" w:line="160" w:lineRule="exact"/></w:pPr>' }.
				   { 'Paragraphedeliste'. 'List Paragraph'. '<w:pPr><w:spacing w:after="40"/></w:pPr>' } } do: [ :p | s nextPutAll: (style valueWithArguments: { 'paragraph'. p first. p second. 'Normal'. p third }) ].
			   s nextPutAll: (style valueWithArguments: { 'character'. 'Lienhypertexte'. 'Hyperlink'. nil. '<w:rPr><w:color w:val="0B57D0"/><w:u w:val="single"/></w:rPr>' }).
			   s nextPutAll: (style valueWithArguments: { 'table'. 'Grille'. 'Grille EBIOS RM'. 'TableauNormal'. '<w:tblPr><w:tblBorders>'
					    , (String empty join: (#( 'top' 'left' 'bottom' 'right' 'insideH' 'insideV' ) collect: [ :b | '<w:' , b , ' w:val="single" w:sz="4" w:space="0" w:color="A6A6A6"/>' ])) , '</w:tblBorders></w:tblPr>' }).
			   s nextPutAll: '</w:styles>' ])
]
