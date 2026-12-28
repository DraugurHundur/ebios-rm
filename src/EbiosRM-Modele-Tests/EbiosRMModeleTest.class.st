"
I test the common model: references, components, links and deletion (J15).
"
Class {
	#name : 'EbiosRMModeleTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude',
		'vm1',
		'vm2',
		'bs1',
		'bs2',
		'er1',
		'sr1',
		'co1'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMModeleTest >> lier: unBloc [

	etude journal executer: 'Lier' pendant: unBloc
]

{ #category : 'running' }
EbiosRMModeleTest >> setUp [

	super setUp.
	etude := EbiosRMEssaiModeleEtude nouvelle.
	vm1 := etude ajouter: (EbiosRMEssaiValeurMetier libelle: 'Recherche') dans: #valeurs.
	vm2 := etude ajouter: (EbiosRMEssaiValeurMetier libelle: 'Production') dans: #valeurs.
	bs1 := vm1 ajouter: (EbiosRMEssaiBienSupport libelle: 'Serveur de calcul') dans: #biens.
	bs2 := vm2 ajouter: (EbiosRMEssaiBienSupport libelle: 'Usine') dans: #biens.
	er1 := etude ajouter: (EbiosRMEssaiEvenementRedoute libelle: 'Fuite') dans: #evenements.
	sr1 := etude ajouter: (EbiosRMEssaiSourceRisque libelle: 'Concurrent') dans: #sources.
	co1 := etude ajouter: (EbiosRMEssaiCouple libelle: 'Voler les travaux') dans: #couplesEssai.
	self lier: [
		er1 valeur: vm1.
		er1 biens: { bs1. bs2 }.
		co1 source: sr1 ]
]

{ #category : 'tests' }
EbiosRMModeleTest >> testAjoutAnnulable [

	etude ajouter: (EbiosRMEssaiValeurMetier libelle: 'Vente') dans: #valeurs.
	self assert: etude journal libelleAnnuler equals: 'Ajouter la valeur métier'.
	etude journal annuler.
	self assert: etude valeurs size equals: 2
]

{ #category : 'tests' }
EbiosRMModeleTest >> testControleTrouveLesLiensCasses [

	| seul |
	self assert: (EbiosRMControleLiens de: etude) estCorrect.
	seul := EbiosRMEssaiValeurMetier libelle: 'Hors étude'.
	self lier: [ er1 valeur: seul ].
	self assert: (EbiosRMControleLiens de: etude) problemes equals: { 'la valeur métier « Hors étude » n''appartient pas à l''étude, mais un lien y mène' }.
	self lier: [
		er1 valeur: vm1.
		vm2 biens: { bs1. bs2 } ].
	self assert: (EbiosRMControleLiens de: etude) problemes size equals: 1
]

{ #category : 'tests' }
EbiosRMModeleTest >> testDesignations [

	self assert: vm1 designation equals: 'la valeur métier VM1 « Recherche »'.
	self assert: er1 designation equals: 'l''événement redouté ER1 « Fuite »'.
	self assert: bs2 designation equals: 'le bien support BS2 « Usine »'.
	self assert: EbiosRMEtude leType equals: 'l''étude'
]

{ #category : 'tests' }
EbiosRMModeleTest >> testEtudeNonSupprimable [

	self should: [ etude suppressionDe: { etude } ] raise: Error.
	self should: [ etude suppressionDe: { EbiosRMEssaiSourceRisque new } ] raise: Error
]

{ #category : 'tests' }
EbiosRMModeleTest >> testFichier [

	| format relue |
	format := EbiosRMEssaiModeleFormat new.
	relue := format etudeDepuis: (format texteDe: etude).
	self assert: (EbiosRMEmpreinte de: relue) texte equals: (EbiosRMEmpreinte de: etude) texte.
	self assert: relue evenements first valeur identicalTo: relue valeurs first
]

{ #category : 'tests' }
EbiosRMModeleTest >> testReferences [

	| vm3 vm4 |
	self assert: (etude valeurs collect: [ :each | each reference ]) equals: #( 'VM1' 'VM2' ).
	self assert: (bs2 reference) equals: 'BS2'.
	vm3 := etude ajouter: (EbiosRMEssaiValeurMetier libelle: 'Vente') dans: #valeurs.
	(etude suppressionDe: { vm2 }) executer.
	vm4 := etude ajouter: EbiosRMEssaiValeurMetier new dans: #valeurs.
	self assert: vm3 reference equals: 'VM3'.
	self assert: vm4 reference equals: 'VM4'.
	self assert: (EbiosRMEssaiValeurMetier new reference: 'VM12a'; numeroPour: 'VM') equals: 0
]

{ #category : 'tests' }
EbiosRMModeleTest >> testSansLienPasDAvertissement [

	| suppression |
	suppression := etude suppressionDe: { bs2. er1 }.
	self assert: suppression avertissement isNil.
	suppression := etude suppressionDe: { er1 }.
	self assert: suppression avertissement isNil.
	suppression executer.
	self assert: etude evenements isEmpty.
	self assert: etude journal libelleAnnuler equals: 'Supprimer l''événement redouté'
]

{ #category : 'tests' }
EbiosRMModeleTest >> testSuppressionAleatoire [
	"Delete random elements of random studies: never a broken link, and undo always gives back the study."

	| generateur |
	generateur := Random seed: 15.
	50 timesRepeat: [
		| avant suppression victimes apres |
		etude := self etudeAuHasard: generateur.
		avant := (EbiosRMEmpreinte de: etude) texte.
		victimes := (etude objets asArray shuffleBy: generateur) first: (generateur nextInteger: 3).
		suppression := etude suppressionDe: victimes.
		suppression executer.
		apres := (EbiosRMEmpreinte de: etude) texte.
		self assert: (EbiosRMControleLiens de: etude) estCorrect.
		victimes do: [ :each | self deny: (etude objets identityIncludes: each) ].
		etude journal annuler.
		self assert: (EbiosRMEmpreinte de: etude) texte equals: avant.
		etude journal retablir.
		self assert: (EbiosRMEmpreinte de: etude) texte equals: apres ]
]

{ #category : 'private' }
EbiosRMModeleTest >> etudeAuHasard: generateur [

	| e valeurs biens sources |
	e := EbiosRMEssaiModeleEtude nouvelle.
	valeurs := (1 to: (generateur nextInteger: 4)) collect: [ :i | e ajouter: (EbiosRMEssaiValeurMetier libelle: 'V' , i printString) dans: #valeurs ].
	biens := valeurs flatCollect: [ :v | (1 to: (generateur nextInteger: 3)) collect: [ :i | v ajouter: EbiosRMEssaiBienSupport new dans: #biens ] ].
	sources := (1 to: (generateur nextInteger: 3)) collect: [ :i | e ajouter: EbiosRMEssaiSourceRisque new dans: #sources ].
	(generateur nextInteger: 5) timesRepeat: [
		| ev |
		ev := e ajouter: EbiosRMEssaiEvenementRedoute new dans: #evenements.
		e journal executer: 'Lier' pendant: [
			ev valeur: (valeurs atRandom: generateur).
			ev biens: ((biens asArray shuffleBy: generateur) first: (generateur nextInteger: biens size)) ] ].
	(generateur nextInteger: 4) timesRepeat: [
		| co |
		co := e ajouter: EbiosRMEssaiCouple new dans: #couplesEssai.
		e journal executer: 'Lier' pendant: [ co source: (sources atRandom: generateur) ] ].
	^ e
]

{ #category : 'tests' }
EbiosRMModeleTest >> testSupprimerAvecLaCible [

	| suppression |
	suppression := etude suppressionDe: { sr1 }.
	self assert: suppression supprimes asArray equals: { sr1. co1 }.
	self assert: suppression avertissement equals: 'Supprimer la source de risque :
supprime aussi
- le couple SR/OV CO1 « Voler les travaux »'.
	suppression executer.
	self assert: etude couplesEssai isEmpty.
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMModeleTest >> testSupprimerUneValeurLiee [
	"The success criterion of J15: deleting a linked element warns, and leaves no broken link."

	| avant suppression |
	avant := (EbiosRMEmpreinte de: etude) texte.
	suppression := etude suppressionDe: { vm1 }.
	self assert: suppression supprimes asArray equals: { vm1. bs1 }.
	self assert: suppression liensRetires size equals: 2.
	self assert: suppression avertissement equals: 'Supprimer la valeur métier :
supprime aussi
- le bien support BS1 « Serveur de calcul »
retire le lien depuis
- l''événement redouté ER1 « Fuite »'.
	suppression executer.
	self assert: etude valeurs asArray equals: { vm2 }.
	self assert: er1 valeur isNil.
	self assert: er1 biens asArray equals: { bs2 }.
	self assert: (EbiosRMControleLiens de: etude) estCorrect.
	self assert: etude journal libelleAnnuler equals: 'Supprimer la valeur métier'.
	etude journal annuler.
	self assert: (EbiosRMEmpreinte de: etude) texte equals: avant.
	self assert: er1 valeur identicalTo: vm1
]
