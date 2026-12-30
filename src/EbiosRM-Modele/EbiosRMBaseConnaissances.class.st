"
I am a knowledge base: the lists, criteria and grids that a new study starts with, and that an existing study can be completed with (J58).

	EbiosRMBaseConnaissances fournie.
	EbiosRMBaseConnaissances lire: 'fiches.json' asFileReference.
	(EbiosRMBaseConnaissances deEtude: etude nom: 'Santé') ecrireDans: 'sante.json' asFileReference.	""J72""

#fournie is the base of the application (#texteFourni): written for it, with what the guide EBIOS Risk Manager gives (Licence Ouverte). The texts of the fiches méthode of the ANSSI, whose reuse needs its agreement, are in a file apart that the user chooses (page « Options »), as any base of an organisation. #choisie is the base chosen on this computer for the new studies.

A file is JSON: « format » is base-ebios-rm, « version » 1, « nom », « source », then the sections, all optional. A section that is absent is that of #fournie; so is a criterion or a grid that is missing. The study copies what I give: it does not depend on my file.
"
Class {
	#name : 'EbiosRMBaseConnaissances',
	#superclass : 'Object',
	#instVars : [
		'donnees'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMBaseConnaissances class >> choisie [
	"Answer the base that the user chose on this computer for the new studies, or #fournie. Signal EbiosRMFichierIllisible if its file is absent or wrong."

	^ EbiosRMPreferences courantes baseConnaissances
		  ifNil: [ self fournie ]
		  ifNotNil: [ :fichier | self lire: fichier ]
]

{ #category : 'accessing' }
EbiosRMBaseConnaissances class >> format [

	^ 'base-ebios-rm'
]

{ #category : 'instance creation' }
EbiosRMBaseConnaissances class >> fournie [

	^ self new setDonnees: (EbiosRMLecteurJson lire: self texteFourni)
]

{ #category : 'instance creation' }
EbiosRMBaseConnaissances class >> lire: aFileReference [
	"Answer the base of the file, or signal EbiosRMFichierIllisible with what is wrong."

	| lues base |
	aFileReference isFile ifFalse: [ ^ self refuser: aFileReference car: 'il est introuvable' ].
	lues := [ EbiosRMLecteurJson lire: (aFileReference binaryReadStreamDo: [ :flux | flux upToEnd ]) utf8Decoded ]
		        on: Error
		        do: [ :e | ^ self refuser: aFileReference car: 'ce n''est pas du JSON lisible' ].
	base := self new setDonnees: lues.
	base probleme ifNotNil: [ :texte | ^ self refuser: aFileReference car: texte ].
	^ base
]

{ #category : 'private' }
EbiosRMBaseConnaissances class >> refuser: aFileReference car: aString [

	^ EbiosRMFichierIllisible signal: 'La base « ' , aFileReference fullName , ' » ne peut pas être utilisée : ' , aString , '.'
]

{ #category : 'private' }
EbiosRMBaseConnaissances class >> sections [
	"Section -> the texts of its elements; the first is required."

	^ {
		  ('categoriesSources' -> #( 'libelle' 'description' )).
		  ('categoriesObjectifs' -> #( 'libelle' 'description' )).
		  ('categoriesPartiesPrenantes' -> #( 'libelle' 'description' 'nature' 'code' )).
		  ('criteres' -> #( 'code' 'nom' 'prefixe' )).
		  ('phases' -> #( 'libelle' 'description' )).
		  ('categoriesActions' -> #( 'libelle' 'description' 'phase' )).
		  ('actions' -> #( 'libelle' 'description' 'categorie' 'phase' )).
		  ('grilles' -> #( 'code' 'nom' 'prefixe' )).
		  ('elementsCotation' -> #( 'libelle' 'description' 'theme' )) }
]

{ #category : 'data' }
EbiosRMBaseConnaissances class >> texteFourni [
	"The base of the application, in the format of a file."

	^ '{
"format": "base-ebios-rm",
"version": 1,
"nom": "Base fournie",
"source": "Rédigée pour l''application. Reprend du guide EBIOS Risk Manager v1.5 de l''ANSSI (Licence Ouverte) les phases d''attaque, les critères de dangerosité et des exemples de catégories. Numéros de techniques : MITRE ATT&CK®.",
"categoriesSources": [
  {"libelle": "Organisme étatique", "description": "Service d''un État, ou groupe qui agit pour lui. Moyens importants, actions préparées et discrètes."},
  {"libelle": "Groupe criminel", "description": "Cherche un gain : rançon, fraude, revente de données."},
  {"libelle": "Concurrent", "description": "Cherche un avantage commercial ou technique, directement ou par un intermédiaire."},
  {"libelle": "Activiste", "description": "Défend une cause : cherche à se faire entendre ou à discréditer."},
  {"libelle": "Collaborateur", "description": "Travaille ou a travaillé pour l''organisation. Connaît ses locaux, ses outils et ses habitudes."},
  {"libelle": "Prestataire ou partenaire", "description": "Dispose d''un accès légitime, qu''il détourne à son profit."},
  {"libelle": "Individu isolé", "description": "Agit par curiosité, par jeu ou par opportunité, avec des outils courants."} ],
"categoriesObjectifs": [
  {"libelle": "Vol d''informations", "description": "Obtenir des données ou un savoir-faire, le plus souvent sans être vu."},
  {"libelle": "Perturbation de l''activité", "description": "Arrêter, ralentir ou fausser un service, une production ou une installation."},
  {"libelle": "Gain financier", "description": "Obtenir de l''argent : rançon, fraude, détournement."},
  {"libelle": "Atteinte à l''image", "description": "Discréditer l''organisation, influencer l''opinion, divulguer."},
  {"libelle": "Préparation d''une attaque future", "description": "S''installer durablement, ou se servir de l''organisation pour en atteindre une autre."},
  {"libelle": "Démonstration", "description": "Prouver que l''attaque est possible, sans autre but."} ],
"categoriesPartiesPrenantes": [
  {"libelle": "Clients", "description": "Utilisent les produits ou les services de l''objet de l''étude.", "nature": "Externe", "code": "C"},
  {"libelle": "Partenaires", "description": "Contribuent à la mission sans lien de fourniture.", "nature": "Externe", "code": "P"},
  {"libelle": "Prestataires", "description": "Fournissent un produit ou un service, sous contrat.", "nature": "Externe", "code": "F"},
  {"libelle": "Services informatiques", "description": "Exploitent les moyens informatiques communs de l''organisation.", "nature": "Interne", "code": "SI"},
  {"libelle": "Autres directions métier", "description": "Échangent des données avec l''objet de l''étude, ou en dépendent.", "nature": "Interne", "code": "DM"},
  {"libelle": "Entités du groupe", "description": "Filiales, établissements et sites distants.", "nature": "Interne", "code": "EG"} ],
"criteres": [
  {"code": "dependance", "nom": "Dépendance", "prefixe": "D", "niveaux": [{"libelle": "1", "description": "La mission continue sans elle."}, {"libelle": "2", "description": "Son absence gêne la mission sans l''arrêter."}, {"libelle": "3", "description": "Son absence arrête la mission ; une autre peut prendre le relais."}, {"libelle": "4", "description": "Son absence arrête la mission ; personne ne peut prendre le relais."}]},
  {"code": "penetration", "nom": "Pénétration", "prefixe": "P", "niveaux": [{"libelle": "1", "description": "Aucun accès au système d''information, ou un accès de simple utilisateur."}, {"libelle": "2", "description": "Administre des postes de travail, ou entre librement dans les bureaux."}, {"libelle": "3", "description": "Administre des serveurs ou des applications métier."}, {"libelle": "4", "description": "Administre le cœur du système d''information (annuaire, réseau, sauvegardes), ou entre dans les salles qui l''abritent."}]},
  {"code": "maturite", "nom": "Maturité cyber", "prefixe": "M", "niveaux": [{"libelle": "1", "description": "Aucune démarche de sécurité connue."}, {"libelle": "2", "description": "Des bonnes pratiques, sans personne pour les piloter."}, {"libelle": "3", "description": "Une politique de sécurité, un responsable et des contrôles."}, {"libelle": "4", "description": "Une sécurité fondée sur l''analyse des risques, vérifiée et améliorée régulièrement."}]},
  {"code": "confiance", "nom": "Confiance", "prefixe": "C", "niveaux": [{"libelle": "1", "description": "Intentions inconnues, ou raisons de s''en méfier."}, {"libelle": "2", "description": "Aucun signe favorable ni défavorable."}, {"libelle": "3", "description": "Relation suivie, sans incident connu."}, {"libelle": "4", "description": "Intérêts communs, engagements écrits et vérifiés."}]} ],
"phases": [
  {"libelle": "Connaître", "description": "Se renseigner sur la cible, ses personnes et ses points d''entrée."},
  {"libelle": "Rentrer", "description": "Obtenir un premier accès, à distance, sur place ou par un tiers."},
  {"libelle": "Trouver", "description": "Explorer, progresser et localiser ce qui est recherché."},
  {"libelle": "Exploiter", "description": "Atteindre l''objectif : voler, modifier, bloquer, détourner."} ],
"categoriesActions": [
  {"libelle": "Renseignement sur la cible", "description": "Réunir ce qui servira à préparer l''attaque.", "phase": "Connaître"},
  {"libelle": "Complicité interne", "description": "Obtenir l''aide d''une personne qui a déjà un accès, de gré ou de force.", "phase": "Rentrer"},
  {"libelle": "Intrusion à distance", "description": "Entrer par le réseau, la messagerie ou un tiers connecté.", "phase": "Rentrer"},
  {"libelle": "Intrusion sur place", "description": "Entrer par un équipement, un support ou un local.", "phase": "Rentrer"},
  {"libelle": "Exploration du système", "description": "Repérer les réseaux, les comptes et les données utiles.", "phase": "Trouver"},
  {"libelle": "Progression dans le système", "description": "Gagner des droits, atteindre d''autres machines, rester en place.", "phase": "Trouver"},
  {"libelle": "Atteinte de l''objectif", "description": "Produire l''effet recherché sur les données ou l''activité.", "phase": "Exploiter"} ],
"actions": [
  {"libelle": "Recherche dans les sources ouvertes", "description": "Site de l''organisation, réseaux sociaux, offres d''emploi, marchés publics.", "categorie": "Renseignement sur la cible", "techniques": ["T1593", "T1594", "T1591"]},
  {"libelle": "Approche de personnes sous une fausse identité", "description": "Faux client, faux candidat, faux journaliste.", "categorie": "Renseignement sur la cible", "techniques": ["T1598", "T1585"]},
  {"libelle": "Renseignement non public", "description": "Achat de données volées, enquête privée, interception.", "categorie": "Renseignement sur la cible", "techniques": ["T1597"]},
  {"libelle": "Corruption ou pression sur une personne", "description": "Salarié, prestataire ou visiteur régulier.", "categorie": "Complicité interne"},
  {"libelle": "Message piégé (hameçonnage)", "description": "Pièce jointe ou lien, envoyé en nombre ou à une personne choisie.", "categorie": "Intrusion à distance", "techniques": ["T1566", "T1204"]},
  {"libelle": "Site piégé (point d''eau)", "description": "Site que les personnes visées consultent habituellement.", "categorie": "Intrusion à distance", "techniques": ["T1189"]},
  {"libelle": "Exploitation d''un service exposé", "description": "Faille ou mot de passe faible sur un service accessible d''Internet.", "categorie": "Intrusion à distance", "techniques": ["T1190", "T1133"]},
  {"libelle": "Logiciel ou mise à jour piégé", "description": "Produit légitime modifié avant d''arriver chez la victime.", "categorie": "Intrusion à distance", "techniques": ["T1195"]},
  {"libelle": "Accès d''un tiers détourné", "description": "Télémaintenance, liaison avec un partenaire.", "categorie": "Intrusion à distance", "techniques": ["T1199"]},
  {"libelle": "Canal d''accès déjà en place", "description": "Accès oublié, ou laissé par une attaque précédente.", "categorie": "Intrusion à distance", "techniques": ["T1133", "T1078"]},
  {"libelle": "Support amovible piégé", "description": "Clé USB donnée, abandonnée ou branchée par un complice.", "categorie": "Intrusion sur place", "techniques": ["T1091"]},
  {"libelle": "Branchement d''un matériel sur le réseau", "description": "Boîtier ou ordinateur inconnu, relié à une prise du réseau.", "categorie": "Intrusion sur place", "techniques": ["T1200"]},
  {"libelle": "Accès par un réseau sans fil", "description": "Depuis l''intérieur ou les abords du site.", "categorie": "Intrusion sur place", "techniques": ["T1669"]},
  {"libelle": "Vol d''un équipement", "description": "Ordinateur, téléphone, disque.", "categorie": "Intrusion sur place"},
  {"libelle": "Repérage des réseaux et des serveurs", "description": "Machines, services et liaisons visibles depuis l''accès obtenu.", "categorie": "Exploration du système", "techniques": ["T1046", "T1018"]},
  {"libelle": "Recherche de mots de passe et de clés", "description": "Fichiers, mémoire des machines, documents.", "categorie": "Exploration du système", "techniques": ["T1552", "T1003", "T1555"]},
  {"libelle": "Localisation des données visées", "description": "Partages, bases de données, messageries.", "categorie": "Exploration du système", "techniques": ["T1083", "T1135"]},
  {"libelle": "Exploitation d''une faille interne", "description": "Machine non corrigée ou mal configurée.", "categorie": "Progression dans le système", "techniques": ["T1210"]},
  {"libelle": "Prise de droits d''administration", "description": "Compte privilégié volé ou abusé.", "categorie": "Progression dans le système", "techniques": ["T1068", "T1078"]},
  {"libelle": "Maintien d''un accès discret", "description": "Accès de secours, effacement des traces.", "categorie": "Progression dans le système", "techniques": ["T1136", "T1547", "T1070"]},
  {"libelle": "Collecte et exfiltration de données", "description": "Vers l''extérieur, par le réseau ou un support.", "categorie": "Atteinte de l''objectif", "techniques": ["T1005", "T1560", "T1041"]},
  {"libelle": "Chiffrement ou destruction de données", "description": "Avec ou sans demande de rançon.", "categorie": "Atteinte de l''objectif", "techniques": ["T1486", "T1485"]},
  {"libelle": "Modification de données ou d''une application", "description": "Pour fausser un résultat, une commande ou une décision.", "categorie": "Atteinte de l''objectif", "techniques": ["T1565"]},
  {"libelle": "Interruption d''un service", "description": "Saturation, arrêt ou mise hors d''état.", "categorie": "Atteinte de l''objectif", "techniques": ["T1499", "T1498", "T1489"]},
  {"libelle": "Détournement d''argent ou de biens", "description": "Faux ordre de paiement, livraison détournée.", "categorie": "Atteinte de l''objectif", "techniques": ["T1657"]},
  {"libelle": "Publication au nom de la victime", "description": "Site modifié, compte pris en main.", "categorie": "Atteinte de l''objectif", "techniques": ["T1491"]} ],
"grilles": [
  {"code": "probabilite", "nom": "Probabilité de succès", "prefixe": "Pr", "niveaux": [{"libelle": "Faible", "description": "L''action échoue le plus souvent."}, {"libelle": "Moyenne", "description": "L''action peut réussir comme échouer.", "seuil": 25}, {"libelle": "Élevée", "description": "L''action réussit le plus souvent.", "seuil": 50}, {"libelle": "Quasi certaine", "description": "L''action réussit presque toujours.", "seuil": 75}]},
  {"code": "difficulte", "nom": "Difficulté technique", "prefixe": "Diff", "niveaux": [{"libelle": "Faible", "description": "À la portée d''un amateur, avec des outils courants."}, {"libelle": "Moyenne", "description": "Demande du temps et de bonnes connaissances."}, {"libelle": "Élevée", "description": "Demande une équipe compétente et des moyens dédiés."}, {"libelle": "Très élevée", "description": "Demande une expertise rare ou des moyens exceptionnels."}]} ],
"elementsCotation": [
  {"libelle": "Informations publiées sur l''organisation", "description": "Plus elles sont nombreuses et précises, plus l''attaque est facile à préparer.", "theme": "Renseignement", "categories": ["Renseignement sur la cible"]},
  {"libelle": "Discrétion des personnes", "description": "Des personnes averties livrent moins d''informations à un inconnu.", "theme": "Renseignement", "categories": ["Renseignement sur la cible"]},
  {"libelle": "Nombre de personnes qui ont accès", "description": "Plus elles sont nombreuses, plus il est probable d''en trouver une à corrompre.", "theme": "Personnes", "categories": ["Complicité interne"]},
  {"libelle": "Vérifications avant de donner un accès", "description": "Habilitation, références, engagement signé : la complicité devient moins probable.", "theme": "Personnes", "categories": ["Complicité interne"]},
  {"libelle": "Climat de travail", "description": "Un conflit ou un départ difficile rend la complicité plus probable.", "theme": "Personnes", "categories": ["Complicité interne"]},
  {"libelle": "Entraînement face aux messages piégés", "description": "Des exercices réguliers font baisser la probabilité de succès, sans l''annuler.", "theme": "Messages et navigation", "categories": ["Intrusion à distance"]},
  {"libelle": "Filtrage des messages et des sites", "description": "Arrête surtout les attaques envoyées en nombre.", "theme": "Messages et navigation", "categories": ["Intrusion à distance"]},
  {"libelle": "Services accessibles depuis Internet", "description": "Chaque service exposé est une entrée possible.", "theme": "Services exposés", "categories": ["Intrusion à distance"]},
  {"libelle": "Authentification à plusieurs facteurs", "description": "Un mot de passe volé ne suffit plus.", "theme": "Services exposés", "categories": ["Intrusion à distance"]},
  {"libelle": "Délai d''installation des correctifs", "description": "Une faille publique non corrigée demande peu de compétences.", "theme": "Services exposés", "categories": ["Intrusion à distance", "Progression dans le système"]},
  {"libelle": "Contrôle des accès aux locaux", "description": "Badges, accompagnement des visiteurs, salles fermées.", "theme": "Locaux et matériels", "categories": ["Intrusion sur place"]},
  {"libelle": "Contrôle des supports et des équipements branchés", "description": "Un support inconnu refusé rend l''action plus difficile.", "theme": "Locaux et matériels", "categories": ["Intrusion sur place"]},
  {"libelle": "Séparation des réseaux", "description": "Limite ce qui est visible et accessible depuis le premier accès.", "theme": "Réseau interne", "categories": ["Exploration du système", "Progression dans le système"]},
  {"libelle": "Protection des comptes d''administration", "description": "Des comptes réservés, sur des postes dédiés, sont plus difficiles à voler.", "theme": "Réseau interne", "categories": ["Exploration du système", "Progression dans le système"]},
  {"libelle": "Surveillance et alertes", "description": "Une détection rapide oblige l''attaquant à plus de discrétion, donc à plus de moyens.", "theme": "Réseau interne", "categories": ["Exploration du système", "Progression dans le système", "Atteinte de l''objectif"]},
  {"libelle": "Contrôle des échanges sortants", "description": "Rend une exfiltration plus difficile et plus visible.", "theme": "Effet recherché", "categories": ["Atteinte de l''objectif"]},
  {"libelle": "Sauvegardes hors ligne", "description": "Une destruction ou un chiffrement a moins d''effet.", "theme": "Effet recherché", "categories": ["Atteinte de l''objectif"]} ] }'
]

{ #category : 'elements' }
EbiosRMBaseConnaissances >> actionsDans: desCategories phases: desPhases [
	"Each in its category among desCategories, found by name; without category if it is absent. A phase of its own (J72) is kept only when the action has one."

	^ (self section: 'actions') collect: [ :d |
		  | action |
		  action := (EbiosRMActionElementaire libelle: (d at: 'libelle') categorie: (self trouver: (d at: 'categorie' ifAbsent: [ nil ]) parmi: desCategories))
			            description: (self texte: 'description' de: d);
			            yourself.
		  (d at: 'techniques' ifAbsent: [ nil ]) ifNotNil: [ :t | action techniques: t asArray ].
		  (self trouver: (d at: 'phase' ifAbsent: [ nil ]) parmi: desPhases) ifNotNil: [ :p | action phase: p ].
		  action ]
]

{ #category : 'elements' }
EbiosRMBaseConnaissances >> categoriesActionsDans: desPhases [
	"Each in its phase among desPhases, found by name; without phase if it is absent."

	^ (self section: 'categoriesActions') collect: [ :d |
		  EbiosRMCategorieAction
			  libelle: (d at: 'libelle')
			  description: (self texte: 'description' de: d)
			  phase: (self trouver: (d at: 'phase' ifAbsent: [ nil ]) parmi: desPhases) ]
]

{ #category : 'elements' }
EbiosRMBaseConnaissances >> categoriesObjectifs [

	^ self elements: 'categoriesObjectifs' de: EbiosRMCategorieObjectif
]

{ #category : 'elements' }
EbiosRMBaseConnaissances >> categoriesPartiesPrenantes [

	^ (self section: 'categoriesPartiesPrenantes') collect: [ :d |
		  EbiosRMCategoriePartiePrenante
			  libelle: (d at: 'libelle')
			  description: (self texte: 'description' de: d)
			  nature: (d at: 'nature' ifAbsent: [ nil ])
			  code: (d at: 'code' ifAbsent: [ nil ]) ]
]

{ #category : 'elements' }
EbiosRMBaseConnaissances >> categoriesSources [

	^ self elements: 'categoriesSources' de: EbiosRMCategorieSource
]

{ #category : 'elements' }
EbiosRMBaseConnaissances >> criteres [
	"The four criteria, in the order of EbiosRMCritere class>>#codes."

	^ self echelles: 'criteres' codes: EbiosRMCritere codes de: EbiosRMCritere
]

{ #category : 'private' }
EbiosRMBaseConnaissances >> echelles: uneSection codes: desCodes de: uneClasse [
	"The study cannot do without one of them: the one that I have not is that of #fournie."

	| miennes |
	miennes := self section: uneSection.
	^ desCodes asArray collect: [ :unCode |
		  | d echelle |
		  d := miennes
			       detect: [ :each | (each at: 'code') = unCode ]
			       ifNone: [ (self class fournie section: uneSection) detect: [ :each | (each at: 'code') = unCode ] ].
		  echelle := uneClasse
			             code: unCode
			             nom: (d at: 'nom')
			             prefixe: (d at: 'prefixe')
			             niveaux: ((d at: 'niveaux') collect: [ :n | (n at: 'libelle') -> (self texte: 'description' de: n) ]) asArray.
		  (d at: 'niveaux') doWithIndex: [ :n :i | (n at: 'seuil' ifAbsent: [ nil ]) ifNotNil: [ :seuil | (echelle niveau: i) seuil: seuil ] ].
		  echelle ]
]

{ #category : 'private' }
EbiosRMBaseConnaissances >> elements: uneSection de: uneClasse [

	^ (self section: uneSection) collect: [ :d | uneClasse libelle: (d at: 'libelle') description: (self texte: 'description' de: d) ]
]

{ #category : 'elements' }
EbiosRMBaseConnaissances >> elementsCotationDans: desCategories [
	"Each linked to its categories among desCategories, found by name; those absent are left out."

	^ (self section: 'elementsCotation') collect: [ :d |
		  (EbiosRMElementCotation libelle: (d at: 'libelle') description: (self texte: 'description' de: d))
			  theme: (d at: 'theme' ifAbsent: [ nil ]);
			  categories: (((d at: 'categories' ifAbsent: [ #(  ) ]) collect: [ :nom | self trouver: nom parmi: desCategories ]) reject: [ :c | c isNil ]);
			  yourself ]
]

{ #category : 'elements' }
EbiosRMBaseConnaissances >> grilles [

	^ self echelles: 'grilles' codes: #( 'probabilite' 'difficulte' ) de: EbiosRMGrilleCotation
]

{ #category : 'accessing' }
EbiosRMBaseConnaissances >> nom [

	^ donnees at: 'nom' ifAbsent: [ 'Base sans nom' ]
]

{ #category : 'elements' }
EbiosRMBaseConnaissances >> phases [

	^ self elements: 'phases' de: EbiosRMPhaseAttaque
]

{ #category : 'checking' }
EbiosRMBaseConnaissances >> probleme [
	"Answer what makes me unusable, as the end of a sentence, or nil. A base is written by hand or by another tool: say where."

	(donnees isDictionary and: [ (donnees at: 'format' ifAbsent: [ nil ]) = self class format ]) ifFalse: [ ^ 'ce n''est pas une base de connaissances (« format » attendu : « ' , self class format , ' »)' ].
	(donnees at: 'version' ifAbsent: [ nil ]) = 1 ifFalse: [ ^ 'sa version n''est pas connue de cette application' ].
	(self nom isString and: [ self source isString ]) ifFalse: [ ^ '« nom » et « source » sont des textes' ].
	self class sections do: [ :paire |
		(self problemeDeSection: paire key textes: paire value) ifNotNil: [ :texte | ^ '« ' , paire key , ' », ' , texte ] ].
	^ nil
]

{ #category : 'checking' }
EbiosRMBaseConnaissances >> problemeDeNiveaux: unElement [

	| niveaux |
	niveaux := unElement at: 'niveaux' ifAbsent: [ nil ].
	((niveaux isArray or: [ niveaux isKindOf: OrderedCollection ]) and: [ niveaux size >= 2 ]) ifFalse: [ ^ '« niveaux » : une liste de deux niveaux ou plus' ].
	niveaux do: [ :n |
		(n isDictionary and: [ (n at: 'libelle' ifAbsent: [ nil ]) isString and: [ (n at: 'description' ifAbsent: [ '' ]) isString and: [ (n at: 'seuil' ifAbsent: [ 0 ]) isNumber ] ] ]) ifFalse: [
			^ 'chaque niveau a un « libelle », une « description » et, au besoin, un « seuil » en nombre' ] ].
	^ nil
]

{ #category : 'checking' }
EbiosRMBaseConnaissances >> problemeDeSection: unNom textes: desTextes [

	| elements |
	elements := donnees at: unNom ifAbsent: [ ^ nil ].
	(elements isArray or: [ elements isKindOf: OrderedCollection ]) ifFalse: [ ^ 'liste attendue' ].
	elements doWithIndex: [ :e :i |
		| debut |
		debut := 'élément ' , i printString , ' : '.
		e isDictionary ifFalse: [ ^ debut , 'objet attendu' ].
		((e at: desTextes first ifAbsent: [ nil ]) isString and: [ (e at: desTextes first) trimBoth notEmpty ]) ifFalse: [ ^ debut , '« ' , desTextes first , ' » manque' ].
		desTextes allButFirst do: [ :t | (e at: t ifAbsent: [ nil ]) ifNotNil: [ :valeur | valeur isString ifFalse: [ ^ debut , '« ' , t , ' » est un texte' ] ] ].
		desTextes first = 'code' ifTrue: [
			(desTextes allSatisfy: [ :t | (e at: t ifAbsent: [ nil ]) isString ]) ifFalse: [ ^ debut , '« nom » et « prefixe » sont obligatoires' ].
			(self problemeDeNiveaux: e) ifNotNil: [ :texte | ^ debut , texte ] ].
		unNom = 'elementsCotation' ifTrue: [
			| categories |
			categories := e at: 'categories' ifAbsent: [ #(  ) ].
			((categories isArray or: [ categories isKindOf: OrderedCollection ]) and: [ categories allSatisfy: [ :c | c isString ] ]) ifFalse: [ ^ debut , '« categories » est une liste de noms' ] ].
		(unNom = 'actions' and: [ (e at: 'techniques' ifAbsent: [ nil ]) notNil ]) ifTrue: [
			| techniques |
			techniques := e at: 'techniques'.
			((techniques isArray or: [ techniques isKindOf: OrderedCollection ]) and: [ techniques allSatisfy: [ :n | n isString and: [ EbiosRMAttack estNumero: n ] ] ]) ifFalse: [
				^ debut , '« techniques » est une liste de numéros ATT&CK, comme T1566' ] ].
		(unNom = 'categoriesPartiesPrenantes' and: [ (e at: 'nature' ifAbsent: [ nil ]) notNil ]) ifTrue: [
			(EbiosRMCategoriePartiePrenante natures includes: (e at: 'nature')) ifFalse: [ ^ debut , '« nature » : Externe ou Interne' ] ].
		(unNom = 'categoriesPartiesPrenantes' and: [ (e at: 'code' ifAbsent: [ nil ]) notNil and: [ (e at: 'code') size > 3 ] ]) ifTrue: [ ^ debut , '« code » : trois lettres au plus' ] ].
	^ nil
]

{ #category : 'accessing' }
EbiosRMBaseConnaissances >> section: unNom [
	"Answer the dictionaries of a section; those of #fournie if I have not this section."

	^ (donnees at: unNom ifAbsent: [ ^ self class fournie section: unNom ]) asArray
]

{ #category : 'initialization' }
EbiosRMBaseConnaissances >> setDonnees: unDictionnaire [

	donnees := unDictionnaire
]

{ #category : 'accessing' }
EbiosRMBaseConnaissances >> source [

	^ donnees at: 'source' ifAbsent: [ '' ]
]

{ #category : 'private' }
EbiosRMBaseConnaissances >> texte: unNom de: unElement [

	^ (unElement at: unNom ifAbsent: [ nil ]) ifNil: [ '' ]
]

{ #category : 'private' }
EbiosRMBaseConnaissances >> trouver: unNom parmi: desElements [
	"By name, without regard to case nor accents; nil if absent."

	unNom ifNil: [ ^ nil ].
	^ desElements detect: [ :e | (EbiosRMCleTexte de: (e libelle ifNil: [ '' ])) = (EbiosRMCleTexte de: unNom) ] ifNone: [ nil ]
]

{ #category : 'instance creation' }
EbiosRMBaseConnaissances class >> deEtude: uneEtude nom: unNom [
	"The lists, criteria and grids of uneEtude (J72): a new study made with me has the same. An element without a name is left out, since a base finds its elements by their names. Nothing else of the study is in me, not even its name."

	| donnees objet nommes |
	objet := [ :paires |
		         | d |
		         d := OrderedDictionary new.
		         paires do: [ :p | (p value isNil or: [ p value isString and: [ p value isEmpty ] ]) ifFalse: [ d at: p key put: p value ] ].
		         d ].
	nommes := [ :elements :paires |
		          (elements select: [ :e | e libelle notNil and: [ e libelle trimBoth notEmpty ] ]) asArray collect: [ :e |
			          objet value: { ('libelle' -> e libelle). ('description' -> e description) } , (paires value: e) ] ].
	donnees := OrderedDictionary new.
	donnees
		at: 'format' put: self format;
		at: 'version' put: 1;
		at: 'nom' put: unNom;
		at: 'source' put: 'Écrite depuis une étude, le ' , (EbiosRMRegleSaisie texteDeDate: Date today) , '.';
		at: 'categoriesSources' put: (nommes value: uneEtude categoriesSources value: [ :e | #(  ) ]);
		at: 'categoriesObjectifs' put: (nommes value: uneEtude categoriesObjectifs value: [ :e | #(  ) ]);
		at: 'categoriesPartiesPrenantes' put: (nommes value: uneEtude categoriesPartiesPrenantes value: [ :e | { ('nature' -> e nature). ('code' -> e code) } ]);
		at: 'criteres' put: (self echelles: uneEtude criteresDangerosite objet: objet);
		at: 'phases' put: (nommes value: uneEtude phasesAttaque value: [ :e | #(  ) ]);
		at: 'categoriesActions' put: (nommes value: uneEtude categoriesActions value: [ :e | { 'phase' -> (e phase ifNotNil: [ :p | p libelle ]) } ]);
		at: 'actions' put: (nommes value: uneEtude actionsElementaires value: [ :e |
				 { ('categorie' -> (e categorie ifNotNil: [ :c | c libelle ])). ('phase' -> (e phasePropre ifNotNil: [ :p | p libelle ])).
				   ('techniques' -> (e techniques ifEmpty: [ nil ])) } ]);
		at: 'grilles' put: (self echelles: uneEtude grillesCotation objet: objet);
		at: 'elementsCotation' put: (nommes value: uneEtude elementsCotation value: [ :e |
				 { ('theme' -> e theme). ('categories' -> (e categories collect: [ :c | c libelle ] as: Array)) } ]).
	^ self new setDonnees: donnees
]

{ #category : 'private' }
EbiosRMBaseConnaissances class >> echelles: desEchelles objet: unBloc [

	^ desEchelles asArray collect: [ :g |
		  unBloc value: {
				  ('code' -> g code).
				  ('nom' -> g nom).
				  ('prefixe' -> g prefixe).
				  ('niveaux' -> (g niveaux asArray collect: [ :n | unBloc value: { ('libelle' -> n libelle). ('description' -> n description). ('seuil' -> n seuil) } ])) } ]
]

{ #category : 'writing' }
EbiosRMBaseConnaissances >> ecrireDans: aFileReference [
	"Beside the target, then in its place. What #lire: would refuse is not written."

	| temporaire |
	self probleme ifNotNil: [ :raison | EbiosRMEcritureImpossible signal: 'La base ne peut pas être écrite : ' , raison , '.' ].
	temporaire := aFileReference parent / (aFileReference basename , '.partiel').
	[
	temporaire ensureDelete.
	temporaire binaryWriteStreamDo: [ :s | s nextPutAll: self texteJson utf8Encoded ].
	aFileReference ensureDelete.
	temporaire renameTo: aFileReference basename ]
		on: FileException
		do: [ :e | EbiosRMEcritureImpossible signal: 'Le fichier « ' , aFileReference fullName , ' » n''a pas pu être écrit.' ]
]

{ #category : 'writing' }
EbiosRMBaseConnaissances >> texteJson [
	"One element on a line, as in a file written by hand."

	^ String streamContents: [ :s |
		  s nextPut: ${; lf.
		  donnees associations
			  do: [ :a |
				  s nextPutAll: (STONJSON toString: a key); nextPutAll: ': '.
				  a value isArray
					  ifFalse: [ s nextPutAll: (STONJSON toString: a value) ]
					  ifTrue: [
						  s nextPut: $[.
						  a value do: [ :e | s lf; space; space; nextPutAll: (STONJSON toString: e) ] separatedBy: [ s nextPut: $, ].
						  s nextPut: $] ] ]
			  separatedBy: [ s nextPut: $,; lf ].
		  s lf; nextPut: $}; lf ]
]
