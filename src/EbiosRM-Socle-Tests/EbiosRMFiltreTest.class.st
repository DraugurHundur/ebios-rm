"
I test the combined filter of the tables (J21).
"
Class {
	#name : 'EbiosRMFiltreTest',
	#superclass : 'TestCase',
	#instVars : [
		'filtre',
		'lignes'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'running' }
EbiosRMFiltreTest >> setUp [

	super setUp.
	lignes := {
		          { 'Fuite des informations vers un concurrent'. 'Recherche'. 4 }.
		          { 'Fuite des données de santé'. 'Études cliniques'. 3 }.
		          { 'Interruption de la production'. 'Fabriquer des vaccins'. 4 }.
		          { 'Perte de la traçabilité'. 'Traçabilité et contrôle'. 2 } }.
	filtre := EbiosRMFiltre new.
	filtre texteDe: [ :l | l first , ' ' , l second ]
]

{ #category : 'tests' }
EbiosRMFiltreTest >> testCleRecalculeeQuandLeTexteChange [

	| ligne |
	ligne := OrderedCollection withAll: #( 'Avant' 'X' 1 ).
	filtre recherche: 'apres'.
	self deny: (filtre retient: ligne).
	ligne at: 1 put: 'Après'.
	self assert: (filtre retient: ligne)
]

{ #category : 'tests' }
EbiosRMFiltreTest >> testCriteresCombines [
	"Several values of one criterion: or; several criteria, and the search: and."

	filtre critere: 'Gravité' valeurDe: [ :l | l third ] parmi: #( 4 3 ).
	self assert: (filtre filtrer: lignes) size equals: 3.
	filtre critere: 'Valeur' valeurDe: [ :l | l second ] parmi: #( 'Recherche' 'Traçabilité et contrôle' ).
	self assert: (filtre filtrer: lignes) equals: { lignes first }.
	filtre critere: 'Gravité' valeurDe: [ :l | l third ] parmi: #(  ).
	self assert: (filtre filtrer: lignes) equals: { lignes first. lignes fourth }.
	filtre recherche: 'perte'.
	self assert: (filtre filtrer: lignes) equals: { lignes fourth }.
	self assert: filtre criteres asArray equals: #( 'Valeur' )
]

{ #category : 'tests' }
EbiosRMFiltreTest >> testMilleLignes [
	"1 000 rows, a search and a criterion, filtered again for each key typed: far below what a user notices."

	| milles duree |
	milles := (1 to: 1000) collect: [ :i | lignes atWrap: i ].
	filtre critere: 'Gravité' valeurDe: [ :l | l third ] parmi: #( 4 ).
	duree := [
	         #( 'f' 'fu' 'fui' 'fuit' 'fuite' 'fuite c' 'fuite co' ) do: [ :texte |
		         filtre recherche: texte.
		         filtre filtrer: milles ] ] timeToRun.
	self assert: (filtre filtrer: milles) size equals: 250.
	self assert: duree asMilliSeconds < 500
]

{ #category : 'tests' }
EbiosRMFiltreTest >> testRechercheParMots [
	"Every word, in any order, without accents nor case."

	filtre recherche: 'FUITE'.
	self assert: (filtre filtrer: lignes) equals: { lignes first. lignes second }.
	filtre recherche: '  concur   fuite '.
	self assert: (filtre filtrer: lignes) equals: { lignes first }.
	filtre recherche: 'etudes sante'.
	self assert: (filtre filtrer: lignes) equals: { lignes second }.
	filtre recherche: 'tracabilite'.
	self assert: (filtre filtrer: lignes) equals: { lignes fourth }.
	filtre recherche: 'absent'.
	self assert: (filtre filtrer: lignes) isEmpty
]

{ #category : 'tests' }
EbiosRMFiltreTest >> testVide [

	self assert: filtre estVide.
	self assert: (filtre filtrer: lignes) equals: lignes.
	filtre recherche: '   '.
	self assert: filtre estVide.
	filtre critere: 'Gravité' valeurDe: [ :l | l third ] parmi: #( 2 ).
	self deny: filtre estVide.
	filtre reinitialiser.
	self assert: filtre estVide
]
