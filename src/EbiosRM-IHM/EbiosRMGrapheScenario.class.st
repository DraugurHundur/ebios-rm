"
I build the graph of a strategic scenario (EXI_M3_23, J38), as the figures of the guide (v1.5, p. 50-51) show it, with the attack graph of J08 (EbiosRMGrapheAttaque): the risk origin on the left; two bands, « Écosystème » for the intermediate events (on a stakeholder) and « Objet de l'étude » for the feared events (on a business asset); the target objective on the right. Each attack path is one way from the source to the objective, numbered in the legend as the paths of the scenario.

	(EbiosRMGrapheScenario scenario: unScenario) graphe
"
Class {
	#name : 'EbiosRMGrapheScenario',
	#superclass : 'Object',
	#instVars : [
		'scenario'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMGrapheScenario class >> scenario: unScenario [

	^ self new
		  setScenario: unScenario;
		  yourself
]

{ #category : 'building' }
EbiosRMGrapheScenario >> graphe [
	"Answer the graph (EbiosRMGrapheAttaque); a path without events is not drawn."

	| graphe source objectif couple |
	couple := scenario couple.
	graphe := EbiosRMGrapheAttaque
		          titre: scenario reference , ' ' , (scenario libelle ifNil: [ '' ])
		          phases: #( 'Écosystème' 'Objet de l''étude' ).
	graphe nomModes: 'Chemin d''attaque'.
	source := graphe ajouter: (EbiosRMNoeudAttaque source: (couple
				            ifNil: [ 'Source de risque' ]
				            ifNotNil: [ EbiosRMPageSources texteDeSource: couple source ])).
	objectif := graphe ajouter: ((EbiosRMNoeudAttaque objectif: (couple
				              ifNil: [ 'Objectif visé' ]
				              ifNotNil: [ couple reference , ' ' , (couple libelle ifNil: [ '' ]) ]))
			             objet: scenario;
			             yourself).
	scenario chemins do: [ :chemin |
		chemin evenements ifNotEmpty: [
			| precedent |
			precedent := source.
			chemin evenements do: [ :e |
				| noeud |
				noeud := graphe ajouter: ((EbiosRMNoeudAttaque action: (self libelleDe: e) phase: (e estRedoute ifTrue: [ 2 ] ifFalse: [ 1 ]))
						          objet: e;
						          yourself).
				graphe relier: precedent a: noeud.
				precedent := noeud ].
			graphe relier: precedent a: objectif ] ].
	^ graphe
]

{ #category : 'private' }
EbiosRMGrapheScenario >> libelleDe: unEvenement [
	"« Canal d'exfiltration sur le SI du laboratoire (P3) », « Vol des informations de R&D (ER3, VM1) »."

	| lien |
	lien := unEvenement partiePrenante
		        ifNotNil: [ :p | p reference ]
		        ifNil: [
			        unEvenement evenementRedoute ifNotNil: [ :er |
				        er reference , (er valeurMetier ifNil: [ '' ] ifNotNil: [ :v | ', ' , v reference ]) ] ].
	^ (unEvenement libelle ifNil: [ '' ]) , (lien ifNil: [ '' ] ifNotNil: [ ' (' , lien , ')' ])
]

{ #category : 'initialization' }
EbiosRMGrapheScenario >> setScenario: unScenario [

	scenario := unScenario
]
