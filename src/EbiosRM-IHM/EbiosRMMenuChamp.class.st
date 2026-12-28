"
I give the text fields of the application their context menu: Cut, Copy, Paste, Select all, and Cancel the input when the field supports it. The menu of Pharo would offer commands of the development environment; in the closed application, a field has no menu at all without me (J12, J19).

	EbiosRMMenuChamp installerSur: unPresenterTexte.
	EbiosRMMenuChamp installerSur: unPresenterTexte champ: unChampAvecSaisie.

The keys Ctrl+X, Ctrl+C, Ctrl+V and Ctrl+A are those of the text editor; I do not bind them again.
"
Class {
	#name : 'EbiosRMMenuChamp',
	#superclass : 'Object',
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'private' }
EbiosRMMenuChamp class >> editeurDe: unPresenter [

	^ unPresenter adapter ifNotNil: [ :adapter | adapter widget ifNotNil: [ :widget | widget textArea editor ] ]
]

{ #category : 'installing' }
EbiosRMMenuChamp class >> installerSur: unPresenter [

	self installerSur: unPresenter champ: nil
]

{ #category : 'installing' }
EbiosRMMenuChamp class >> installerSur: unPresenter champ: unChamp [
	"unChamp, if not nil, answers #enSaisie and #annulerSaisie."

	| groupe |
	"The edition menu of Spec, in English, would be added to mine."
	(unPresenter respondsTo: #withoutEditionContextMenu) ifTrue: [ unPresenter withoutEditionContextMenu ].
	groupe := SpActionGroup new.
	unChamp ifNotNil: [
		groupe add: (SpAction new
				 name: 'Annuler la saisie';
				 description: 'Revenir au texte enregistré dans l''étude (Ctrl+Z)';
				 action: [ unChamp annulerSaisie ];
				 actionEnabled: [ unChamp enSaisie ];
				 yourself) ].
	{
		('Couper' -> [ :editeur | editeur cut ]).
		('Copier' -> [ :editeur | editeur copySelection ]).
		('Coller' -> [ :editeur | editeur paste ]).
		('Tout sélectionner' -> [ :editeur | editeur selectAll ]) } do: [ :each |
		groupe add: (SpAction new
				 name: each key;
				 action: [ (self editeurDe: unPresenter) ifNotNil: [ :editeur | each value value: editeur ] ];
				 yourself) ].
	unPresenter actions: groupe
]

{ #category : 'accessing' }
EbiosRMMenuChamp class >> nomsSur: unPresenter [
	"Answer the names of the commands of the menu, for the tests."

	^ (unPresenter actions allCommands collect: [ :each | each name ]) asArray
]
