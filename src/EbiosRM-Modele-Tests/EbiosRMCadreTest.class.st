"
I test the frame of a study (J25, EXI_M1_01 and EXI_M1_02): participants and their RACI roles, steps of the planning, cycles; each change undone, the versions of the study, the file.
"
Class {
	#name : 'EbiosRMCadreTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'running' }
EbiosRMCadreTest >> remplir [

	| dg rssi |
	etude journal executer: 'Cadrer' pendant: [
		etude objectifs: 'Évaluer les risques du **SI de R&D**'.
		etude contraintes: '- Étude menée en 3 mois'.
		etude cycleStrategique: 36.
		etude cycleOperationnel: 12 ].
	dg := etude ajouter: (EbiosRMParticipant nom: 'Directeur général' fonction: 'Direction') dans: #participants.
	rssi := etude ajouter: (EbiosRMParticipant nom: 'RSSI' fonction: 'Sécurité') dans: #participants.
	etude journal executer: 'Rôles' pendant: [
		dg role: 1 est: 'A'.
		rssi role: 1 est: 'R'.
		rssi role: 5 est: 'R' ].
	etude ajouter: (EbiosRMEtapePlanning intitule: 'Atelier 2' date: (Date year: 2027 month: 2 day: 10) atelier: 2) dans: #planning.
	etude ajouter: (EbiosRMEtapePlanning intitule: 'Restitution' date: nil atelier: nil) dans: #planning.
	etude ajouter: (EbiosRMEtapePlanning intitule: 'Atelier 1' date: (Date year: 2027 month: 1 day: 15) atelier: 1) dans: #planning
]

{ #category : 'running' }
EbiosRMCadreTest >> setUp [

	super setUp.
	etude := EbiosRMEtude nouvelle
]

{ #category : 'tests' }
EbiosRMCadreTest >> testAnnulerUnRole [
	"The list of the roles is replaced, not changed: undo gives the old one back."

	| rssi |
	self remplir.
	rssi := etude participants second.
	etude journal executer: 'Rôle' pendant: [ rssi role: 1 est: 'C' ].
	self assert: (rssi role: 1) equals: 'C'.
	etude journal annuler.
	self assert: rssi roles equals: #( 'R' nil nil nil 'R' ).
	etude journal retablir.
	self assert: rssi roles equals: #( 'C' nil nil nil 'R' )
]

{ #category : 'tests' }
EbiosRMCadreTest >> testFichier [

	| format relue |
	self remplir.
	format := EbiosRMFormatEtude new.
	relue := format etudeDepuis: (format texteDe: etude).
	self assert: relue objectifs equals: 'Évaluer les risques du **SI de R&D**'.
	self assert: relue contraintes equals: '- Étude menée en 3 mois'.
	self assert: relue cycleStrategique equals: 36.
	self assert: relue cycleOperationnel equals: 12.
	self assert: (relue participants collect: [ :each | each nom ]) asArray equals: #( 'Directeur général' 'RSSI' ).
	self assert: relue participants second roles equals: #( 'R' nil nil nil 'R' ).
	self assert: (relue planningParDate collect: [ :each | each intitule ]) asArray equals: #( 'Atelier 1' 'Atelier 2' 'Restitution' ).
	self assert: relue planning first date equals: (Date year: 2027 month: 2 day: 10).
	self assert: relue planning first atelier equals: 2
]

{ #category : 'tests' }
EbiosRMCadreTest >> testPlanningParDate [

	self remplir.
	self assert: (etude planning collect: [ :each | each intitule ]) asArray equals: #( 'Atelier 2' 'Restitution' 'Atelier 1' ).
	self assert: (etude planningParDate collect: [ :each | each intitule ]) asArray equals: #( 'Atelier 1' 'Atelier 2' 'Restitution' )
]

{ #category : 'tests' }
EbiosRMCadreTest >> testSuppressionEtVersions [
	"Adding, changing and removing participants and steps count as changes of activity 1a (§3.4)."

	| activites |
	self remplir.
	activites := etude activitesModifiees.
	self assert: activites size equals: 1.
	self assert: (activites first beginsWith: '1a:').
	(etude suppressionDe: { etude participants first. etude planning last }) executer.
	self assert: (etude participants collect: [ :each | each nom ]) asArray equals: #( 'RSSI' ).
	self assert: etude planning size equals: 2.
	etude journal annuler.
	self assert: etude participants size equals: 2.
	self assert: etude planning size equals: 3
]
