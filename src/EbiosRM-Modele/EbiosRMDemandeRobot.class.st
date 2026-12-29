"
I am a request that the user copies to a conversational robot (J62, J68): the task, the rules of the method, what the user chose to give of the study, and the format of the answer, that of EbiosRMImportLie (J66).

	(EbiosRMDemandeRobot toutesPour: etude) do: [ :d | d titre ].
	demande := EbiosRMDemandeRobot pour: '1c' etude: etude.
	demande contenu: #valeursMetier coche: true.
	demande contexte: 'Une PME qui fabrique des vélos.'.
	demande texte.

I only write a text: the application sends nothing (D13). Without a choice of the user, nothing of the study is in it, not even its name (D14); the fields of the answer that would refer to what is left out are not asked. As soon as something of the study is in the text, its protection marking heads it, as in every export.
The answer goes to the import of linked tables, or to that of the page (#destination).
A request is described by a class method named demande and its activity (#demande1cPour:).
"
Class {
	#name : 'EbiosRMDemandeRobot',
	#superclass : 'Object',
	#instVars : [
		'etude',
		'code',
		'titre',
		'tache',
		'contenus',
		'modele',
		'reserve',
		'contexte',
		'avecDescriptions',
		'liens',
		'destination',
		'parNom'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demande1cPour: uneEtude [

	^ (self etude: uneEtude code: '1c' titre: 'Proposer des événements redoutés')
		  tache: 'Propose des événements redoutés pour les valeurs métier : un ou deux par valeur métier. Chaque événement porte sur une seule atteinte : par exemple, l''altération et l''indisponibilité font deux événements. Un événement redouté dit l''atteinte crainte (disponibilité, intégrité, confidentialité, traçabilité), du point de vue de l''organisation, sans décrire l''attaque ni son auteur. Pense aux conséquences indirectes : une information fausse peut cacher un danger. Donne ses impacts, choisis si possible parmi : '
			  , (' ; ' join: EbiosRMEvenementRedoute typesImpacts) , '.';
		  tacheSi: #echelleGravite texte: 'Donne aussi sa gravité, sur l''échelle ci-dessous. Elle se juge sur les seuls impacts, si l''événement se produit : ni sa vraisemblance ni les mesures en place ne la réduisent.';
		  contenu: #missions titre: 'Missions' elements: uneEtude missions utilite: nil;
		  contenu: #valeursMetier titre: 'Valeurs métier' elements: uneEtude valeursMetier utilite: 'les propositions ne seront pas rattachées aux valeurs métier de l''étude';
		  contenu: #echelleGravite titre: 'Échelle de gravité' elements: ((uneEtude echelleDe: 'gravite') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ]) utilite: 'la gravité ne sera pas proposée';
		  contenu: #evenementsRedoutes titre: 'Événements redoutés déjà dans l''étude, à ne pas répéter' elements: uneEtude evenementsRedoutes utilite: 'des événements déjà saisis pourront être proposés de nouveau';
		  reserve: 'justification';
		  modele: [ :d |
			  d objet: {
					  ('evenementsRedoutes' -> { (d objet: {
							   ('libelle' -> '…').
							   (#valeursMetier -> ('valeurMetier' -> 'VM1')).
							   ('impacts' -> #( '…' '…' )).
							   (#echelleGravite -> ('gravite' -> 'G…')).
							   ('justification' -> '…') }) }) } ];
		  yourself
]

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demande1bPour: uneEtude [

	^ (self etude: uneEtude code: '1b' titre: 'Proposer des missions, des valeurs métier et des biens supports')
		  tache: 'Propose le périmètre métier et technique de l''étude : une à trois missions, trois à six valeurs métier et les biens supports qui les portent. Une mission dit la raison d''être de l''objet étudié. Une valeur métier est un processus ou une information dont dépend une mission : ce que l''on veut protéger, jamais un matériel ni un logiciel. Deux valeurs métier ne se recouvrent pas. Un bien support est ce sur quoi repose une valeur métier : système, logiciel, réseau, local, équipe ou prestataire. Regroupe : une étude reste lisible avec cinq à dix biens supports. La nature d''une valeur métier est « Processus » ou « Information ». Le propriétaire est une fonction, jamais le nom d''une personne.';
		  contenu: #missions titre: 'Missions déjà dans l''étude, à ne pas répéter' elements: uneEtude missions utilite: nil;
		  contenu: #valeursMetier titre: 'Valeurs métier déjà dans l''étude, à ne pas répéter' elements: uneEtude valeursMetier utilite: nil;
		  contenu: #biensSupports titre: 'Biens supports déjà dans l''étude, à ne pas répéter' elements: uneEtude biensSupports utilite: nil;
		  liens: 'Dans « missions » et « valeursMetier », recopie exactement le libellé de l''élément que tu proposes.';
		  reserve: 'description';
		  modele: [ :d |
			  d objet: {
					  ('missions' -> { (d objet: { ('libelle' -> 'Nom de la mission'). ('description' -> '…') }) }).
					  ('valeursMetier' -> { (d objet: {
							   ('libelle' -> 'Nom de la valeur métier').
							   ('nature' -> 'Processus').
							   ('description' -> '…').
							   ('proprietaire' -> '…').
							   ('missions' -> #( 'Nom de la mission' )) }) }).
					  ('biensSupports' -> { (d objet: {
							   ('libelle' -> 'Nom du bien support').
							   ('description' -> '…').
							   ('proprietaire' -> '…').
							   ('valeursMetier' -> #( 'Nom de la valeur métier' )) }) }) } ];
		  yourself
]

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demande1dPour: uneEtude [
	"The robot cannot know the gaps: it only says what to check. The text of the frameworks is not asked for."

	^ (self etude: uneEtude code: '1d' titre: 'Proposer des exigences à vérifier dans le socle')
		  tache: 'Propose cinq à dix exigences de sécurité à vérifier en priorité, compte tenu de l''objet étudié. Une exigence est une règle dont on peut dire « appliquée » ou « non appliquée » : « Les comptes des personnes parties sont fermés le jour même », et non « Encadrer les départs ». Écris-la avec tes mots : ne recopie pas le texte d''un guide ou d''une norme, et ne cite pas de numéro de règle. Le commentaire dit pourquoi elle compte ici, et la question à poser pour savoir si elle est appliquée. Tu ne sais pas si l''organisation l''applique : ne le suppose pas, dans un sens ni dans l''autre.';
		  contenu: #referentiels titre: 'Référentiels du socle' elements: uneEtude referentiels utilite: nil;
		  contenu: #biensSupports titre: 'Biens supports' elements: uneEtude biensSupports utilite: 'les exigences ne tiendront pas compte des biens supports de l''étude';
		  contenu: #exigences titre: 'Exigences déjà dans l''étude, à ne pas répéter' elements: (uneEtude referentiels flatCollect: [ :r | r exigences ]) utilite: 'des exigences déjà saisies pourront être proposées de nouveau';
		  pourLaPage;
		  reserve: 'Commentaire ou justification';
		  modele: [ :d | { (d objet: { ('Exigence' -> '…'). ('Commentaire ou justification' -> 'À vérifier : …') }) } ];
		  yourself
]

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demande2aPour: uneEtude [

	^ (self etude: uneEtude code: '2a' titre: 'Proposer des sources de risque et des objectifs visés')
		  tache: 'Propose trois à cinq sources de risque, chacune avec un ou deux objectifs visés. Une source de risque est une personne ou un groupe qui pourrait vouloir nuire à l''organisation, ou en tirer profit. Un objectif visé dit ce qu''elle cherche à obtenir ou à provoquer, et dans quel but, sans la technique d''attaque ni le chemin suivi : « Obtenir une rançon », et non « Obtenir une rançon en chiffrant les serveurs ». Une erreur, une panne ou une catastrophe naturelle n''est pas une source de risque ici ; un tiers à qui l''on vole son accès non plus : l''attaquant ne fait que passer par lui. Choisis des couples plausibles pour cette organisation, et différents entre eux ; n''accuse aucune organisation ni aucune personne réelle, ni un prestataire ou un partenaire précis cité ci-dessous.';
		  tacheSi: #categoriesSources texte: 'Donne à chaque source de risque une catégorie de la liste ci-dessous, recopiée telle quelle.';
		  tacheSi: #categoriesObjectifs texte: 'Donne à chaque objectif visé une catégorie de sa liste, recopiée telle quelle.';
		  contenu: #missions titre: 'Missions' elements: uneEtude missions utilite: nil;
		  contenu: #valeursMetier titre: 'Valeurs métier' elements: uneEtude valeursMetier utilite: 'les objectifs visés ne tiendront pas compte des valeurs métier de l''étude';
		  contenu: #evenementsRedoutes titre: 'Événements redoutés' elements: uneEtude evenementsRedoutes utilite: nil;
		  contenu: #categoriesSources titre: 'Catégories de sources de risque' elements: uneEtude categoriesSources utilite: 'les sources de risque n''auront pas de catégorie';
		  contenu: #categoriesObjectifs titre: 'Catégories d''objectifs visés' elements: uneEtude categoriesObjectifs utilite: 'les objectifs visés n''auront pas de catégorie';
		  contenu: #couples titre: 'Couples source de risque / objectif visé déjà dans l''étude, à ne pas répéter' elements: uneEtude couples utilite: nil;
		  liens: 'Dans « source », recopie exactement le libellé de la source de risque que tu proposes.';
		  reserve: 'description';
		  modele: [ :d |
			  d objet: {
					  ('sourcesRisque' -> { (d objet: {
							   ('libelle' -> 'Nom de la source de risque').
							   (#categoriesSources -> ('categorie' -> (self exempleDe: uneEtude categoriesSources))).
							   ('description' -> '…') }) }).
					  ('couples' -> { (d objet: {
							   ('source' -> 'Nom de la source de risque').
							   ('libelle' -> 'Objectif visé').
							   (#categoriesObjectifs -> ('categorie' -> (self exempleDe: uneEtude categoriesObjectifs))) }) }) } ];
		  yourself
]

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demande2bPour: uneEtude [
	"The relevance is not asked: the application computes it."

	^ (self etude: uneEtude code: '2b' titre: 'Proposer l''évaluation des couples')
		  tache: 'Évalue chaque couple source de risque / objectif visé ci-dessous selon trois critères, chacun sur l''échelle : '
			  , (', ' join: EbiosRMCouple niveaux)
			  , '. La motivation : l''intérêt de la source de risque à atteindre cet objectif contre cette organisation. Les ressources : ses moyens financiers, ses compétences, son temps et son outillage. L''activité : est-elle active aujourd''hui contre des organisations de ce secteur ou de ce territoire ? Juge chaque critère séparément, et sers-toi de toute l''échelle. La justification donne la raison de chacune des trois cotes. Ne cite ni rapport, ni chiffre, ni incident dont tu n''es pas certain.';
		  contenu: #couples titre: 'Couples source de risque / objectif visé' elements: uneEtude couples utilite: 'le robot n''a rien à évaluer';
		  contenu: #missions titre: 'Missions' elements: uneEtude missions utilite: nil;
		  contenu: #valeursMetier titre: 'Valeurs métier' elements: uneEtude valeursMetier utilite: nil;
		  pourLaPage;
		  reserve: 'Justification';
		  modele: [ :d |
			  { (d objet: {
					   ('Couple' -> 'SR1 / OV1').
					   ('Motivation' -> 'un niveau de l''échelle').
					   ('Ressources' -> 'un niveau de l''échelle').
					   ('Activité' -> 'un niveau de l''échelle').
					   ('Justification' -> '…') }) } ];
		  texteDe: #couples par: [ :c | c designationCourte , ' : ' , (c source ifNil: [ '' ] ifNotNil: [ :s | (s libelle ifNil: [ '' ]) , ' / ' ]) , (c libelle ifNil: [ '' ]) ];
		  yourself
]

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demande3aPour: uneEtude [
	"The dangerousness is not asked: the application computes it."

	^ (self etude: uneEtude code: '3a' titre: 'Proposer des parties prenantes de l''écosystème')
		  tache: 'Propose quatre à huit parties prenantes de l''écosystème : les organisations ou les services, internes ou externes, en relation avec l''objet étudié, et par lesquels une attaque pourrait passer. L''équipe qui exploite elle-même l''objet étudié n''en est pas une. Une partie prenante est un rôle (« Hébergeur de la messagerie »), jamais une entreprise ni une personne nommée. La description dit la relation : ce qu''elle fournit ou reçoit, et l''accès que cela suppose.';
		  tacheSi: #categories texte: 'Donne à chacune une catégorie de la liste ci-dessous, recopiée telle quelle.';
		  tacheSi: #criteres texte: 'Donne-lui un niveau pour chaque critère ci-dessous, et explique ces niveaux dans la justification. Quand rien ne permet de juger, ne suppose jamais un bon niveau : donne 1 en maturité cyber et 2 en confiance, et dis-le.';
		  contenu: #missions titre: 'Missions' elements: uneEtude missions utilite: nil;
		  contenu: #valeursMetier titre: 'Valeurs métier' elements: uneEtude valeursMetier utilite: nil;
		  contenu: #biensSupports titre: 'Biens supports' elements: uneEtude biensSupports utilite: 'les propositions ne tiendront pas compte des biens supports de l''étude';
		  contenu: #categories titre: 'Catégories de parties prenantes' elements: uneEtude categoriesPartiesPrenantes utilite: 'les parties prenantes n''auront pas de catégorie';
		  contenu: #criteres titre: 'Critères de dangerosité' elements: uneEtude criteresDangerosite utilite: 'les critères de dangerosité ne seront pas évalués';
		  contenu: #partiesPrenantes titre: 'Parties prenantes déjà dans l''étude, à ne pas répéter' elements: uneEtude partiesPrenantes utilite: nil;
		  texteDe: #criteres par: [ :c |
			  c nom , ' (champ « ' , c code , ' ») : ' , (' ; ' join: (c niveaux collect: [ :n | n valeur printString , ' = ' , (n description asString trimRight: [ :x | x = $. or: [ x isSeparator ] ]) ])) ];
		  reserve: 'justification';
		  modele: [ :d |
			  d objet: { ('partiesPrenantes' -> { (d objet: {
							   ('libelle' -> '…').
							   (#categories -> ('categorie' -> (self exempleDe: uneEtude categoriesPartiesPrenantes))).
							   ('description' -> '…') } , (uneEtude criteresDangerosite collect: [ :c | #criteres -> (c code -> 'un nombre') ]) asArray , { ('justification' -> '…') }) }) } ];
		  yourself
]

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demande3cPour: uneEtude [

	| critiques |
	critiques := uneEtude partiesPrenantesCritiques ifEmpty: [ uneEtude partiesPrenantes ].
	^ (self etude: uneEtude code: '3c' titre: 'Proposer des mesures sur l''écosystème')
		  tache: 'Propose des mesures de sécurité sur l''écosystème : une à trois par partie prenante. Une mesure réduit la dangerosité d''une partie prenante : dépendre moins d''elle, limiter ses accès, élever sa maturité ou la confiance (contrat, audit, contrôle). Elle s''adresse à l''organisation, qui peut la décider. Indique les chemins d''attaque qu''elle rend plus difficiles. Pense aussi à pouvoir se passer un temps de la partie prenante. La description dit comment mettre la mesure en œuvre et nomme le critère amélioré : dépendance, pénétration, maturité cyber ou confiance.';
		  contenu: #partiesPrenantes titre: 'Parties prenantes concernées' elements: critiques utilite: 'les mesures ne seront rattachées à aucune partie prenante';
		  contenu: #chemins titre: 'Chemins d''attaque stratégiques' elements: uneEtude cheminsAttaque utilite: 'les mesures ne seront rattachées à aucun chemin d''attaque';
		  contenu: #mesures titre: 'Mesures sur l''écosystème déjà dans l''étude, à ne pas répéter' elements: uneEtude mesuresEcosysteme utilite: nil;
		  texteDe: #chemins par: [ :c | self texteDeChemin: c ];
		  reserve: 'description';
		  modele: [ :d |
			  d objet: { ('mesuresEcosysteme' -> { (d objet: {
							   ('libelle' -> '…').
							   (#partiesPrenantes -> ('partiePrenante' -> 'F1')).
							   (#chemins -> ('chemins' -> #( 'CA1' ))).
							   ('description' -> '…') }) }) } ];
		  yourself
]

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demande4aPour: uneEtude [
	"At the level of the method: what an attack does, not how to do it."

	| sans |
	sans := uneEtude cheminsAttaque reject: [ :c | uneEtude scenariosOperationnels anySatisfy: [ :s | s chemin == c ] ].
	^ (self etude: uneEtude code: '4a' titre: 'Proposer des scénarios opérationnels')
		  tache: 'Propose un scénario opérationnel pour chaque chemin d''attaque ci-dessous. Un scénario est une suite de cinq à dix actions, de la reconnaissance à l''objectif : « predecesseurs » donne les numéros des actions qui précèdent chacune, dans l''ordre de la liste, à partir de 1 ; la première n''en a pas. « versObjectif » donne les numéros des actions qui atteignent l''objectif. Un mode opératoire est une des façons de parcourir le graphe : la liste des numéros de ses actions, de la première à celle qui atteint l''objectif. Donne un à trois modes opératoires ; le libellé de chacun dit ce qui le distingue. Les actions conviennent à l''attaquant et à son objectif : pars de ce qu''il sait et de ce qu''il a déjà. Reste au niveau de l''analyse de risques : dis ce que fait l''attaquant, sans outil, commande ni procédure détaillée.';
		  tacheSi: #actionsElementaires texte: 'Rattache chaque action à une action élémentaire de la base ci-dessous, par sa référence.';
		  tacheSi: #biensSupports texte: 'Indique le bien support visé par chaque action, s''il y en a un.';
		  contenu: #chemins titre: 'Chemins d''attaque stratégiques sans scénario opérationnel' elements: sans utilite: 'les scénarios ne seront rattachés à aucun chemin d''attaque';
		  contenu: #biensSupports titre: 'Biens supports' elements: uneEtude biensSupports utilite: 'les actions ne viseront aucun bien support de l''étude';
		  contenu: #actionsElementaires titre: 'Base d''actions élémentaires' elements: uneEtude actionsElementaires utilite: 'les actions n''auront ni action élémentaire ni phase';
		  texteDe: #chemins par: [ :c | (self texteDeChemin: c) , (self texteDAttaquant: c dans: uneEtude) ];
		  texteDe: #actionsElementaires par: [ :a | a reference , ' ' , a libelle , (a phase ifNil: [ '' ] ifNotNil: [ :p | ' (' , p libelle , ')' ]) ];
		  reserve: 'description';
		  modele: [ :d |
			  d objet: { ('scenariosOperationnels' -> { (d objet: {
							   ('libelle' -> '…').
							   (#chemins -> ('chemin' -> 'CA1')).
							   ('description' -> '…').
							   ('libelleObjectif' -> 'Ce que l''attaquant obtient').
							   ('actions' -> {
									    (d objet: { ('libelle' -> '…'). (#actionsElementaires -> ('actionElementaire' -> 'AE1')). ('predecesseurs' -> #(  )) }).
									    (d objet: { ('libelle' -> '…'). (#actionsElementaires -> ('actionElementaire' -> 'AE5')). (#biensSupports -> ('bienSupport' -> 'BS1')). ('predecesseurs' -> #( 1 )) }) }).
							   ('versObjectif' -> #( 2 )).
							   ('modes' -> { (d objet: { ('libelle' -> '…'). ('description' -> '…'). ('actions' -> #( 1 2 )) }) }) }) }) } ];
		  yourself
]

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demande4bPour: uneEtude [
	"The likelihood is not asked: the application computes it. The rating is that of the current method."

	| lignes avancee |
	uneEtude methodeVraisemblance = 'expresse' ifTrue: [ ^ self demande4bExpressePour: uneEtude ].
	avancee := uneEtude methodeVraisemblance = 'avancee'.
	lignes := uneEtude scenariosOperationnels flatCollect: [ :s | s actions collect: [ :a | a -> s ] ].
	^ (self etude: uneEtude code: '4b' titre: 'Proposer la cotation des actions')
		  tache: 'Cote chaque action ci-dessous sur l''échelle donnée. La probabilité de succès se juge en supposant que les actions précédentes ont réussi, et compte tenu de ce que l''on sait des protections en place : la dernière action se cote avec l''attaquant déjà en place, et une règle non respectée augmente la probabilité des actions qu''elle devait empêcher.'
			  , (avancee ifTrue: [ ' La difficulté technique dit l''effort et les compétences que l''action demande à l''attaquant : une action difficile peut très bien réussir, juge les deux séparément.' ] ifFalse: [ '' ]);
		  contenu: #actions titre: 'Actions des scénarios opérationnels' elements: lignes utilite: 'le robot n''a rien à coter';
		  contenu: #probabilite titre: 'Échelle de probabilité de succès' elements: (uneEtude grilleCotation: 'probabilite') niveaux utilite: 'la probabilité de succès ne sera pas proposée';
		  contenu: #difficulte titre: 'Échelle de difficulté technique' elements: (avancee ifTrue: [ (uneEtude grilleCotation: 'difficulte') niveaux ] ifFalse: [ #(  ) ]) utilite: (avancee ifTrue: [ 'la difficulté technique ne sera pas proposée' ]);
		  contenu: #exigences titre: 'Règles du socle de sécurité non respectées, ou pas encore vérifiées' elements: (uneEtude referentiels flatCollect: [ :r | r nonRespectees ]) utilite: 'les cotes ne tiendront pas compte des écarts du socle';
		  texteDe: #exigences par: [ :e | self texteDEcart: e ];
		  texteDe: #actions par: [ :paire |
			  | action |
			  action := paire key.
			  paire value reference , ', n° ' , (paire value numeroDe: action) printString , ' : ' , (action libelle ifNil: [ '' ]) , (action bienSupport ifNil: [ '' ] ifNotNil: [ :b | ' (sur ' , (b libelle ifNil: [ '' ]) , ')' ]) ];
		  pourLaPage;
		  sansReserve;
		  modele: [ :d |
			  { (d objet: {
					   ('Scénario' -> 'SO1').
					   ('N°' -> 1).
					   (#probabilite -> ('Probabilité de succès' -> 'Pr…')).
					   (#difficulte -> ('Difficulté technique' -> 'Diff…')) }) } ];
		  yourself
]

{ #category : 'private' }
EbiosRMDemandeRobot class >> demande4bExpressePour: uneEtude [
	"With the « expresse » method, the likelihood of the operating modes is rated directly."

	| lignes |
	lignes := uneEtude scenariosOperationnels flatCollect: [ :s | s modes collect: [ :m | m -> s ] ].
	^ (self etude: uneEtude code: '4b' titre: 'Proposer la vraisemblance des modes opératoires')
		  tache: 'Pour chaque mode opératoire ci-dessous, propose sa vraisemblance sur l''échelle donnée : la chance que l''attaquant atteigne son objectif de cette façon, compte tenu de l''effort demandé et de ce que l''on sait des protections en place.';
		  contenu: #modes titre: 'Modes opératoires des scénarios opérationnels' elements: lignes utilite: 'le robot n''a rien à coter';
		  contenu: #echelleVraisemblance titre: 'Échelle de vraisemblance' elements: ((uneEtude echelleDe: 'vraisemblance') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ]) utilite: 'la vraisemblance ne sera pas proposée';
		  contenu: #exigences titre: 'Règles du socle de sécurité non respectées, ou pas encore vérifiées' elements: (uneEtude referentiels flatCollect: [ :r | r nonRespectees ]) utilite: 'la vraisemblance ne tiendra pas compte des écarts du socle';
		  texteDe: #exigences par: [ :e | self texteDEcart: e ];
		  texteDe: #modes par: [ :paire |
			  paire value reference , ', mode ' , (paire value numeroDe: paire key) printString , ' : ' , (paire key libelle ifNil: [ '' ])
			  , (paire key actions ifEmpty: [ '' ] ifNotEmpty: [ :actions | ' (' , (' → ' join: (actions collect: [ :a | a libelle ifNil: [ '' ] ])) , ')' ]) ];
		  pourLaPage;
		  sansReserve;
		  modele: [ :d |
			  { (d objet: {
					   ('Scénario' -> 'SO1').
					   ('Mode opératoire' -> 1).
					   (#echelleVraisemblance -> ('Vraisemblance' -> 'V…')) }) } ];
		  yourself
]

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demande5bPour: uneEtude [

	^ (self etude: uneEtude code: '5b' titre: 'Proposer des mesures de traitement')
		  tache: 'Propose un plan de traitement du risque : cinq à dix mesures de sécurité, les plus utiles d''abord. Une mesure est concrète et vérifiable, et l''organisation peut la décider. Sa catégorie est l''une de celles-ci : ' , (', ' join: EbiosRMMesure categories)
			  , '. Couvre plusieurs catégories. Chaque risque a au moins une mesure propre à son scénario ou à ses conséquences, qui n''est pas toujours informatique. Ne rattache une mesure qu''aux risques qu''elle réduit vraiment. Le responsable est une fonction, jamais le nom d''une personne. Le coût ou la complexité se note ' , (', ' join: EbiosRMMesure couts)
			  , '. L''échéance est une durée en mois (« 6 mois »). Les freins disent ce qui peut gêner la mise en place.';
		  contenu: #risques titre: 'Risques à traiter, avec leur gravité et leur vraisemblance' elements: uneEtude risques utilite: 'les mesures ne seront rattachées à aucun risque';
		  contenu: #biensSupports titre: 'Biens supports' elements: uneEtude biensSupports utilite: 'les mesures ne seront rattachées à aucun bien support';
		  contenu: #exigences titre: 'Règles du socle de sécurité non respectées, ou pas encore vérifiées' elements: (uneEtude referentiels flatCollect: [ :r | r nonRespectees ]) utilite: nil;
		  contenu: #mesures titre: 'Mesures déjà dans l''étude, à ne pas répéter' elements: uneEtude mesures , uneEtude mesuresEcosystemeNonReprises utilite: nil;
		  texteDe: #risques par: [ :r | self texteDeRisque: r ];
		  texteDe: #exigences par: [ :e | self texteDEcart: e ];
		  reserve: 'commentaires';
		  modele: [ :d |
			  d objet: { ('mesures' -> { (d objet: {
							   ('libelle' -> '…').
							   ('categorie' -> EbiosRMMesure categories second).
							   (#risques -> ('risques' -> #( 'R1' ))).
							   (#biensSupports -> ('elements' -> #( 'BS1' ))).
							   ('responsable' -> '…').
							   ('freins' -> '…').
							   ('cout' -> '++').
							   ('echeance' -> '6 mois').
							   ('commentaires' -> '…') }) }) } ];
		  yourself
]

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demande5cPour: uneEtude [

	^ (self etude: uneEtude code: '5c' titre: 'Proposer les niveaux des risques résiduels')
		  tache: 'Pour chaque risque ci-dessous, propose ses niveaux résiduels : la gravité et la vraisemblance qui resteront une fois les mesures appliquées. Une mesure qui rend l''attaque plus difficile réduit la vraisemblance ; seule une mesure qui limite les conséquences réduit la gravité, et seulement si l''on s''aperçoit à temps de l''événement. Un risque qu''aucune mesure ne traite garde ses niveaux. Un niveau résiduel n''est jamais plus haut que le niveau initial. La justification cite les mesures qui expliquent chaque changement.';
		  contenu: #risques titre: 'Risques, avec leur gravité et leur vraisemblance initiales' elements: uneEtude risques utilite: 'le robot n''a rien à évaluer';
		  contenu: #mesures titre: 'Mesures du plan de traitement, avec les risques traités' elements: uneEtude mesures utilite: 'rien n''expliquera une baisse des niveaux';
		  contenu: #echelleGravite titre: 'Échelle de gravité' elements: ((uneEtude echelleDe: 'gravite') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ]) utilite: 'la gravité résiduelle ne sera pas proposée';
		  contenu: #echelleVraisemblance titre: 'Échelle de vraisemblance' elements: ((uneEtude echelleDe: 'vraisemblance') ifNil: [ #(  ) ] ifNotNil: [ :e | e niveaux ]) utilite: 'la vraisemblance résiduelle ne sera pas proposée';
		  texteDe: #risques par: [ :r | self texteDeRisque: r ];
		  texteDe: #mesures par: [ :m |
			  m reference , ' ' , (m libelle ifNil: [ '' ]) , (m risques ifEmpty: [ '' ] ifNotEmpty: [ ' (' , (', ' join: (m risques collect: [ :r | r reference ])) , ')' ]) ];
		  pourLaPage;
		  reserve: 'Justification';
		  modele: [ :d |
			  { (d objet: {
					   ('Réf.' -> 'R1').
					   (#echelleGravite -> ('Gravité résiduelle' -> 'G…')).
					   (#echelleVraisemblance -> ('Vraisemblance résiduelle' -> 'V…')).
					   ('Justification' -> '…') }) } ];
		  yourself
]

{ #category : 'private' }
EbiosRMDemandeRobot class >> texteDeChemin: unChemin [
	"« CA1 Canal d'exfiltration : Compromission du laboratoire (P3) → Vol des informations (ER3) »."

	^ unChemin reference , ' ' , (unChemin libelle ifNil: [ '' ]) , (unChemin evenements ifEmpty: [ '' ] ifNotEmpty: [ :tous |
			   ' : ' , (' → ' join: (tous collect: [ :e |
						     (e libelle ifNil: [ '' ]) , ((e partiePrenante ifNil: [ e evenementRedoute ]) ifNil: [ '' ] ifNotNil: [ :x | ' (' , x reference , ' ' , (x libelle ifNil: [ '' ]) , ')' ]) ])) ])
]

{ #category : 'private' }
EbiosRMDemandeRobot class >> texteDAttaquant: unChemin dans: uneEtude [
	"Who follows the path, and why: without it, a robot gives the same actions to a former employee and to a gang (J70)."

	| scenario |
	scenario := uneEtude scenariosStrategiques detect: [ :s | s chemins includes: unChemin ] ifNone: [ ^ '' ].
	^ scenario couple ifNil: [ '' ] ifNotNil: [ :c |
		  '. Attaquant : ' , ((c source ifNil: [ nil ] ifNotNil: [ :s | s libelle ]) ifNil: [ 'non précisé' ]) , ' ; objectif visé : ' , (c libelle ifNil: [ 'non précisé' ]) ]
]

{ #category : 'private' }
EbiosRMDemandeRobot class >> texteDEcart: uneExigence [
	"A rule reads like a fact: say that it is not met, or not checked, and why if known."

	| justification |
	justification := (uneExigence justification ifNil: [ '' ]) trimBoth.
	^ '« ' , (uneExigence libelle ifNil: [ '' ]) , ' » : non respectée ou non vérifiée' , (justification ifEmpty: [ '' ] ifNotEmpty: [ ' (' , justification , ')' ])
]

{ #category : 'private' }
EbiosRMDemandeRobot class >> texteDeRisque: unRisque [
	"« R1 Un concurrent vole… (G3, V4) »."

	| niveaux |
	niveaux := { unRisque gravite. unRisque vraisemblance } reject: [ :n | n isNil ] thenCollect: [ :n | n texte ].
	^ unRisque reference , ' ' , (unRisque libelle ifNil: [ '' ]) , (niveaux ifEmpty: [ '' ] ifNotEmpty: [ ' (' , (', ' join: niveaux) , ')' ])
]

{ #category : 'private' }
EbiosRMDemandeRobot class >> exempleDe: desElements [

	^ desElements ifEmpty: [ '…' ] ifNotEmpty: [ desElements first libelle ]
]

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demande3bPour: uneEtude [

	| critiques couples |
	critiques := uneEtude partiesPrenantesCritiques.
	couples := (uneEtude couples select: [ :c | c retenu ]) ifEmpty: [ uneEtude couples ].
	^ (self etude: uneEtude code: '3b' titre: 'Proposer des scénarios stratégiques')
		  tache: 'Propose un scénario stratégique pour chaque couple source de risque / objectif visé. Chaque scénario a un à trois chemins d''attaque. Un chemin est une suite d''événements, dans l''ordre : d''abord, s''il y en a, des événements intermédiaires, chacun sur une partie prenante de l''écosystème par laquelle passe l''attaquant ; enfin un seul événement redouté. Un chemin peut aussi viser directement l''événement redouté. Reste au niveau stratégique : pas de détail technique. Le libellé et la description d''un scénario valent pour tous ses chemins, et ne parlent que de ce qu''ils montrent.';
		  contenu: #valeursMetier titre: 'Valeurs métier' elements: uneEtude valeursMetier utilite: nil;
		  contenu: #couples titre: 'Couples source de risque / objectif visé' elements: couples utilite: 'les scénarios ne seront pas rattachés aux couples de l''étude';
		  contenu: #evenementsRedoutes titre: 'Événements redoutés' elements: uneEtude evenementsRedoutes utilite: 'les chemins n''atteindront aucun événement redouté de l''étude';
		  contenu: #partiesPrenantes
			  titre: (critiques ifEmpty: [ 'Parties prenantes de l''écosystème' ] ifNotEmpty: [ 'Parties prenantes critiques de l''écosystème' ])
			  elements: (critiques ifEmpty: [ uneEtude partiesPrenantes ])
			  utilite: 'les chemins ne passeront par aucune partie prenante de l''étude';
		  contenu: #scenarios titre: 'Scénarios stratégiques déjà dans l''étude, à ne pas répéter' elements: uneEtude scenariosStrategiques utilite: nil;
		  reserve: 'description';
		  modele: [ :d |
			  d objet: {
					  ('scenariosStrategiques' -> { (d objet: {
							   ('libelle' -> '…').
							   (#couples -> ('couple' -> 'OV1')).
							   ('description' -> '…').
							   ('chemins' -> { (d objet: {
										('libelle' -> '…').
										('description' -> '…').
										('evenements' -> {
												 (d objet: { ('libelle' -> '…'). (#partiesPrenantes -> ('partiePrenante' -> 'F1')) }).
												 (d objet: { ('libelle' -> '…'). (#evenementsRedoutes -> ('evenementRedoute' -> 'ER1')) }) }) }) }) }) }) } ];
		  yourself
]

{ #category : 'instance creation' }
EbiosRMDemandeRobot class >> etude: uneEtude code: unCode titre: aString [

	^ self new
		  setEtude: uneEtude code: unCode titre: aString;
		  yourself
]

{ #category : 'instance creation' }
EbiosRMDemandeRobot class >> pour: unCode etude: uneEtude [
	"Answer the request of the activity unCode, or nil."

	| selecteur |
	selecteur := ('demande' , unCode , 'Pour:') asSymbol.
	^ (self class includesSelector: selecteur) ifTrue: [ self perform: selecteur with: uneEtude ] ifFalse: [ nil ]
]

{ #category : 'instance creation' }
EbiosRMDemandeRobot class >> toutesPour: uneEtude [
	"In the order of the activities; what completes the knowledge base (J72) comes after the request of its activity."

	^ (EbiosRMProcessus activites keys flatCollect: [ :unCode | { (self pour: unCode etude: uneEtude). (self pour: 'Base' , unCode etude: uneEtude) } ]) asArray reject: [ :d | d isNil ]
]

{ #category : 'testing' }
EbiosRMDemandeRobot >> avecContenu [
	"Whether something of the study is in my text."

	^ contenus anySatisfy: [ :c | c estCoche ]
]

{ #category : 'accessing' }
EbiosRMDemandeRobot >> avecDescriptions [

	^ avecDescriptions
]

{ #category : 'accessing' }
EbiosRMDemandeRobot >> avecDescriptions: aBoolean [
	"The descriptions of the elements often tell more than their names: they are given only on request."

	avecDescriptions := aBoolean
]

{ #category : 'accessing' }
EbiosRMDemandeRobot >> code [
	"The activity that my answer fills."

	^ code
]

{ #category : 'accessing' }
EbiosRMDemandeRobot >> contenu: unSymbole [

	^ contenus detect: [ :c | c cle = unSymbole ]
]

{ #category : 'accessing' }
EbiosRMDemandeRobot >> contenu: unSymbole coche: aBoolean [

	(self contenu: unSymbole) coche: aBoolean
]

{ #category : 'initialization' }
EbiosRMDemandeRobot >> contenu: unSymbole titre: aString elements: desElements utilite: unePhrase [

	contenus add: (EbiosRMContenuDemande cle: unSymbole titre: aString elements: desElements utilite: unePhrase)
]

{ #category : 'initialization' }
EbiosRMDemandeRobot >> pourLaPage [
	"The answer is a list of rows, whose fields are the columns of the page."

	destination := #page
]

{ #category : 'accessing' }
EbiosRMDemandeRobot >> contenus [

	^ contenus
]

{ #category : 'accessing' }
EbiosRMDemandeRobot >> contexte [

	^ contexte
]

{ #category : 'accessing' }
EbiosRMDemandeRobot >> contexte: unTexte [
	"What the user adds in their own words. It is not kept in the study."

	contexte := unTexte asString withUnixLineEndings trimBoth
]

{ #category : 'private' }
EbiosRMDemandeRobot >> ecrireContenusSur: s [

	(contexte isEmpty and: [ self avecContenu not ]) ifTrue: [
		^ s nextPutAll: '[Décrivez ici l''organisation et l''objet de l''étude, sans information sensible.]'; lf; lf ].
	contexte ifNotEmpty: [ s nextPutAll: contexte; lf; lf ].
	contenus do: [ :c | c estCoche ifTrue: [ c ecrireSur: s avecDescriptions: avecDescriptions ] ]
]

{ #category : 'private' }
EbiosRMDemandeRobot >> ecrireFormatSur: s [

	s nextPutAll: 'Réponds par un seul bloc de code JSON valide, sans texte avant ni après, exactement sur ce modèle :'; lf; lf.
	s nextPutAll: '```json'; lf; nextPutAll: (STONJSON toStringPretty: (modele value: self)) withUnixLineEndings trimBoth; lf; nextPutAll: '```'; lf; lf.
	s nextPutAll: self class consigneFinale; lf.
	liens ifNotNil: [ s nextPutAll: '- '; nextPutAll: liens; lf ].
	self avecContenu ifTrue: [
		s nextPutAll: (parNom
				 ifTrue: [ '- Désigne les catégories et les phases par leur nom exact, tel qu''il est donné ci-dessus ou dans ta réponse.' ]
				 ifFalse: [ '- Dans les champs qui désignent un élément de l''étude, écris sa référence, telle qu''elle est donnée ci-dessus ; n''en invente aucune.' , (reserve ifNil: [ '' ] ifNotNil: [ ' Dans les phrases, écris son nom, pas sa référence.' ]) ]); lf ].
	s nextPutAll: '- N''invente aucun fait sur l''organisation.'.
	reserve ifNotNil: [ s nextPutAll: ' S''il manque une information qui changerait ta proposition, termine le champ « '; nextPutAll: reserve; nextPutAll: ' » par « À préciser : » et ce qu''il faut demander.' ].
	s lf.
	reserve ifNil: [ ^ self ].
	s nextPutAll: '- Commence par « Hypothèse : » toute phrase qui tient pour vrai un fait absent de ce texte, même plausible (un accès, un contrat, un partage de données). N''emploie pas ce mot pour dire qu''une information manque.'; lf.
	s nextPutAll: '- Un libellé fait 80 caractères au plus et ne contient ni référence ni description recopiée. Les autres textes font deux phrases au plus, sans compter « Hypothèse : » ni « À préciser : ».'; lf
]

{ #category : 'accessing' }
EbiosRMDemandeRobot >> destination [
	"What reads the answer: #tableaux, the import of linked tables (J66), or #page, that of the page of my activity, for what completes elements already in the study (J67)."

	^ destination
]

{ #category : 'initialization' }
EbiosRMDemandeRobot >> liens: unePhrase [
	"How the new elements refer to each other in the answer."

	liens := unePhrase
]

{ #category : 'accessing' }
EbiosRMDemandeRobot >> manques [
	"What the answer will lack because of what is left out, for the user: « Sans « Valeurs métier » : … »."

	^ (contenus reject: [ :c | c estCoche or: [ c utilite isNil or: [ c elements isEmpty and: [ #( #evenementsRedoutes ) includes: c cle ] ] ] ]) collect: [ :c |
		  'Sans « ' , c titre , ' » : ' , c utilite , '.' ]
]

{ #category : 'initialization' }
EbiosRMDemandeRobot >> modele: unBloc [
	"unBloc receives me and answers the example of the answer, built with #objet:."

	modele := unBloc
]

{ #category : 'initialization' }
EbiosRMDemandeRobot >> objet: desPaires [
	"The fields of an object of the example: name -> value, or #piece -> (name -> value) for a field that refers to a piece of the study, asked only when this piece is given."

	| objet |
	objet := OrderedDictionary new.
	desPaires do: [ :paire |
		paire key isSymbol
			ifTrue: [ (self contenu: paire key) estCoche ifTrue: [ objet add: paire value ] ]
			ifFalse: [ objet add: paire ] ].
	^ objet
]

{ #category : 'initialization' }
EbiosRMDemandeRobot >> reserve: unNomDeChamp [
	"The field where the robot tells what it does not know."

	reserve := unNomDeChamp
]

{ #category : 'initialization' }
EbiosRMDemandeRobot >> setEtude: uneEtude code: unCode titre: aString [

	etude := uneEtude.
	code := unCode.
	titre := aString.
	tache := OrderedCollection new.
	contenus := OrderedCollection new.
	contexte := ''.
	destination := #tableaux.
	avecDescriptions := false.
	parNom := false
]

{ #category : 'initialization' }
EbiosRMDemandeRobot >> tache: unTexte [

	tache add: nil -> unTexte
]

{ #category : 'initialization' }
EbiosRMDemandeRobot >> tacheSi: unSymbole texte: unTexte [
	"A part of the task that needs a piece of the study."

	tache add: unSymbole -> unTexte
]

{ #category : 'writing' }
EbiosRMDemandeRobot >> texte [
	"The exact text to copy."

	^ (String streamContents: [ :s |
		   self avecContenu ifTrue: [ s nextPutAll: 'Mention de protection : '; nextPutAll: etude mention asString; nextPut: $.; lf; lf ].
		   s nextPutAll: 'Tu aides à préparer un atelier d''analyse de risques selon la méthode EBIOS Risk Manager (guide de l''ANSSI, version 1.5). Tes propositions seront relues et corrigées par les participants.'; lf; lf.
		   s nextPutAll: '## Ta tâche'; lf; lf.
		   s nextPutAll: (' ' join: (tache select: [ :p | p key isNil or: [ (self contenu: p key) estCoche ] ] thenCollect: [ :p | p value ])); lf; lf.
		   s nextPutAll: '## Ce que dit l''étude'; lf; lf.
		   self ecrireContenusSur: s.
		   s nextPutAll: '## Format de la réponse'; lf; lf.
		   self ecrireFormatSur: s ]) withUnixLineEndings
]

{ #category : 'accessing' }
EbiosRMDemandeRobot >> titre [

	^ titre
]

{ #category : 'accessing' }
EbiosRMDemandeRobot >> titreComplet [
	"« 1c – Proposer des événements redoutés »."

	^ code , ' – ' , titre
]

{ #category : 'initialization' }
EbiosRMDemandeRobot >> texteDe: unSymbole par: unBloc [

	(self contenu: unSymbole) texte: unBloc
]

{ #category : 'initialization' }
EbiosRMDemandeRobot >> sansReserve [
	"The answer holds no sentence: only references and levels."

	reserve := nil
]

{ #category : 'private' }
EbiosRMDemandeRobot class >> texteOriginal [
	"A base may be given to others: its texts must be free to use (T69)."

	^ ' Rédige tes propres textes : ne cite et ne recopie ni les fiches méthode de l''ANSSI, ni une norme, ni une base publiée. Le libellé tient en quelques mots, 80 caractères au plus, et la description en une phrase. N''y nomme ni l''organisation, ni une personne, ni un produit : la base servira à d''autres études.'
]

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demandeBase2aPour: uneEtude [

	^ (self etude: uneEtude code: '2a' titre: 'Compléter les catégories de la base')
		  tache: 'Complète les catégories qui servent à classer les sources de risque (qui pourrait attaquer) et les objectifs visés (dans quel but). Propose deux à cinq catégories de chaque sorte, utiles au secteur décrit. Une catégorie est générale et ne recouvre aucune autre.' , self texteOriginal;
		  contenu: #categoriesSources titre: 'Catégories de sources de risque déjà dans la base, à ne pas répéter' elements: uneEtude categoriesSources utilite: 'des catégories déjà présentes pourront être proposées de nouveau';
		  contenu: #categoriesObjectifs titre: 'Catégories d''objectifs visés déjà dans la base, à ne pas répéter' elements: uneEtude categoriesObjectifs utilite: 'des catégories déjà présentes pourront être proposées de nouveau';
		  parNom;
		  sansReserve;
		  modele: [ :d |
			  d objet: {
					  ('categoriesSources' -> { (d objet: { ('libelle' -> '…'). ('description' -> '…') }) }).
					  ('categoriesObjectifs' -> { (d objet: { ('libelle' -> '…'). ('description' -> '…') }) }) } ];
		  yourself
]

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demandeBase4aPour: uneEtude [
	"At the level of the method, as #demande4aPour:."

	^ (self etude: uneEtude code: '4a' titre: 'Compléter les actions élémentaires de la base')
		  tache: 'Complète une base d''actions élémentaires d''attaque. Une action élémentaire nomme ce que fait un attaquant à une étape, au niveau de l''analyse de risques, sans outil, commande ni procédure. Propose dix à quinze actions courantes qui manquent, utiles au secteur et aux systèmes décrits. Range chacune dans une catégorie d''actions. Si aucune ne convient, crée-la dans « categoriesActions » ; sinon, laisse cette liste vide.' , self texteOriginal;
		  tacheSi: #phasesAttaque texte: 'Rattache chaque nouvelle catégorie à une phase de l''attaque.';
		  contenu: #phasesAttaque titre: 'Phases de l''attaque' elements: uneEtude phasesAttaque utilite: 'les nouvelles catégories ne seront rattachées à aucune phase';
		  contenu: #categoriesActions titre: 'Catégories d''actions' elements: uneEtude categoriesActions utilite: 'les actions ne seront pas rangées dans les catégories de l''étude';
		  contenu: #actionsElementaires titre: 'Actions déjà dans la base, à ne pas répéter' elements: uneEtude actionsElementaires utilite: 'des actions déjà présentes pourront être proposées de nouveau';
		  texteDe: #actionsElementaires par: [ :a | (a libelle ifNil: [ '' ]) , (a categorie ifNil: [ '' ] ifNotNil: [ :c | ' (' , (c libelle ifNil: [ '' ]) , ')' ]) ];
		  parNom;
		  sansReserve;
		  modele: [ :d |
			  d objet: {
					  ('categoriesActions' -> { (d objet: {
							   ('libelle' -> 'Nom de la nouvelle catégorie').
							   ('description' -> '…').
							   (#phasesAttaque -> ('phase' -> (self exempleDe: uneEtude phasesAttaque))) }) }).
					  ('actionsElementaires' -> { (d objet: {
							   ('libelle' -> '…').
							   ('description' -> '…').
							   ('categorie' -> 'Nom de la nouvelle catégorie') }) }) } ];
		  yourself
]

{ #category : 'requests' }
EbiosRMDemandeRobot class >> demandeBase4bPour: uneEtude [

	^ (self etude: uneEtude code: '4b' titre: 'Compléter l''aide à la cotation de la base')
		  tache: 'Complète une aide à la cotation. Chaque élément nomme un point à regarder dans l''organisation pour juger la probabilité de succès ou la difficulté technique d''une action d''attaque. Sa description dit dans quel sens il les fait varier. Propose dix éléments au plus, regroupés par thème, utiles au secteur et aux systèmes décrits.' , self texteOriginal;
		  tacheSi: #categoriesActions texte: 'Rattache chaque élément à une ou plusieurs catégories d''actions ci-dessous.';
		  contenu: #categoriesActions titre: 'Catégories d''actions' elements: uneEtude categoriesActions utilite: 'les éléments ne seront rattachés à aucune action, donc affichés pour aucune';
		  contenu: #elementsCotation titre: 'Éléments déjà dans la base, à ne pas répéter' elements: uneEtude elementsCotation utilite: 'des éléments déjà présents pourront être proposés de nouveau';
		  parNom;
		  sansReserve;
		  modele: [ :d |
			  d objet: { ('elementsCotation' -> { (d objet: {
							   ('libelle' -> '…').
							   ('description' -> '…').
							   ('theme' -> '…').
							   (#categoriesActions -> ('categories' -> { (self exempleDe: uneEtude categoriesActions) })) }) }) } ];
		  yourself
]

{ #category : 'initialization' }
EbiosRMDemandeRobot >> parNom [
	"The elements that the answer refers to have no reference."

	parNom := true
]

{ #category : 'private' }
EbiosRMDemandeRobot class >> consigneFinale [
	"After the example of the answer, in every request: by it, EbiosRMReponseRobot knows a request pasted by mistake."

	^ '- Garde les noms des champs tels quels.'
]
