"
I test the security baseline of a study (J28, EXI_M1_17 to EXI_M1_22): baselines, requirements, state of application.
"
Class {
	#name : 'EbiosRMSocleTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude',
		'hygiene',
		'regle8',
		'regle37',
		'regle1'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'running' }
EbiosRMSocleTest >> setUp [
	"The example of the guide (p. 28-29): two gaps in the guide of the ANSSI."

	super setUp.
	etude := EbiosRMEtude nouvelle.
	hygiene := etude
		           ajouter: (EbiosRMReferentiel libelle: 'Guide d''hygiène informatique de l''ANSSI' type: 'Règles d''hygiène informatique et bonnes pratiques')
		           dans: #referentiels.
	regle1 := hygiene ajouterExigence: 'Règle 1 : former les équipes opérationnelles à la sécurité des systèmes d''information'.
	regle8 := hygiene ajouterExigence: 'Règle 8 : identifier nommément chaque personne accédant au système et distinguer les rôles'.
	regle37 := hygiene ajouterExigence: 'Règle 37 : définir et appliquer une politique de sauvegarde des composants critiques'.
	etude journal executer: 'Évaluer' pendant: [
		regle1 respectee: true.
		regle8 justification: 'Existence d''un compte admin non nominatif pour l''administration de l''ERP'.
		regle37 justification: 'Politique de sauvegarde en cours de rédaction par un groupe de travail' ]
]

{ #category : 'tests' }
EbiosRMSocleTest >> testCocherTout [
	"EXI_M1_18: the whole baseline at once, as one action."

	hygiene cocherTout.
	self assert: hygiene toutRespecte.
	self assert: etude journal libelleAnnuler equals: 'Cocher toutes les exigences'.
	hygiene cocherTout.
	self assert: hygiene nonRespectees size equals: 3.
	etude journal annuler.
	self assert: hygiene toutRespecte.
	etude journal annuler.
	self assert: hygiene nonRespectees asArray equals: { regle8. regle37 }
]

{ #category : 'tests' }
EbiosRMSocleTest >> testEtatCalculeOuChoisi [
	"EXI_M1_20, EXI_M1_22: computed from the requirements, unless chosen."

	self assert: hygiene etat equals: 'Appliqué avec restrictions'.
	self assert: (EbiosRMReferentiel couleurDe: hygiene etat) notNil.
	regle8 basculer.
	regle37 basculer.
	self assert: hygiene etat equals: 'Appliqué sans restriction'.
	etude journal executer: 'Choisir' pendant: [ hygiene etatForce: 'Non appliqué' ].
	self assert: hygiene etat equals: 'Non appliqué'.
	self assert: hygiene estForce.
	etude journal executer: 'Revenir' pendant: [ hygiene etatForce: nil ].
	self assert: hygiene etat equals: 'Appliqué sans restriction'.
	hygiene cocherTout.
	self assert: hygiene etat equals: 'Non appliqué'.
	self assert: (etude ajouter: (EbiosRMReferentiel libelle: 'ISO 27001' type: 'Normes') dans: #referentiels) etat isNil
]

{ #category : 'tests' }
EbiosRMSocleTest >> testFichier [

	| format relue r |
	format := EbiosRMFormatEtude new.
	etude journal executer: 'Choisir' pendant: [ hygiene etatForce: 'Non appliqué'; justification: 'Audit de 2026' ].
	relue := format etudeDepuis: (format texteDe: etude).
	r := relue referentiels first.
	self assert: r reference equals: 'RS1'.
	self assert: r type equals: 'Règles d''hygiène informatique et bonnes pratiques'.
	self assert: r etatForce equals: 'Non appliqué'.
	self assert: r justification equals: 'Audit de 2026'.
	self assert: (r exigences collect: [ :each | each respectee ]) asArray equals: #( true false false ).
	self assert: r exigences second referentiel identicalTo: r.
	self assert: r exigences third justification equals: 'Politique de sauvegarde en cours de rédaction par un groupe de travail'
]

{ #category : 'tests' }
EbiosRMSocleTest >> testRegleOuiNon [

	| regle |
	regle := EbiosRMRegleSaisie ouiNon.
	self assert: (regle analyser: 'Oui') equals: true.
	self assert: (regle analyser: 'x') equals: true.
	self assert: (regle analyser: 'NON') equals: false.
	self assert: (regle analyser: '0') equals: false.
	self assert: (regle analyser: '') isNil.
	self assert: (regle erreurDe: 'peut-être') equals: 'Oui ou non attendu.'.
	self assert: (regle texteDe: true) equals: 'oui'
]

{ #category : 'tests' }
EbiosRMSocleTest >> testRegleDesEtats [
	"A part of a state that is in no other one is enough."

	| regle |
	regle := EbiosRMRegleSaisie parmi: EbiosRMReferentiel etats.
	self assert: (regle analyser: 'non') equals: 'Non appliqué'.
	self assert: (regle analyser: 'AVEC') equals: 'Appliqué avec restrictions'.
	self assert: (regle analyser: 'appliqué sans restriction') equals: 'Appliqué sans restriction'.
	self assert: (regle erreurDe: 'appliqué') equals:
		'Valeur attendue parmi : Appliqué sans restriction, Appliqué avec restrictions, Non appliqué.'
]

{ #category : 'tests' }
EbiosRMSocleTest >> testRegleDesTypes [
	"J29: a part of a kind of baseline is completed; any other text is kept."

	| regle |
	regle := EbiosRMRegleSaisie texteParmi: EbiosRMReferentiel types.
	self assert: (regle analyser: 'hygiène') equals: 'Règles d''hygiène informatique et bonnes pratiques'.
	self assert: (regle analyser: ' REGLEMENTATION ') equals: 'Réglementation'.
	self assert: (regle analyser: 'Règles') equals: 'Règles'.
	self assert: (regle analyser: 'Exigences du client') equals: 'Exigences du client'.
	self assert: (regle analyser: '') equals: ''
]

{ #category : 'tests' }
EbiosRMSocleTest >> testSuppression [
	"A requirement alone; a baseline with its requirements. One undo brings back everything."

	| suppression |
	(etude suppressionDe: { regle1 }) executer.
	self assert: hygiene exigences asArray equals: { regle8. regle37 }.
	etude journal annuler.
	self assert: hygiene exigences size equals: 3.
	suppression := etude suppressionDe: { hygiene }.
	suppression executer.
	self assert: etude referentiels isEmpty.
	etude journal annuler.
	self assert: etude referentiels asArray equals: { hygiene }.
	self assert: hygiene exigences size equals: 3
]

{ #category : 'tests' }
EbiosRMSocleTest >> testVersions [

	self assert: EbiosRMReferentiel activite equals: '1d'.
	self assert: EbiosRMExigence activite equals: '1d'.
	self assert: hygiene designation equals: 'le référentiel RS1 « Guide d''hygiène informatique de l''ANSSI »'.
	self assert: (regle8 designation beginsWith: 'l''exigence « Règle 8')
]
