"
I am a security baseline given with the application (J75, T92): the user adds me to the study with one action (#ajouterA:), in activity 1d; nothing is added without being asked.

- #guideHygiene: the 42 rules of the « Guide d'hygiène informatique » of the ANSSI, with their chapter and page; the text of the guide stays in the guide;
- #annexeCRA: the 22 requirements of annex I of the regulation (EU) 2024/2847 (Cyber Resilience Act), with their full text; the short titles are ours.

#detail gives my source, my version and my licence: it goes into the study with me. The texts come from the PDF files of the ANSSI and of the Official Journal, by a script that compared them.
"
Class {
	#name : 'EbiosRMReferentielFourni',
	#superclass : 'Object',
	#instVars : [
		'libelle',
		'type',
		'detail',
		'exigences'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMReferentielFourni class >> annexeCRA [

	^ self
		  libelle: 'Règlement (UE) 2024/2847 sur la cyberrésilience (CRA), annexe I'
		  type: 'Réglementation'
		  detail: 'Source : règlement (UE) 2024/2847 du 23 octobre 2024, annexe I, Journal officiel de l''Union européenne, série L, 20.11.2024 (http://data.europa.eu/eli/reg/2024/2847/oj). © Union européenne, réutilisation permise en citant la source (CC BY 4.0). Les titres courts sont ceux de l''application ; seul le texte du Journal officiel fait foi.'
		  exigences: self exigencesAnnexeCRA
]

{ #category : 'private' }
EbiosRMReferentielFourni class >> exigencesAnnexeCRA [

	^ {
		   { 'Partie I, 1 : Niveau de cybersécurité approprié aux risques'.
		   'Les produits comportant des éléments numériques sont conçus, développés et fabriqués de manière à garantir un niveau de cybersécurité approprié en fonction des risques.' }.
		   { 'Partie I, 2 a) : Pas de vulnérabilité exploitable connue à la mise sur le marché'.
		   'Sur la base de l’évaluation des risques de cybersécurité visée à l’article 13, paragraphe 2, les produits comportant des éléments numériques doivent, le cas échéant: a) être mis à disposition sur le marché sans vulnérabilité exploitable connue;' }.
		   { 'Partie I, 2 b) : Configuration de sécurité par défaut, avec retour à l''état d''origine'.
		   'Sur la base de l’évaluation des risques de cybersécurité visée à l’article 13, paragraphe 2, les produits comportant des éléments numériques doivent, le cas échéant: b) être mis à disposition sur le marché avec une configuration de sécurité par défaut, sauf accord contraire entre le fabricant et l’entreprise utilisatrice en ce qui concerne un produit sur mesure comportant des éléments numériques, y compris la possibilité de réinitialiser le produit à son état d’origine;' }.
		   { 'Partie I, 2 c) : Vulnérabilités corrigeables par des mises à jour de sécurité'.
		   'Sur la base de l’évaluation des risques de cybersécurité visée à l’article 13, paragraphe 2, les produits comportant des éléments numériques doivent, le cas échéant: c) être conçus de façon à ce leurs vulnérabilités puissent être corrigées par des mises à jour de sécurité, y compris, le cas échéant, par des mises à jour automatiques de sécurité régulières activées par défaut, mais faciles à désactiver, par la communication aux utilisateurs des mises à jour disponibles et par la possibilité de les différer temporairement;' }.
		   { 'Partie I, 2 d) : Protection contre les accès non autorisés, et leur signalement'.
		   'Sur la base de l’évaluation des risques de cybersécurité visée à l’article 13, paragraphe 2, les produits comportant des éléments numériques doivent, le cas échéant: d) assurer la protection contre les accès non autorisés par des mécanismes de contrôle appropriés, y compris, mais sans s’y limiter, par des systèmes d’authentification, d’identité ou de gestion des accès et signaler tout accès non autorisé;' }.
		   { 'Partie I, 2 e) : Confidentialité des données'.
		   'Sur la base de l’évaluation des risques de cybersécurité visée à l’article 13, paragraphe 2, les produits comportant des éléments numériques doivent, le cas échéant: e) protéger la confidentialité des données stockées, transmises ou traitées de toute autre manière, à caractère personnel ou autres, par exemple en chiffrant les données pertinentes au repos ou en transit au moyen de mécanismes de pointe et par d’autres moyens techniques;' }.
		   { 'Partie I, 2 f) : Intégrité des données, des programmes et de la configuration'.
		   'Sur la base de l’évaluation des risques de cybersécurité visée à l’article 13, paragraphe 2, les produits comportant des éléments numériques doivent, le cas échéant: f) protéger l’intégrité des données stockées, transmises ou traitées de toute autre manière, à caractère personnel ou autres, des commandes, des programmes et de la configuration contre toute manipulation ou modification non autorisée par l’utilisateur et signaler les corruptions;' }.
		   { 'Partie I, 2 g) : Minimisation des données'.
		   'Sur la base de l’évaluation des risques de cybersécurité visée à l’article 13, paragraphe 2, les produits comportant des éléments numériques doivent, le cas échéant: g) ne traiter que les données, à caractère personnel ou autres, qui sont adéquates, pertinentes et limitées à ce qui est nécessaire au regard de la finalité prévue du produit comportant des éléments numériques (minimisation des données);' }.
		   { 'Partie I, 2 h) : Disponibilité des fonctions essentielles, y compris après un incident'.
		   'Sur la base de l’évaluation des risques de cybersécurité visée à l’article 13, paragraphe 2, les produits comportant des éléments numériques doivent, le cas échéant: h) protéger la disponibilité des fonctions essentielles et de base, notamment après un incident, y compris par des mesures de résilience et d’atténuation face aux attaques par déni de service;' }.
		   { 'Partie I, 2 i) : Répercussions limitées sur les autres dispositifs et réseaux'.
		   'Sur la base de l’évaluation des risques de cybersécurité visée à l’article 13, paragraphe 2, les produits comportant des éléments numériques doivent, le cas échéant: i) réduire au maximum les répercussions négatives générées par les produits eux-mêmes ou par les appareils connectés sur la disponibilité des services fournis par d’autres dispositifs ou réseaux;' }.
		   { 'Partie I, 2 j) : Surfaces d''attaque limitées'.
		   'Sur la base de l’évaluation des risques de cybersécurité visée à l’article 13, paragraphe 2, les produits comportant des éléments numériques doivent, le cas échéant: j) être conçus, développés et fabriqués de manière à limiter les surfaces d’attaque, y compris les interfaces externes;' }.
		   { 'Partie I, 2 k) : Répercussions d''un incident réduites'.
		   'Sur la base de l’évaluation des risques de cybersécurité visée à l’article 13, paragraphe 2, les produits comportant des éléments numériques doivent, le cas échéant: k) être conçus, développés et fabriqués de manière à réduire les répercussions d’un incident, en utilisant des mécanismes et des techniques appropriés de limitation de l’exploitation de failles;' }.
		   { 'Partie I, 2 l) : Enregistrement et surveillance des activités, pour la sécurité'.
		   'Sur la base de l’évaluation des risques de cybersécurité visée à l’article 13, paragraphe 2, les produits comportant des éléments numériques doivent, le cas échéant: l) fournir des informations relatives à la sécurité en enregistrant et en surveillant les activités internes pertinentes, y compris l’accès ou la modification des données, des services ou des fonctions, tout en laissant à l’utilisateur la possibilité de désactiver le mécanisme;' }.
		   { 'Partie I, 2 m) : Suppression et transfert sécurisés des données et des paramètres'.
		   'Sur la base de l’évaluation des risques de cybersécurité visée à l’article 13, paragraphe 2, les produits comportant des éléments numériques doivent, le cas échéant: m) donner aux utilisateurs la possibilité de supprimer facilement, en toute sécurité et de manière permanente toutes les données et tous les paramètres et, lorsque ces données peuvent être transférées vers d’autres produits ou systèmes, veiller à ce que cela puisse se faire de manière sécurisée.' }.
		   { 'Partie II, 1 : Vulnérabilités et composants recensés, avec une nomenclature des logiciels'.
		   'Les fabricants des produits comportant des éléments numériques: 1) recensent et documentent les vulnérabilités et les composants des produits, notamment par l’établissement d’une nomenclature des logiciels dans un format couramment utilisé et lisible par machine couvrant au moins les dépendances de niveau supérieur des produits;' }.
		   { 'Partie II, 2 : Vulnérabilités corrigées sans retard'.
		   'Les fabricants des produits comportant des éléments numériques: 2) gèrent et corrigent sans retard les vulnérabilités qui touchent les produits comportant des éléments numériques, y compris par des mises à jour de sécurité; lorsque cela est techniquement possible, de nouvelles mises à jour de sécurité sont fournies séparément des mises à jour de fonctionnalité;' }.
		   { 'Partie II, 3 : Tests et examens de sécurité réguliers'.
		   'Les fabricants des produits comportant des éléments numériques: 3) soumettent régulièrement les produits comportant des éléments numériques à des tests et examens de sécurité efficaces;' }.
		   { 'Partie II, 4 : Informations publiées sur les vulnérabilités corrigées'.
		   'Les fabricants des produits comportant des éléments numériques: 4) dès la publication d’une mise à jour de sécurité, communiquent sur les vulnérabilités corrigées, en publiant notamment une description des vulnérabilités, des informations permettant aux utilisateurs d’identifier le produit comportant des éléments numérique concerné, les conséquences de ces vulnérabilités, leur gravité et des informations claires et accessibles aidant les utilisateurs à y remédier; dans des cas dûment justifiés, lorsque les fabricants considèrent que les risques pour la sécurité liés à la publication l’emportent sur les avantages en matière de sécurité, ils peuvent retarder la publication des informations relatives à une vulnérabilité corrigée jusqu’à ce que les utilisateurs aient eu la possibilité d’appliquer le correctif adapté;' }.
		   { 'Partie II, 5 : Politique de divulgation coordonnée des vulnérabilités'.
		   'Les fabricants des produits comportant des éléments numériques: 5) mettent en place et appliquent une politique de divulgation coordonnée des vulnérabilités;' }.
		   { 'Partie II, 6 : Partage d''informations et adresse de contact pour les signalements'.
		   'Les fabricants des produits comportant des éléments numériques: 6) prennent des mesures pour faciliter le partage d’informations sur les vulnérabilités potentielles de leurs produits comportant des éléments numériques ainsi que des composants tiers contenus dans ces produits, y compris en fournissant une adresse de contact pour le signalement des vulnérabilités découvertes dans les produits concernés;' }.
		   { 'Partie II, 7 : Distribution sécurisée des mises à jour'.
		   'Les fabricants des produits comportant des éléments numériques: 7) prévoient des mécanismes de distribution sécurisée des mises à jour pour les produits comportant des éléments numériques afin de garantir que les vulnérabilités soient corrigées ou atténuées rapidement et, le cas échéant, automatisent les mises à jour de sécurité;' }.
		   { 'Partie II, 8 : Correctifs diffusés sans retard et gratuitement, avec des messages consultatifs'.
		   'Les fabricants des produits comportant des éléments numériques: 8) veillent à ce que, lorsque des correctifs ou des mises à jour de sécurité sont disponibles pour remédier à des problèmes de sécurité constatés, ils soient diffusés sans retard et, sauf accord contraire entre un fabricant et un utilisateur professionnel en ce qui concerne un produit sur mesure comportant des éléments numériques, gratuitement et accompagnées de messages consultatifs fournissant aux utilisateurs les informations pertinentes, y compris sur les éventuelles mesures à prendre.' } }
]

{ #category : 'private' }
EbiosRMReferentielFourni class >> exigencesGuideHygiene [

	^ {
		   { 'Règle 1 : former les équipes opérationnelles à la sécurité des systèmes d''information'.
		   'Chapitre I – Sensibiliser et former, page 5 du guide.' }.
		   { 'Règle 2 : sensibiliser les utilisateurs aux bonnes pratiques élémentaires de sécurité informatique'.
		   'Chapitre I – Sensibiliser et former, page 6 du guide.' }.
		   { 'Règle 3 : maîtriser les risques de l''infogérance'.
		   'Chapitre I – Sensibiliser et former, page 7 du guide.' }.
		   { 'Règle 4 : identifier les informations et serveurs les plus sensibles et maintenir un schéma du réseau'.
		   'Chapitre II – Connaître le système d''information, page 9 du guide.' }.
		   { 'Règle 5 : disposer d''un inventaire exhaustif des comptes privilégiés et le maintenir à jour'.
		   'Chapitre II – Connaître le système d''information, page 10 du guide.' }.
		   { 'Règle 6 : organiser les procédures d''arrivée, de départ et de changement de fonction des utilisateurs'.
		   'Chapitre II – Connaître le système d''information, page 11 du guide.' }.
		   { 'Règle 7 : autoriser la connexion au réseau de l''entité aux seuls équipements maîtrisés'.
		   'Chapitre II – Connaître le système d''information, page 12 du guide.' }.
		   { 'Règle 8 : identifier nommément chaque personne accédant au système et distinguer les rôles utilisateur/administrateur'.
		   'Chapitre III – Authentifier et contrôler les accès, page 14 du guide.' }.
		   { 'Règle 9 : attribuer les bons droits sur les ressources sensibles du système d''information'.
		   'Chapitre III – Authentifier et contrôler les accès, page 15 du guide.' }.
		   { 'Règle 10 : définir et vérifier des règles de choix et de dimensionnement des mots de passe'.
		   'Chapitre III – Authentifier et contrôler les accès, page 16 du guide.' }.
		   { 'Règle 11 : protéger les mots de passe stockés sur les systèmes'.
		   'Chapitre III – Authentifier et contrôler les accès, page 17 du guide.' }.
		   { 'Règle 12 : changer les éléments d''authentification par défaut sur les équipements et services'.
		   'Chapitre III – Authentifier et contrôler les accès, page 18 du guide.' }.
		   { 'Règle 13 : privilégier lorsque c''est possible une authentification forte'.
		   'Chapitre III – Authentifier et contrôler les accès, page 19 du guide.' }.
		   { 'Règle 14 : mettre en place un niveau de sécurité minimal sur l''ensemble du parc informatique'.
		   'Chapitre IV – Sécuriser les postes, page 21 du guide.' }.
		   { 'Règle 15 : se protéger des menaces relatives à l''utilisation de supports amovibles'.
		   'Chapitre IV – Sécuriser les postes, page 22 du guide.' }.
		   { 'Règle 16 : utiliser un outil de gestion centralisée afin d''homogénéiser les politiques de sécurité'.
		   'Chapitre IV – Sécuriser les postes, page 23 du guide.' }.
		   { 'Règle 17 : activer et configurer le pare-feu local des postes de travail'.
		   'Chapitre IV – Sécuriser les postes, page 24 du guide.' }.
		   { 'Règle 18 : chiffrer les données sensibles transmises par voie Internet'.
		   'Chapitre IV – Sécuriser les postes, page 25 du guide.' }.
		   { 'Règle 19 : segmenter le réseau et mettre en place un cloisonnement entre ces zones'.
		   'Chapitre V – Sécuriser le réseau, page 27 du guide.' }.
		   { 'Règle 20 : s''assurer de la sécurité des réseaux d''accès Wi-Fi et de la séparation des usages'.
		   'Chapitre V – Sécuriser le réseau, page 28 du guide.' }.
		   { 'Règle 21 : utiliser des protocoles sécurisés dès qu''ils existent'.
		   'Chapitre V – Sécuriser le réseau, page 29 du guide.' }.
		   { 'Règle 22 : mettre en place une passerelle d''accès sécurisé à Internet'.
		   'Chapitre V – Sécuriser le réseau, page 30 du guide.' }.
		   { 'Règle 23 : cloisonner les services visibles depuis Internet du reste du système d''information'.
		   'Chapitre V – Sécuriser le réseau, page 31 du guide.' }.
		   { 'Règle 24 : protéger sa messagerie professionnelle'.
		   'Chapitre V – Sécuriser le réseau, page 32 du guide.' }.
		   { 'Règle 25 : sécuriser les interconnexions réseau dédiées avec les partenaires'.
		   'Chapitre V – Sécuriser le réseau, page 34 du guide.' }.
		   { 'Règle 26 : contrôler et protéger l''accès aux salles serveurs et aux locaux techniques'.
		   'Chapitre V – Sécuriser le réseau, page 35 du guide.' }.
		   { 'Règle 27 : interdire l''accès à Internet depuis les postes ou serveurs utilisés pour l''administration du système d''information'.
		   'Chapitre VI – Sécuriser l''administration, page 37 du guide.' }.
		   { 'Règle 28 : utiliser un réseau dédié et cloisonné pour l''administration du système d''information'.
		   'Chapitre VI – Sécuriser l''administration, page 38 du guide.' }.
		   { 'Règle 29 : limiter au strict besoin opérationnel les droits d''administration sur les postes de travail'.
		   'Chapitre VI – Sécuriser l''administration, page 39 du guide.' }.
		   { 'Règle 30 : prendre des mesures de sécurisation physique des terminaux nomades'.
		   'Chapitre VII – Gérer le nomadisme, page 41 du guide.' }.
		   { 'Règle 31 : chiffrer les données sensibles, en particulier sur le matériel potentiellement perdable'.
		   'Chapitre VII – Gérer le nomadisme, page 42 du guide.' }.
		   { 'Règle 32 : sécuriser la connexion réseau des postes utilisés en situation de nomadisme'.
		   'Chapitre VII – Gérer le nomadisme, page 43 du guide.' }.
		   { 'Règle 33 : adopter des politiques de sécurité dédiées aux terminaux mobiles'.
		   'Chapitre VII – Gérer le nomadisme, page 44 du guide.' }.
		   { 'Règle 34 : définir une politique de mise à jour des composants du système d''information'.
		   'Chapitre VIII – Maintenir le système d''information à jour, page 46 du guide.' }.
		   { 'Règle 35 : anticiper la fin de la maintenance des logiciels et systèmes et limiter les adhérences logicielles'.
		   'Chapitre VIII – Maintenir le système d''information à jour, page 47 du guide.' }.
		   { 'Règle 36 : activer et configurer les journaux des composants les plus importants'.
		   'Chapitre IX – Superviser, auditer, réagir, page 49 du guide.' }.
		   { 'Règle 37 : définir et appliquer une politique de sauvegarde des composants critiques'.
		   'Chapitre IX – Superviser, auditer, réagir, page 51 du guide.' }.
		   { 'Règle 38 : procéder à des contrôles et audits de sécurité réguliers puis appliquer les actions correctives associées'.
		   'Chapitre IX – Superviser, auditer, réagir, page 52 du guide.' }.
		   { 'Règle 39 : désigner un référent en sécurité des systèmes d''information et le faire connaître auprès du personnel'.
		   'Chapitre IX – Superviser, auditer, réagir, page 53 du guide.' }.
		   { 'Règle 40 : définir une procédure de gestion des incidents de sécurité'.
		   'Chapitre IX – Superviser, auditer, réagir, page 54 du guide.' }.
		   { 'Règle 41 : mener une analyse de risques formelle'.
		   'Chapitre X – Pour aller plus loin, page 56 du guide.' }.
		   { 'Règle 42 : privilégier l''usage de produits et de services qualifiés par l''ANSSI'.
		   'Chapitre X – Pour aller plus loin, page 58 du guide.' } }
]

{ #category : 'instance creation' }
EbiosRMReferentielFourni class >> guideHygiene [

	^ self
		  libelle: 'Guide d''hygiène informatique de l''ANSSI, version 2.0'
		  type: 'Règles d''hygiène informatique et bonnes pratiques'
		  detail: 'Source : ANSSI, Guide d''hygiène informatique – Renforcer la sécurité de son système d''information en 42 mesures, version 2.0, septembre 2017 (https://messervices.cyber.gouv.fr/guides/guide-dhygiene-informatique). Licence Ouverte Etalab, v1. Seuls les titres sont repris : le guide explique chaque règle, avec un niveau standard, renforcé ou les deux.'
		  exigences: self exigencesGuideHygiene
]

{ #category : 'instance creation' }
EbiosRMReferentielFourni class >> libelle: unNom type: unType detail: unTexte exigences: desPaires [

	^ self new
		  setLibelle: unNom type: unType detail: unTexte exigences: desPaires;
		  yourself
]

{ #category : 'accessing' }
EbiosRMReferentielFourni class >> tous [

	^ { self guideHygiene. self annexeCRA }
]

{ #category : 'actions' }
EbiosRMReferentielFourni >> ajouterA: uneEtude [
	"Add me with all my requirements, none met yet, as one action, and answer the baseline."

	^ uneEtude executer: 'Ajouter un référentiel fourni' pendant: [
		  | referentiel |
		  referentiel := uneEtude ajouter: (EbiosRMReferentiel libelle: libelle type: type) dans: #referentiels.
		  referentiel detail: detail.
		  exigences do: [ :paire | (referentiel ajouterExigence: paire first) detail: paire second ].
		  referentiel ]
]

{ #category : 'accessing' }
EbiosRMReferentielFourni >> detail [

	^ detail
]

{ #category : 'testing' }
EbiosRMReferentielFourni >> estDans: uneEtude [
	"By the source, which the pages do not change: the user may have renamed the baseline."

	^ uneEtude referentiels anySatisfy: [ :r | r detail = detail ]
]

{ #category : 'accessing' }
EbiosRMReferentielFourni >> exigences [
	"An array of pairs: title, detail."

	^ exigences
]

{ #category : 'accessing' }
EbiosRMReferentielFourni >> libelle [

	^ libelle
]

{ #category : 'initialization' }
EbiosRMReferentielFourni >> setLibelle: unNom type: unType detail: unTexte exigences: desPaires [

	libelle := unNom.
	type := unType.
	detail := unTexte.
	exigences := desPaires
]

{ #category : 'accessing' }
EbiosRMReferentielFourni >> type [

	^ type
]
