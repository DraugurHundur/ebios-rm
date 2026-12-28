"
I test the J07 prototype: a risk reassessed by a drag on the residual map or by an input in the table gives the same study, and the action can be undone.
"
Class {
	#name : 'EbiosRMEcranMatriceTest',
	#superclass : 'TestCase',
	#instVars : [
		'ecran'
	],
	#category : 'EbiosRM-Prototypes-Tests',
	#package : 'EbiosRM-Prototypes-Tests'
}

{ #category : 'running' }
EbiosRMEcranMatriceTest >> etat: unEcran [
	"The residual levels of every risk, as the table shows them and as the residual map places them."

	| dessin |
	dessin := self residuelleDessinee: unEcran.
	^ unEcran etude risques collect: [ :risque |
		  | point |
		  point := dessin matrice points detect: [ :each | each objet == risque ].
		  self assert: (dessin celluleEn: (dessin pastilleDe: risque) position) equals: point gravite @ point vraisemblance.
		  {
			  risque reference.
			  risque graviteResiduelle.
			  risque vraisemblanceResiduelle.
			  point gravite.
			  point vraisemblance } ]
]

{ #category : 'running' }
EbiosRMEcranMatriceTest >> glisser: uneReference gravite: g vraisemblance: v dans: unEcran [

	| dessin |
	dessin := self residuelleDessinee: unEcran.
	EbiosRMSourisSimulee glisser: (dessin pastilleDe: (self risque: uneReference dans: unEcran)) vers: (dessin centreDeGravite: g vraisemblance: v)
]

{ #category : 'running' }
EbiosRMEcranMatriceTest >> residuelleDessinee: unEcran [
	"The window is not open: draw the residual map into a canvas of our own."

	| dessin |
	dessin := unEcran residuelle dessin.
	dessin dessinerDans: RSCanvas new.
	^ dessin
]

{ #category : 'running' }
EbiosRMEcranMatriceTest >> risque: uneReference dans: unEcran [

	^ unEcran etude risques detect: [ :each | each reference = uneReference ]
]

{ #category : 'running' }
EbiosRMEcranMatriceTest >> saisir: aString colonne: unIndex pour: uneReference dans: unEcran [
	"What the table does when an input is validated with Enter."

	(unEcran tableau columns at: unIndex) acceptAction value: (self risque: uneReference dans: unEcran) value: aString
]

{ #category : 'running' }
EbiosRMEcranMatriceTest >> setUp [

	super setUp.
	ecran := EbiosRMEcranMatrice sur: EbiosRMEssaiTraitement biotech
]

{ #category : 'tests' }
EbiosRMEcranMatriceTest >> testAnnulerRetablir [

	| initial apres |
	initial := self etat: ecran.
	self glisser: 'R1' gravite: 3 vraisemblance: 2 dans: ecran.
	self saisir: '1' colonne: 6 pour: 'R2' dans: ecran.
	apres := self etat: ecran.
	self assert: ecran journal libelleAnnuler equals: 'Réévaluer R2'.
	ecran journal annuler; annuler.
	self assert: (self etat: ecran) equals: initial.
	ecran journal retablir; retablir.
	self assert: (self etat: ecran) equals: apres
]

{ #category : 'tests' }
EbiosRMEcranMatriceTest >> testExempleDuGuide [
	"Guide EBIOS Risk Manager, atelier 5: from the initial to the residual risk map, by drags only."

	#( #( 'R1' 3 2 ) #( 'R2' 3 1 ) #( 'R3' 3 3 ) #( 'R4' 4 1 ) ) do: [ :each |
		self glisser: each first gravite: each second vraisemblance: each third dans: ecran ].
	self assert: (self etat: ecran) equals: {
			{ 'R1'. 3. 2. 3. 2 }.
			{ 'R2'. 3. 1. 3. 1 }.
			{ 'R3'. 3. 3. 3. 3 }.
			{ 'R4'. 4. 1. 4. 1 }.
			{ 'R5'. nil. nil. 4. 1 } }.
	self assert: ((self residuelleDessinee: ecran) matrice points count: [ :each | each estDeplace ]) equals: 4
]

{ #category : 'tests' }
EbiosRMEcranMatriceTest >> testGlisserEgaleSaisir [
	"The same reassessment, by the map on one screen and by the table on another, gives the same study and the same action."

	| autre |
	autre := EbiosRMEcranMatrice sur: EbiosRMEssaiTraitement biotech.
	self glisser: 'R3' gravite: 2 vraisemblance: 3 dans: ecran.
	self saisir: '2' colonne: 5 pour: 'R3' dans: autre.
	self saisir: '3' colonne: 6 pour: 'R3' dans: autre.
	self assert: (self etat: autre) equals: (self etat: ecran).
	self assert: autre journal libelleAnnuler equals: ecran journal libelleAnnuler.
	autre journal annuler.
	self assert: ((self risque: 'R3' dans: autre) graviteResiduelle) equals: 2.
	self assert: ((self risque: 'R3' dans: autre) vraisemblanceResiduelle) equals: 4.
	ecran journal annuler.
	self assert: ((self risque: 'R3' dans: ecran) graviteResiduelle) isNil
]

{ #category : 'tests' }
EbiosRMEcranMatriceTest >> testSaisieRefusee [

	| initial |
	initial := self etat: ecran.
	#( '0' '5' 'deux' '' ' ' '2,5' '-1' ) do: [ :each |
		self saisir: each colonne: 5 pour: 'R1' dans: ecran.
		self assert: (self etat: ecran) equals: initial.
		self assert: (ecran message label includesSubstring: 'de 1 à 4') ].
	self deny: ecran journal peutAnnuler.
	self saisir: ' 2 ' colonne: 5 pour: 'R1' dans: ecran.
	self assert: (self risque: 'R1' dans: ecran) graviteResiduelle equals: 2.
	self assert: ecran message label isEmpty
]

{ #category : 'tests' }
EbiosRMEcranMatriceTest >> testSelectionPartagee [

	| r4 |
	r4 := self risque: 'R4' dans: ecran.
	EbiosRMSourisSimulee cliquer: ((self residuelleDessinee: ecran) pastilleDe: r4).
	self assert: ecran tableau selectedItem equals: r4.
	self assert: ((self residuelleDessinee: ecran) pastilleDe: r4) shapes first border width equals: 3.
	self glisser: 'R4' gravite: 4 vraisemblance: 1 dans: ecran.
	self assert: ecran tableau selectedItem == r4 description: 'la sélection survit au nouveau dessin'
]
