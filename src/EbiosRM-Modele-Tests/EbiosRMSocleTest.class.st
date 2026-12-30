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
EbiosRMSocleTest >> testSansObjet [
	"J78: a requirement that does not apply is no gap, and does not count in the state."

	| e format relue |
	self assert: hygiene etat equals: 'Appliqué avec restrictions'.
	etude journal executer: 'Essai' pendant: [ (hygiene nonRespectees) do: [ :x | x sansObjet: true ] ].
	self assert: hygiene etat equals: 'Appliqué sans restriction'.
	self assert: hygiene nonRespectees isEmpty.
	self assert: hygiene applicables size equals: 1.
	e := hygiene exigences second.
	hygiene cocherTout.
	self assert: hygiene etat equals: 'Non appliqué'.
	hygiene cocherTout.
	self deny: e respectee.
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: etude).
	self assert: relue referentiels first exigences second sansObjet.
	self deny: relue referentiels first exigences first sansObjet.
	etude journal executer: 'Essai' pendant: [ hygiene exigences do: [ :x | x sansObjet: true ] ].
	self assert: hygiene etat isNil.
	self assert: ((EbiosRMRegleSaisie ouiNonOu: 'sans objet') analyser: 'Sans objet') equals: 'sans objet'.
	self assert: ((EbiosRMRegleSaisie ouiNonOu: 'sans objet') analyser: 'x') equals: true.
	self assert: ((EbiosRMRegleSaisie ouiNonOu: 'sans objet') erreurDe: 'peut-être') equals: 'Oui, non ou « sans objet » attendu.'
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

{ #category : 'tests' }
EbiosRMSocleTest >> testReferentielsFournis [
	"J75: added in one action, with the source, kept in the file; nothing without being asked."

	| vierge guide cra relue |
	vierge := EbiosRMEtude nouvelle.
	self assert: vierge referentiels isEmpty.
	guide := EbiosRMReferentielFourni guideHygiene ajouterA: vierge.
	self assert: guide exigences size equals: 42.
	self assert: (guide exigences at: 8) libelle equals: 'Règle 8 : identifier nommément chaque personne accédant au système et distinguer les rôles utilisateur/administrateur'.
	self assert: (guide exigences at: 8) detail equals: 'Chapitre III – Authentifier et contrôler les accès, page 14 du guide.'.
	self assert: (guide detail includesSubstring: 'Licence Ouverte').
	self assert: guide etat equals: 'Non appliqué'.
	self assert: (EbiosRMReferentielFourni guideHygiene estDans: vierge).
	self deny: (EbiosRMReferentielFourni annexeCRA estDans: vierge).
	cra := EbiosRMReferentielFourni annexeCRA ajouterA: vierge.
	self assert: cra exigences size equals: 22.
	self assert: ((cra exigences at: 2) detail endsWith: 'a) être mis à disposition sur le marché sans vulnérabilité exploitable connue;').
	self assert: (cra exigences allSatisfy: [ :e | e referentiel == cra and: [ e detail notEmpty and: [ e respectee not ] ] ]).
	EbiosRMReferentielFourni tous do: [ :f | self assert: (EbiosRMReferentiel types includes: f type) ].
	relue := EbiosRMFormatEtude new etudeDepuis: (EbiosRMFormatEtude new texteDe: vierge).
	self assert: relue referentiels last detail equals: cra detail.
	self assert: relue referentiels last exigences last detail equals: cra exigences last detail.
	vierge journal annuler.
	self assert: vierge referentiels asArray equals: { guide }.
	vierge journal annuler.
	self assert: vierge referentiels isEmpty
]
