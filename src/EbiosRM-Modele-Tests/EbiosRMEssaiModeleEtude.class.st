"
I am a study with a few lists, to test the common model before the workshops exist.
"
Class {
	#name : 'EbiosRMEssaiModeleEtude',
	#superclass : 'EbiosRMEtude',
	#instVars : [
		'#valeurs => EbiosRMAttribut',
		'#evenements => EbiosRMAttribut',
		'#sources => EbiosRMAttribut',
		'#couplesEssai => EbiosRMAttribut',
		'#scenarios => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'model' }
EbiosRMEssaiModeleEtude class >> composants [

	^ super composants , #( #valeurs #evenements #sources #couplesEssai #scenarios )
]

{ #category : 'accessing' }
EbiosRMEssaiModeleEtude >> valeurs [

	^ valeurs
]

{ #category : 'accessing' }
EbiosRMEssaiModeleEtude >> valeurs: aValue [

	valeurs := aValue
]

{ #category : 'accessing' }
EbiosRMEssaiModeleEtude >> evenements [

	^ evenements
]

{ #category : 'accessing' }
EbiosRMEssaiModeleEtude >> evenements: aValue [

	evenements := aValue
]

{ #category : 'accessing' }
EbiosRMEssaiModeleEtude >> sources [

	^ sources
]

{ #category : 'accessing' }
EbiosRMEssaiModeleEtude >> sources: aValue [

	sources := aValue
]

{ #category : 'accessing' }
EbiosRMEssaiModeleEtude >> couplesEssai [

	^ couplesEssai
]

{ #category : 'accessing' }
EbiosRMEssaiModeleEtude >> couplesEssai: aValue [

	couplesEssai := aValue
]

{ #category : 'examples' }
EbiosRMEssaiModeleEtude class >> exempleVersions [
	"A study at version 2.0, after two updates: for the captures of the screens of J18."

	| etude vm er |
	etude := self nouvelle.
	etude journal executer: 'Nommer' pendant: [
		etude nom: 'Biotech'.
		etude mention: 'Diffusion restreinte' ].
	vm := etude ajouter: (EbiosRMEssaiValeurMetier libelle: 'Recherche') dans: #valeurs.
	er := etude ajouter: (EbiosRMEssaiEvenementRedoute libelle: 'Fuite des travaux') dans: #evenements.
	etude commencerMiseAJour: 'operationnel' modifications: 'Nouvelle source de risque : un concurrent' ateliers: #( 2 ).
	etude ajouter: (EbiosRMEssaiSourceRisque libelle: 'Concurrent') dans: #sources.
	etude journal executer: 'Renommer' pendant: [ vm libelle: 'Recherche et développement' ].
	etude commencerMiseAJour: 'strategique' modifications: 'Revue annuelle du périmètre' ateliers: #( 1 2 3 4 5 ).
	(etude suppressionDe: { er }) executer.
	^ etude
]

{ #category : 'accessing' }
EbiosRMEssaiModeleEtude >> scenarios [

	^ scenarios
]

{ #category : 'initialization' }
EbiosRMEssaiModeleEtude >> setBaseActions: uneBase [
	"The model of the trials has no knowledge base of elementary actions (J41): its random actions draw among few objects."
]
