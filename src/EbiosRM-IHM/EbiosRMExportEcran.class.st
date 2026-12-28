"
I take from a screen what it shows, for the export engine (EbiosRMExportation, J23): a table gives its rows in the order shown (after a sort by a click on a header) and the texts of its columns, as the user reads them.

	EbiosRMExportEcran tableau: unSpTablePresenter titre: 'Synthèse des versions'
"
Class {
	#name : 'EbiosRMExportEcran',
	#superclass : 'Object',
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMExportEcran class >> lignesAffichees: unTableau [
	"The rows in the order shown: the table sorts a copy of its items when a header is clicked."

	unTableau adapter ifNotNil: [ :adaptateur |
		| source |
		source := adaptateur widget dataSource.
		^ (1 to: source numberOfRows) collect: [ :i | source elementAt: i ] ].
	^ unTableau items asArray
]

{ #category : 'converting' }
EbiosRMExportEcran class >> tableau: unTableau titre: unTitre [

	^ self tableau: unTableau titre: unTitre colonnes: unTableau columns
]

{ #category : 'converting' }
EbiosRMExportEcran class >> tableau: unTableau titre: unTitre colonnes: desColonnes [

	^ EbiosRMContenuTableau
		  titre: unTitre
		  entetes: (desColonnes asArray collect: [ :colonne | colonne title ])
		  lignes: ((self lignesAffichees: unTableau) collect: [ :element | desColonnes asArray collect: [ :colonne | self texteDe: element colonne: colonne ] ])
]

{ #category : 'converting' }
EbiosRMExportEcran class >> texteDe: unElement colonne: uneColonne [

	(uneColonne isKindOf: EbiosRMColonne) ifTrue: [ ^ uneColonne texteDe: unElement ].
	^ (uneColonne readObject: unElement) ifNil: [ '' ] ifNotNil: [ :valeur | valeur asString ]
]
