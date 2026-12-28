"
I test the rules of the fields (J20, annexe A 4).
"
Class {
	#name : 'EbiosRMRegleSaisieTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'tests' }
EbiosRMRegleSaisieTest >> testDate [

	| regle |
	regle := EbiosRMRegleSaisie date.
	self assert: (regle analyser: '16/12/2026') equals: (Date year: 2026 month: 12 day: 16).
	self assert: (regle analyser: ' 1/2/2027 ') equals: (Date year: 2027 month: 2 day: 1).
	self assert: (regle analyser: '29/02/2028') equals: (Date year: 2028 month: 2 day: 29).
	self assert: (regle texteDe: (Date year: 2027 month: 2 day: 1)) equals: '01/02/2027'.
	self assert: (regle analyser: '') isNil.
	self assert: (regle texteDe: nil) equals: '' .
	self assert: regle modele equals: 'JJ/MM/AAAA'
]

{ #category : 'tests' }
EbiosRMRegleSaisieTest >> testDateRefusee [

	| regle |
	regle := EbiosRMRegleSaisie date.
	#( '2026-12-16' '16/12/26' '16.12.2026' '16/12' 'demain' '1/2/2027 10h' '123/1/2026' ) do: [ :each |
		self assert: (regle erreurDe: each) equals: 'Date attendue au format JJ/MM/AAAA, par exemple 16/12/2026.' ].
	self assert: (regle erreurDe: '12/13/2026') equals: 'Le mois doit être compris entre 1 et 12.'.
	self assert: (regle erreurDe: '31/04/2026') equals: 'Ce jour n''existe pas : avril 2026 compte 30 jours.'.
	self assert: (regle erreurDe: '29/02/2027') equals: 'Ce jour n''existe pas : février 2027 compte 28 jours.'.
	self assert: (regle erreurDe: '0/01/2027') equals: 'Ce jour n''existe pas : janvier 2027 compte 31 jours.'.
	self should: [ regle analyser: '31/04/2026' ] raise: EbiosRMSaisieInvalide
]

{ #category : 'tests' }
EbiosRMRegleSaisieTest >> testEntier [

	| regle |
	regle := EbiosRMRegleSaisie entierDe: 1 a: 2000.
	self assert: (regle analyser: '4') equals: 4.
	self assert: (regle analyser: ' 1 000 ') equals: 1000.
	self assert: (regle analyser: '1' , (String with: Character nbsp) , '500') equals: 1500.
	self assert: (regle texteDe: 1000) equals: '1000'.
	self assert: (regle erreurDe: '0') equals: 'La valeur doit être comprise entre 1 et 2000.'.
	self assert: (regle erreurDe: '2,5') equals: 'Nombre entier attendu, de 1 à 2000.'.
	self assert: (regle erreurDe: 'quatre') equals: 'Nombre entier attendu, de 1 à 2000.'.
	self assert: (regle erreurDe: '-') equals: 'Nombre entier attendu, de 1 à 2000.'.
	self assert: (regle erreurDe: '-3') equals: 'La valeur doit être comprise entre 1 et 2000.'.
	self assert: ((EbiosRMRegleSaisie entierDe: -5 a: 5) analyser: '-3') equals: -3.
	self assert: regle modele equals: '1 à 2000'
]

{ #category : 'tests' }
EbiosRMRegleSaisieTest >> testObligatoire [

	| regle |
	regle := EbiosRMRegleSaisie texte obligatoire.
	self assert: regle estObligatoire.
	self assert: (regle erreurDe: '   ') equals: 'Ce champ est obligatoire.'.
	self assert: (regle analyser: ' Biotech ') equals: ' Biotech '.
	self assert: ((EbiosRMRegleSaisie date obligatoire) erreurDe: '') equals: 'Ce champ est obligatoire.'
]

{ #category : 'tests' }
EbiosRMRegleSaisieTest >> testTexte [

	| regle |
	regle := EbiosRMRegleSaisie texte.
	self deny: regle estObligatoire.
	self assert: (regle analyser: '') equals: ''.
	self assert: (regle analyser: ' a b ') equals: ' a b '.
	self assert: (regle texteDe: nil) equals: ''.
	self assert: (regle erreurDe: 'x') isNil
]

{ #category : 'tests' }
EbiosRMRegleSaisieTest >> testPropositions [
	"Decision 3 of the review of phase 3: a rule among values answers its proposals, text shown -> text inserted; a free rule answers nil (EbiosRMSourcesRisqueTest>>#testCategorieParSonNom for #nommeParmi:)."

	self assert: EbiosRMRegleSaisie texte propositions isNil.
	self assert: (EbiosRMRegleSaisie entierDe: 1 a: 4) propositions isNil.
	self assert: (EbiosRMRegleSaisie parmi: #( 'Oui' 'Non' )) propositions equals: { 'Oui' -> 'Oui'. 'Non' -> 'Non' }.
	self assert: (EbiosRMRegleSaisie listeParmi: #( 'A' )) separateurs equals: ';'.
	self assert: (EbiosRMRegleSaisie listeParmi: #( 'A' )) propositions equals: { 'A' -> 'A' }
]

{ #category : 'tests' }
EbiosRMRegleSaisieTest >> testPlanDeTraitement [
	"J50: deadline, work, percentage."

	| echeance charge pourcentage |
	echeance := EbiosRMRegleSaisie echeance.
	#( '6 mois' '6' '6mois' ' 6 MOIS ' ) do: [ :texte | self assert: (echeance analyser: texte) equals: 6 ].
	self assert: (echeance texteDe: 18) equals: '18 mois'.
	self assert: (echeance analyser: '30/6/2027') equals: (Date year: 2027 month: 6 day: 30).
	self assert: (echeance texteDe: (Date year: 2027 month: 6 day: 30)) equals: '30/06/2027'.
	self assert: (echeance analyser: '') isNil.
	#( '0' '0 mois' 'mois' 'juin' '6 ans' '31/02/2027' '-3' ) do: [ :texte | self assert: (echeance erreurDe: texte) notNil ].
	charge := EbiosRMRegleSaisie chargeEnJours.
	#( '10 j/h' '10' '10 j' '10jours' ) do: [ :texte | self assert: (charge analyser: texte) equals: 10 ].
	self assert: (charge texteDe: (charge analyser: '2,5 j/h')) equals: '2,5 j/h'.
	#( 'j/h' 'dix' '-1' ) do: [ :texte | self assert: (charge erreurDe: texte) notNil ].
	pourcentage := EbiosRMRegleSaisie pourcentage.
	#( '40' '40 %' '40%' ) do: [ :texte | self assert: (pourcentage analyser: texte) equals: 40 ].
	self assert: (pourcentage texteDe: 40) equals: '40 %'.
	#( '101' '%' 'x' ) do: [ :texte | self assert: (pourcentage erreurDe: texte) notNil ]
]
