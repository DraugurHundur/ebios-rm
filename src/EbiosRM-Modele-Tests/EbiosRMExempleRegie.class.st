"
I build an invented study, a municipal water service, to try the requests to conversational robots (J69, J70). Unlike the example of the guide, no robot can have read it: the place, the organisation and its systems do not exist.

	EbiosRMExempleRegie jusqua: '5b'

gives the study once the activities up to 5b are done.
"
Class {
	#name : 'EbiosRMExempleRegie',
	#superclass : 'Object',
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'examples' }
EbiosRMExempleRegie class >> contexte [
	"What a user would write in their own words."

	^ 'La régie des eaux du Val d''Ambre produit et distribue l''eau potable de douze communes de montagne, environ 38 000 habitants en hiver et 90 000 en été. Elle compte 45 agents. Une petite équipe pilote à distance, depuis un poste de conduite, les captages, une usine de traitement et une trentaine de réservoirs. Les compteurs des abonnés transmettent leurs relevés par radio. Un intégrateur assure la maintenance des automates, un autre prestataire héberge la facturation. L''étude porte sur la production et la distribution de l''eau, avec les services numériques rendus aux abonnés.'
]

{ #category : 'examples' }
EbiosRMExempleRegie class >> jusqua: unCode [

	| etude |
	etude := EbiosRMEtude nouvelle.
	etude journal executer: 'Exemple de la régie des eaux' pendant: [
		etude
			nom: 'Régie des eaux du Val d''Ambre (étude fictive)';
			mention: 'Sensible'.
		unCode >= '4a' ifTrue: [ etude changerMethodeVraisemblance: 'avancee' ].
		#( '1b' '1c' '1d' '2a' '3a' '3b' '4a' '4b' '5b' ) do: [ :code | code <= unCode ifTrue: [ self perform: ('activite' , code , 'Dans:') asSymbol with: etude ] ] ].
	^ etude
]

{ #category : 'private' }
EbiosRMExempleRegie class >> activite1bDans: etude [

	| produire abonnes valeurs |
	produire := etude ajouter: (EbiosRMMission libelle: 'Produire et distribuer l''eau potable' description: 'Capter, traiter, stocker et distribuer l''eau de douze communes') dans: #missions.
	abonnes := etude ajouter: (EbiosRMMission libelle: 'Servir les abonnés' description: 'Relever, facturer et informer les abonnés') dans: #missions.
	valeurs := {
		           { 'Traitement de l''eau'. 'Processus'. 'Filtration, désinfection et dosage des produits à l''usine'. 'Responsable de l''usine'. produire }.
		           { 'Distribution de l''eau'. 'Processus'. 'Remplissage des réservoirs, pression et sectorisation du réseau'. 'Responsable du réseau'. produire }.
		           { 'Résultats de la surveillance sanitaire'. 'Information'. 'Mesures de chlore et de turbidité, analyses, historique réglementaire'. 'Responsable qualité de l''eau'. produire }.
		           { 'Relève et facturation'. 'Processus'. 'Collecte des index de consommation, factures et paiements'. 'Responsable clientèle'. abonnes } } collect: [ :l |
		           etude
			           ajouter: ((EbiosRMValeurMetier libelle: l first nature: l second)
					            description: l third;
					            proprietaire: l fourth;
					            missions: { l fifth };
					            yourself)
			           dans: #valeursMetier ].
	{
		{ 'Supervision et poste de conduite'. 'Logiciel de supervision, postes des opérateurs, astreinte à distance'. 'Responsable de l''usine'. #( 1 2 ) }.
		{ 'Automates de l''usine et des réservoirs'. 'Automates reliés par radio ou par le réseau mobile'. 'Intégrateur'. #( 1 2 ) }.
		{ 'Analyseurs en ligne et serveur de mesures'. 'Capteurs de chlore et de turbidité, serveur d''historique'. 'Responsable qualité de l''eau'. #( 3 ) }.
		{ 'Compteurs communicants'. 'Compteurs radio et concentrateurs'. 'Responsable clientèle'. #( 4 ) }.
		{ 'Logiciel de facturation hébergé'. 'Application et portail des abonnés, chez un hébergeur'. 'Hébergeur de la facturation'. #( 4 ) } } do: [ :l |
		etude
			ajouter: ((EbiosRMBienSupport libelle: l first description: l second proprietaire: l third)
					 valeursMetier: (l fourth collect: [ :i | valeurs at: i ]);
					 yourself)
			dans: #biensSupports ]
]

{ #category : 'private' }
EbiosRMExempleRegie class >> activite1cDans: etude [

	{
		{ 1. 'Une eau mal désinfectée est distribuée'. 4. #( 'Impacts sur la sécurité ou la santé des personnes' 'Impacts juridiques' ) }.
		{ 2. 'L''eau est coupée plus d''une journée dans plusieurs communes'. 3. #( 'Impacts sur les missions et services de l''organisme' 'Impacts sur l''image et la confiance' ) }.
		{ 3. 'Les mesures sanitaires sont falsifiées'. 4. #( 'Impacts sur la sécurité ou la santé des personnes' ) }.
		{ 4. 'Les données des abonnés sont divulguées'. 2. #( 'Impacts juridiques' 'Impacts sur l''image et la confiance' ) } } do: [ :l |
		etude
			ajouter: ((EbiosRMEvenementRedoute libelle: l second valeurMetier: (etude valeursMetier at: l first))
					 gravite: ((etude echelleDe: 'gravite') niveau: l third);
					 impacts: l fourth;
					 yourself)
			dans: #evenementsRedoutes ]
]

{ #category : 'private' }
EbiosRMExempleRegie class >> activite1dDans: etude [

	| charte |
	charte := etude ajouter: (EbiosRMReferentiel libelle: 'Charte de sécurité de la régie' type: 'Règles de sécurité internes') dans: #referentiels.
	(charte ajouterExigence: 'Les accès à distance des prestataires sont ouverts à la demande') justification: 'Accès permanent de l''intégrateur'.
	(charte ajouterExigence: 'Les programmes des automates sont sauvegardés') respectee: true
]

{ #category : 'private' }
EbiosRMExempleRegie class >> activite2aDans: etude [

	| categorie |
	categorie := [ :liste :nom | liste detect: [ :c | c libelle = nom ] ].
	{
		{ 'Groupe de rançonneurs'. 'Groupe criminel'. 'Bloquer la facturation et la supervision pour obtenir une rançon'. 'Gain financier' }.
		{ 'Opposants à un projet de retenue d''eau'. 'Activiste'. 'Perturber la distribution pendant la saison touristique pour attirer l''attention sur le partage de l''eau'. 'Perturbation de l''activité' }.
		{ 'Ancien agent mécontent'. 'Collaborateur'. 'Dérégler le traitement pour discréditer la direction'. 'Atteinte à l''image' } } do: [ :l |
		| source |
		source := etude ajouter: (EbiosRMSourceRisque libelle: l first categorie: (categorie value: etude categoriesSources value: l second)) dans: #sourcesRisque.
		etude ajouter: (EbiosRMCouple source: source objectif: l third categorie: (categorie value: etude categoriesObjectifs value: l fourth)) dans: #couples ]
]

{ #category : 'private' }
EbiosRMExempleRegie class >> activite3aDans: etude [

	etude couples do: [ :c | c priorite: 'P1' ].
	{
		{ 'Intégrateur des automates'. 'Prestataires'. 'Maintient les automates et la supervision, avec un accès à distance permanent'. #( 3 4 2 3 ). true }.
		{ 'Hébergeur de la facturation'. 'Prestataires'. 'Héberge la facturation et le portail des abonnés'. #( 2 3 3 3 ). true }.
		{ 'Laboratoire d''analyses agréé'. 'Partenaires'. 'Analyse les prélèvements et dépose ses résultats sur le serveur de mesures'. #( 3 1 2 4 ). false } } do: [ :l |
		| partie |
		partie := etude
			          ajouter: ((EbiosRMPartiePrenante libelle: l first categorie: (etude categoriesPartiesPrenantes detect: [ :c | c libelle = l second ]))
					           description: l third;
					           yourself)
			          dans: #partiesPrenantes.
		etude criteresDangerosite with: l fourth do: [ :critere :n | partie niveau: (critere niveau: n) pour: critere ].
		partie critique: l fifth ]
]

{ #category : 'private' }
EbiosRMExempleRegie class >> activite3bDans: etude [

	| integrateur hebergeur |
	integrateur := etude partiesPrenantes first.
	hebergeur := etude partiesPrenantes second.
	{
		{ 1. 'Des rançonneurs paralysent la régie'. {
			('Par l''accès de l''intégrateur' -> { ('Compromission de l''accès à distance de l''intégrateur' -> integrateur). ('Arrêt de la supervision et coupure d''eau' -> (etude evenementsRedoutes at: 2)) }).
			('Par l''hébergeur de la facturation' -> { ('Compromission de l''hébergeur' -> hebergeur). ('Vol des données des abonnés' -> (etude evenementsRedoutes at: 4)) }) } }.
		{ 3. 'Un ancien agent dérègle le traitement de l''eau'. {
			('Directement sur le poste de conduite' -> { ('Modification des consignes de désinfection' -> (etude evenementsRedoutes at: 1)) }) } } } do: [ :l |
		| scenario |
		scenario := etude ajouter: (EbiosRMScenarioStrategique libelle: l second couple: (etude couples at: l first)) dans: #scenariosStrategiques.
		l third do: [ :c |
			| chemin |
			chemin := scenario ajouter: (EbiosRMCheminAttaque libelle: c key) dans: #chemins.
			c value do: [ :e |
				chemin
					ajouter: ((e value isKindOf: EbiosRMPartiePrenante)
							 ifTrue: [ EbiosRMEvenementStrategique libelle: e key partiePrenante: e value ]
							 ifFalse: [ EbiosRMEvenementStrategique libelle: e key evenementRedoute: e value ])
					dans: #evenements ] ] ]
]

{ #category : 'private' }
EbiosRMExempleRegie class >> activite4aDans: etude [
	"Two scenarios, for the first and the third path; the second one stays without, for the request of activity 4a."

	{
		{ 1. 1. 'Blocage de la supervision par l''accès de l''intégrateur'. 'Supervision inutilisable et rançon demandée'. {
			{ 'Repérer l''intégrateur dans les marchés publics'. 'AE1'. nil. #(  ) }.
			{ 'Piéger un technicien de l''intégrateur par la messagerie'. 'AE5'. nil. #( 1 ) }.
			{ 'Entrer par l''accès à distance permanent'. 'AE10'. 1. #( 2 ) }.
			{ 'Atteindre les postes de conduite et les sauvegardes'. 'AE18'. 1. #( 3 ) }.
			{ 'Chiffrer la supervision'. nil. 1. #( 4 ) } }. 'Par un technicien piégé' }.
		{ 2. 1. 'Dérèglement de la désinfection avec un compte oublié'. 'Eau mal désinfectée distribuée'. {
			{ 'Vérifier que son ancien compte fonctionne encore'. 'AE10'. 1. #(  ) }.
			{ 'Se connecter par l''accès d''astreinte'. 'AE10'. 1. #( 1 ) }.
			{ 'Modifier les consignes de chlore et masquer l''alarme'. nil. 2. #( 2 ) } }. 'Avec l''ancien compte d''astreinte' } } do: [ :l |
		| strategique scenario |
		strategique := etude scenariosStrategiques at: l first.
		scenario := etude
			            ajouter: ((EbiosRMScenarioOperationnel libelle: l third)
					             chemin: (strategique chemins at: l second) scenario: strategique;
					             yourself)
			            dans: #scenariosOperationnels.
		l fifth do: [ :a |
			scenario
				ajouter: (EbiosRMActionScenario
						 libelle: a first
						 action: (a second ifNotNil: [ :r | etude actionsElementaires detect: [ :x | x reference = r ] ])
						 bienSupport: (a third ifNotNil: [ :i | etude biensSupports at: i ]))
				dans: #actions ].
		l fifth withIndexDo: [ :a :i |
			scenario predecesseursDe: (scenario actionNumero: i) sont: (a fourth collect: [ :n | scenario actionNumero: n ]) ].
		scenario libelleObjectif: l fourth.
		scenario mener: scenario actions last aLObjectif: true.
		scenario ajouter: ((EbiosRMModeOperatoire libelle: l sixth) actions: scenario actions; yourself) dans: #modes ]
]

{ #category : 'private' }
EbiosRMExempleRegie class >> activite4bDans: etude [

	etude scenariosOperationnels with: #( #( #( 4 1 ) #( 3 2 ) #( 4 1 ) #( 3 2 ) #( 4 2 ) ) #( #( 3 1 ) #( 3 1 ) #( 2 3 ) ) ) do: [ :scenario :cotes |
		scenario actions with: cotes do: [ :a :c |
			a
				probabilite: ((etude grilleCotation: 'probabilite') niveau: c first);
				difficulte: ((etude grilleCotation: 'difficulte') niveau: c second) ] ]
]

{ #category : 'private' }
EbiosRMExempleRegie class >> activite5bDans: etude [
	"The risks come from the scenarios (one each); three measures, one of them on the consequences."

	etude ajouterRisquesManquantsParChemin: false.
	{
		{ 'Ouvrir l''accès de l''intégrateur à la demande seulement, avec un second facteur'. 'Protection'. #( 1 ) }.
		{ 'Fermer les comptes le jour du départ d''un agent'. 'Gouvernance'. #( 2 ) }.
		{ 'Garder une conduite manuelle de l''usine, essayée deux fois par an'. 'Résilience'. #( 1 2 ) } } do: [ :l |
		etude
			ajouter: ((EbiosRMMesure libelle: l first)
					 categorie: (EbiosRMMesure categories detect: [ :c | c includesSubstring: l second caseSensitive: false ] ifNone: [ EbiosRMMesure categories first ]);
					 risques: (l third collect: [ :i | etude risques at: i ]);
					 yourself)
			dans: #mesures ]
]
