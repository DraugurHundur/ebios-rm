"
I build the example attack graphs of the tests and of the J08 prototype.

- #fiche8: the biotechnology company of fiche méthode 8 of ANSSI (atelier 4). Probabilities of the standard method (figure page 5), difficulties of the advanced method (figure page 7). The fiche leaves blank the probabilities of « Reconnaissance externe avancée » and « Clé USB piégée »: 2 and 3 keep the cumulated index of path 3 at 2, as in its table.
- #mairie: figure 5 of the guide of Club EBIOS « Atelier 4 - Conception des scénarios opérationnels » (method based on the architecture), without ratings.
- #aleatoire:graine: random graphs, for measures.
"
Class {
	#name : 'EbiosRMExemplesGraphe',
	#superclass : 'Object',
	#category : 'EbiosRM-Cartographies-Tests',
	#package : 'EbiosRM-Cartographies-Tests'
}

{ #category : 'private' }
EbiosRMExemplesGraphe class >> action: aString phase: anInteger pr: p diff: d dans: unGraphe [

	^ unGraphe ajouter: ((EbiosRMNoeudAttaque action: aString phase: anInteger)
			   probabilite: p difficulte: d;
			   yourself)
]

{ #category : 'random' }
EbiosRMExemplesGraphe class >> aleatoire: aNumber graine: anInteger [
	"aNumber actions spread over the four phases, each linked to actions of the same or the previous phase: one most often, two or three sometimes, as in the examples of the guides. One in five combines its predecessors with ET."

	| graphe hasard actions objectif |
	hasard := Random seed: anInteger.
	graphe := EbiosRMGrapheAttaque titre: 'Graphe de ' , aNumber printString , ' actions'.
	actions := OrderedCollection new.
	1 to: aNumber do: [ :i |
		| phase action candidats |
		phase := (i - 1 * 4 // aNumber) + 1.
		action := self action: 'Action élémentaire numéro ' , i printString phase: phase pr: (hasard nextInteger: 4) diff: (hasard nextInteger: 4) dans: graphe.
		candidats := actions select: [ :each | each phase >= (phase - 1) ].
		candidats ifNotEmpty: [
			| nombre tirage |
			tirage := hasard nextInteger: 20.
			nombre := tirage <= 14
				          ifTrue: [ 1 ]
				          ifFalse: [
					          tirage <= 19
						          ifTrue: [ 2 ]
						          ifFalse: [ 3 ] ].
			((1 to: (nombre min: candidats size)) collect: [ :k | candidats atRandom: hasard ]) asSet do: [ :each |
				graphe relier: each a: action ] ].
		(hasard nextInteger: 5) = 1 ifTrue: [ action operateur: #et ].
		actions add: action ].
	objectif := graphe ajouter: (EbiosRMNoeudAttaque objectif: 'Objectif visé').
	(actions select: [ :each | (graphe successeursDe: each) isEmpty ]) do: [ :each | graphe relier: each a: objectif ].
	^ graphe
]

{ #category : 'examples' }
EbiosRMExemplesGraphe class >> avecEt [
	"A small graph where an action needs two others."

	| graphe reco mail usb admin exfil objectif |
	graphe := EbiosRMGrapheAttaque titre: 'Exfiltration exigeant deux accès'.
	reco := self action: 'Reconnaissance externe' phase: 1 pr: 3 diff: 1 dans: graphe.
	mail := self action: 'Hameçonnage d''un administrateur' phase: 2 pr: 3 diff: 2 dans: graphe.
	usb := self action: 'Clé USB piégée dans la salle serveurs' phase: 2 pr: 2 diff: 3 dans: graphe.
	admin := self action: 'Compte d''administration et accès physique' phase: 3 pr: 4 diff: 1 dans: graphe.
	admin operateur: #et.
	exfil := self action: 'Exfiltration des sauvegardes' phase: 4 pr: 3 diff: 2 dans: graphe.
	objectif := graphe ajouter: (EbiosRMNoeudAttaque objectif: 'Vol des sauvegardes').
	graphe
		relier: reco a: mail;
		relier: reco a: usb;
		relier: mail a: admin;
		relier: usb a: admin;
		relier: admin a: exfil;
		relier: exfil a: objectif.
	^ graphe
]

{ #category : 'examples' }
EbiosRMExemplesGraphe class >> fiche8 [

	| g c1 c2 r1 r2 r3 r4 r5 r6 t1 t2 e1 e2 objectif |
	g := EbiosRMGrapheAttaque titre: 'Société de biotechnologie : vol de données de R&D (fiche méthode 8)'.
	c1 := self action: 'Reconnaissance externe sources ouvertes' phase: 1 pr: 3 diff: 1 dans: g.
	c2 := self action: 'Reconnaissance externe avancée' phase: 1 pr: 2 diff: 2 dans: g.
	r1 := self action: 'Intrusion via un canal d''accès préexistant' phase: 2 pr: 2 diff: 1 dans: g.
	r2 := self action: 'Intrusion via mail de hameçonnage sur service RH' phase: 2 pr: 4 diff: 1 dans: g.
	r3 := self action: 'Intrusion via le site du CE (point d''eau)' phase: 2 pr: 4 diff: 1 dans: g.
	r4 := self action: 'Corruption d''un personnel de l''équipe R&D' phase: 2 pr: 1 diff: 2 dans: g.
	r5 := self action: 'Corruption d''un prestataire d''entretien des locaux' phase: 2 pr: 3 diff: 2 dans: g.
	r6 := self action: 'Clé USB piégée connectée sur un poste R&D' phase: 2 pr: 3 diff: 1 dans: g.
	t1 := self action: 'Reconnaissance interne réseaux bureautique & IT site de Paris' phase: 3 pr: 3 diff: 2 dans: g.
	t2 := self action: 'Latéralisation vers réseaux LAN et R&D' phase: 3 pr: 4 diff: 3 dans: g.
	e1 := self action: 'Exploitation maliciel de collecte et d''exfiltration' phase: 4 pr: 4 diff: 1 dans: g.
	e2 := self action: 'Création et maintien d''un canal d''exfiltration via un poste internet' phase: 4 pr: 3 diff: 3 dans: g.
	objectif := g ajouter: (EbiosRMNoeudAttaque objectif: 'Vol et exploitation de données R&D').
	{ r1. r2. r3. r4 } do: [ :each | g relier: c1 a: each ].
	{ r1. r2. r3 } do: [ :each | g relier: each a: t1 ].
	g
		relier: t1 a: t2;
		relier: t2 a: e1;
		relier: e1 a: e2;
		relier: e2 a: objectif;
		relier: r4 a: objectif;
		relier: c2 a: r5;
		relier: r5 a: r6;
		relier: r6 a: objectif.
	^ g
]

{ #category : 'examples' }
EbiosRMExemplesGraphe class >> mairie [

	| g source reco usb infection controle admin corruption vol demontage t1 t2 t3 t4 e1 e2 e3 objectif |
	g := EbiosRMGrapheAttaque titre: 'Organisation de malfaiteurs : vol des informations des citoyens via la mairie (Club EBIOS)'.
	source := g ajouter: (EbiosRMNoeudAttaque source: 'Organisation de malfaiteurs').
	reco := self action: 'Reconnaissance' phase: 1 pr: nil diff: nil dans: g.
	usb := self action: 'Dépôt d''une clé USB infectée (maliciel) dans la zone d''accueil et dans la zone de travail' phase: 2 pr: nil diff: nil dans: g.
	infection := self action: 'Infection du PC agent mairie via le logiciel malveillant introduit par la clé USB' phase: 2 pr: nil diff: nil dans: g.
	controle := self action: 'Prise de contrôle du PC agent' phase: 2 pr: nil diff: nil dans: g.
	admin := self action: 'Accès administrateurs' phase: 2 pr: nil diff: nil dans: g.
	corruption := self action: 'Corruption d''un agent de mairie' phase: 2 pr: nil diff: nil dans: g.
	vol := self action: 'Vol du PC agent de mairie' phase: 2 pr: nil diff: nil dans: g.
	demontage := self action: 'Démontage et récupération du disque interne' phase: 2 pr: nil diff: nil dans: g.
	t1 := self action: 'Exploration de dossiers et fichiers sur le serveur de fichiers stockant les pièces justificatives' phase: 3 pr: nil diff: nil dans: g.
	t2 := self action: 'Exploration de dossiers et fichiers sur le logiciel de renouvellement des TIN et sur le serveur de fichiers' phase: 3 pr: nil diff: nil dans: g.
	t3 := self action: 'Recherche des informations citoyens sur le logiciel de renouvellement et sur le serveur de fichiers' phase: 3 pr: nil diff: nil dans: g.
	t4 := self action: 'Exploration de dossiers et fichiers sur le disque dur interne' phase: 3 pr: nil diff: nil dans: g.
	e1 := self action: 'Compression et segmentation des fichiers puis création d''un canal d''exfiltration FTP depuis le poste de travail compromis' phase: 4 pr: nil diff: nil dans: g.
	e2 := self action: 'Copie des informations sur une clé USB et envoi au groupe de malfaiteurs' phase: 4 pr: nil diff: nil dans: g.
	e3 := self action: 'Copie des informations citoyens enregistrées en interne et non sur le serveur de fichiers' phase: 4 pr: nil diff: nil dans: g.
	objectif := g ajouter: (EbiosRMNoeudAttaque objectif: 'Vol des informations des citoyens').
	g
		relier: source a: reco;
		relier: reco a: usb;
		relier: reco a: corruption;
		relier: reco a: vol;
		relier: corruption a: usb;
		relier: usb a: infection;
		relier: infection a: controle;
		relier: controle a: admin;
		relier: admin a: t1;
		relier: admin a: t2;
		relier: t1 a: e1;
		relier: t2 a: e1;
		relier: corruption a: t3;
		relier: t3 a: e2;
		relier: vol a: demontage;
		relier: demontage a: t4;
		relier: t4 a: e3;
		relier: e1 a: objectif;
		relier: e2 a: objectif;
		relier: e3 a: objectif.
	^ g
]
