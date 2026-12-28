"
I am the J06 prototype: the four example radars in one window, with the filter by category and the detail of the clicked point, to judge the radar component from the point of view of the user.
"
Class {
	#name : 'EbiosRMEcranRadar',
	#superclass : 'SpPresenter',
	#instVars : [
		'choix',
		'filtres',
		'detail',
		'radar',
		'vue'
	],
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'examples' }
EbiosRMEcranRadar class >> exemples [

	^ {
		  ('Dangerosité initiale' -> #dangerositeInitiale).
		  ('Dangerosité résiduelle' -> #dangerositeResiduelle).
		  ('SR/OV par sources de risque' -> #srovParSources).
		  ('SR/OV par objectifs visés' -> #srovParObjectifs) }
]

{ #category : 'actions' }
EbiosRMEcranRadar >> afficher: unExemple [

	radar := EbiosRMExemplesRadar perform: unExemple value.
	detail text: 'Cliquez sur un point pour voir son détail ; survolez-le pour une info-bulle.'.
	filtres layout: (radar secteurs
			 inject: SpBoxLayout newTopToBottom
			 into: [ :boite :secteur |
				 boite
					 add: (self newCheckBox
							  label: secteur libelle;
							  state: true;
							  whenChangedDo: [ :visible | self filtrer: secteur libelle visible: visible ];
							  yourself)
					 expand: false;
					 yourself ]).
	vue radar: radar
]

{ #category : 'layout' }
EbiosRMEcranRadar >> defaultLayout [

	^ SpBoxLayout newLeftToRight
		  borderWidth: 10;
		  spacing: 10;
		  add: (SpBoxLayout newTopToBottom
				   spacing: 8;
				   add: 'Cartographie' expand: false;
				   add: choix expand: false;
				   add: 'Catégories affichées' expand: false;
				   add: filtres expand: false;
				   add: detail;
				   yourself)
		  width: 260;
		  add: vue;
		  yourself
]

{ #category : 'actions' }
EbiosRMEcranRadar >> filtrer: unSecteur visible: aBoolean [

	aBoolean
		ifTrue: [ radar afficherSecteur: unSecteur ]
		ifFalse: [ radar masquerSecteur: unSecteur ].
	vue radar: radar
]

{ #category : 'initialization' }
EbiosRMEcranRadar >> initializePresenters [

	choix := self newDropList.
	filtres := self newPresenter.
	filtres layout: SpBoxLayout newTopToBottom.
	detail := self newText.
	detail beNotEditable.
	vue := self instantiate: EbiosRMRadarPresenter.
	vue whenClicDo: [ :point | detail text: point infobulle ].
	choix
		items: self class exemples;
		display: [ :each | each key ];
		whenSelectedItemChangedDo: [ :each | each ifNotNil: [ self afficher: each ] ].
	self afficher: self class exemples first
]

{ #category : 'initialization' }
EbiosRMEcranRadar >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: EbiosRMProduit titre;
		initialExtent: 1100 @ 720
]
