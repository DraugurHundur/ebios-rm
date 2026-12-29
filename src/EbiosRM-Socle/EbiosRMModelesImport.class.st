"
I am the tables that a page can import (EbiosRMModeleImport), when it has several: the columns of the file tell which one it holds, whatever the tab shown (J67). A file that matches none signals EbiosRMFichierIllisible, with the tables expected.

	EbiosRMModelesImport titre: 'Importer dans l''activité 1a' modeles: { participants. planning }
"
Class {
	#name : 'EbiosRMModelesImport',
	#superclass : 'Object',
	#instVars : [
		'titre',
		'modeles'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMModelesImport class >> titre: aString modeles: desModeles [

	^ self new
		  setTitre: aString modeles: desModeles;
		  yourself
]

{ #category : 'accessing' }
EbiosRMModelesImport >> choisirPour: desNomsDeColonnes [
	"Answer the model whose key and required columns are all there, and that knows the most columns."

	| candidats |
	candidats := modeles select: [ :m |
		             m colonnes allSatisfy: [ :c | (c == m cle or: [ c estObligatoire ]) not or: [ desNomsDeColonnes anySatisfy: [ :nom | c accepte: nom ] ] ] ].
	candidats ifEmpty: [
		EbiosRMFichierIllisible signal: 'Ses colonnes ne sont celles d''aucun tableau que cette page importe : ' , (' ; ' join: (modeles collect: [ :m | self texteDe: m ])) , '.' ].
	^ candidats detectMax: [ :m | desNomsDeColonnes count: [ :nom | (m colonnePour: nom) notNil ] ]
]

{ #category : 'accessing' }
EbiosRMModelesImport >> modeles [

	^ modeles
]

{ #category : 'initialization' }
EbiosRMModelesImport >> setTitre: aString modeles: desModeles [

	titre := aString.
	modeles := desModeles
]

{ #category : 'private' }
EbiosRMModelesImport >> texteDe: unModele [
	"« Importer le planning (Étape, Date, Atelier, Commentaire) »."

	^ '« ' , unModele titre , ' » (' , (', ' join: (unModele colonnes collect: [ :c | c nom ])) , ')'
]

{ #category : 'accessing' }
EbiosRMModelesImport >> titre [

	^ titre
]
