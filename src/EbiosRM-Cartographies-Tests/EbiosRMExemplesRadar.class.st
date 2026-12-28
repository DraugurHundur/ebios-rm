"
I build the example radars of the tests and of the J06 prototype.

The dangerousness maps use the biotechnology company of fiche méthode 5 of ANSSI (atelier 3), with its table of stakeholders. The thresholds are not given by the fiche: 2,5 / 0,9 / 0,2 put one stakeholder out of nine in the danger zone and one outside the watch zone, as the default rule of the fiche (10 %, 40 %, 40 %, 10 %). The residual values are made up.

The risk source / targeted objective maps follow the layout of fiche méthode 4 (atelier 2) with made-up pairs for the same company.
"
Class {
	#name : 'EbiosRMExemplesRadar',
	#superclass : 'Object',
	#category : 'EbiosRM-Cartographies-Tests',
	#package : 'EbiosRM-Cartographies-Tests'
}

{ #category : 'random' }
EbiosRMExemplesRadar class >> aleatoire: aNumber graine: anInteger [
	"aNumber stakeholders in five categories, with random criteria."

	| radar hasard |
	hasard := Random seed: anInteger.
	radar := EbiosRMRadar titre: 'Dangerosité de ' , aNumber printString , ' parties prenantes' echelle: self echelleDangerosite.
	1 to: 5 do: [ :i | radar ajouterSecteur: 'Catégorie ' , i printString ].
	1 to: aNumber do: [ :i |
		radar ajouterPoint: (self
				 partiePrenante: 'PP' , i printString
				 nom: 'Partie prenante ' , i printString
				 categorie: 'Catégorie ' , (hasard nextInteger: 5) printString
				 criteres: ((1 to: 4) collect: [ :each | hasard nextInteger: 4 ])) ].
	self legendesDangerosite: radar.
	^ radar
]

{ #category : 'colours' }
EbiosRMExemplesRadar class >> couleurFiabilite: aNumber [
	"Cyber reliability is maturity times trust, from 1 to 16: the less reliable, the darker."

	aNumber < 4 ifTrue: [ ^ Color fromHexString: '3F007D' ].
	aNumber < 6 ifTrue: [ ^ Color fromHexString: '6A51A3' ].
	aNumber < 8 ifTrue: [ ^ Color fromHexString: '9E9AC8' ].
	^ Color fromHexString: 'DADAEB'
]

{ #category : 'colours' }
EbiosRMExemplesRadar class >> couleurRetenu: aBoolean [

	^ aBoolean
		  ifTrue: [ Color r: 0.86 g: 0.13 b: 0.15 ]
		  ifFalse: [ Color r: 0.55 g: 0.75 b: 0.36 ]
]

{ #category : 'data' }
EbiosRMExemplesRadar class >> couples [
	"Risk source, targeted objective, relevance from 1 to 4, kept or not."

	^ #( #( 'SR1' 'OV1' 4 true ) #( 'SR1' 'OV2' 2 false ) #( 'SR1' 'OV5' 2 false )
		#( 'SR2' 'OV3' 4 true ) #( 'SR2' 'OV4' 3 true )
		#( 'SR3' 'OV4' 2 false ) #( 'SR3' 'OV5' 1 false )
		#( 'SR4' 'OV1' 3 true ) #( 'SR4' 'OV6' 2 false )
		#( 'SR5' 'OV5' 3 true ) #( 'SR5' 'OV6' 3 false ) #( 'SR5' 'OV7' 1 false )
		#( 'SR6' 'OV5' 2 false ) #( 'SR6' 'OV4' 2 false ) #( 'SR6' 'OV6' 1 false )
		#( 'SR7' 'OV7' 2 false ) )
]

{ #category : 'examples' }
EbiosRMExemplesRadar class >> dangerositeInitiale [

	^ self dangerositeAvec: self partiesPrenantes titre: 'Cartographie de dangerosité initiale'
]

{ #category : 'examples' }
EbiosRMExemplesRadar class >> dangerositeAvec: desLignes titre: aString [

	| radar critiques |
	radar := EbiosRMRadar titre: aString echelle: self echelleDangerosite.
	#( 'Clients' 'Partenaires' 'Prestataires' ) do: [ :each | radar ajouterSecteur: each ].
	critiques := #( 'F3' 'P3' 'F2' ).
	"Guide EBIOS RM, atelier 3 example: P1 and F1 lie in the control zone but were not retained."
	desLignes do: [ :ligne |
		(radar ajouterPoint: (self partiePrenante: ligne first nom: ligne second categorie: ligne third criteres: (ligne allButFirst: 3)))
			critique: (critiques includes: ligne first) ].
	self legendesDangerosite: radar.
	^ radar
]

{ #category : 'examples' }
EbiosRMExemplesRadar class >> dangerositeResiduelle [
	"After made-up measures on F1, F2, F3 and P3; same scale as the initial map (EXI_M3_27)."

	| lignes |
	lignes := self partiesPrenantes collect: [ :ligne |
		          | changement |
		          changement := #( #( 'F3' 2 4 3 3 ) #( 'P3' 3 3 2 3 ) #( 'F2' 4 2 2 3 ) #( 'F1' 4 2 3 3 ) )
			                        detect: [ :each | each first = ligne first ]
			                        ifNone: [ nil ].
		          changement
			          ifNil: [ ligne ]
			          ifNotNil: [ (ligne first: 3) , changement allButFirst ] ].
	^ self dangerositeAvec: lignes titre: 'Cartographie de dangerosité résiduelle'
]

{ #category : 'scales' }
EbiosRMExemplesRadar class >> echelleDangerosite [

	^ EbiosRMEchelleSeuils danger: 2.5 controle: 0.9 veille: 0.2
]

{ #category : 'scales' }
EbiosRMExemplesRadar class >> echellePertinence [

	^ EbiosRMEchelleNiveaux libelles: #( '1' '2' '3' '4' )
]

{ #category : 'sizes' }
EbiosRMExemplesRadar class >> diametreExposition: aNumber [
	"Exposure is dependence times penetration, from 1 to 16."

	aNumber < 3 ifTrue: [ ^ 10 ].
	aNumber < 7 ifTrue: [ ^ 16 ].
	aNumber < 10 ifTrue: [ ^ 22 ].
	^ 28
]

{ #category : 'examples' }
EbiosRMExemplesRadar class >> legendeCouples: aRadar [

	(aRadar ajouterLegende: (EbiosRMRadarLegende titre: 'Couples SR/OV'))
		ajouter: 'Retenu' couleur: (self couleurRetenu: true) diametre: 18;
		ajouter: 'Non retenu' couleur: (self couleurRetenu: false) diametre: 18.
	(aRadar ajouterLegende: (EbiosRMRadarLegende titre: 'Pertinence'))
		ajouter: '4 au centre, 1 au bord' couleur: Color transparent diametre: 0
]

{ #category : 'examples' }
EbiosRMExemplesRadar class >> legendesDangerosite: aRadar [

	(aRadar ajouterLegende: (EbiosRMRadarLegende titre: 'Exposition'))
		ajouter: 'moins de 3' couleur: Color gray diametre: 10;
		ajouter: '3 à 6' couleur: Color gray diametre: 16;
		ajouter: '7 à 9' couleur: Color gray diametre: 22;
		ajouter: '10 et plus' couleur: Color gray diametre: 28.
	(aRadar ajouterLegende: (EbiosRMRadarLegende titre: 'Fiabilité cyber'))
		ajouter: 'moins de 4' couleur: (self couleurFiabilite: 1) diametre: 16;
		ajouter: '4 à 5' couleur: (self couleurFiabilite: 4) diametre: 16;
		ajouter: '6 à 7' couleur: (self couleurFiabilite: 6) diametre: 16;
		ajouter: '8 et plus' couleur: (self couleurFiabilite: 8) diametre: 16.
	(aRadar ajouterLegende: (EbiosRMRadarLegende titre: 'Partie prenante'))
		ajouter: 'critique' couleur: Color white diametre: 16 critique: true
]

{ #category : 'data' }
EbiosRMExemplesRadar class >> objectifs [
	"Code, label, category of targeted objective (fiche méthode 4)."

	^ #( #( 'OV1' 'Voler des résultats de recherche' 'Espionnage' ) #( 'OV2' 'Se prépositionner dans le réseau' 'Prépositionnement' )
		#( 'OV3' 'Rançonner la production' 'Lucratif' ) #( 'OV4' 'Revendre des données de santé' 'Lucratif' )
		#( 'OV5' 'Arrêter la production' 'Entrave' ) #( 'OV6' 'Discréditer les vaccins' 'Influence' )
		#( 'OV7' 'Réussir un exploit technique' 'Défi' ) )
]

{ #category : 'private' }
EbiosRMExemplesRadar class >> partiePrenante: unCode nom: unNom categorie: uneCategorie criteres: desCriteres [
	"desCriteres: dependence, penetration, cyber maturity, trust."

	| exposition fiabilite valeur zone |
	exposition := desCriteres first * desCriteres second.
	fiabilite := desCriteres third * desCriteres fourth.
	valeur := exposition / fiabilite.
	zone := self echelleDangerosite zoneDe: valeur.
	^ (EbiosRMRadarPoint libelle: unCode secteur: uneCategorie valeur: valeur)
		  diametre: (self diametreExposition: exposition);
		  couleur: (self couleurFiabilite: fiabilite);
		  infobulle: ('<1s> – <2s><n>Dépendance <3p>, pénétration <4p>, maturité <5p>, confiance <6p><n>Dangerosité <7s> (<8s>)'
				   expandMacrosWithArguments: {
						   unCode.
						   unNom.
						   desCriteres first.
						   desCriteres second.
						   desCriteres third.
						   desCriteres fourth.
						   EbiosRMEchelleRadiale texte: valeur.
						   self texteZone: zone });
		  yourself
]

{ #category : 'data' }
EbiosRMExemplesRadar class >> partiesPrenantes [
	"Fiche méthode 5: code, name, category, dependence, penetration, cyber maturity, trust."

	^ #( #( 'C1' 'Établissements de santé' 'Clients' 1 1 1 3 ) #( 'C2' 'Pharmacies' 'Clients' 1 1 2 3 )
		#( 'C3' 'Dépositaires / Grossistes répartiteurs' 'Clients' 1 2 2 3 ) #( 'P1' 'Universités' 'Partenaires' 2 1 1 2 )
		#( 'P2' 'Régulateurs' 'Partenaires' 2 1 2 4 ) #( 'P3' 'Laboratoires' 'Partenaires' 3 3 2 2 )
		#( 'F1' 'Fournisseurs industriels chimistes' 'Prestataires' 4 2 2 3 ) #( 'F2' 'Fournisseurs de matériel de production' 'Prestataires' 4 3 2 3 )
		#( 'F3' 'Prestataire informatique' 'Prestataires' 3 4 2 2 ) )
]

{ #category : 'data' }
EbiosRMExemplesRadar class >> sources [
	"Code, label, category of risk source (fiche méthode 4)."

	^ #( #( 'SR1' 'Service de renseignement étranger' 'Organisation étatique' ) #( 'SR2' 'Groupe cybercriminel' 'Organisation criminelle' )
		#( 'SR3' 'Réseau de contrefaçon' 'Organisation criminelle' ) #( 'SR4' 'Laboratoire concurrent' 'Concurrent' )
		#( 'SR5' 'Militant anti-vaccin' 'Activiste' ) #( 'SR6' 'Salarié mécontent' 'Collaborateur' ) #( 'SR7' 'Amateur' 'Amateur' ) )
]

{ #category : 'examples' }
EbiosRMExemplesRadar class >> srovParObjectifs [

	^ self srovVu: 'Couples SR/OV, vision par objectifs visés' selon: self objectifs autres: self sources indices: #( 2 1 )
]

{ #category : 'examples' }
EbiosRMExemplesRadar class >> srovParSources [

	^ self srovVu: 'Couples SR/OV, vision par sources de risque' selon: self sources autres: self objectifs indices: #( 1 2 )
]

{ #category : 'private' }
EbiosRMExemplesRadar class >> srovVu: aString selon: desElements autres: desAutres indices: desIndices [
	"Sectors are the categories of desElements, sub-sectors their codes; points are labelled by the code of the other element of each pair."

	| radar categories |
	radar := EbiosRMRadar titre: aString echelle: self echellePertinence.
	radar libellesDedans: true.
	categories := OrderedCollection new.
	desElements do: [ :each | (categories includes: each third) ifFalse: [ categories add: each third ] ].
	categories do: [ :categorie |
		radar
			ajouterSecteur: categorie
			sousSecteurs: ((desElements select: [ :each | each third = categorie ]) collect: [ :each | each first ]) ].
	self couples do: [ :couple |
		| element autre |
		element := desElements detect: [ :each | each first = (couple at: desIndices first) ].
		autre := desAutres detect: [ :each | each first = (couple at: desIndices second) ].
		radar ajouterPoint: ((EbiosRMRadarPoint libelle: autre first secteur: element third valeur: couple third)
				 sousSecteur: element first;
				 diametre: 22;
				 couleur: (self couleurRetenu: couple fourth);
				 infobulle: ('<1s> – <2s><n><3s> – <4s><n>Pertinence <5p>, <6s>' expandMacrosWithArguments: {
								  element first.
								  element second.
								  autre first.
								  autre second.
								  couple third.
								  (couple fourth
									   ifTrue: [ 'retenu' ]
									   ifFalse: [ 'non retenu' ]) });
				 yourself) ].
	self legendeCouples: radar.
	^ radar
]

{ #category : 'private' }
EbiosRMExemplesRadar class >> texteZone: aSymbol [

	^ {
		  (#danger -> 'zone de danger').
		  (#controle -> 'zone de contrôle').
		  (#veille -> 'zone de veille').
		  (#horsPerimetre -> 'hors périmètre') } asDictionary at: aSymbol
]
