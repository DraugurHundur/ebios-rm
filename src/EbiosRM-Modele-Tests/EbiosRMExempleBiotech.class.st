"
I build the example of the guide EBIOS Risk Manager (ANSSI, 2018) : a fictitious biotechnology company that makes vaccines. Used by the acceptance of each workshop (J29 for workshop 1) and by the tests.

- #atelier1 : the frame (invented: the guide gives none), the scope of pp. 22-23, the feared events of p. 27, the security baseline of p. 30 (completed with two other frameworks).
- #atelier2a : workshop 1, then the risk origins and target objectives of p. 37 of the guide v1.5 (J30); the categories are those of the fiche méthode n° 4;
- #atelier2 : #atelier2a, then the assessment of p. 39-40 (2b) and the couples kept (2c: high relevance in P1, medium in P2; the guide does not rank them) (J31), linked to the feared events they would cause (J32; the guide gives no such table);
- #ecrireDans: writes the study in a file, for the trials under Windows;
- #descriptionAtelier1De: describes workshop 1 of any study, one line per element, and #ecartsAtelier1Avec: compares it with the example: the acceptance typed in the application (outils/recette-atelier1.sh) must find no difference.
- #descriptionAtelier2De: and #ecartsAtelier2Avec: do the same for workshop 2, with the categories, sources, couples, assessments, priorities, reasons and links to the feared events (outils/recette-atelier2.sh, J33).
- #descriptionAtelier3De: and #ecartsAtelier3Avec: do the same for workshop 3: stakeholders and their levels, criteria and thresholds, scenarios, paths and events, measures and target levels (outils/recette-atelier3.sh, J40).
- #atelier4a: workshop 3, then the operational scenario of the guide (v1.5, p. 63-64), with four supporting assets that the guide does not list in workshop 1 (J42).
- #atelier4b: #atelier4a, then the ratings of the example of the fiche méthode n° 8 (J44).
- #atelier4: #atelier4b, then the four other operational scenarios of the guide (p. 67), with the likelihood that it gives to each one, hence the express method (J47).
- #atelier5a: #atelier4, then the five risks of the guide (p. 72), one per attack path (J49), hence the choice « par chemin » of page 5a (T62); #atelier5b: then the treatment plan (p. 77, J50); #atelier5c: then the residual levels (p. 80, J51) and the sheet of R3 (J52). #atelier5: the whole example (J53), compared with an entry by #ecartsAtelier5Avec:.
- #descriptionAtelier4De: and #ecartsAtelier4Avec: do the same as for the other workshops for workshop 4: knowledge bases and grids, scenarios, actions with their links and ratings, operating modes, likelihoods (outils/recette-atelier4.sh, J48).
"
Class {
	#name : 'EbiosRMExempleBiotech',
	#superclass : 'Object',
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'examples' }
EbiosRMExempleBiotech class >> atelier1 [
	"A new study holding workshop 1 of the example. The journal holds a single action."

	| etude |
	etude := EbiosRMEtude nouvelle.
	etude journal executer: 'Exemple biotech, atelier 1' pendant: [
		etude nom: 'Société de biotechnologie (exemple du guide)'.
		etude mention: 'Diffusion restreinte'.
		self cadreDans: etude.
		self perimetreDans: etude.
		self evenementsDans: etude.
		self socleDans: etude ].
	^ etude
]

{ #category : 'private' }
EbiosRMExempleBiotech class >> cadreDans: etude [

	| participant |
	etude objectifs: 'Apprécier les risques numériques pesant sur l''activité de **recherche et de production de vaccins**, afin de :
- définir une stratégie de traitement du risque validée par la direction générale ;
- préparer l''homologation du système d''information de R&D.' withUnixLineEndings.
	etude contraintes: '- Durée de l''étude : trois mois, à raison d''un atelier par mois.
- Les systèmes de production des fournisseurs ne sont pas audités.
- Hypothèse : le socle de sécurité est celui de la fin de l''année précédente.' withUnixLineEndings.
	etude cycleStrategique: 36.
	etude cycleOperationnel: 12.
	participant := [ :nom :fonction :roles |
	               | p |
	               p := etude ajouter: (EbiosRMParticipant nom: nom fonction: fonction) dans: #participants.
	               roles doWithIndex: [ :lettre :atelier | lettre = $- ifFalse: [ p role: atelier est: lettre asString ] ] ].
	participant value: 'Directeur général' value: 'Direction' value: 'AAAAA'.
	participant value: 'RSSI' value: 'Sécurité des systèmes d''information' value: 'RRRRR'.
	participant value: 'DSI' value: 'Direction des systèmes d''information' value: 'CCCRC'.
	participant value: 'Pharmacien responsable' value: 'Recherche et développement' value: 'C-C-I'.
	participant value: 'Responsable production' value: 'Production' value: 'C-CCI'.
	participant value: 'Responsable qualité' value: 'Qualité' value: 'I-C-I'.
	etude ajouter: (EbiosRMEtapePlanning intitule: 'Atelier 1 : cadrage et socle' date: (Date year: 2027 month: 1 day: 12) atelier: 1) dans: #planning.
	etude ajouter: (EbiosRMEtapePlanning intitule: 'Atelier 2 : sources de risque' date: (Date year: 2027 month: 2 day: 9) atelier: 2) dans: #planning.
	etude ajouter: (EbiosRMEtapePlanning intitule: 'Ateliers 3 et 4 : scénarios' date: (Date year: 2027 month: 3 day: 9) atelier: 3) dans: #planning.
	etude ajouter: (EbiosRMEtapePlanning intitule: 'Validation par la direction' date: (Date year: 2027 month: 4 day: 6) atelier: 5) dans: #planning
]

{ #category : 'writing' }
EbiosRMExempleBiotech class >> ecrireDans: aFileReference [
	"Write the example of workshop 1 in aFileReference (an .ebiosrm file)."

	aFileReference parent ensureCreateDirectory.
	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :s | s nextPutAll: (EbiosRMFormatEtude new texteDe: self atelier1) ]
]

{ #category : 'private' }
EbiosRMExempleBiotech class >> evenementsDans: etude [
	"The table of p. 27 of the guide."

	| vm evenement |
	vm := [ :reference | etude valeursMetier detect: [ :each | each reference = reference ] ].
	evenement := [ :valeur :libelle :impacts :gravite |
	             etude
		             ajouter: ((EbiosRMEvenementRedoute libelle: libelle valeurMetier: (vm value: valeur))
				              impacts: impacts;
				              gravite: ((etude echelleDe: 'gravite') niveau: gravite);
				              yourself)
		             dans: #evenementsRedoutes ].
	evenement
		value: 'VM1'
		value: 'Perte ou destruction des informations d''études et recherches conduisant à un fort impact, notamment sur les futures autorisations de mises sur le marché'
		value: #( 'Impacts sur les missions et services de l''organisme' 'Impacts sur les coûts de développement' 'Impacts sur la gouvernance de l''organisme' )
		value: 3.
	evenement
		value: 'VM1'
		value: 'Altération des informations d''études et recherches aboutissant à une formule de vaccin erronée'
		value: #( 'Impacts sur la sécurité ou la santé des personnes' 'Impacts sur l''image et la confiance' 'Impacts juridiques' )
		value: 3.
	evenement
		value: 'VM1'
		value: 'Fuite des informations d''études et recherches de l''entreprise'
		value: #( 'Impacts sur la gouvernance de l''organisme' 'Impacts financiers' )
		value: 3.
	evenement
		value: 'VM1'
		value: 'Interruption des phases de tests des vaccins pendant plus d''une semaine'
		value: #( 'Impacts sur les missions et services de l''organisme' 'Impacts financiers' )
		value: 2.
	evenement
		value: 'VM2'
		value: 'Fuite du savoir-faire de l''entreprise concernant le processus de fabrication des vaccins et de leurs tests qualité'
		value: #( 'Impacts financiers' )
		value: 2.
	evenement
		value: 'VM2'
		value: 'Interruption de la production ou de la distribution de vaccins pendant plus d''une semaine pendant un pic d''épidémie'
		value: #( 'Impacts sur la sécurité ou la santé des personnes' 'Impacts sur l''image et la confiance' 'Impacts financiers' )
		value: 4.
	evenement
		value: 'VM3'
		value: 'Altération des résultats des contrôles qualité aboutissant à une non-conformité sanitaire'
		value: #( 'Impacts sur la sécurité ou la santé des personnes' 'Impacts sur l''image et la confiance' 'Impacts juridiques' )
		value: 4
]

{ #category : 'private' }
EbiosRMExempleBiotech class >> perimetreDans: etude [
	"The table of pp. 22-23 of the guide."

	| mission valeur bien rd fabrication tracabilite |
	mission := etude
		           ajouter: (EbiosRMMission libelle: 'Identifier et fabriquer des vaccins' description: 'Mission principale de la société')
		           dans: #missions.
	valeur := [ :libelle :nature :description :proprietaire |
	          etude
		          ajouter: ((EbiosRMValeurMetier libelle: libelle nature: nature)
				           description: description;
				           proprietaire: proprietaire;
				           missions: { mission };
				           yourself)
		          dans: #valeursMetier ].
	rd := valeur
		      value: 'Recherche & développement (R&D)'
		      value: 'Processus'
		      value: 'Activité de recherche et développement des vaccins nécessitant : l''identification des antigènes, la production des antigènes, l''évaluation préclinique et le développement clinique'
		      value: 'Pharmacien responsable'.
	fabrication := valeur
		               value: 'Fabriquer des vaccins'
		               value: 'Processus'
		               value: 'Activité de fabrication des vaccins : remplissage des seringues, conditionnement, contrôle qualité et libération des lots'
		               value: 'Responsable production'.
	tracabilite := valeur
		               value: 'Traçabilité et contrôle'
		               value: 'Information'
		               value: 'Informations relatives au contrôle qualité et à la libération des lots'
		               value: 'Responsable qualité'.
	bien := [ :libelle :description :proprietaire :valeurs |
	        etude
		        ajouter: ((EbiosRMBienSupport libelle: libelle description: description proprietaire: proprietaire)
				         valeursMetier: valeurs;
				         yourself)
		        dans: #biensSupports ].
	bien value: 'Serveurs bureautiques (internes)' value: 'Stockent l''ensemble des données de R&D' value: 'DSI' value: { rd. tracabilite }.
	bien value: 'Serveurs bureautiques (externes)' value: 'Stockent une partie des données de R&D' value: 'Laboratoires partenaires' value: { rd }.
	bien
		value: 'Systèmes de production des antigènes'
		value: 'Machines et équipements informatiques produisant les antigènes'
		value: 'Laboratoires'
		value: { rd }.
	bien
		value: 'Systèmes de production'
		value: 'Machines et équipements informatiques fabriquant les vaccins à grande échelle'
		value: 'DSI et fournisseurs de matériel'
		value: { fabrication }.
	bien
		value: 'Système de contrôle qualité'
		value: 'Appareils de mesure et logiciel d''enregistrement des résultats'
		value: 'Responsable qualité'
		value: { tracabilite }
]

{ #category : 'private' }
EbiosRMExempleBiotech class >> socleDans: etude [
	"The table of p. 30 of the guide, with two other frameworks."

	| hygiene interne bpf |
	hygiene := etude
		           ajouter: (EbiosRMReferentiel libelle: 'Guide d''hygiène informatique de l''ANSSI' type: 'Règles d''hygiène informatique et bonnes pratiques')
		           dans: #referentiels.
	(hygiene ajouterExigence: 'Règle 1 : former les équipes opérationnelles à la sécurité des systèmes d''information') respectee: true.
	(hygiene ajouterExigence: 'Règle 8 : identifier nommément chaque personne accédant au système et distinguer les rôles utilisateur/administrateur')
		justification: 'Existence d''un compte admin non nominatif pour l''administration de l''ERP (solution propriétaire ne permettant pas l''administration par un autre compte)'.
	(hygiene ajouterExigence: 'Règle 37 : définir et appliquer une politique de sauvegarde des composants critiques')
		justification: 'Politique de sauvegarde en cours de rédaction par un groupe de travail'.
	(hygiene ajouterExigence: 'Règle 38 : procéder à des sauvegardes régulières') respectee: true.
	interne := etude ajouter: (EbiosRMReferentiel libelle: 'Politique de sécurité interne' type: 'Règles de sécurité internes') dans: #referentiels.
	(interne ajouterExigence: 'Chiffrement des postes nomades') respectee: true.
	(interne ajouterExigence: 'Revue annuelle des droits d''accès') respectee: true.
	bpf := etude ajouter: (EbiosRMReferentiel libelle: 'Bonnes pratiques de fabrication (BPF)' type: 'Réglementation') dans: #referentiels.
	(bpf ajouterExigence: 'Annexe 11 : validation des systèmes informatisés') justification: 'Validation des systèmes de production à reprendre'.
	bpf justification: 'Mise en conformité prévue au second semestre'.
	bpf etatForce: 'Non appliqué'
]

{ #category : 'comparing' }
EbiosRMExempleBiotech class >> descriptionAtelier1De: etude [
	"One line per element of workshop 1, fields separated by ' | ' ; links by reference."

	| lignes ligne texte refs |
	lignes := OrderedCollection new.
	"A text of several lines stays on one line: its line breaks are shown as ⏎, whatever their kind."
	texte := [ :x | x ifNil: [ '' ] ifNotNil: [ x asString withUnixLineEndings copyReplaceAll: String lf with: ' ⏎ ' ] ].
	refs := [ :elements | ' ' join: (elements collect: [ :each | each reference ]) ].
	ligne := [ :champs | lignes add: (' | ' join: (champs collect: [ :each | texte value: each ])) ].
	ligne value: { 'Étude'. etude nom. etude mention. etude cycleStrategique. etude cycleOperationnel }.
	ligne value: { 'Objectifs'. etude objectifs }.
	ligne value: { 'Contraintes'. etude contraintes }.
	etude participants do: [ :p | ligne value: { 'Participant'. p nom. p fonction } , (p roles collect: [ :r | r ifNil: [ '-' ] ]) ].
	etude planning do: [ :e |
		ligne value: {
				'Étape'.
				e intitule.
				(e date ifNotNil: [ :d | EbiosRMRegleSaisie texteDeDate: d ]).
				e atelier.
				e commentaire } ].
	etude missions do: [ :m | ligne value: { m reference. m libelle. m description } ].
	etude valeursMetier do: [ :v |
		ligne value: {
				v reference.
				v libelle.
				v nature.
				v description.
				v proprietaire.
				(refs value: v missions) } ].
	etude biensSupports do: [ :b |
		ligne value: {
				b reference.
				b libelle.
				b description.
				b proprietaire.
				(refs value: b valeursMetier) } ].
	etude evenementsRedoutes do: [ :e |
		ligne value: {
				e reference.
				(e valeurMetier ifNotNil: [ :v | v reference ]).
				e libelle.
				('; ' join: e impacts).
				(e gravite ifNotNil: [ :g | g libelle ]).
				e justification } ].
	etude referentiels do: [ :r |
		ligne value: {
				r reference.
				r type.
				r libelle.
				r etatForce.
				r justification }.
		r exigences do: [ :x |
			ligne value: {
					r reference.
					x libelle.
					x respectee.
					x justification } ] ].
	^ lignes asArray
]

{ #category : 'comparing' }
EbiosRMExempleBiotech class >> ecartsAtelier1Avec: etude [
	"The lines of the example missing in etude (« attendu »), then those of etude that the example lacks (« trouvé »)."

	| attendu trouve |
	attendu := self descriptionAtelier1De: self atelier1.
	trouve := self descriptionAtelier1De: etude.
	^ (attendu reject: [ :each | trouve includes: each ] thenCollect: [ :each | 'attendu : ' , each ])
	  , (trouve reject: [ :each | attendu includes: each ] thenCollect: [ :each | 'trouvé : ' , each ])
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> atelier2a [
	"Workshop 1, then activity 2a of the example in a second action."

	| etude |
	etude := self atelier1.
	etude journal executer: 'Exemple biotech, activité 2a' pendant: [ self sourcesDans: etude ].
	^ etude
]

{ #category : 'private' }
EbiosRMExempleBiotech class >> sourcesDans: etude [
	"The table of p. 37 of the guide v1.5: the activist has two target objectives."

	| categorie objectif sources |
	categorie := [ :nom | etude categoriesSources detect: [ :each | each libelle = nom ] ].
	objectif := [ :nom | etude categoriesObjectifs detect: [ :each | each libelle = nom ] ].
	sources := {
		           ('Activiste' -> 'Activiste').
		           ('Concurrent' -> 'Concurrent').
		           ('Cybercriminel' -> 'Groupe criminel') } collect: [ :paire |
		           etude ajouter: (EbiosRMSourceRisque libelle: paire key categorie: (categorie value: paire value)) dans: #sourcesRisque ].
	{
		{ 1. 'Saboter la prochaine campagne nationale de vaccination en perturbant la production ou la distribution des vaccins, pour générer un choc psychologique sur la population et discréditer les pouvoirs publics.'. 'Perturbation de l''activité' }.
		{ 2. 'Voler des informations en espionnant les travaux de R&D en vue d''obtenir un avantage concurrentiel.'. 'Vol d''informations' }.
		{ 1. 'Divulguer au grand public des informations sur la façon dont les vaccins sont conçus en collectant des photos et vidéos des tests animaliers afin de rallier l''opinion publique à sa cause.'. 'Atteinte à l''image' }.
		{ 3. 'Menace d''altération de la composition de vaccins distribués lors d''une campagne nationale de vaccination sous couvert de bioterrorisme à des fins d''extorsion d''une rançon.'. 'Gain financier' } } do: [ :ligne |
		etude
			ajouter: (EbiosRMCouple source: (sources at: ligne first) objectif: ligne second categorie: (objectif value: ligne third))
			dans: #couples ]
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> atelier2 [
	"Activity 2a, then the assessment and the choice in two more actions."

	| etude |
	etude := self atelier2a.
	etude journal executer: 'Exemple biotech, activité 2b' pendant: [ self evaluationDans: etude ].
	etude journal executer: 'Exemple biotech, activité 2c' pendant: [
		etude couples do: [ :each |
			each priorite: (#( nil 'P2' 'P1' ) at: each rangPertinence).
			each retenu ifFalse: [ each motifChoix: 'Menace jugée moins prégnante (guide, p. 40) : laissée de côté dans un premier temps.' ] ].
		self rapprochementDans: etude ].
	^ etude
]

{ #category : 'private' }
EbiosRMExempleBiotech class >> evaluationDans: etude [
	"The table of p. 39 of the guide v1.5 and the justifications of p. 40."

	etude couples with: {
			{ 'Significative'. 'Modérée'. 'Modérée'.
			'Il a été noté un regain d''activité médiatique de groupes d''activistes revendiqués « anti-vaccins » à la reprise du calendrier de la vaccination anti-grippale nationale.' }.
			{ 'Importante'. 'Significative'. 'Importante'.
			'Dernière publication scientifique de BioTech informant de l''aboutissement imminent de ses recherches concernant le vaccin sur lequel nos concurrents sont en compétition acharnée.' }.
			{ 'Modérée'. 'Faible'. 'Faible'.
			'Deux cas dans l''année écoulée d''activistes s''étant introduit dans des abattoirs pour filmer et dénoncer des maltraitances animales, mais aucun dans un laboratoire.' }.
			{ 'Modérée'. 'Modérée'. 'Faible'.
			'Le dernier rapport annuel de l''ANSSI indique une augmentation du nombre d''attaques par rançongiciel, mais avec peu de cas avérés sur un système industriel.' } }
		do: [ :couple :ligne |
			couple
				motivation: ligne first;
				ressources: ligne second;
				activite: ligne third;
				justification: ligne fourth ]
]

{ #category : 'private' }
EbiosRMExempleBiotech class >> rapprochementDans: etude [
	"The couples kept and the feared events they would cause (EXI_M2_10). The guide gives no such table: sabotage causes the interruption of production, theft the leaks."

	| evenement |
	evenement := [ :debut | etude evenementsRedoutes detect: [ :each | each libelle beginsWith: debut ] ].
	etude couples first evenements: { evenement value: 'Interruption de la production' }.
	etude couples second evenements: {
			(evenement value: 'Fuite des informations d''études').
			(evenement value: 'Fuite du savoir-faire') }
]

{ #category : 'comparing' }
EbiosRMExempleBiotech class >> descriptionAtelier2De: etude [
	"One line per element of workshop 2, fields separated by ' | ' ; links by reference."

	| lignes ligne texte nom |
	lignes := OrderedCollection new.
	texte := [ :x | x ifNil: [ '' ] ifNotNil: [ x asString withUnixLineEndings copyReplaceAll: String lf with: ' ⏎ ' ] ].
	nom := [ :categorie | categorie ifNotNil: [ categorie libelle ] ].
	ligne := [ :champs | lignes add: (' | ' join: (champs collect: [ :each | texte value: each ])) ].
	etude categoriesSources do: [ :c | ligne value: { 'Catégorie de source'. c libelle. c description } ].
	etude categoriesObjectifs do: [ :c | ligne value: { 'Catégorie d''objectif'. c libelle. c description } ].
	etude sourcesRisque do: [ :s |
		ligne value: {
				s reference.
				s libelle.
				(nom value: s categorie).
				s description } ].
	etude couples do: [ :c |
		ligne value: {
				c reference.
				(c source ifNotNil: [ :s | s reference ]).
				c libelle.
				(nom value: c categorie).
				c motivation.
				c ressources.
				c activite.
				c pertinence.
				c estForce.
				c justification.
				c priorite.
				c motifChoix.
				(' ' join: (c evenements collect: [ :e | e reference ])) } ].
	^ lignes asArray
]

{ #category : 'comparing' }
EbiosRMExempleBiotech class >> ecartsAtelier2Avec: etude [
	"Workshop 1 and workshop 2 compared with the example: the lines missing in etude (« attendu »), then those that the example lacks (« trouvé »)."

	| exemple attendu trouve |
	exemple := self atelier2.
	attendu := (self descriptionAtelier1De: exemple) , (self descriptionAtelier2De: exemple).
	trouve := (self descriptionAtelier1De: etude) , (self descriptionAtelier2De: etude).
	^ (attendu reject: [ :each | trouve includes: each ] thenCollect: [ :each | 'attendu : ' , each ])
	  , (trouve reject: [ :each | attendu includes: each ] thenCollect: [ :each | 'trouvé : ' , each ])
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> atelier3a [
	"Workshops 1 and 2, then the ecosystem of activity 3a in one more action (J34)."

	| etude |
	etude := self atelier2.
	etude journal executer: 'Exemple biotech, activité 3a' pendant: [ self ecosystemeDans: etude ].
	^ etude
]

{ #category : 'private' }
EbiosRMExempleBiotech class >> ecosystemeDans: etude [
	"The external stakeholders of the guide v1.5 (p. 47) and of the fiche méthode n° 5, in their order, with the levels of the fiche (dependence, penetration, cyber maturity, trust: J35) and the critical stakeholders retained by the guide (p. 48: F3, P3, F2; P1 and F1 not retained, though in the control zone: J36); the guide gives no description."

	| categorie |
	categorie := [ :nom | etude categoriesPartiesPrenantes detect: [ :each | each libelle = nom ] ].
	self notationDuGuide do: [ :ligne |
		| partie |
		partie := EbiosRMPartiePrenante libelle: ligne first categorie: (categorie value: ligne second).
		etude ajouter: partie dans: #partiesPrenantes.
		etude criteresDangerosite doWithIndex: [ :critere :i | partie niveau: (critere niveau: (ligne at: i + 2)) pour: critere ].
		partie critique: (#( 'Laboratoires' 'Fournisseurs de matériel de production' 'Prestataire informatique' ) includes: partie libelle) ]
]

{ #category : 'accessing' }
EbiosRMExempleBiotech class >> notationDuGuide [
	"The stakeholders of the fiche méthode n° 5: name, category, dependence, penetration, cyber maturity, trust, and the threat level the fiche gives, rounded."

	^ #( #( 'Établissements de santé' 'Clients' 1 1 1 3 0.3 ) #( 'Pharmacies' 'Clients' 1 1 2 3 0.2 ) #( 'Dépositaires et grossistes répartiteurs' 'Clients' 1 2 2 3 0.3 )
	     #( 'Universités' 'Partenaires' 2 1 1 2 1 ) #( 'Régulateurs' 'Partenaires' 2 1 2 4 0.3 ) #( 'Laboratoires' 'Partenaires' 3 3 2 2 2.25 )
	     #( 'Fournisseurs industriels chimistes' 'Prestataires' 4 2 2 3 1.3 ) #( 'Fournisseurs de matériel de production' 'Prestataires' 4 3 2 3 2 )
	     #( 'Prestataire informatique' 'Prestataires' 3 4 2 2 3 ) )
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> atelier3b [
	"Workshops 1 and 2 and activity 3a, then the strategic scenarios of the guide (v1.5, p. 50-52) in one more action (J37)."

	| etude |
	etude := self atelier3a.
	etude journal executer: 'Exemple biotech, activité 3b' pendant: [ self scenariosDans: etude ].
	^ etude
]

{ #category : 'private' }
EbiosRMExempleBiotech class >> scenariosDans: etude [
	"The two scenarios of the guide (p. 50-52). The guide names the attack paths and draws the events; the names of the events here follow its figures. Its second figure writes « Prestataire informatique (F2) »: F2 is the supplier of production equipment."

	| couple partie evenement scenario chemin |
	couple := [ :reference | etude couples detect: [ :c | c reference = reference ] ].
	partie := [ :reference | etude partiesPrenantes detect: [ :p | p reference = reference ] ].
	evenement := [ :reference | etude evenementsRedoutes detect: [ :e | e reference = reference ] ].
	scenario := [ :nom :ov :description | etude ajouter: ((EbiosRMScenarioStrategique libelle: nom couple: (couple value: ov)) description: description; yourself) dans: #scenariosStrategiques ].
	chemin := [ :unScenario :nom :desEvenements |
	          | c |
	          c := unScenario ajouter: (EbiosRMCheminAttaque libelle: nom) dans: #chemins.
	          desEvenements do: [ :paire |
		          c ajouter: ((paire value beginsWith: 'ER')
				           ifTrue: [ EbiosRMEvenementStrategique libelle: paire key evenementRedoute: (evenement value: paire value) ]
				           ifFalse: [ EbiosRMEvenementStrategique libelle: paire key partiePrenante: (partie value: paire value) ])
			          dans: #evenements ].
	          c ].
	scenario
		value: 'Vol des travaux de R&D par un concurrent'
		value: 'OV2'
		value: 'Un concurrent vole des travaux de recherche en créant un canal d''exfiltration de données.'.
	chemin value: etude scenariosStrategiques last value: 'Canal d''exfiltration direct sur le SI de la R&D' value: { ('Vol des informations de R&D' -> 'ER3') }.
	chemin
		value: etude scenariosStrategiques last
		value: 'Canal d''exfiltration par le laboratoire'
		value: {
				('Canal d''exfiltration sur le SI du laboratoire' -> 'P3').
				('Vol d''une partie des informations de R&D' -> 'ER3') }.
	chemin
		value: etude scenariosStrategiques last
		value: 'Canal d''exfiltration par le prestataire informatique'
		value: {
				('Canal d''exfiltration passant par le prestataire informatique' -> 'F3').
				('Vol des informations de R&D' -> 'ER3') }.
	scenario
		value: 'Perturbation de la production ou de la distribution des vaccins'
		value: 'OV1'
		value: 'Un activiste perturbe la production ou la distribution de vaccins.'.
	chemin
		value: etude scenariosStrategiques last
		value: 'Arrêt de la production industrielle'
		value: {
				('Compromission de l''outil de maintenance' -> 'F2').
				('Défaillance et arrêt de la ligne de production' -> 'ER6') }.
	chemin value: etude scenariosStrategiques last value: 'Altération de l''étiquetage des vaccins' value: { ('Altération de l''étiquetage' -> 'ER6') }
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> atelier3c [
	"Workshops 1 and 2, activities 3a and 3b, then the security measures on the ecosystem of the guide (v1.5, p. 54-55) in one more action (J39)."

	| etude |
	etude := self atelier3b.
	etude journal executer: 'Exemple biotech, activité 3c' pendant: [ self mesuresDans: etude ].
	^ etude
]

{ #category : 'private' }
EbiosRMExempleBiotech class >> mesuresDans: etude [
	"The table of the guide (p. 54), one measure per idea of its third column, and the target levels it gives: F2 penetration 3 → 2, F3 cyber maturity 2 → 3, P3 penetration 3 → 2."

	| partie chemin critere mesure |
	partie := [ :reference | etude partiesPrenantes detect: [ :p | p reference = reference ] ].
	chemin := [ :reference | etude cheminsAttaque detect: [ :c | c reference = reference ] ].
	critere := [ :code | etude critereDangerosite: code ].
	mesure := [ :pp :nom :ca :description |
	          etude
		          ajouter: ((EbiosRMMesureEcosysteme libelle: nom partiePrenante: (partie value: pp))
				           chemins: { (chemin value: ca) };
				           description: description;
				           yourself)
		          dans: #mesuresEcosysteme ].
	mesure
		value: 'F2'
		value: 'Réduire le risque de piégeage des équipements de maintenance utilisés sur le système industriel'
		value: 'CA4'
		value: 'Dotation de matériels de maintenance administrés par la DSI et mis à disposition du prestataire sur site (réduit la pénétration des fournisseurs de 3 à 2).'.
	mesure
		value: 'F3'
		value: 'Accroître la maturité cyber du prestataire (2 → 3)'
		value: 'CA3'
		value: 'Audit de sécurité (à inclure dans le contrat) ; suivi du plan d''action interne.'.
	mesure
		value: 'F3'
		value: 'Renforcer la protection des données de R&D'
		value: 'CA3'
		value: 'Solutions à investiguer : chiffrement, cloisonnement du réseau R&D.'.
	mesure
		value: 'P3'
		value: 'Diminuer la pénétration des laboratoires (3 → 2)'
		value: 'CA2'
		value: 'Limitation des données transmises au laboratoire au juste besoin (mauvaise habitude actuelle de tout diffuser).'.
	(partie value: 'F2') cible: ((critere value: 'penetration') niveau: 2) pour: (critere value: 'penetration').
	(partie value: 'F3') cible: ((critere value: 'maturite') niveau: 3) pour: (critere value: 'maturite').
	(partie value: 'P3') cible: ((critere value: 'penetration') niveau: 2) pour: (critere value: 'penetration')
]

{ #category : 'comparing' }
EbiosRMExempleBiotech class >> descriptionAtelier3De: etude [
	"One line per element of workshop 3, fields separated by ' | ' ; links by reference, levels by their label."

	| lignes ligne texte ref |
	lignes := OrderedCollection new.
	texte := [ :x | x ifNil: [ '' ] ifNotNil: [ x asString withUnixLineEndings copyReplaceAll: String lf with: ' ⏎ ' ] ].
	ref := [ :x | x ifNotNil: [ x reference ] ].
	ligne := [ :champs | lignes add: (' | ' join: (champs collect: [ :each | texte value: each ])) ].
	etude categoriesPartiesPrenantes do: [ :c | ligne value: { 'Catégorie de partie prenante'. c libelle. c description. c nature. c code } ].
	etude criteresDangerosite do: [ :c | ligne value: { 'Critère'. c code. c nom. c poids. (', ' join: (c niveaux collect: [ :n | n libelle ])) } ].
	ligne value: { 'Seuils'. (' ' join: (etude seuilsDangerosite collect: [ :x | x printString ])) }.
	etude partiesPrenantes do: [ :p |
		ligne value: {
				p reference.
				p libelle.
				(p categorie ifNotNil: [ :c | c libelle ]).
				p description.
				(' ' join: (etude criteresDangerosite collect: [ :c | (p niveauPour: c) ifNil: [ '-' ] ifNotNil: [ :n | n libelle ] ])).
				p justification.
				p dangerositeForcee.
				p estCritique.
				(' ' join: (etude criteresDangerosite collect: [ :c | (p ciblePour: c) ifNil: [ '-' ] ifNotNil: [ :n | n libelle ] ])) } ].
	etude scenariosStrategiques do: [ :s |
		ligne value: {
				s reference.
				s libelle.
				(ref value: s couple).
				s description.
				(s evaluation: #gravite) estForcee.
				(s evaluation: #vraisemblance) estForcee }.
		s chemins do: [ :c |
			ligne value: {
					c reference.
					s reference.
					c libelle.
					c description }.
			c evenements doWithIndex: [ :e :i |
				ligne value: {
						e reference.
						c reference.
						i.
						e libelle.
						(ref value: e partiePrenante).
						(ref value: e evenementRedoute) } ] ] ].
	etude mesuresEcosysteme do: [ :m |
		ligne value: {
				m reference.
				m libelle.
				(ref value: m partiePrenante).
				(' ' join: (m chemins collect: [ :c | c reference ])).
				m description } ].
	^ lignes asArray
]

{ #category : 'comparing' }
EbiosRMExempleBiotech class >> ecartsAtelier3Avec: etude [
	"Workshops 1 to 3 compared with the example (activity 3c included): the lines missing in etude (« attendu »), then those that the example lacks (« trouvé »)."

	| exemple attendu trouve decrire |
	exemple := self atelier3c.
	decrire := [ :e | (self descriptionAtelier1De: e) , (self descriptionAtelier2De: e) , (self descriptionAtelier3De: e) ].
	attendu := decrire value: exemple.
	trouve := decrire value: etude.
	^ (attendu reject: [ :each | trouve includes: each ] thenCollect: [ :each | 'attendu : ' , each ])
	  , (trouve reject: [ :each | attendu includes: each ] thenCollect: [ :each | 'trouvé : ' , each ])
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> ecrireAtelier2Dans: aFileReference [
	"Write workshops 1 and 2 of the example in aFileReference, for the acceptance of workshop 3."

	aFileReference parent ensureCreateDirectory.
	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :s | s nextPutAll: (EbiosRMFormatEtude new texteDe: self atelier2) ]
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> atelier4a [
	"Workshops 1 to 3, then the operational scenario of the guide (v1.5, p. 63-64) in one more action (J42)."

	| etude |
	etude := self atelier3c.
	etude journal executer: 'Exemple biotech, activité 4a' pendant: [ self scenariosOperationnelsDans: etude ].
	^ etude
]

{ #category : 'private' }
EbiosRMExempleBiotech class >> scenariosOperationnelsDans: etude [
	"The graph of the guide (p. 63) and its three operating modes (p. 64), on the path CA1 « Canal d'exfiltration direct sur le SI de la R&D ». The guide writes « Instruction » for « Intrusion ». It names no supporting asset: those here are a choice of the tool, with four assets that the guide does not list in workshop 1 (p. 23). The red box of the figure, « Vol et exploitation de données de R&D », is the targeted objective, as in fiche méthode 8 (J43); actions 6, 8 and 12 reach it."

	| rd bien ae ss scenario action lier mode |
	rd := etude valeursMetier first.
	bien := Dictionary new.
	etude biensSupports do: [ :b | bien at: b libelle put: b ].
	{
		('Postes de travail' -> 'Postes des salariés, dont ceux de la R&D et du service RH ; l''un d''eux est relié directement à Internet').
		('Messagerie' -> 'Messagerie de l''entreprise').
		('Réseaux internes' -> 'Réseaux bureautique et IT du site de Paris, réseau local de la R&D').
		('Personnel' -> 'Salariés et prestataires présents sur le site, dont l''équipe R&D et le personnel d''entretien des locaux') } do: [ :paire |
		bien
			at: paire key
			put: (etude
					 ajouter: ((EbiosRMBienSupport libelle: paire key description: paire value proprietaire: 'DSI')
							  valeursMetier: { rd };
							  yourself)
					 dans: #biensSupports) ].
	ae := [ :reference | etude actionsElementaires detect: [ :a | a reference = reference ] ].
	ss := etude scenariosStrategiques first.
	scenario := etude ajouter: ((EbiosRMScenarioOperationnel libelle: 'Vol des travaux de R&D par un canal d''exfiltration direct')
			              chemin: ss chemins first scenario: ss;
			              description: 'Un concurrent vole des travaux de recherche en créant un canal d''exfiltration de données portant directement sur le système d''information de la R&D.';
			              yourself) dans: #scenariosOperationnels.
	action := [ :nom :reference :unBien | scenario ajouter: (EbiosRMActionScenario libelle: nom action: (ae value: reference) bienSupport: (unBien ifNotNil: [ bien at: unBien ])) dans: #actions ].
	action value: 'Reconnaissance externe sources ouvertes' value: 'AE1' value: nil.
	action value: 'Reconnaissance externe avancée' value: 'AE3' value: nil.
	action value: 'Intrusion via un canal d''accès préexistant' value: 'AE10' value: 'Réseaux internes'.
	action value: 'Intrusion via mail d''hameçonnage sur service RH' value: 'AE5' value: 'Messagerie'.
	action value: 'Intrusion via le site du comité d''entreprise (point d''eau)' value: 'AE6' value: 'Postes de travail'.
	action value: 'Corruption d''un personnel de l''équipe R&D' value: 'AE4' value: 'Personnel'.
	action value: 'Corruption d''un prestataire d''entretien des locaux' value: 'AE4' value: 'Personnel'.
	action value: 'Clé USB piégée connectée sur un poste de R&D' value: 'AE11' value: 'Postes de travail'.
	action value: 'Reconnaissance interne réseaux bureautique & IT site de Paris' value: 'AE15' value: 'Réseaux internes'.
	action value: 'Latéralisation vers réseau LAN R&D' value: 'AE18' value: 'Réseaux internes'.
	action value: 'Exploitation maliciel de collecte et d''exfiltration' value: 'AE21' value: 'Serveurs bureautiques (internes)'.
	action value: 'Création et maintien d''un canal d''exfiltration via un poste Internet' value: 'AE21' value: 'Postes de travail'.
	lier := [ :numero :desNumeros | scenario predecesseursDe: (scenario actionNumero: numero) sont: (desNumeros collect: [ :n | scenario actionNumero: n ]) ].
	lier value: 3 value: #( 1 ).
	lier value: 4 value: #( 1 ).
	lier value: 5 value: #( 1 ).
	lier value: 6 value: #( 1 ).
	lier value: 7 value: #( 2 ).
	lier value: 8 value: #( 7 ).
	lier value: 9 value: #( 3 4 5 ).
	lier value: 10 value: #( 9 ).
	lier value: 11 value: #( 10 ).
	lier value: 12 value: #( 11 ).
	scenario libelleObjectif: 'Vol et exploitation de données de R&D'.
	#( 6 8 12 ) do: [ :n | scenario mener: (scenario actionNumero: n) aLObjectif: true ].
	mode := [ :nom :desNumeros :description |
	        scenario ajouter: ((EbiosRMModeOperatoire libelle: nom)
			         actions: (desNumeros collect: [ :n | scenario actionNumero: n ]);
			         description: description;
			         yourself) dans: #modes ].
	mode
		value: 'Intrusion par la messagerie RH, le site du comité d''entreprise ou un canal caché'
		value: #( 1 3 4 5 9 10 11 12 )
		value: 'L''attaquant s''introduit dans le système d''information par une attaque ciblée sur la messagerie du service des ressources humaines en piégeant le site du comité d''entreprise ou en exploitant un canal caché préexistant. Il accède ensuite aux données stratégiques de R&D du fait notamment de l''absence de cloisonnement entre les réseaux internes puis les exfiltre en utilisant le canal caché voire un canal légitime.'.
	mode
		value: 'Corruption d''un salarié de l''équipe R&D'
		value: #( 1 6 )
		value: 'L''attaquant corrompt un salarié de l''équipe R&D qui récupère ensuite facilement les informations depuis son poste de travail, dans la mesure où aucune action de supervision n''est réalisée.'.
	mode
		value: 'Clé USB piégée par le personnel d''entretien'
		value: #( 2 7 8 )
		value: 'L''attaquant corrompt un personnel d''entretien des locaux et lui demande de brancher une clé USB préalablement piégée sur un poste de travail de R&D. Cette opération est facilitée par le fait que l''entretien des locaux est réalisé en dehors des heures ouvrées, que le personnel d''entretien a accès librement au bureau d''études et que les ports USB ne sont soumis à aucune restriction.'
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> atelier4b [
	"The operational scenario rated as in the example of the fiche méthode n° 8 (p. 6-7), probability then difficulty. The text and the figure of the fiche leave out the probability of actions 2 and 8: 2 and 3 give the index 2 that its table finds for the third operating mode."

	| etude scenario |
	etude := self atelier4a.
	scenario := etude scenariosOperationnels first.
	etude journal executer: 'Exemple biotech, activité 4b' pendant: [
		#( #( 3 1 ) #( 2 2 ) #( 2 1 ) #( 4 1 ) #( 4 1 ) #( 1 2 ) #( 3 2 ) #( 3 1 ) #( 3 2 ) #( 4 3 ) #( 4 1 ) #( 3 3 ) ) doWithIndex: [ :cotes :i |
			(scenario actionNumero: i)
				probabilite: ((etude grilleCotation: 'probabilite') niveau: cotes first);
				difficulte: ((etude grilleCotation: 'difficulte') niveau: cotes second) ] ].
	^ etude
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> atelier4 [
	"The table of the guide (v1.5, p. 67): one operational scenario per attack path. The guide does not draw the last four (p. 66): they have neither actions nor operating modes. Their likelihoods are given without ratings: the study uses the express method; the ratings of SO1 stay."

	| etude scenario ajouter niveau |
	etude := self atelier4b.
	niveau := [ :rang | (etude echelleDe: 'vraisemblance') niveau: rang ].
	ajouter := [ :chemin :nom :rang :description |
	           | ca |
	           ca := etude cheminsAttaque detect: [ :c | c reference = chemin ].
	           etude ajouter: ((EbiosRMScenarioOperationnel libelle: nom)
			            chemin: ca scenario: (etude scenarioDe: ca);
			            description: description;
			            vraisemblanceDirecte: (niveau value: rang);
			            yourself) dans: #scenariosOperationnels ].
	etude journal executer: 'Exemple biotech, synthèse de l''atelier 4' pendant: [
		scenario := etude scenariosOperationnels first.
		scenario vraisemblanceDirecte: (niveau value: 3).
		ajouter
			value: 'CA2'
			value: 'Vol de travaux de R&D par le laboratoire'
			value: 2
			value: 'Un concurrent vole des travaux de recherche en créant un canal d''exfiltration de données sur le système d''information du laboratoire, qui détient une partie des travaux.'.
		ajouter
			value: 'CA3'
			value: 'Vol des travaux de R&D par le prestataire informatique'
			value: 4
			value: 'Le prestataire dispose de droits d''accès élevés sur le système d''information de la société, et la sécurité du sien est faible.'.
		ajouter
			value: 'CA4'
			value: 'Arrêt de la production par l''équipement de maintenance'
			value: 2
			value: 'Un activiste provoque un arrêt de la production industrielle par compromission de l''équipement de maintenance du fournisseur de matériel.'.
		ajouter
			value: 'CA5'
			value: 'Perturbation de la distribution par l''étiquetage'
			value: 1
			value: 'Un activiste perturbe la distribution de vaccins en modifiant leur étiquetage.' ].
	etude changerMethodeVraisemblance: 'expresse'.
	^ etude
]

{ #category : 'comparing' }
EbiosRMExempleBiotech class >> descriptionAtelier4De: etude [
	"One line per element of workshop 4, fields separated by ' | ' ; links by reference, by number in the scenario, or by name for the elements without reference; levels by their code."

	| lignes ligne texte ref nom niveau |
	lignes := OrderedCollection new.
	texte := [ :x | x ifNil: [ '' ] ifNotNil: [ x asString withUnixLineEndings copyReplaceAll: String lf with: ' ⏎ ' ] ].
	ref := [ :x | x ifNotNil: [ x reference ] ].
	nom := [ :x | x ifNotNil: [ x libelle ] ].
	niveau := [ :x | x ifNotNil: [ x texte ] ].
	ligne := [ :champs | lignes add: (' | ' join: (champs collect: [ :each | texte value: each ])) ].
	etude phasesAttaque do: [ :p | ligne value: { 'Phase'. p libelle. p description } ].
	etude categoriesActions do: [ :c | ligne value: { 'Catégorie d''actions'. c libelle. (nom value: c phase). c description } ].
	etude actionsElementaires do: [ :a |
		ligne value: {
				a reference.
				a libelle.
				(nom value: a categorie).
				(nom value: a phasePropre).
				a description } ].
	{ etude echelleDe: 'vraisemblance' } , etude grillesCotation do: [ :g |
		g niveaux do: [ :n |
			ligne value: {
					'Grille'.
					n texte.
					n libelle.
					n seuil.
					n description } ] ].
	etude elementsCotation do: [ :e |
		ligne value: {
				'Aide à la cotation'.
				e theme.
				e libelle.
				(' ; ' join: (e categories collect: [ :c | c libelle ])).
				e description } ].
	etude croisements do: [ :c | ligne value: { 'Croisement'. (niveau value: c probabilite). (niveau value: c difficulte). (niveau value: c vraisemblance) } ].
	ligne value: { 'Méthode'. etude methodeVraisemblance. etude algorithmeVraisemblance }.
	etude scenariosOperationnels do: [ :s |
		ligne value: {
				s reference.
				s libelle.
				(ref value: s scenarioStrategique).
				(ref value: s chemin).
				s libelleObjectif.
				s description.
				(niveau value: s vraisemblanceDirecte).
				(niveau value: s vraisemblanceForcee).
				(niveau value: (EbiosRMCalculVraisemblance scenario: s etude: etude) vraisemblance) }.
		s actions doWithIndex: [ :a :i |
			ligne value: {
					s reference , ' action ' , i printString.
					a libelle.
					(ref value: a actionElementaire).
					(nom value: a phasePropre).
					(ref value: a bienSupport).
					(s texteNumeros: a predecesseurs).
					a operateur.
					(s versObjectif identityIncludes: a).
					(niveau value: a probabilite).
					(niveau value: a difficulte).
					a description } ].
		s modes doWithIndex: [ :m :i |
			ligne value: {
					s reference , ' mode ' , i printString.
					m libelle.
					(s texteNumeros: m actions).
					(niveau value: m vraisemblanceDirecte).
					m description } ] ].
	^ lignes asArray
]

{ #category : 'comparing' }
EbiosRMExempleBiotech class >> ecartsAtelier4Avec: etude [
	"Workshops 1 to 4 compared with the example (#atelier4): the lines missing in etude (« attendu »), then those that the example lacks (« trouvé »)."

	| attendu trouve decrire |
	decrire := [ :e | (self descriptionAtelier1De: e) , (self descriptionAtelier2De: e) , (self descriptionAtelier3De: e) , (self descriptionAtelier4De: e) ].
	attendu := decrire value: self atelier4.
	trouve := decrire value: etude.
	^ (attendu reject: [ :each | trouve includes: each ] thenCollect: [ :each | 'attendu : ' , each ])
	  , (trouve reject: [ :each | attendu includes: each ] thenCollect: [ :each | 'trouvé : ' , each ])
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> ecrireAtelier3Dans: aFileReference [
	"Write workshops 1 to 3 of the example in aFileReference, for the acceptance of workshop 4."

	aFileReference parent ensureCreateDirectory.
	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :s | s nextPutAll: (EbiosRMFormatEtude new texteDe: self atelier3c) ]
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> atelier5a [
	"The risks R1 to R5 of the guide (v1.5, p. 72), one per attack path: the default is one per strategic scenario (T62)."

	| etude |
	etude := self atelier4.
	etude changerDecoupageRisques: 'chemin'.
	etude ajouterRisquesManquants.
	etude journal executer: 'Exemple biotech, activité 5a' pendant: [
		etude risques
			with: #( 'Un concurrent vole des informations de R&D grâce à un canal d''exfiltration direct'
			         'Un concurrent vole des informations de R&D en exfiltrant celles détenues par le laboratoire'
			         'Un concurrent vole des informations de R&D grâce à un canal d''exfiltration via le prestataire informatique'
			         'Un activiste provoque un arrêt de la production des vaccins en compromettant l''équipement de maintenance du fournisseur de matériel'
			         'Un activiste perturbe la distribution de vaccins en modifiant leur étiquetage' )
			do: [ :r :texte | r libelle: texte ] ].
	^ etude
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> atelier5b [
	"#atelier5a, then the treatment plan of the guide (v1.5, p. 77), typing errors aside. In the guide, the row on the encryption of the exchanges names no risk, and its « +++ » stands in the column of the owner: it is taken here as the cost, without risk nor owner."

	| etude |
	etude := self atelier5a.
	etude journal executer: 'Exemple biotech, activité 5b' pendant: [
		self lignesDuPlan do: [ :ligne |
			| m nombre |
			nombre := [ :texte | texte ifEmpty: [ nil ] ifNotEmpty: [ texte asInteger ] ].
			m := EbiosRMMesure libelle: ligne second.
			m
				categorie: ligne first;
				risques: ((ligne third substrings: ' ') collect: [ :ref | etude risques detect: [ :r | r reference = ref ] ]);
				responsable: (ligne at: 4);
				freins: (ligne at: 5);
				cout: (ligne at: 6);
				charge: (nombre value: (ligne at: 7));
				echeance: (nombre value: (ligne at: 8));
				priorite: ((ligne at: 9) ifEmpty: [ nil ]);
				statut: (ligne at: 10).
			etude ajouter: m dans: #mesures ] ].
	^ etude
]

{ #category : 'private' }
EbiosRMExempleBiotech class >> lignesDuPlan [
	"Category, measure, risks, owner, difficulties, cost, days, months, priority, status."

	^ #(
		    #( 'Gouvernance' 'Sensibilisation renforcée à l''hameçonnage par un prestataire spécialisé' 'R1' 'RSSI' 'Validation du CHSCT' '+' '' '6' '' 'En cours' )
		    #( 'Gouvernance' 'Audit de sécurité technique et organisationnel de l''ensemble du SI bureautique par PASSI' 'R1 R5' 'RSSI' '' '++' '10' '' 'P1' 'À lancer' )
		    #( 'Gouvernance' 'Intégration d''une clause de garantie d''un niveau de sécurité satisfaisant dans les contrats avec les prestataires et laboratoires' 'R2 R3 R4' 'Équipe juridique' 'Effectué au fil de l''eau à la renégociation des contrats' '++' '' '18' '' 'En cours' )
		    #( 'Gouvernance' 'Mise en place d''une procédure de signalement de tout incident de sécurité ayant lieu chez un prestataire ou un laboratoire' 'R2 R3 R4' 'RSSI / Équipe juridique' '' '++' '5' '' 'P2' 'À lancer' )
		    #( 'Gouvernance' 'Audit de sécurité organisationnel des prestataires et laboratoires clés. Mise en place et suivi des plans d''action consécutifs' 'R2 R3 R4' 'RSSI' 'Acceptation de la démarche par les prestataires et laboratoires' '++' '' '6' '' 'À lancer' )
		    #( 'Gouvernance' 'Limitation des données transmises aux laboratoires au juste besoin' 'R2' 'Équipe R&D' '' '+' '' '3' '' 'Terminé' )
		    #( 'Protection' 'Protection renforcée des données de R&D sur le SI (pistes : chiffrement, cloisonnement)' 'R1 R3' 'DSI' '' '+++' '' '9' '' 'En cours' )
		    #( 'Protection' 'Renforcement du contrôle d''accès physique au bureau R&D' 'R1' 'Équipe sûreté' '' '++' '' '3' '' 'Terminé' )
		    #( 'Protection' 'Renforcement de la sécurité du système industriel selon les recommandations de l''ANSSI' 'R4 R5' 'RSSI/DSI' 'Stratégie et plan d''action à définir et valider' '' '' '12' '' 'À lancer' )
		    #( 'Protection' 'Chiffrement des échanges de données avec les laboratoires' '' '' '' '+++' '' '9' '' 'À lancer' )
		    #( 'Défense' 'Surveillance renforcée des flux entrants et sortants (sonde IDS). Analyse des journaux d''événements à l''aide d''un outil.' 'R1' 'DSI' 'Achat d''un outil, budget à provisionner' '++' '' '9' '' 'À lancer' )
		    #( 'Résilience' 'Renforcement du plan de continuité d''activité' 'R4 R5' 'Équipe continuité d''activité' '' '++' '' '6' '' 'En cours' ) )
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> atelier5c [
	"#atelier5b, then the residual risks of the guide (v1.5, p. 80): R1, R2 and R3 one likelihood level lower, R4 as well, R5 at its place. The sheet of R3 takes up what the guide says of it (p. 80-81); the guide fills in none."

	| etude vraisemblance r3 |
	etude := self atelier5b.
	vraisemblance := etude echelleDe: 'vraisemblance'.
	etude journal executer: 'Exemple biotech, activité 5c' pendant: [
		#( 2 1 3 1 ) doWithIndex: [ :rang :i | (etude risques at: i) reevaluerGravite: nil vraisemblance: (vraisemblance niveau: rang) ].
		r3 := etude risques third.
		r3
			libelleResiduel: 'Un concurrent vole encore des informations de R&D par le prestataire informatique';
			descriptionResiduelle: 'La direction maintient ce risque à un niveau élevé malgré les mesures prévues : le prestataire informatique est relativement opposé à leur mise en place.';
			vulnerabilitesResiduelles: 'Droits d''accès élevés du prestataire ; sécurité insuffisante de son système d''information';
			facteursAggravants: 'Changement profond des méthodes de travail du prestataire';
			suiviResiduel: 'Entrer dans le capital du prestataire pour modifier la gouvernance en matière de sécurité numérique ; sinon, changer de prestataire' ].
	^ etude
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> atelier5 [
	"The whole example, for the acceptance of workshop 5 (outils/recette-atelier5.sh, J53): #atelier5c, whose page 5d keeps the outline of the guide."

	^ self atelier5c
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> ecrireAtelier4Dans: aFileReference [
	"Write workshops 1 to 4 of the example in aFileReference, for the acceptance of workshop 5."

	aFileReference parent ensureCreateDirectory.
	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :s | s nextPutAll: (EbiosRMFormatEtude new texteDe: self atelier4) ]
]

{ #category : 'comparing' }
EbiosRMExempleBiotech class >> descriptionAtelier5De: etude [
	"One line per element of workshop 5, fields separated by ' | ' ; links by reference, levels by their code. The follow-up text (5d) is left out: the example has none."

	| lignes texte refs niveau ligne |
	lignes := OrderedCollection new.
	texte := [ :x | x ifNil: [ '' ] ifNotNil: [ x asString withUnixLineEndings copyReplaceAll: String lf with: ' ⏎ ' ] ].
	refs := [ :desElements | ', ' join: (desElements collect: [ :x | x reference ]) ].
	niveau := [ :x | x ifNotNil: [ x texte ] ].
	ligne := [ :champs | lignes add: (' | ' join: (champs collect: [ :each | texte value: each ])) ].
	etude risques do: [ :r |
		ligne value: { r reference. r libelle. r description. (r origine ifNotNil: [ :o | o reference ]). (niveau value: r gravite). (niveau value: r vraisemblance). (r evaluation: #strategie) texte. ((r evaluation: #strategie) justification ifNil: [ '' ]) }.
		ligne value: { r referenceResiduelle. r libelleResiduel. (niveau value: r graviteResiduelle). (niveau value: r vraisemblanceResiduelle). r niveauResiduel. r justificationResiduelle }.
		ligne value: { r referenceResiduelle , ' fiche'. r descriptionResiduelle. r vulnerabilitesResiduelles. r facteursAggravants. r suiviResiduel } ].
	etude casesStrategie do: [ :c | ligne value: { 'Case'. (niveau value: c gravite). (niveau value: c vraisemblance). c strategie } ].
	etude mesures do: [ :m |
		ligne value: { m reference. m libelle. m categorie. (refs value: m risques). (refs value: m elements). m responsable. m freins. m cout. m charge. m echeance. m priorite. m statut. m avancement. m commentaires. (m mesureEcosysteme ifNotNil: [ :e | e reference ]) } ].
	^ lignes asArray
]

{ #category : 'comparing' }
EbiosRMExempleBiotech class >> ecartsAtelier5Avec: etude [
	"Workshops 1 to 5 compared with the example (#atelier5): the lines missing in etude (« attendu »), then those that the example lacks (« trouvé »)."

	| attendu trouve |
	attendu := self descriptionAtelier5De: self atelier5.
	trouve := self descriptionAtelier5De: etude.
	^ (self ecartsAtelier4Avec: etude) , (attendu reject: [ :each | trouve includes: each ] thenCollect: [ :each | 'attendu : ' , each ])
	  , (trouve reject: [ :each | attendu includes: each ] thenCollect: [ :each | 'trouvé : ' , each ])
]

{ #category : 'examples' }
EbiosRMExempleBiotech class >> ecrireAtelier5Dans: aFileReference [
	"Write the whole example in aFileReference, for the trial of the package (outils/essai-paquet.sh)."

	aFileReference parent ensureCreateDirectory.
	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :s | s nextPutAll: (EbiosRMFormatEtude new texteDe: self atelier5) ]
]
