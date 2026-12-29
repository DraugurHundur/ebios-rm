"
I describe the packages of the EBIOS RM application and their dependencies.

Groups:
- Application : what is delivered to users
- Tests : unit tests
- Prototypes : throwaway code of phase 1, delivered only in the trial packages of phase 1 (W1), never to users

EbiosRM-Correctifs holds workarounds for upstream bugs, each one to be removed when the fixed version is adopted.
EbiosRM-Deploiement closes a copy of the image into an application (outils/paquet.sh); loaded in the development image, it closes nothing.
"
Class {
	#name : 'BaselineOfEbiosRM',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfEbiosRM',
	#package : 'BaselineOfEbiosRM'
}

{ #category : 'baselines' }
BaselineOfEbiosRM >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec
			package: 'EbiosRM-Socle';
			package: 'EbiosRM-Socle-Tests' with: [ spec requires: #( 'EbiosRM-Socle' ) ];
			package: 'EbiosRM-Modele' with: [ spec requires: #( 'EbiosRM-Socle' ) ];
			package: 'EbiosRM-Modele-Tests' with: [ spec requires: #( 'EbiosRM-Modele' ) ];
			package: 'EbiosRM-Correctifs';
			package: 'EbiosRM-Correctifs-Tests' with: [ spec requires: #( 'EbiosRM-Correctifs' ) ];
			package: 'EbiosRM-IHM' with: [ spec requires: #( 'EbiosRM-Socle' 'EbiosRM-Modele' 'EbiosRM-Correctifs' 'EbiosRM-Cartographies' ) ];
			package: 'EbiosRM-IHM-Tests' with: [ spec requires: #( 'EbiosRM-IHM' 'EbiosRM-Socle-Tests' 'EbiosRM-Modele-Tests' ) ];
			package: 'EbiosRM-Robustesse-Tests' with: [ spec requires: #( 'EbiosRM-IHM-Tests' ) ];
			package: 'EbiosRM-Deploiement' with: [ spec requires: #( 'EbiosRM-IHM' ) ];
			package: 'EbiosRM-Deploiement-Tests' with: [ spec requires: #( 'EbiosRM-Deploiement' ) ];
			package: 'EbiosRM-Cartographies';
			package: 'EbiosRM-Cartographies-Tests' with: [ spec requires: #( 'EbiosRM-Cartographies' ) ];
			package: 'EbiosRM-Prototypes' with: [ spec requires: #( 'EbiosRM-IHM' 'EbiosRM-Socle-Tests' 'EbiosRM-Modele-Tests' 'EbiosRM-Cartographies-Tests' ) ];
			package: 'EbiosRM-Prototypes-Tests' with: [ spec requires: #( 'EbiosRM-Prototypes' ) ].
		spec
			group: 'Application' with: #( 'EbiosRM-Socle' 'EbiosRM-Modele' 'EbiosRM-Correctifs' 'EbiosRM-IHM' 'EbiosRM-Cartographies' 'EbiosRM-Deploiement' );
			group: 'Tests' with: #( 'EbiosRM-Socle-Tests' 'EbiosRM-Modele-Tests' 'EbiosRM-Correctifs-Tests' 'EbiosRM-IHM-Tests' 'EbiosRM-Robustesse-Tests' 'EbiosRM-Cartographies-Tests' 'EbiosRM-Deploiement-Tests' );
			group: 'Prototypes' with: #( 'EbiosRM-Prototypes' 'EbiosRM-Prototypes-Tests' );
			group: 'default' with: #( 'Application' 'Tests' 'Prototypes' ) ]
]
