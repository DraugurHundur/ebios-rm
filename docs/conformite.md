# Matrice de conformité

Cahier des charges Label EBIOS Risk Manager v3.1 · mode « standalone » · relue le 23/12/2026 (J55)

L'outil vise la conformité, sans dépôt de label (décision D1). Il n'a été évalué par personne d'autre que nous.

## Bilan

| Périmètre | Résultat |
| --- | --- |
| Exigences fonctionnelles des ateliers 1 à 5 (91) | **84 exigences obligatoires couvertes**, dont EXI_M4_05 avec une précision ; **1 à confirmer** (EXI_M1_11). Six exigences sont entièrement optionnelles : 4 faites, 2 non faites (EXI_M3_20, EXI_M4_02). Une option d'une exigence couverte n'est pas faite (EXI_M3_08) |
| Spécifications générales (§3.1 à §3.4) | 4 couvertes |
| Recommandations de l'annexe A (13) | 11 suivies ; 2 en partie (5, 13) |
| Exigences de sécurité (§5) et SaaS (§6) | Ne s'appliquent pas au mode « standalone » (tableau des p. 5 et 6) |

## Écarts et précisions

1. **EXI_M1_11, à confirmer** : le texte demande de créer, modifier et supprimer « des échelles de gravité ». Une étude a **une** échelle, celle du guide au départ. On peut changer l'intitulé, la description, l'ordre et le nombre de ses niveaux, donc la refaire entièrement, mais pas en garder plusieurs.
2. **EXI_M4_05** : une action sans bien support est signalée, pas refusée. Votre décision du 22/12/2026 (T55) : une reconnaissance externe n'en touche souvent aucun.
3. **EXI_M3_08, option** : les métriques de dangerosité se modifient, mais ne s'importent pas (T40).
4. **EXI_M3_20 et EXI_M4_02, options** : pas de glisser-déposer pour construire les scénarios. La saisie se fait en tableaux, avec le graphe à côté (J09) ; prévu pour la V2.
5. **Annexe A 5** : gras, italique, listes et liens. Ni souligné, ni centrage, ni taille, ni couleur, ni surlignage (D6, bilan J14).
6. **Annexe A 9** : les colonnes à coter et les grilles suivent la méthode choisie. L'onglet « Croisement » de 4b reste visible, et dit quand il ne sert pas.
7. **Annexe A 13** : une archive à décompresser, sans installeur ni signature (D1).

« Éditer » est lu comme « produire un document », au sens de l'export.

## Spécifications générales

| Paragraphe | Demande | État | Où | Preuves |
| --- | --- | --- | --- | --- |
| §3.1 | Autonome sur un poste ; les cinq ateliers de bout en bout | Couverte | Paquets Linux et Windows | `outils/essai-paquet.sh`, `outils/recette-atelier1.sh` à `outils/recette-atelier5.sh` |
| §3.1 | Travail itératif ; un livrable par étape, avec les données de sortie du guide | Couverte | Toute activité ouverte à tout moment ; Ctrl+E par page, Ctrl+Maj+E pour le rapport | `testNavigation`, `testRapportComplet` |
| §3.2 | Mention de protection obligatoire | Couverte | 1a ; bandeau de chaque écran ; tout export (refusé sans mention) | `testMention`, `testMentionEtVersion` |
| §3.3 | Guide d'utilisation : installation, fonctions de base, données sensibles | Couverte | « Aide > Guide d'utilisation » ; `docs/guide/guide.md` | `testGuide`, `outils/essai-guide.sh` |
| §3.4 | Version x.y, cycle opérationnel ou stratégique, modifications et ateliers déclarés, synthèse | Couverte | Question à l'ouverture ; « Versions de l'étude » | `testDeuxMisesAJourRetracees` |

Les données de sortie du guide, atelier par atelier, se trouvent toutes dans le rapport :

| Atelier (page du guide) | Données de sortie | Parties du rapport |
| --- | --- | --- |
| 1 (p. 18) | Cadrage ; périmètre ; événements redoutés et gravité ; socle, état et écarts | 1a, 1b, 1c, 1d |
| 2 (p. 34) | Couples retenus ; couples secondaires ; cartographie des sources de risque | 2c |
| 3 | Dangerosité et parties prenantes critiques ; scénarios stratégiques ; mesures sur l'écosystème | 3a, 3b, 3c |
| 4 (p. 58) | Scénarios opérationnels et vraisemblance | 4a, 4b |
| 5 (p. 70) | Stratégie ; risques résiduels ; plan de traitement ; cadre du suivi | 5b, 5c, 5d |

## Exigences fonctionnelles

« Où » donne l'activité de l'application et son onglet. Les preuves sont des tests automatiques. Chaque atelier est aussi saisi en entier au clavier dans l'application livrée, puis comparé à l'exemple du guide (`outils/recette-atelier1.sh` à `outils/recette-atelier5.sh`).

### Atelier 1 – Cadrage et socle de sécurité

| Exigence | Demande | État | Où | Preuves |
| --- | --- | --- | --- | --- |
| EXI_M1_01 | Objectifs, participants (RACI), cycles, contraintes, planning | Couverte | 1a | `testCadreDeLEtude` |
| EXI_M1_02 | Ajouter, modifier, supprimer ces éléments | Couverte | 1a | `testCadreDeLEtude`, `testAnnulerUnRole` |
| EXI_M1_03 | Exporter le cadre | Couverte | 1a, Ctrl+E | `testCadreDeLEtude` |
| EXI_M1_04 | Missions, avec description | Couverte | 1b, « Missions » | `testPerimetre` |
| EXI_M1_05 | Valeurs métier : nom, nature, description, propriétaire | Couverte | 1b, « Valeurs métier » | `testPerimetre` |
| EXI_M1_06 | Biens supports de chaque valeur métier : nom, description, propriétaire | Couverte | 1b, « Biens supports » | `testPerimetre` |
| EXI_M1_07 | Ajouter, modifier, supprimer | Couverte | 1b | `testPerimetre`, `testSuppressionDUneValeurMetier` |
| EXI_M1_08 | Importer, exporter. *Option : filtres* | Couverte, option comprise | 1b, Ctrl+E, « Importer dans la page… » | `testPerimetre`, `testCritereAPlusieursValeurs` |
| EXI_M1_09 | Ajouter, modifier, supprimer des événements redoutés | Couverte | 1c | `testEvenementsRedoutes` |
| EXI_M1_10 | Plusieurs événements par valeur métier | Couverte | 1c | `testEvenementsRedoutes`, `testOrdreDuTableau` |
| EXI_M1_11 | Échelle de gravité décrite ; créer, modifier, supprimer des échelles | **À confirmer** (écart 1) | 1a, « Échelles » | `testEvenementsRedoutes` |
| EXI_M1_12 | Un ou plusieurs impacts | Couverte | 1c, « Impacts » | `testRegleDesImpacts` |
| EXI_M1_13 | Un niveau de gravité par couple | Couverte | 1c, « Gravité » | `testRegleDuNiveau`, `testEvenementsRedoutes` |
| EXI_M1_14 | Justification des impacts | Couverte | 1c, « Justification des impacts » | `testEvenementsRedoutes` |
| EXI_M1_15 | Événement sans valeur métier, vraisemblance en mode express | Couverte | 1c, puis 5a (vraisemblance saisie) | `testOrdreDuTableau`, `testRisqueNonIntentionnel` |
| EXI_M1_16 | Exporter les événements redoutés | Couverte | 1c, Ctrl+E | `testEvenementsRedoutes` |
| EXI_M1_17 | Référentiels et exigences saisis, ou ajoutés depuis un référentiel fourni. *Option : import* | Couverte, option comprise | 1d | `testSocle` |
| EXI_M1_18 | Cocher chaque exigence, ou tout le référentiel | Couverte. En plus : « sans objet » | 1d | `testSocle`, `testCocherTout`, `testSansObjet` |
| EXI_M1_19 | Montrer ou cacher le détail en un clic | Couverte | 1d, triangle | `testSocle` |
| EXI_M1_20 | Indicateur de couleur de l'état d'application | Couverte | 1d, « État d'application » | `testSocle`, `testEtatCalculeOuChoisi` |
| EXI_M1_21 | Commentaire ou justification par exigence | Couverte | 1d | `testSocle` |
| EXI_M1_22 | Ajouter, modifier, supprimer ; état et indicateur modifiables | Couverte | 1d | `testSocle`, `testEtatCalculeOuChoisi` |
| EXI_M1_23 | Exporter le socle. *Option : écarts seulement* | Couverte, option comprise | 1d, « Écarts seulement » | `testSocle` |

### Atelier 2 – Sources de risque

| Exigence | Demande | État | Où | Preuves |
| --- | --- | --- | --- | --- |
| EXI_M2_01 | Catégories par défaut de sources et d'objectifs | Couverte | 2a, « Catégories… » | `testCategoriesParDefaut` |
| EXI_M2_02 | Compléter, modifier ces catégories | Couverte | 2a | `testSources`, `testSupprimerUneCategorie` |
| EXI_M2_03 | Objectifs visés saisis par source. *Option : import et fusion de catégories* | Couverte, option comprise | 2a | `testSources` |
| EXI_M2_04 | Motivation, ressources, activité | Couverte | 2b | `testEvaluation` |
| EXI_M2_05 | Pertinence calculée ou saisie | Couverte | 2b, « Pertinence » | `testGrille`, `testChoisirLaPertinence` |
| EXI_M2_06 | Justification des cotations | Couverte | 2b, « Justification » | `testEvaluation` |
| EXI_M2_07 | Exporter les couples et leur évaluation. *Option : filtres* | Couverte, option comprise | 2b, Ctrl+E | `testEvaluation` |
| EXI_M2_08 | Choisir les couples retenus | Couverte | 2c, « Priorité » | `testSelection`, `testRetenir` |
| EXI_M2_09 | Radar des couples. *Option : filtres* | Couverte, option comprise | 2c, « Cartographie » | `testCartographieDesCouples`, `testFiltreParCategorie` |
| EXI_M2_10 | Rapprocher événements redoutés et couples retenus | Couverte | 2c, « Rapprochement » | `testRapprochement` |

### Atelier 3 – Scénarios stratégiques

| Exigence | Demande | État | Où | Preuves |
| --- | --- | --- | --- | --- |
| EXI_M3_01 | Catégories par défaut, internes et externes | Couverte | 3a, « Catégories » | `testCategoriesParDefaut` |
| EXI_M3_02 | Ajouter, modifier, supprimer ces catégories | Couverte | 3a, « Catégories » | `testEcosysteme`, `testSupprimerUneCategorie` |
| EXI_M3_03 | *Option : importer et fusionner des catégories* | Option faite | 3a | `testEcosysteme` |
| EXI_M3_04 | Parties prenantes : nom, description, catégorie | Couverte | 3a | `testEcosysteme` |
| EXI_M3_05 | Dangerosité initiale et résiduelle | Couverte | 3a et 3c | `testDangerosite`, `testCibles` |
| EXI_M3_06 | Dangerosité calculée d'après critères et métriques | Couverte | 3a, « Dangerosité » | `testDangerosite` |
| EXI_M3_07 | Grille par défaut à quatre critères | Couverte | 3a, « Critères et seuils » | `testCriteresParDefaut` |
| EXI_M3_08 | Métriques modifiables. *Option : import de métriques* | Couverte ; option non faite | 3a, « Critères et seuils » | `testDangerosite`, `testRetirerUnNiveau` |
| EXI_M3_09 | Formule du guide, critères pondérables | Couverte | 3a, « Poids » | `testPoids`, `testDangerosite` |
| EXI_M3_10 | Justification des cotations | Couverte | 3a, « Justification » | `testDangerosite` |
| EXI_M3_11 | Dangerosité « forcée » | Couverte | 3a, « Dangerosité » | `testDangerosite` |
| EXI_M3_12 | Seuils des zones de danger, contrôle, veille | Couverte | 3a, « Critères et seuils » | `testZones`, `testDangerosite` |
| EXI_M3_13 | Radar de dangerosité initiale | Couverte | 3a, « Cartographie » | `testFigureDuGuide`, `testCartographieDangerosite` |
| EXI_M3_14 | Parties prenantes critiques, visibles sur le radar | Couverte | 3a, « Critique » | `testCritiques`, `testCartographieDangerosite` |
| EXI_M3_15 | Modifier parties, critères, seuils ; valeur forcée visible | Couverte | 3a, gras | `testDangerosite` |
| EXI_M3_16 | Sans atelier 4, vraisemblance tirée de la pertinence, modifiable | Couverte | 3b, « Vraisemblance » | `testVraisemblanceSansAtelier4` |
| EXI_M3_17 | Exporter la cartographie initiale. *Option : filtres* | Couverte, option comprise | 3a, Ctrl+E | `testCartographieDangerosite`, `testFiltres` |
| EXI_M3_18 | Scénarios stratégiques et chemins, avec nom et description | Couverte | 3b | `testScenariosStrategiques` |
| EXI_M3_19 | Scénario lié à un couple retenu ; suite d'événements liés aux parties prenantes et aux valeurs métier | Couverte | 3b, « Chemins d'attaque » | `testScenariosStrategiques`, `testEvenements` |
| EXI_M3_20 | *Option : glisser-déposer des événements* | Option non faite (V2) | – | – |
| EXI_M3_21 | Gravité tirée des événements redoutés | Couverte | 3b, « Gravité » | `testGravite`, `testGraviteDesScenarios` |
| EXI_M3_22 | Gravité « forcée » | Couverte | 3b, « Gravité » | `testGravite`, `testGraviteDesScenarios` |
| EXI_M3_23 | Exporter scénarios et chemins. *Option : filtres* | Couverte, option comprise | 3b, « Graphe », Ctrl+E | `testGraviteDesScenarios` |
| EXI_M3_24 | Mesures ou niveau cible par partie prenante | Couverte | 3c, « Mesures », « Niveaux cibles » | `testMesuresEcosysteme`, `testCibles` |
| EXI_M3_25 | Dangerosité résiduelle, même formule | Couverte | 3c | `testCibles` |
| EXI_M3_26 | Radar de dangerosité résiduelle | Couverte | 3c, « Cartographie » | `testMesuresEcosysteme` |
| EXI_M3_27 | Mêmes seuils sur les deux cartographies | Couverte | 3c | `testMesuresEcosysteme` |
| EXI_M3_28 | Exporter la cartographie et la synthèse des mesures. *Option : filtres* | Couverte, option comprise | 3c, Ctrl+E | `testMesuresEcosysteme` |

### Atelier 4 – Scénarios opérationnels

| Exigence | Demande | État | Où | Preuves |
| --- | --- | --- | --- | --- |
| EXI_M4_01 | Scénarios opérationnels et modes opératoires : nom, description, scénario stratégique | Couverte | 4a | `testScenariosOperationnels`, `testCoherenceDesModes` |
| EXI_M4_02 | *Option : glisser-déposer des actions* | Option non faite (V2) | – | – |
| EXI_M4_03 | Base d'actions par défaut, par catégorie et phase, avec des techniques ATT&CK, modifiable | Couverte | 4a, trois derniers onglets | `testBaseActionsElementaires`, `testNouvellePhase` |
| EXI_M4_04 | *Option : importer et fusionner des bases* | Option faite | 4a | `testBaseActionsElementaires`, `testFusionSansDoublon` |
| EXI_M4_05 | Un bien support par action | Couverte (précision 2) | 4a, « Bien support » | `testScenariosOperationnels` |
| EXI_M4_06 | Opérateurs ET et OU | Couverte | 4a, « Opérateur » et graphe | `testOperateurs`, `testEt` |
| EXI_M4_07 | Méthode expresse, standard ou avancée | Couverte | 4b, liste en haut | `testCotation` |
| EXI_M4_08 | Changer de méthode à tout moment | Couverte | 4b | `testChangerDeMethodeSansPerte` |
| EXI_M4_09 | Expresse : vraisemblance du scénario, et des modes si on veut | Couverte | 4b, « Cotation » | `testCotation` |
| EXI_M4_10 | Standard : probabilité de succès par action | Couverte | 4b, « Cotation » | `testCotation` |
| EXI_M4_11 | Avancée : probabilité et difficulté | Couverte | 4b, « Cotation » | `testCotation` |
| EXI_M4_12 | Grilles par défaut, modifiables | Couverte | 4b, « Grilles » | `testGrilles`, `testCotation` |
| EXI_M4_13 | *Option : importer des métriques* | Option faite | 4b, « Grilles » | `testCotation` |
| EXI_M4_14 | Calcul de la vraisemblance ; choix de l'algorithme | Couverte | 4b, « Vraisemblance » | `testExempleFiche8`, `testVraisemblance` |
| EXI_M4_15 | Base d'aide à la cotation, modifiable | Couverte | 4b, « Aide à la cotation » | `testBaseAide`, `testCotation` |
| EXI_M4_16 | Vraisemblance « forcée » | Couverte | 4b, « Vraisemblance » | `testForcer`, `testVraisemblance` |
| EXI_M4_17 | Actions critiques et mode de moindre effort | Couverte | 4b, « Points critiques » | `testPointsCritiques` |
| EXI_M4_18 | Exporter scénarios et synthèse, modes si on veut. *Option : seuil* | Couverte, option comprise | 4b, « Synthèse », Ctrl+E | `testSyntheseVraisemblance` |

### Atelier 5 – Traitement du risque

| Exigence | Demande | État | Où | Preuves |
| --- | --- | --- | --- | --- |
| EXI_M5_01 | Cartographie du risque initial | Couverte | 5a, « Cartographie » | `testRisques`, `testExempleDuGuide` |
| EXI_M5_02 | Exporter la cartographie et la synthèse. *Option : catégorie de source, seuil de gravité* | Couverte, option comprise | 5a, Ctrl+E | `testRisques` |
| EXI_M5_03 | *Option : matrice de couverture* | Option faite | 5a, « Couverture » | `testCouverture`, `testRisques` |
| EXI_M5_04 | Stratégie par couleur. *Option : par clic* | Couverte, option comprise | 5b, « Stratégie » | `testStrategieDeTraitement` |
| EXI_M5_05 | Mesures par risque, sur l'objet de l'étude ou l'écosystème | Couverte | 5b, « Plan de traitement » | `testPlanDeTraitement` |
| EXI_M5_06 | Catégorie, élément, responsable, coût, échéance, avancement, commentaires | Couverte | 5b, « Plan de traitement » | `testPlanDeTraitement`, `testStatutEtAvancement` |
| EXI_M5_07 | Exporter tout ou partie du plan ; tri et filtres | Couverte | 5b, Ctrl+E | `testPlanDeTraitement` |
| EXI_M5_08 | Réévaluer en glissant sur la carte ou dans le tableau | Couverte | 5c | `testRisquesResiduels` |
| EXI_M5_09 | Niveaux résiduels « forcés » | Couverte | 5c | `testForcage` |
| EXI_M5_10 | Cartographie résiduelle, mêmes échelles ; et à chaque étape du plan (guide, p. 79) | Couverte | 5c, « Réévaluation » et « Étapes » | `testRisquesResiduels`, `testEtapesDuPlan` |
| EXI_M5_11 | Exporter la cartographie résiduelle et la synthèse | Couverte | 5c, Ctrl+E | `testRisquesResiduels` |
| EXI_M5_12 | Documenter les risques résiduels (modèle p. 78), exporter la liste. *Option : filtres* | Couverte, option comprise | 5c, « Fiches » | `testFicheDuRisque`, `testFichesDesRisquesResiduels` |

## Recommandations de l'annexe A

| N° | Recommandation | État | Preuves |
| --- | --- | --- | --- |
| 1 | L'interface s'adapte à la fenêtre | Suivie, à partir de 1 024 × 640 | `testArborescenceDansUnePetiteFenetre` |
| 2 | Souris et raccourcis clavier | Suivie ; Ctrl+Maj+N et Ctrl+Maj+D ajoutent un élément | `outils/essai-paquet.sh`, recettes |
| 3 | Sauvegarde manuelle et automatique | Suivie ; reprise proposée après un arrêt brutal | `outils/essai-reprise.sh` |
| 4 | Saisie contrôlée | Suivie ; saisies fausses essayées dans chaque colonne de chaque page | `testAtelier1` à `testAtelier5` (`EbiosRMSaisiesFaussesTest`) |
| 5 | Texte mis en forme | **En partie** (écart 5) | – |
| 6 | En-têtes fixes, lignes alternées, texte adapté | Suivie | `testLignesMaximum` |
| 7 | Atelier et activité en cours visibles | Suivie : schéma du processus en haut, arborescence à gauche | `testNavigation` |
| 8 | Accès à tout moment à chaque activité | Suivie | `testNavigation` |
| 9 | Seulement les métriques utiles | Suivie (précision 6) | `testCotation`, `testGrillesSelonLaMethode` |
| 10 | Annuler | Suivie, sans limite, en nommant l'action | `testCinquanteAnnulationsEtRetablissements` |
| 11 | Molette dans les listes | Suivie | `testMoletteDansLaListe` |
| 12 | Listes triées, saisie prédictive | Suivie | `EbiosRMSelecteurTest` |
| 13 | Installation simple | **En partie** (écart 7) | `outils/paquet.sh` |

## Sécurité (§5) et SaaS (§6)

Le tableau du cahier des charges (p. 5 et 6) ne demande ces exigences qu'aux modes client-serveur et SaaS. Pour information :

- Le code de l'application n'ouvre aucune connexion réseau, et il n'y a ni compte ni mot de passe.
- Une étude est un fichier lisible (JSON), **non chiffré**. Les données sensibles se protègent par le poste : disque chiffré, droits du dossier. Le guide d'utilisation le dit et donne les précautions (chapitre 6).
