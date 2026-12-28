"
I test the J10 prototype: the HTML export of the example text.
"
Class {
	#name : 'EbiosRMEcranTexteTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Prototypes-Tests',
	#package : 'EbiosRM-Prototypes-Tests'
}

{ #category : 'tests' }
EbiosRMEcranTexteTest >> testExportHtml [

	| ecran fichier contenu |
	ecran := EbiosRMEcranTexte new.
	fichier := FileSystem memory / 'essai é.html'.
	ecran exporterHtml: fichier.
	contenu := fichier contents.
	self assert: (contenu includesSubstring: '<meta charset="utf-8">').
	self assert: (contenu includesSubstring: 'Le <strong>serveur de messagerie</strong> héberge').
	self assert: (contenu includesSubstring: '99,5 % ; contact : support@exemple.fr ; coût &lt; 5 000 €').
	self assert: (contenu includesSubstring: '<ol><li>par le VPN').
	self assert: (contenu includesSubstring: '<a href="https://cyber.gouv.fr/">guide ANSSI</a>').
	self assert: (contenu includesSubstring: '<p>2026. Voir le fichier nom_de_fichier.txt et la règle 2*3*4.</p>').
	self assert: ecran message label equals: 'Exporté : essai é.html'
]
