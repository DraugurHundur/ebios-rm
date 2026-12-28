"
I test the strategic scenarios (J37, EXI_M3_18, EXI_M3_19): the example of the guide (v1.5, p. 50-52), the attack paths moved between scenarios, the events, the gaps with the links set a priori in activity 2c.
"
Class {
	#name : 'EbiosRMScenariosStrategiquesTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'running' }
EbiosRMScenariosStrategiquesTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier3b
]

{ #category : 'tests' }
EbiosRMScenariosStrategiquesTest >> testDeplacerUnChemin [

	| ss1 ss2 ca3 |
	ss1 := etude scenariosStrategiques first.
	ss2 := etude scenariosStrategiques second.
	ca3 := ss1 chemins third.
	etude deplacer: ca3 vers: ss2.
	self assert: (ss1 chemins collect: [ :c | c reference ]) asArray equals: #( 'CA1' 'CA2' ).
	self assert: (ss2 chemins collect: [ :c | c reference ]) asArray equals: #( 'CA4' 'CA5' 'CA3' ).
	self assert: (etude scenarioDe: ca3) identicalTo: ss2.
	self assert: ca3 suite equals: 'F3 → ER3'.
	self assert: etude journal libelleAnnuler equals: 'Déplacer le chemin d''attaque vers SS2'.
	etude journal annuler.
	self assert: (ss1 chemins collect: [ :c | c reference ]) asArray equals: #( 'CA1' 'CA2' 'CA3' ).
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMScenariosStrategiquesTest >> testEcarts [
	"The couple SR2 / OV2 was linked a priori to ER3 and ER5 (activity 2c): its scenario reaches ER3 only. A path of the scenario of SR1 / OV1 reaching ER4 is not linked a priori."

	| ecarts |
	ecarts := etude ecartsRapprochement.
	self assert: (ecarts first collect: [ :a | a key designationCourte , ' ' , a value reference ]) asArray equals: #( 'SR2 / OV2 ER5' ).
	self assert: ecarts second isEmpty.
	etude journal executer: 'ER4' pendant: [ etude scenariosStrategiques second chemins first evenements last evenementRedoute: (etude evenementsRedoutes at: 4) ].
	ecarts := etude ecartsRapprochement.
	self assert: (ecarts first collect: [ :a | a key designationCourte , ' ' , a value reference ]) asArray equals: #( 'SR2 / OV2 ER5' ).
	self assert: (ecarts second collect: [ :a | a key designationCourte , ' ' , a value reference ]) asArray equals: #( 'SR1 / OV1 ER4' )
]

{ #category : 'tests' }
EbiosRMScenariosStrategiquesTest >> testEvenements [
	"An event is on a stakeholder or on a feared event, not both; the order of the sequence can change."

	| chemin ev |
	chemin := etude scenariosStrategiques second chemins first.
	ev := chemin evenements first.
	self assert: ev nature equals: 'Intermédiaire'.
	etude journal executer: 'Redouté' pendant: [ ev evenementRedoute: etude evenementsRedoutes last ].
	self assert: ev nature equals: 'Redouté'.
	self assert: ev partiePrenante isNil.
	self assert: ev valeurMetier reference equals: 'VM3'.
	etude journal annuler.
	self assert: ev partiePrenante reference equals: 'F2'.
	self assert: (chemin deplacer: ev de: 1).
	self assert: chemin suite equals: 'ER6 → F2'.
	self deny: (chemin deplacer: ev de: 1).
	etude journal annuler.
	self assert: chemin suite equals: 'F2 → ER6'
]

{ #category : 'tests' }
EbiosRMScenariosStrategiquesTest >> testExempleDuGuide [

	| ss1 ss2 |
	ss1 := etude scenariosStrategiques first.
	ss2 := etude scenariosStrategiques second.
	self assert: ss1 reference equals: 'SS1'.
	self assert: ss1 couple designationCourte equals: 'SR2 / OV2'.
	self assert: (ss1 chemins collect: [ :c | c suite ]) asArray equals: #( 'ER3' 'P3 → ER3' 'F3 → ER3' ).
	self assert: (ss1 partiesPrenantes collect: [ :p | p reference ]) asArray equals: #( 'P3' 'F3' ).
	self assert: (ss1 evenementsRedoutes collect: [ :e | e reference ]) asArray equals: #( 'ER3' ).
	self assert: ss2 couple designationCourte equals: 'SR1 / OV1'.
	self assert: (ss2 chemins collect: [ :c | c reference , ' ' , c suite ]) asArray equals: #( 'CA4 F2 → ER6' 'CA5 ER6' ).
	self assert: (etude evenementsStrategiques collect: [ :e | e reference ]) asArray equals: ((1 to: 8) collect: [ :i | 'EV' , i printString ])
]

{ #category : 'tests' }
EbiosRMScenariosStrategiquesTest >> testFichier [

	| relue |
	relue := EbiosRMFormatEtude new etudeDepuis: (EbiosRMFormatEtude new texteDe: etude).
	self assert: (relue cheminsAttaque collect: [ :c | c reference , ' ' , c suite ]) asArray equals: (etude cheminsAttaque collect: [ :c | c reference , ' ' , c suite ]) asArray.
	self assert: relue scenariosStrategiques first couple identicalTo: relue couples second.
	self assert: relue evenementsStrategiques second partiePrenante identicalTo: (relue partiesPrenantes detect: [ :p | p reference = 'P3' ])
]

{ #category : 'tests' }
EbiosRMScenariosStrategiquesTest >> testSuppressions [
	"A deleted stakeholder or feared event leaves the event without link; a deleted couple leaves the scenario without couple; a deleted scenario takes its paths and events with it."

	| f3 ev |
	f3 := etude partiesPrenantes detect: [ :p | p reference = 'F3' ].
	ev := etude scenariosStrategiques first chemins third evenements first.
	(etude suppressionDe: { f3 }) executer.
	self assert: ev partiePrenante isNil.
	self assert: etude scenariosStrategiques first chemins third suite equals: 'Canal d''exfiltration passant par le prestataire informatique → ER3'.
	etude journal annuler.
	(etude suppressionDe: { etude couples second }) executer.
	self assert: etude scenariosStrategiques first couple isNil.
	etude journal annuler.
	(etude suppressionDe: { etude scenariosStrategiques first }) executer.
	self assert: etude cheminsAttaque size equals: 2.
	self assert: etude evenementsStrategiques size equals: 3.
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMScenariosStrategiquesTest >> testGravite [
	"J38: the severity of the guide (p. 52): SS1 G3 Grave, SS2 G4 Critique, from the feared events of their paths (EXI_M3_21); forced with a justification (EXI_M3_22)."

	| ss1 ss2 |
	ss1 := etude scenariosStrategiques first.
	ss2 := etude scenariosStrategiques second.
	self assert: ss1 gravite texte equals: 'G3'.
	self assert: ss1 gravite libelle equals: 'Grave'.
	self assert: ss2 gravite texte equals: 'G4'.
	ss1 forcer: #gravite a: ((etude echelleDe: 'gravite') niveau: 4) justification: 'Données de santé'.
	self assert: ss1 gravite texte equals: 'G4'.
	self assert: (ss1 evaluation: #gravite) estForcee.
	self assert: (ss1 evaluation: #gravite) calculee texte equals: 'G3'.
	self assert: etude journal libelleAnnuler equals: 'Forcer la gravité'.
	etude journal annuler.
	self assert: ss1 gravite texte equals: 'G3'.
	"From the feared events of the paths, not from the grid of activity 2c: ER5, presumed for SR2 / OV2, is reached by no path."
	self deny: (ss1 evenementsRedoutes includes: (etude evenementsRedoutes at: 5))
]

{ #category : 'tests' }
EbiosRMScenariosStrategiquesTest >> testCheminMoinsGrave [
	"The case of the guide of the Club EBIOS: a path that reaches only a less severe feared event than its scenario."

	| ss2 ca5 er |
	ss2 := etude scenariosStrategiques second.
	ca5 := ss2 chemins second.
	self assert: ss2 cheminsMoinsGraves isEmpty.
	er := etude evenementsRedoutes detect: [ :e | e reference = 'ER4' ].
	self assert: er gravite texte equals: 'G2'.
	etude journal executer: 'ER4' pendant: [ ca5 evenements last evenementRedoute: er ].
	self assert: ss2 cheminsMoinsGraves asArray equals: { ca5 }.
	self assert: (ss2 graviteDe: ca5) texte equals: 'G2'.
	self assert: ss2 gravite texte equals: 'G4'
]

{ #category : 'tests' }
EbiosRMScenariosStrategiquesTest >> testVraisemblanceSansAtelier4 [
	"EXI_M3_16: the relevance of the couple, rank for rank on the likelihood scale; the user may reassess it."

	| ss1 ss2 |
	ss1 := etude scenariosStrategiques first.
	ss2 := etude scenariosStrategiques second.
	self assert: ss1 couple pertinence equals: 'Élevée'.
	self assert: ss1 vraisemblance texte equals: 'V3'.
	self assert: ss2 couple pertinence equals: 'Moyenne'.
	self assert: ss2 vraisemblance texte equals: 'V2'.
	ss2 forcer: #vraisemblance a: ((etude echelleDe: 'vraisemblance') niveau: 4) justification: 'Campagne annoncée'.
	self assert: ss2 vraisemblance texte equals: 'V4'.
	etude journal executer: 'Pertinence' pendant: [ ss1 couple choisirPertinence: 'Faible' ].
	self assert: ss1 vraisemblance texte equals: 'V1'.
	etude journal executer: 'Sans couple' pendant: [ ss1 couple: nil ].
	self assert: ss1 vraisemblance isNil
]

