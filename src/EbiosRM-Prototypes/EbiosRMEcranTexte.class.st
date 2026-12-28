"
I am the J10 prototype: a formatted text field (EbiosRMChampMicrodown) and its HTML export, to compare the preview with the page a browser shows.
"
Class {
	#name : 'EbiosRMEcranTexte',
	#superclass : 'SpPresenter',
	#instVars : [
		'champ',
		'exporter',
		'message'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'examples' }
EbiosRMEcranTexte class >> exemple [
	"A description as a user would write it, with the characters Microdown would otherwise take for markup."

	^ String lf join: #(
		'Le **serveur de messagerie** héberge les boîtes de _toute_ l''équipe R&D.'
		'Taux de disponibilité visé : 99,5 % ; contact : support@exemple.fr ; coût < 5 000 €.'
		''
		'- Sauvegarde **chiffrée** chaque nuit'
		'- Accès distant :'
		'  1. par le VPN de l''entreprise'
		'  2. avec une authentification _forte_'
		'- Référentiel : [guide ANSSI](https://cyber.gouv.fr/)'
		''
		'2026. Voir le fichier nom_de_fichier.txt et la règle 2*3*4.' )
]

{ #category : 'accessing' }
EbiosRMEcranTexte >> champ [

	^ champ
]

{ #category : 'layout' }
EbiosRMEcranTexte >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 6;
		  add: champ;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   add: exporter expand: false;
				   add: message;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'actions' }
EbiosRMEcranTexte >> exporterHtml: aFileReference [
	"Write the HTML page of the text in aFileReference, in UTF-8."

	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :s |
		s nextPutAll: (EbiosRMTexteHtml page: 'Essai de texte mis en forme' corps: (EbiosRMTexteEnrichi htmlDe: champ texte)) ].
	message label: 'Exporté : ' , aFileReference basename
]

{ #category : 'initialization' }
EbiosRMEcranTexte >> initializePresenters [

	champ := self instantiate: EbiosRMChampMicrodown.
	champ valeur: self class exemple.
	message := self newLabel.
	exporter := self newButton
		            label: 'Exporter en HTML';
		            action: [ self exporterHtml: FileLocator imageDirectory / 'texte.html' ];
		            yourself
]

{ #category : 'accessing' }
EbiosRMEcranTexte >> message [

	^ message
]

{ #category : 'initialization' }
EbiosRMEcranTexte >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: EbiosRMProduit titre;
		initialExtent: 1100 @ 520
]
