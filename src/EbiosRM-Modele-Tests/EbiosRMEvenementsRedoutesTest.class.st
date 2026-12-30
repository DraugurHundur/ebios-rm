"
I test the feared events of a study (J27, EXI_M1_09 to EXI_M1_15): their business asset, impacts, severity and justification.
"
Class {
	#name : 'EbiosRMEvenementsRedoutesTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude',
		'recherche',
		'tracabilite',
		'fuite',
		'alteration',
		'panne'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'running' }
EbiosRMEvenementsRedoutesTest >> setUp [
	"Part of the example of the guide (p. 27), and an event linked to no business asset (EXI_M1_15)."

	super setUp.
	etude := EbiosRMEtude nouvelle.
	recherche := etude ajouter: (EbiosRMValeurMetier libelle: 'R&D' nature: 'Processus') dans: #valeursMetier.
	tracabilite := etude ajouter: (EbiosRMValeurMetier libelle: 'Traçabilité et contrôle' nature: 'Information') dans: #valeursMetier.
	alteration := etude
		              ajouter: (EbiosRMEvenementRedoute
				               libelle: 'Altération des résultats des contrôles qualité aboutissant à une non-conformité sanitaire'
				               valeurMetier: tracabilite)
		              dans: #evenementsRedoutes.
	panne := etude ajouter: (EbiosRMEvenementRedoute libelle: 'Inondation de la salle des serveurs' valeurMetier: nil) dans: #evenementsRedoutes.
	fuite := etude
		         ajouter: (EbiosRMEvenementRedoute libelle: 'Fuite des informations d''études et recherches de l''entreprise' valeurMetier: recherche)
		         dans: #evenementsRedoutes.
	etude journal executer: 'Évaluer' pendant: [
		fuite
			impacts: #( 'Impacts sur la gouvernance de l''organisme' 'Impacts financiers' );
			gravite: (self gravite: 3);
			justification: 'Perte d''avance sur la concurrence'.
		alteration
			impacts: #( 'Impacts sur la sécurité ou la santé des personnes' 'Impacts juridiques' );
			gravite: (self gravite: 4) ]
]

{ #category : 'private' }
EbiosRMEvenementsRedoutesTest >> gravite: unRang [

	^ (etude echelleDe: 'gravite') niveau: unRang
]

{ #category : 'tests' }
EbiosRMEvenementsRedoutesTest >> testFichier [
	"The events, their links to the business asset and to the level are written, then read back."

	| format relue e |
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: etude).
	e := relue evenementsRedoutes detect: [ :each | each reference = fuite reference ].
	self assert: e valeurMetier identicalTo: relue valeursMetier first.
	self assert: e impacts asArray equals: #( 'Impacts sur la gouvernance de l''organisme' 'Impacts financiers' ).
	self assert: e gravite identicalTo: ((relue echelleDe: 'gravite') niveau: 3).
	self assert: e justification equals: 'Perte d''avance sur la concurrence'.
	self assert: (relue evenementsRedoutes detect: [ :each | each reference = panne reference ]) valeurMetier isNil
]

{ #category : 'tests' }
EbiosRMEvenementsRedoutesTest >> testOrdreDuTableau [
	"By business asset, as in the table of the guide, then the events linked to none."

	self assert: etude evenementsParValeurMetier equals: { fuite. alteration. panne }.
	self assert: (etude evenementsDe: nil) asArray equals: { panne }.
	self assert: (fuite reference , alteration reference , panne reference) equals: 'ER3ER1ER2'
]

{ #category : 'tests' }
EbiosRMEvenementsRedoutesTest >> testRegleDesImpacts [

	| regle |
	regle := EbiosRMRegleSaisie listeParmi: EbiosRMEvenementRedoute typesImpacts.
	self assert: (regle analyser: 'financ ; IMAGE; Impacts environnementaux') equals: #( 'Impacts financiers' 'Impacts sur l''image et la confiance' 'Impacts environnementaux' ).
	self assert: (regle analyser: 'impacts') equals: #( 'impacts' ).
	self assert: (regle analyser: 'juridiques; Juridiques') equals: #( 'Impacts juridiques' ).
	self assert: (regle analyser: '') equals: #(  ).
	self assert: (regle texteDe: #( 'Impacts financiers' 'Impacts juridiques' )) equals: 'Impacts financiers; Impacts juridiques'
]

{ #category : 'tests' }
EbiosRMEvenementsRedoutesTest >> testRegleDuNiveau [

	| regle |
	regle := EbiosRMRegleSaisie niveauParmi: [ (etude echelleDe: 'gravite') niveaux ].
	self assert: (regle analyser: '3') identicalTo: (self gravite: 3).
	self assert: (regle analyser: 'g4') identicalTo: (self gravite: 4).
	self assert: (regle analyser: 'grave') identicalTo: (self gravite: 3).
	self assert: (regle analyser: (self gravite: 3) titre) identicalTo: (self gravite: 3).
	self assert: (regle analyser: 'G1 Mineure') identicalTo: (self gravite: 1).
	self should: [ regle analyser: 'G1 – Grave' ] raise: EbiosRMSaisieInvalide.
	self assert: (regle analyser: 'crit') identicalTo: (self gravite: 4).
	self assert: (regle analyser: '') isNil.
	self assert: (regle texteDe: (self gravite: 2)) equals: 'G2'.
	self assert: (regle erreurDe: '7') equals: 'Niveau attendu parmi : G1 Mineure, G2 Significative, G3 Grave, G4 Critique.'
]

{ #category : 'tests' }
EbiosRMEvenementsRedoutesTest >> testRegleDUneReference [

	| regle |
	regle := EbiosRMRegleSaisie reference: [ etude valeursMetier ] modele: 'VM1'.
	self assert: (regle analyser: 'vm2') identicalTo: tracabilite.
	self assert: (regle analyser: (regle texteDe: recherche)) identicalTo: recherche.
	self assert: (regle texteDe: recherche) equals: 'VM1 R&D'.
	self assert: (regle analyser: ' ') isNil.
	self assert: (regle erreurDe: 'VM5') equals: 'Référence inconnue : VM5. Références possibles : VM1, VM2.'
]

{ #category : 'tests' }
EbiosRMEvenementsRedoutesTest >> testRetraitDUnNiveauUtilise [
	"A level of the severity scale used by an event is found by the deletion of J22: the event loses its severity, without a broken link."

	| retrait |
	retrait := etude retraitDe: (self gravite: 4).
	self assert: retrait estUtilise.
	retrait executer.
	self assert: alteration gravite isNil.
	self assert: (etude evenementsRedoutes includes: alteration).
	etude journal annuler.
	self assert: alteration gravite texte equals: 'G4'
]

{ #category : 'tests' }
EbiosRMEvenementsRedoutesTest >> testSuppressionDeLaValeurMetier [
	"An event is deleted with its business asset; the deletion asks first and is undone in one step."

	| suppression |
	suppression := etude suppressionDe: { recherche }.
	self assert: suppression avertissement notNil.
	suppression executer.
	self assert: etude evenementsRedoutes asArray equals: { alteration. panne }.
	etude journal annuler.
	self assert: (etude evenementsRedoutes includes: fuite).
	self assert: fuite valeurMetier identicalTo: recherche
]

{ #category : 'tests' }
EbiosRMEvenementsRedoutesTest >> testVersions [
	"The events count in activity 1c for the summary of the versions."

	self assert: EbiosRMEvenementRedoute activite equals: '1c'.
	self assert: fuite class nomType equals: 'événement redouté'
]

{ #category : 'tests' }
EbiosRMEvenementsRedoutesTest >> testNonRetenu [
	"J74: an event left out stays in the list, says why, and does not count any more; what used it is named."

	| e er scenario chemin couple risque coherence |
	e := EbiosRMExempleBiotech atelier3b.
	scenario := e scenariosStrategiques first.
	chemin := scenario chemins first.
	er := chemin evenementsRedoutes first.
	couple := e couples detect: [ :c | c evenements identityIncludes: er ].
	risque := e ajouter: (EbiosRMRisque evenement: er) dans: #risques.
	self assert: scenario gravite notNil.
	self deny: risque graviteSaisie.
	self assert: (EbiosRMCoherenceEtude de: e) evenementsRedoutes isEmpty.
	e executer: 'Écarter' pendant: [ er basculerRetenu ].
	self deny: er retenu.
	self assert: (e evenementsRedoutes identityIncludes: er).
	self deny: (e evenementsRetenus identityIncludes: er).
	self deny: (e evenementsNonCouverts identityIncludes: er).
	self deny: (e evenementsSansCouple identityIncludes: er).
	self assert: (scenario evenementsRedoutes identityIncludes: er).
	self deny: (scenario evenementsRetenus identityIncludes: er).
	self assert: risque graviteSaisie.
	self assert: risque gravite isNil.
	self assert: risque impacts isEmpty.
	coherence := (EbiosRMCoherenceEtude de: e) evenementsRedoutes.
	self assert: coherence size equals: 2.
	self assert: coherence first equals: er reference , ' : non retenu, sans motif.'.
	{ couple designationCourte , ' (2c)'. chemin reference , ' (3b)'. risque reference , ' (5a)' } do: [ :texte |
		self assert: (coherence second includesSubstring: texte) ].
	self assert: ((EbiosRMCoherenceEtude de: e) scenarios anySatisfy: [ :l | l includesSubstring: er reference , ' n''est pas retenu en 1c' ]).
	e executer: 'Motif' pendant: [ er motifNonRetenu: 'Déjà traité par une autre étude' ].
	self assert: (EbiosRMCoherenceEtude de: e) evenementsRedoutes size equals: 1.
	e executer: 'Retenir' pendant: [ er basculerRetenu ].
	self assert: er motifNonRetenu equals: ''.
	self assert: risque gravite identicalTo: er gravite.
	e journal annuler.
	self assert: er motifNonRetenu equals: 'Déjà traité par une autre étude'
]

{ #category : 'tests' }
EbiosRMEvenementsRedoutesTest >> testNonRetenuDansLeFichier [

	| format relue e |
	etude executer: 'Écarter' pendant: [
		panne
			retenu: false;
			motifNonRetenu: 'Hors périmètre' ].
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: etude).
	e := relue evenementsRedoutes detect: [ :each | each reference = panne reference ].
	self deny: e retenu.
	self assert: e motifNonRetenu equals: 'Hors périmètre'.
	self assert: relue evenementsRetenus size equals: 2
]

{ #category : 'tests' }
EbiosRMEvenementsRedoutesTest >> testValeurMetierSansEvenementRetenu [
	"A business asset whose events are all left out is not a blind spot: the study says why."

	self assert: (etude valeursMetierNonCouvertes includes: recherche).
	etude executer: 'Écarter' pendant: [ fuite retenu: false ].
	self deny: (etude valeursMetierNonCouvertes includes: recherche).
	self assert: (etude valeursMetierNonCouvertes includes: tracabilite)
]
