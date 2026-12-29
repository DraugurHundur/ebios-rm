"
I test the Word document of J64 without Word: a zip whose XML files are well formed and point to files that exist, sections, header, lists, special characters; the whole report has the same pieces as the HTML one. The schema of the format was checked outside Pharo (docs/jalons/J64.md).
"
Class {
	#name : 'EbiosRMExportDocxTest',
	#superclass : 'TestCase',
	#instVars : [
		'export',
		'fichier'
	],
	#category : 'EbiosRM-Prototypes-Tests',
	#package : 'EbiosRM-Prototypes-Tests'
}

{ #category : 'private' }
EbiosRMExportDocxTest >> document [
	"The main file, after writing and reading the archive again."

	^ self lire: 'word/document.xml'
]

{ #category : 'private' }
EbiosRMExportDocxTest >> lire: unNom [

	export ecrireDans: fichier.
	^ fichier binaryReadStreamDo: [ :s | ((ZipArchive new readFrom: s) memberNamed: unNom) contents asByteArray utf8Decoded ]
]

{ #category : 'private' }
EbiosRMExportDocxTest >> nombreDe: unTexte dans: unAutre [

	^ (unAutre allRangesOfSubstring: unTexte) size
]

{ #category : 'running' }
EbiosRMExportDocxTest >> setUp [

	super setUp.
	fichier := FileLocator temp / ('ebiosrm-' , UUID new asString36 , '.docx').
	export := EbiosRMExportDocx titre: 'Rapport A & B' mention: 'Diffusion restreinte' version: '1.0'
]

{ #category : 'running' }
EbiosRMExportDocxTest >> tearDown [

	fichier ensureDelete.
	super tearDown
]

{ #category : 'tests' }
EbiosRMExportDocxTest >> testCaracteresSpeciaux [

	export ajouterNote: 'a < b & c → é' , (String with: (Character value: 7)) , 'fin'.
	self assert: (self document includesSubstring: 'a &lt; b &amp; c → éfin')
]

{ #category : 'tests' }
EbiosRMExportDocxTest >> testEnteteEtPied [

	self assert: ((self lire: 'word/header1.xml') includesSubstring: 'Diffusion restreinte').
	self assert: ((self lire: 'word/header1.xml') includesSubstring: 'Version 1.0').
	self assert: ((self lire: 'word/footer1.xml') includesSubstring: 'NUMPAGES')
]

{ #category : 'tests' }
EbiosRMExportDocxTest >> testListes [
	"A numbered list begins again at 1; a list inside another goes one level down."

	| xml |
	export ajouterTexte: '1. un' , String lf , '2. deux'.
	export ajouterTexte: '- a' , String lf , '  - b'.
	export ajouterTexte: '1. un'.
	xml := self document.
	self assert: (self nombreDe: '<w:numId w:val="1"/>' dans: xml) equals: 2.
	self assert: (self nombreDe: '<w:numId w:val="4"/>' dans: xml) equals: 1.
	self assert: (self nombreDe: '<w:ilvl w:val="1"/>' dans: xml) equals: 1.
	self assert: (self nombreDe: '<w:num w:numId=' dans: (self lire: 'word/numbering.xml')) equals: 4
]

{ #category : 'tests' }
EbiosRMExportDocxTest >> testPaysage [
	"The title written just before goes on the landscape page."

	| xml debut titre fin |
	export ajouterNote: 'avant'.
	export ajouterTitre: 'Tableau large'.
	export enPaysage: [ export ajouterTableau: #( 'A' ) lignes: #( ( 1 ) ) ].
	export ajouterNote: 'apres'.
	xml := self document.
	self assert: (self nombreDe: '<w:sectPr>' dans: xml) equals: 3.
	self assert: (self nombreDe: 'w:orient="landscape"' dans: xml) equals: 1.
	debut := xml findString: '<w:sectPr>'.
	titre := xml findString: 'Tableau large'.
	fin := xml findString: 'landscape'.
	self assert: (debut < titre and: [ titre < fin ])
]

{ #category : 'tests' }
EbiosRMExportDocxTest >> testTableauTropLarge [
	"Twelve columns of long words do not fit a portrait page."

	export ajouterTableau: ((1 to: 12) collect: [ :i | i printString ]) lignes: { (Array new: 12 withAll: 'Reconnaissance') }.
	self assert: (self nombreDe: 'w:orient="landscape"' dans: self document) equals: 1.
	export ajouterTableau: #( 'A' 'B' ) lignes: #( ( 'x' 'y' ) ).
	self assert: (self nombreDe: 'w:orient="landscape"' dans: self document) equals: 1
]

{ #category : 'tests' }
EbiosRMExportDocxTest >> testPaysagesQuiSeSuivent [
	"No empty page between them (seen in LibreOffice)."

	| xml |
	export ajouterNote: 'avant'.
	2 timesRepeat: [ export enPaysage: [ export ajouterNote: 'large' ] ].
	xml := self document.
	self assert: (self nombreDe: '<w:sectPr>' dans: xml) equals: 4.
	self assert: (self nombreDe: 'w:orient="landscape"' dans: xml) equals: 2
]

{ #category : 'tests' }
EbiosRMExportDocxTest >> testRapport [
	"The report of the biotech example: the same tables and images as in HTML, and at least its landscape pages. Two whole reports take about 7 seconds alone, too near the usual limit of 10."

	| session html xml |
	self timeLimit: 60 seconds.
	session := EbiosRMSession etude: EbiosRMExempleBiotech atelier5 format: EbiosRMFormatEtude new fichier: nil.
	html := (EbiosRMRapport session: session) html contenu.
	export := (EbiosRMRapportDocx session: session) docx.
	xml := self document.
	self assert: (self nombreDe: '<w:tbl>' dans: xml) equals: (self nombreDe: '<table class="donnees">' dans: html).
	self assert: (self nombreDe: '<w:drawing>' dans: xml) equals: (self nombreDe: '<img ' dans: html).
	self assert: (self nombreDe: 'w:orient="landscape"' dans: xml) >= (self nombreDe: '<section class="paysage">' dans: html).
	self assert: (self nombreDe: 'w:anchor="_Toc' dans: xml) equals: (self nombreDe: 'w:name="_Toc' dans: xml)
]

{ #category : 'tests' }
EbiosRMExportDocxTest >> testTableau [
	"The header row is repeated; the widths add up to that of the page."

	| xml largeurs |
	export ajouterTableau: #( 'Nom' 'Description' 'Niveau' ) lignes: { { 'a'. (String new: 200 withAll: $m). 3 }. { 'b'. nil. nil } }.
	xml := self document.
	self assert: (self nombreDe: '<w:tblHeader/>' dans: xml) equals: 1.
	largeurs := export largeurs: { #( 'a' ). { (String new: 200 withAll: $m) }. #( '3' ) }.
	self assert: (largeurs inject: 0 into: [ :a :b | a + b ]) equals: export largeurTexte.
	self assert: largeurs second > largeurs first
]
