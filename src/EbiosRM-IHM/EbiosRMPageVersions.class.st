"
I am the page of the versions of the study (cahier des charges §3.4): their synthesis, and the start of a new version.
"
Class {
	#name : 'EbiosRMPageVersions',
	#superclass : 'EbiosRMPage',
	#instVars : [
		'synthese',
		'nouvelle'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMPageVersions class >> activite [

	^ 'versions'
]

{ #category : 'layout' }
EbiosRMPageVersions >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 8;
		  borderWidth: 3;
		  add: (self newLabel label: self titre; displayBold: [ :x | true ]; yourself) expand: false;
		  add: synthese;
		  add: (SpBoxLayout newLeftToRight add: nouvelle expand: false; yourself) expand: false;
		  yourself
]

{ #category : 'initialization' }
EbiosRMPageVersions >> initializePresenters [

	synthese := self instantiate: EbiosRMSyntheseVersions on: self etude.
	nouvelle := self newButton
		            label: 'Commencer une nouvelle version…';
		            action: [ (EbiosRMDemandeVersion on: self etude) open ];
		            yourself
]

{ #category : 'accessing' }
EbiosRMPageVersions >> synthese [

	^ synthese
]

{ #category : 'accessing' }
EbiosRMPageVersions >> titre [

	^ 'Versions de l''étude'
]

{ #category : 'exporting' }
EbiosRMPageVersions >> contenusExport [
	"The synthesis of the versions (EXI_M3_05 of J18)."

	^ { EbiosRMExportEcran tableau: synthese tableau titre: 'Synthèse des versions' }
]

{ #category : 'exporting' }
EbiosRMPageVersions >> sujetExport [

	^ self titre
]
