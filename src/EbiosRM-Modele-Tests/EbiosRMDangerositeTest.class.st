"
I test the dangerousness of the stakeholders (J35, EXI_M3_06 to EXI_M3_12): the criteria and metrics of the fiche méthode n° 5, the formula and its weights, the forced value, the zones, the file.
"
Class {
	#name : 'EbiosRMDangerositeTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'tests' }
EbiosRMDangerositeTest >> testCriteresParDefaut [

	| etude |
	etude := EbiosRMEtude nouvelle.
	self assert: (etude criteresDangerosite collect: [ :c | c nom ]) asArray equals: #( 'Dépendance' 'Pénétration' 'Maturité cyber' 'Confiance' ).
	self assert: (etude criteresDangerosite collect: [ :c | c estExposition ]) asArray equals: #( true true false false ).
	self assert: (etude criteresDangerosite allSatisfy: [ :c | c niveaux size = 4 and: [ c poids = 1 ] ]).
	self assert: ((etude critereDangerosite: 'penetration') niveau: 4) description equals:
		'Administre le cœur du système d''information (annuaire, réseau, sauvegardes), ou entre dans les salles qui l''abritent.'.
	self assert: etude seuilsDangerosite equals: #( 2.5 0.9 0.2 )
]

{ #category : 'tests' }
EbiosRMDangerositeTest >> testExempleDuGuide [
	"The threat levels of the fiche méthode n° 5, rounded as the fiche does, and the zones of the guide (p. 47 of v1.5)."

	| etude |
	etude := EbiosRMExempleBiotech atelier3a.
	etude partiesPrenantes with: EbiosRMExempleBiotech notationDuGuide do: [ :p :ligne |
		| valeur |
		valeur := etude dangerositeDe: p.
		self assert: ((valeur roundTo: 0.01) closeTo: ((ligne at: 7) roundTo: 0.01)) | ((valeur roundTo: 0.1) closeTo: (ligne at: 7)) ].
	self assert: ((etude partiesPrenantes collect: [ :p | etude zoneDe: (etude dangerositeDe: p) ]) asArray) equals: #( 'Veille' 'Hors périmètre' 'Veille' 'Contrôle' 'Veille' 'Contrôle' 'Contrôle' 'Contrôle' 'Danger' )
]

{ #category : 'tests' }
EbiosRMDangerositeTest >> testFichier [

	| etude relue f3 |
	etude := EbiosRMExempleBiotech atelier3a.
	f3 := etude partiesPrenantes last.
	etude journal executer: 'Forcer' pendant: [
		f3 dangerositeForcee: 2.4.
		f3 justification: 'Accès aux annuaires'.
		(etude critereDangerosite: 'confiance') poids: 0.5.
		etude seuilsDangerosite: #( 3 1 0.25 ) ].
	relue := EbiosRMFormatEtude new etudeDepuis: (EbiosRMFormatEtude new texteDe: etude).
	self assert: (relue dangerositeDe: relue partiesPrenantes last) equals: 2.4.
	self assert: relue partiesPrenantes last justification equals: 'Accès aux annuaires'.
	self assert: (relue critereDangerosite: 'confiance') poids equals: 0.5.
	self assert: relue seuilsDangerosite equals: #( 3 1 0.25 ).
	self assert: (relue partiesPrenantes first niveauPour: (relue critereDangerosite: 'confiance')) identicalTo: ((relue critereDangerosite: 'confiance') niveau: 3)
]

{ #category : 'tests' }
EbiosRMDangerositeTest >> testForcer [

	| etude p |
	etude := EbiosRMExempleBiotech atelier3a.
	p := etude partiesPrenantes first.
	etude journal executer: 'Forcer' pendant: [ p dangerositeForcee: 2 ].
	self assert: (etude dangerositeDe: p) equals: 2.
	self assert: (etude zoneDe: 2) equals: 'Contrôle'.
	etude journal annuler.
	self assert: (etude dangerositeDe: p) equals: 1 / 3
]

{ #category : 'tests' }
EbiosRMDangerositeTest >> testPoids [
	"The fiche allows to weight a criterion, or to take trust out of the formula."

	| etude f3 |
	etude := EbiosRMExempleBiotech atelier3a.
	f3 := etude partiesPrenantes last.
	etude journal executer: 'Poids' pendant: [ (etude critereDangerosite: 'confiance') poids: 0 ].
	self assert: (etude dangerositeDe: f3) equals: 6.
	etude journal executer: 'Poids' pendant: [ (etude critereDangerosite: 'maturite') poids: 2 ].
	self assert: (etude dangerositeDe: f3) equals: 3.
	"A criterion without level: no dangerousness."
	etude journal executer: 'Effacer' pendant: [ f3 maturite: nil ].
	self assert: (etude dangerositeDe: f3) isNil.
	self assert: (etude zoneDe: nil) isNil
]

{ #category : 'tests' }
EbiosRMDangerositeTest >> testRetirerUnNiveau [
	"A level of a criterion in use is moved to another one, as for any scale."

	| etude critere retrait |
	etude := EbiosRMExempleBiotech atelier3a.
	critere := etude critereDangerosite: 'dependance'.
	retrait := etude retraitDe: (critere niveau: 4).
	self assert: retrait estUtilise.
	retrait executerEnReportantSur: (critere niveau: 3).
	self assert: (etude partiesPrenantes collect: [ :p | p dependance valeur ]) asArray equals: #( 1 1 1 2 2 3 3 3 3 ).
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMDangerositeTest >> testZones [

	| etude |
	etude := EbiosRMEtude nouvelle.
	self assert: (#( 3 2.5 2 0.9 0.5 0.2 0.1 ) collect: [ :v | etude zoneDe: v ]) equals: #( 'Danger' 'Danger' 'Contrôle' 'Contrôle' 'Veille' 'Veille' 'Hors périmètre' )
]

{ #category : 'tests' }
EbiosRMDangerositeTest >> testCritiques [
	"J36: the guide retains F3, P3 and F2 (p. 48), not P1 and F1 though in the control zone; the fiche advises the zones of danger and control."

	| etude nouvelles |
	etude := EbiosRMExempleBiotech atelier3a.
	self assert: (etude partiesPrenantesCritiques collect: [ :p | p reference ]) asArray equals: #( 'P3' 'F2' 'F3' ).
	etude journal executer: 'Retenir' pendant: [ nouvelles := etude retenirPartiesPrenantesDangereuses ].
	self assert: (nouvelles collect: [ :p | p reference ]) asArray equals: #( 'P1' 'F1' ).
	etude journal annuler.
	etude journal executer: 'Basculer' pendant: [ etude partiesPrenantes last basculerCritique ].
	self deny: etude partiesPrenantes last estCritique.
	self assert: etude partiesPrenantes last critique isNil.
	self assert: ((EbiosRMFormatEtude new etudeDepuis: (EbiosRMFormatEtude new texteDe: etude)) partiesPrenantesCritiques collect: [ :p | p reference ]) asArray
		equals: #( 'P3' 'F2' )
]

