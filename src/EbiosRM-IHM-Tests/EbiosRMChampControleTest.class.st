"
I test the fields with a rule (J20, annexe A 4): an input refused is signaled, and its text is not lost.
"
Class {
	#name : 'EbiosRMChampControleTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'champ',
		'valides'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'running' }
EbiosRMChampControleTest >> setUp [

	super setUp.
	valides := OrderedCollection new.
	champ := EbiosRMChampControle new.
	champ regle: EbiosRMRegleSaisie date.
	champ whenValideDo: [ :each | valides add: each ].
	champ valeur: (Date year: 2026 month: 12 day: 16)
]

{ #category : 'private' }
EbiosRMChampControleTest >> taper: unTexte [

	champ champ text: unTexte.
	champ champ valider
]

{ #category : 'tests' }
EbiosRMChampControleTest >> testAnnulerLaSaisieRefusee [

	self taper: '31/04/2026'.
	champ champ annulerSaisie.
	self assert: champ champ text asString equals: '16/12/2026'.
	self assert: champ erreur isNil.
	self assert: champ message label equals: ''.
	"Ctrl+Y gives the refused input back, with its message."
	self assert: champ champ retablirSaisie.
	self assert: champ champ text asString equals: '31/04/2026'.
	self assert: champ erreur equals: 'Ce jour n''existe pas : avril 2026 compte 30 jours.'
]

{ #category : 'tests' }
EbiosRMChampControleTest >> testCadreRouge [
	"In a window, the field refused is framed in red, then gets back the frame of the theme."

	| fenetre morph avant |
	fenetre := champ open.
	[
	morph := champ champ adapter widget.
	avant := { morph borderColor. morph borderWidth }.
	self taper: 'demain'.
	self assert: morph borderColor equals: EbiosRMChampTexte couleurErreur.
	self assert: morph borderWidth equals: 2.
	self assert: champ message adapter widget color equals: EbiosRMChampTexte couleurErreur.
	self assert: champ champ help equals: 'Date attendue au format JJ/MM/AAAA, par exemple 16/12/2026.'.
	self taper: '17/12/2026'.
	self assert: { morph borderColor. morph borderWidth } equals: avant ] ensure: [ fenetre close ]
]

{ #category : 'tests' }
EbiosRMChampControleTest >> testCorrectionPendantLaSaisie [
	"The message goes as soon as the text is right; the value is given only on validation."

	self taper: '31/04/2026'.
	champ champ text: '30/04/2026'.
	self assert: champ erreur isNil.
	self assert: champ message label equals: ''.
	self assert: valides isEmpty.
	champ champ valider.
	self assert: valides asArray equals: { Date year: 2026 month: 4 day: 30 }
]

{ #category : 'tests' }
EbiosRMChampControleTest >> testEntier [

	champ := EbiosRMChampControle new.
	champ regle: (EbiosRMRegleSaisie entierDe: 1 a: 4).
	champ whenValideDo: [ :each | valides add: each ].
	champ valeur: 2.
	self assert: champ champ text asString equals: '2'.
	self taper: '5'.
	self assert: champ erreur equals: 'La valeur doit être comprise entre 1 et 4.'.
	self taper: ' 3 '.
	self assert: valides asArray equals: #( 3 ).
	self assert: champ champ text asString equals: '3'
]

{ #category : 'tests' }
EbiosRMChampControleTest >> testModeleDansLeChampVide [

	self assert: champ champ placeholder equals: 'JJ/MM/AAAA'
]

{ #category : 'tests' }
EbiosRMChampControleTest >> testNormalisation [

	self taper: '1/2/2027'.
	self assert: valides asArray equals: { Date year: 2027 month: 2 day: 1 }.
	self assert: champ champ text asString equals: '01/02/2027'.
	self deny: champ champ enSaisie
]

{ #category : 'tests' }
EbiosRMChampControleTest >> testSaisieRefuseeGardeLeTexte [

	self taper: '31/04/2026'.
	self assert: champ champ text asString equals: '31/04/2026'.
	self assert: champ erreur equals: 'Ce jour n''existe pas : avril 2026 compte 30 jours.'.
	self assert: champ message label equals: champ erreur.
	self assert: champ champ enSaisie.
	self assert: valides isEmpty.
	"Validating again (the focus leaves twice) changes nothing."
	champ champ valider.
	self assert: champ champ text asString equals: '31/04/2026'.
	self assert: valides isEmpty
]

{ #category : 'tests' }
EbiosRMChampControleTest >> testMemeValeurGardeLaSaisie [
	"The page is refreshed after each change of the study: the same value must not erase a refused input."

	self taper: '31/04/2026'.
	champ valeur: (Date year: 2026 month: 12 day: 16).
	self assert: champ champ text asString equals: '31/04/2026'.
	self assert: champ erreur notNil.
	"A new value (undo, for instance) replaces it."
	champ valeur: (Date year: 2027 month: 1 day: 5).
	self assert: champ champ text asString equals: '05/01/2027'.
	self assert: champ erreur isNil
]
