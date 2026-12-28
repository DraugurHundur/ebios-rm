"
I test the risk treatment plan (J50, EXI_M5_05 to EXI_M5_07): the measures of the example of the guide (v1.5, p. 77), status and progress, the measures taken from activity 3c, deletions and file.
"
Class {
	#name : 'EbiosRMPlanTraitementTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'running' }
EbiosRMPlanTraitementTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier5b
]

{ #category : 'private' }
EbiosRMPlanTraitementTest >> referencesDe: desElements [

	^ (desElements collect: [ :e | e reference ]) asArray
]

{ #category : 'tests' }
EbiosRMPlanTraitementTest >> testExempleDuGuide [

	| r1 |
	self assert: etude mesures size equals: 12.
	self assert: (EbiosRMMesure categories collect: [ :c | (etude mesures select: [ :m | m categorie = c ]) size ]) asArray equals: #( 6 4 1 1 ).
	r1 := etude risques first.
	self assert: (self referencesDe: (etude mesuresDuRisque: r1)) equals: #( 'MS1' 'MS2' 'MS7' 'MS8' 'MS11' ).
	self assert: etude mesures fourth responsables equals: { 'RSSI'. 'Équipe juridique' }.
	self assert: etude risquesSansMesure isEmpty
]

{ #category : 'tests' }
EbiosRMPlanTraitementTest >> testFichier [

	| format relue m |
	m := etude mesures first.
	etude journal executer: 'Essai' pendant: [
		m
			elements: { etude valeursMetier first. etude biensSupports first. etude partiesPrenantes first };
			echeance: (Date year: 2027 month: 6 day: 30);
			avancement: 40;
			charge: 2.5 ].
	etude reprendreMesuresEcosysteme.
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: etude).
	EbiosRMJournal sur: relue.
	self assert: relue mesures size equals: 16.
	m := relue mesures first.
	self assert: (self referencesDe: m elements) equals: (self referencesDe: etude mesures first elements).
	self assert: m echeance equals: (Date year: 2027 month: 6 day: 30).
	self assert: m avancement equals: 40.
	self assert: m charge equals: 2.5.
	self assert: relue mesures second echeance isNil.
	self assert: relue mesures third echeance equals: 18.
	self assert: relue mesures last mesureEcosysteme identicalTo: relue mesuresEcosysteme last
]

{ #category : 'tests' }
EbiosRMPlanTraitementTest >> testMesuresEcosysteme [
	"The measures of activity 3c enter the plan once, with the risks of their paths."

	| nouvelles |
	self assert: etude mesuresEcosystemeNonReprises size equals: 4.
	nouvelles := etude reprendreMesuresEcosysteme.
	self assert: (self referencesDe: nouvelles) equals: #( 'MS13' 'MS14' 'MS15' 'MS16' ).
	self assert: (self referencesDe: nouvelles first elements) equals: #( 'F2' ).
	self assert: (self referencesDe: nouvelles first risques) equals: #( 'R4' ).
	self assert: (nouvelles first commentaires beginsWith: 'Dotation de matériels').
	self assert: etude reprendreMesuresEcosysteme isEmpty.
	etude journal annuler.
	self assert: etude mesures size equals: 12.
	"Without the measure of 3c, that of the plan stays."
	etude journal retablir.
	(etude suppressionDe: { etude mesuresEcosysteme first }) executer.
	self assert: etude mesures size equals: 16.
	self assert: (etude mesures at: 13) mesureEcosysteme isNil
]

{ #category : 'tests' }
EbiosRMPlanTraitementTest >> testRetard [

	| m |
	m := EbiosRMMesure libelle: 'Essai'.
	self deny: m estEnRetard.
	m echeance: 1.
	self deny: m estEnRetard.
	m echeance: Date yesterday.
	self assert: m estEnRetard.
	m statut: 'Terminé'.
	self deny: m estEnRetard.
	m statut: 'En cours'; echeance: Date today.
	self deny: m estEnRetard
]

{ #category : 'tests' }
EbiosRMPlanTraitementTest >> testRisquesSansMesure [
	"A risk to accept as it is needs no measure; a deleted risk leaves its measures."

	| r2 |
	r2 := etude risques second.
	(etude suppressionDe: (etude mesuresDuRisque: r2)) executer.
	self assert: (self referencesDe: etude risquesSansMesure) equals: #( 'R2' ).
	r2 forcer: #strategie a: EbiosRMStrategie acceptable justification: 'Essai'.
	self assert: etude risquesSansMesure isEmpty.
	(etude suppressionDe: { etude risques first }) executer.
	self assert: etude mesures first risques isEmpty
]

{ #category : 'tests' }
EbiosRMPlanTraitementTest >> testStatutEtAvancement [
	"They never disagree."

	| m |
	m := EbiosRMMesure libelle: 'Essai'.
	self assert: { m statut. m avancement } equals: { 'À lancer'. 0 }.
	m avancement: 40.
	self assert: { m statut. m avancement } equals: { 'En cours'. 40 }.
	self assert: m texteStatut equals: 'En cours (40' , (String with: Character nbsp) , '%)'.
	m statut: 'En cours'.
	self assert: m avancement equals: 40.
	m avancement: 100.
	self assert: { m statut. m avancement } equals: { 'Terminé'. 100 }.
	m statut: 'En cours'.
	self assert: { m statut. m avancement } equals: { 'En cours'. nil }.
	m avancement: 30; avancement: nil.
	self assert: { m statut. m avancement } equals: { 'En cours'. nil }.
	m avancement: 30; statut: 'À lancer'.
	self assert: { m statut. m avancement } equals: { 'À lancer'. 0 }
]
