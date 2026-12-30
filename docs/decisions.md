# Journal des décisions techniques

Les décisions D1 à D11, prises avec l'utilisateur, sont dans le plan de développement.

## T1 – Pharo 14.0.0, build 786 (J01, remplacée par T4)

- **Contexte** : pharo.org ne propose au téléchargement courant que la dernière image du jour, qui change sans cesse.
- **Choix** : image numérotée 786, construite sur le commit `1ad0bf20f2`, celui de l'étiquette `v14.0.0`. Machine virtuelle `v12.0.8-beta` (commit `58b42c9`), distribuée comme « stable » pour Pharo 14 et disponible au même numéro pour Windows.
- **Vérification** : empreintes SHA-256 dans `outils/versions.env`, contrôlées à chaque préparation.
- **À confirmer en J02** : Pharo 13 ou 14, et l'usage d'une machine virtuelle encore étiquetée « beta ».

## T2 – Captures prises hors de Pharo (J01)

- **Choix** : écran virtuel Xvfb, gestionnaire de fenêtres openbox, capture par ImageMagick.
- **Raison** : on photographie ce que l'utilisateur verrait, y compris les défauts d'affichage que Pharo ne verrait pas lui-même.
- **Détail utile** : la machine virtuelle n'ouvre aucune fenêtre sans l'option `--interactive`, placée après le nom de l'image.

## T3 – Image jamais versionnée (J01)

- **Choix** : seuls le code (format Tonel, dossier `src`) et les scripts sont dans Git. L'image se reconstruit avec `outils/preparer.sh`.
- **Conséquence** : toute modification faite dans l'image et non écrite dans `src` est perdue.

## T4 – Pharo 14 build 803 et machine virtuelle 12.0.8-beta (J02)

> Build 830 depuis le 29/12/2026 (T78). La machine virtuelle ne change pas.

- **Image** : Pharo 14 plutôt que 13, car les deux passent leurs tests et la 14 sera maintenue plus longtemps. Le build 803 (10/12/2026) apporte des corrections faites après la 14.0.0, dont une sur le rendu de la fenêtre au redémarrage d'une image. Il précède la refonte des dépréciations fusionnée le 12/12/2026, trop récente.
- **Machine virtuelle** : 12.0.8-beta, malgré son étiquette. C'est celle que pharo.org distribue comme stable pour Pharo 14, et la 10.3.13 relit faux certains grands entiers négatifs.
- **Bibliothèques** : celles de l'image, sans version chargée à part.
- **Repli** : Pharo 13 ; il faudrait alors une machine virtuelle sans ce défaut.
- **Changer de version** : modifier `outils/versions.env`, puis lancer `outils/preparer.sh`, `outils/tester-bibliotheques.sh` et `outils/tout.sh`.

## T5 – Spec2 avec composants sur mesure (J03)

- **Choix** : Spec2 pour tous les écrans. Trois manques comblés dans `EbiosRM-IHM` : texte renvoyé à la ligne dans les tableaux, liste à saisie prédictive stricte, tri français.
- **Raison** : Spec2 fournit déjà en-têtes fixes, lignes alternées et échelle d'écran. Les compléments sont des sous-classes, sans modifier Spec2.
- **Fenêtre** : une seule, sans barre de Pharo, ouverte par `EbiosRMFenetre ouvrir:`.

## T6 – Correctifs de Pharo isolés (J03)

- **Choix** : deux méthodes de Pharo remplacées dans `EbiosRM-Correctifs` (rapports 002 et 003).
- **Conséquence** : à 125 ou 150 %, Pharo dessine à 200 % puis réduit : image nette, plus de mémoire utilisée.
- **Retrait** : dès qu'une version de Pharo adoptée contient la correction.

## T7 – Thème clair par défaut (J03, choix de l'utilisateur)

- **Choix** : thème clair par défaut ; le thème sombre sera proposé dans les préférences.

## T8 – Annulation par journal des modifications (J04)

- **Choix** : les attributs du modèle sont déclarés avec `EbiosRMAttribut`. Chaque écriture est notée dans `EbiosRMJournal`, à l'intérieur d'une action nommée.
- **Raison** : rien à inverser à la main, coût négligeable, et les objets restent les mêmes après une annulation.
- **Règles pour le modèle** : sous-classer `EbiosRMElement` ; ne jamais modifier une liste sur place, en donner une nouvelle ; stocker chaque lien dans un seul sens ; modifier l'étude uniquement dans `executer:pendant:`.
- **Saisie** : un champ crée une action à la validation ou à la sortie du champ, pas à chaque touche.

## T6, complément (J04)

- Deux correctifs de plus dans `EbiosRM-Correctifs` : mise en page de Spec2 (rapport 005) et sélection de Rubric (rapport 006).

## T9 – Fichier d'étude en JSON (J05)

- **Choix** : JSON, un élément par ligne, types propres au format. Classes `EbiosRMFormat` et `EbiosRMFichier`, lecteur strict `EbiosRMLecteurJson`.
- **Raison** : indépendant des classes Pharo, lisible par d'autres outils, et un fichier piégé ne peut pas créer d'objets quelconques.
- **Évolution** : chaque changement de contenu augmente le numéro de format et s'accompagne d'une conversion et d'un fichier témoin dans les tests. Voir `docs/format-fichier.md`.
- **Identifiants** : chaque élément en a un, définitif, pour comparer deux versions d'une étude (§3.4).

## T10 – Un composant radar dessiné avec Roassal (J06)

- **Choix** : un modèle sans dessin (`EbiosRMRadar`, `EbiosRMEchelleSeuils`, `EbiosRMEchelleNiveaux`, `EbiosRMRadarDisposition`) et un dessin Roassal (`EbiosRMRadarDessin`, `EbiosRMRadarPresenter`), dans le paquet `EbiosRM-Cartographies`. Le Kiviat de Roassal n'est pas utilisé.
- **Raison** : les quatre cartographies de la méthode ne diffèrent que par les secteurs, l'échelle et la signification de la taille et de la couleur. Le placement est testé sans dessin.
- **Exports d'images** : Cairo écrit le PNG (0,3 s contre 5 s pour l'encodeur de Pharo). À reprendre pour J11 et J23.
- **Polices** : un objet police par taille, gardé pour toute la session (voir J06, texte abîmé).


## T11 – Matrice de risque : le dessin propose, l'écran décide (J07)

- **Choix** : `EbiosRMMatrice` décrit la matrice (échelles, stratégie de chaque case, risques) ; `EbiosRMMatriceDessin` la dessine avec Roassal. Un risque glissé revient toujours à sa place : le dessin transmet seulement la case visée. L'écran exécute alors l'action de réévaluation dans le journal, puis redessine à partir du modèle.
- **Raison** : le glisser et la saisie au tableau appellent la même méthode, donc donnent le même résultat et la même action annulable (EXI_M5_08). Le dessin ne peut pas s'écarter du modèle.
- **Saisie au tableau** : cellules modifiables de Spec, validées par Entrée ; une valeur hors échelle est refusée avec un message.
- **Code commun** : `EbiosRMDessin`, superclasse du radar et de la matrice (polices, libellés, export PNG).

## T12 – Fenêtres construites dans le processus d'interface (J07)

- **Règle** : toute création ou mise en page de fenêtre passe par `EbiosRMFenetre executerDansInterface:`. Le processus qui appelle attend le résultat.
- **Raison** : Morphic n'accepte qu'un processus à la fois. Ouverte depuis le script de lancement pendant que le processus d'interface la dessinait, la fenêtre de J07 affichait les lignes de son tableau dans le désordre, une fois sur deux. Ce n'est pas un défaut de Pharo : rien à signaler en amont.
- **Suite** : à respecter au démarrage de l'application (J12) et pour tout traitement en tâche de fond qui touche l'écran.

## T13 – Graphe d'attaque : moteur de mise en page propre (J08)

- **Choix** : `EbiosRMGrapheAttaque` (modèle et indices cumulés de la fiche 8), `EbiosRMGrapheDisposition` (mise en page en couches par phase, sans dessin), `EbiosRMGrapheDessin` et `EbiosRMGraphePresenter` (Roassal), dans `EbiosRM-Cartographies`. Les dispositions de Roassal ne sont pas utilisées.
- **Raison** : il faut des colonnes par phase, des liens en équerre qui ne traversent pas les actions, des jonctions OU/ET et des troncs communs, comme sur les figures de l'ANSSI et du Club EBIOS. Les dispositions de Roassal ne font aucune de ces choses. La mise en page est testée sans dessin, en comptant les croisements réels.
- **Lecture** : une couleur par mode opératoire. Un mode se termine par une action qui mène directement à l'objectif. L'affichage se fait à échelle lisible, avec déplacement, plutôt qu'ajusté à la fenêtre.
- **Caméra de Roassal** : une position de caméra se donne en pixels (`positionFromSpace:`).

## T14 – Vérifier le chargement du code (J08)

- **Règle** : après chargement, `outils/preparer.sh` vérifie que chaque fichier `.class.st` ou `.trait.st` du dépôt a produit sa classe ; sinon, il s'arrête en les nommant.
- **Raison** : Tonel écarte sans rien dire un fichier qu'il ne sait pas lire (rapport amont 008).

## T15 – Cellules modifiables selon la ligne ; clavier de l'écran virtuel (J09)

- **Choix** : `EbiosRMColonne>>modifiableSi:` décide, ligne par ligne, si une cellule se modifie. Une cellule sans objet s'affiche comme du texte simple, sans indication grisée. C'est le cas de la phase et des indices de l'objectif visé, et de l'opérateur d'une action qui a moins de deux prédécesseurs.
- **Raison** : dans un même tableau, l'objectif visé et les actions élémentaires n'ont pas les mêmes champs. Une indication du type « 1 à 4 » sur une cellule qui refuse la saisie trompe l'utilisateur.
- **Captures** : `outils/capturer.sh` règle le clavier de l'écran virtuel en français (`CLAVIER`). Les scénarios tapent avec au moins 70 ms entre deux touches : plus vite, des lettres accentuées se perdent avant d'arriver dans Pharo (notes 009).

## T16 – Texte mis en forme : un sous-ensemble de Microdown, le reste échappé (J10)

- **Choix** : l'utilisateur tape un petit sous-ensemble : `**gras**`, `_italique_`, listes `- ` et `1. `, liens `[texte](https://…)`. Ce sont aussi les marques qu'insèrent les boutons. `EbiosRMTexteEnrichi` échappe tout autre caractère spécial avant l'analyse par Microdown. L'aperçu (`EbiosRMTexteApercu`, `EbiosRMTexteStyle`) et l'export (`EbiosRMTexteHtml`, `EbiosRMTexteBrut`) partent du même document analysé. Le texte est conservé tel que tapé, avec des fins de ligne LF.
- **Raison** : Microdown donne un sens à des caractères courants dans un texte libre. Une ligne qui commence par `%` (commentaire) ou par `@` (ancre) disparaît ; `$5 et $6` devient une formule ; `{` avale la suite ; `2026. ` ouvre une liste ; `nom_de_fichier` passe en italique. Sans échappement, l'utilisateur perdrait du texte à l'affichage et à l'export.
- **Règles visibles** :
  - le gras et l'italique s'arrêtent en fin de ligne ;
  - une liste numérotée commence par 1 ;
  - un lien n'est actif qu'avec une adresse `http`, `https` ou `mailto` (pas de `javascript:` dans un export).
- **Listes** : l'aperçu et l'export utilisent les mêmes marques, niveau après niveau : `•`, `◦`, `▪` pour les puces, `1.`, `a.`, `i.` pour les numéros. Le style par défaut de Microdown (`-`, `A)`) n'a pas d'équivalent en CSS.
- **Export HTML** : `EbiosRMTexteHtml` est écrit pour l'outil. Le paquet `Microdown-HTMLExporter` n'est pas dans l'image ; il entraînerait l'export LaTeX et un analyseur XML, et il traduirait toute la syntaxe Microdown, que l'outil n'accepte pas. Le visiteur servira de modèle pour l'export bureautique (J11, R8).

## T17 – Exports : HTML en un seul fichier, CSV pour Excel français, impression par le navigateur (J11)

- **HTML** : `EbiosRMExportHtml` produit un seul fichier, avec les images PNG intégrées (URL `data:`). Chaque image a deux fois plus de pixels que sa largeur affichée. Un graphe d'attaque s'imprime seul, sur une page en paysage.
- **Mention de protection et version (§3.2)** : en tête de page à l'écran. À l'impression, elles figurent dans les marges de chaque page avec le numéro de page, grâce aux cases de marge CSS (`@page { @top-left … }`). Vérifié page par page sur le PDF imprimé par Chromium (`outils/tout.sh`).
- **CSV** : `EbiosRMExportCsv` écrit en UTF-8 avec BOM, avec « ; » comme séparateur, des fins de ligne CR LF et la virgule décimale. Un texte qui commence par `= + - @`, une tabulation ou un retour chariot reçoit une apostrophe devant, contre l'injection de formules. Le texte mis en forme y figure en texte brut (`texteBrutDe:`).
- **PDF** : pas de moteur PDF dans l'outil ; l'utilisateur imprime le rapport HTML depuis son navigateur.
- **Word et ODT (hors V1, D7)** : pandoc a été essayé (voir J11) ; décision reportée à la V2.

## T18 – Application fermée : une copie de l'image, verrouillée au moment du paquet (J12)

- **Choix** : `outils/paquet.sh` copie l'image de développement et appelle `EbiosRMDeploiement fermerSur:`, puis enregistre la copie ; elle devient `Pharo.image` dans le paquet. Les outils de Pharo restent dans l'image, mais plus rien n'y mène. Le paquet `EbiosRM-Deploiement` est chargé aussi dans l'image de développement, où il ne ferme rien.
- **Ce qui est fermé** :
  - barre de menus, barre des tâches, menu du monde, halos, raccourcis globaux (Playground, Spotter, navigateur…), interruption Ctrl+., fichiers déposés sur le bureau ;
  - le débogueur : `EbiosRMGestionnaireErreurs` écrit l'erreur dans `journal.log` (dossier des données de l'utilisateur), l'annonce par un seul message non modal (les erreurs qui suivent vont au journal seulement) et arrête le seul processus fautif. L'interface repart ;
  - la ligne de commande : les arguments (`eval`, `st`…) sont ignorés, sans quoi n'importe qui ferait exécuter du code Pharo à l'application.
- **Démarrage et arrêt** : l'image ouvre seule la fenêtre de l'application. Fermer cette fenêtre, ou celle du système (Alt+F4), quitte sans enregistrer : l'image livrée ne change jamais (empreinte vérifiée).
- **Toujours une fenêtre** : Pharo n'ouvre sa fenêtre que si l'option `--interactive` figure dans ses arguments, ce qu'un double-clic sous Windows ne donne pas. Dans l'image fermée seulement, `SmalltalkImage>>isInteractive` et `OSWorldRenderer class>>isApplicableFor:` répondent toujours vrai.
- **Windows** : la machine virtuelle ouvre `Pharo.image` posée à côté d'elle. L'exécutable s'appelle « EBIOS RM.exe » ; la variante console est retirée.
- **Essai** : `outils/essai-paquet.sh` (dans `tout.sh`) contrôle tout cela sur le paquet Linux, grâce à une sonde qui ne s'active que par une variable d'environnement.

## T19 – Décisions de fin de phase 1 (J14, choix de l'utilisateur, 15/12/2026)

- **Rendu** : réglage « Affichage net / Affichage rapide », net (x2) par défaut. Le rendu x2 coûte 61 ms par défilement en plein écran à 125 % sur un portable ancien (W1). J19, J21.
- **Texte mis en forme** : le sous-ensemble de T16 reste tel quel. Pas de souligné, de couleur, de taille ni de centrage ; l'écart à l'annexe A 5 est assumé et sera noté dans la matrice de couverture.
- **Impression** : en-tête de secours pour Firefox (mention et version sur chaque page, sans numéro de page). Le guide recommande Edge ou Chrome. J23.
- **Signature Windows** : aucune en V1 (usage interne, D8). SmartScreen est expliqué dans le LISEZMOI ; la chaîne de signature est prête pour un certificat. J58.
- **Bugs amont** : l'utilisateur envoie lui-même les rapports, après relecture. Je cherche les doublons et je tiens les fiches à jour.
- **Dépôt distant** : dépôt privé créé par l'utilisateur. Je pousse après son accord.

## T20 – Modèle commun : composants, liens, suppression sans lien cassé (J15)

- **Appartenance** : chaque élément appartient à un seul autre (listes `composants`), sauf l'étude. Supprimer un élément supprime ses composants.
- **Liens** : retirés quand leur cible disparaît, sauf ceux listés dans `suppressionAvecCible`, dont le porteur disparaît avec la cible.
- **Avertissement** : seulement si la suppression touche autre chose que ce qui a été choisi. Sinon, suppression immédiate, annulable. Bouton par défaut : Annuler.
- **Références** : préfixe + numéro (VM1), attribuées à l'ajout. L'identifiant interne (T9, J05) reste la seule clé stable.
- **Format** : `EbiosRMFormatEtude`, schéma 1. Jusqu'à la première version livrée, le schéma reste à 1 et la signature suit les ajouts de types ; ensuite, chaque changement suit la règle de `docs/format-fichier.md`.

## T21 – Raccourcis d'annulation : sur la fenêtre, et sur la zone de texte de chaque champ (J16)

- La fenêtre porte Ctrl+Z, Ctrl+Y et Ctrl+Maj+Z, et s'enregistre comme annulation de ses champs.
- Chaque champ pose ses propres raccourcis sur sa zone de texte, sinon l'éditeur de Pharo l'emporte, et retrouve l'annulation par sa fenêtre : rien à brancher écran par écran.
- Dans un champ, Ctrl+Z défait d'abord la saisie en cours, d'un bloc, et Ctrl+Y la rend.

## T22 – Sauvegarde automatique et reprise (J17)

- **Emplacement remplacé par T68 (J58)** : la copie est à côté de l'étude.
- Une sauvegarde par étude ouverte, dans le dossier des données de l'utilisateur (jamais à côté de l'étude, qui peut être sur un partage), seulement si l'étude a changé ; intervalle réglé par l'écran (J19).
- Un arrêt brutal se reconnaît au processus disparu, et non à une date : une relance immédiate propose la reprise.
- La reprise ne touche pas au fichier d'origine tant que l'utilisateur n'enregistre pas.
- Une même étude ne s'ouvre qu'une fois sur un ordinateur.

## T23 – Versions : relevé par activité au début de chaque version (J18)

- L'utilisateur déclare le cycle, les modifications majeures et les ateliers concernés ; l'outil calcule, lui, les activités réellement modifiées, en comparant l'étude au relevé pris au début de la version.
- Chaque type déclare son activité (et au besoin celle de ses attributs) d'après les étapes a à d du guide.
- Empreintes CRC32 et longueur, pour la rapidité ; ce n'est pas un contrôle d'intégrité.

## T24 – Fenêtre principale : un arbre toujours déplié, un bandeau de mention, une application sans issue vers Pharo (J19)

- Toutes les activités restent visibles dans l'arbre : un clic suffit ; les pages non encore construites le disent.
- La mention de protection est dans un bandeau permanent, en rouge tant qu'elle manque ; elle se choisit dans une liste fermée.
- Les fenêtres de l'application n'ont ni menu de fenêtre (thème `EbiosRMTheme`) ni boutons ou menus anglais de Spec ; la boîte de fichiers est la nôtre.
- Le démonstrateur de la phase 1 reste dans l'image livrée, atteignable seulement par une variable d'environnement, pour l'essai du paquet. Retiré en J54 (T63).

## T25 – Formulaires : une saisie refusée reste dans le champ ; une touche, un raccourci (J20)

- Une saisie refusée par la règle du champ (date, nombre, texte obligatoire) reste affichée, encadrée de rouge, avec un message en français sous le champ ; l'étude n'est pas modifiée. On ne quitte la page qu'après l'avoir corrigée ou annulée (Ctrl+Z).
- Les dates se tapent au format JJ/MM/AAAA, sans calendrier pour l'instant.
- Toutes les listes de choix sont des listes à saisie prédictive, triées en ordre alphabétique français (annexe A 11, 12).
- Une touche n'a qu'un raccourci dans un champ : Entrée valide, Ctrl+S enregistre l'étude. Spec liait aussi Ctrl+S à la validation : nos champs ne prennent plus ce raccourci de Spec.
- Mise en forme du texte : le sous-ensemble de J10 (décision 3 du bilan J14), avec les raccourcis Ctrl+G ou Ctrl+B, Ctrl+I, Ctrl+K.

## T26 – Tableaux : filtres combinés, une seule cellule saisissable à la fois (J21)

- Au-dessus de chaque grand tableau : une recherche (tous les mots, dans l'ordre qu'on veut, sans tenir compte des accents ni des majuscules, dans les colonnes affichées), un critère par colonne utile (une valeur ou toutes), le nombre de lignes affichées (« 167 sur 1 000 lignes »), « Effacer les filtres », « Colonnes… » pour masquer ou réafficher des colonnes. Tout se combine (ET) ; le tri choisi en cliquant sur un en-tête est gardé quand le filtre change. Les colonnes s'élargissent à la souris.
- Une cellule saisissable s'affiche comme du texte. Elle devient un champ au clic, ou par F2 ou Entrée sur la ligne choisie : un champ par cellule visible faisait défiler 1 000 lignes en une seconde par pas. Dans le champ : Entrée valide, Échap annule, quitter la cellule garde la saisie. Une saisie refusée reste dans sa cellule, encadrée de rouge, avec le message en info-bulle (comme T25).
- Suppr (ou Retour arrière sur un clavier Mac) demande la suppression des lignes choisies, comme « Supprimer » dans le menu du tableau. La page décide de la suite : dans les pages des ateliers (à partir de J25), la question de J15 (`EbiosRMDemandeSuppression`) ; dans le prototype, une suppression qu'on annule par Ctrl+Z.
- Info-bulles des dessins (radar, matrice, graphe) : posées au-dessus des fenêtres, jamais coupées au bord du dessin, effacées dès que la souris sort de la forme ou du dessin.

## T27 – Échelles de l'étude et valeurs forcées (J22)

- Chaque étude a ses échelles, modifiables, saisies avec le cadre de l'étude (page 1a) : gravité (G1 Mineure à G4 Critique) et vraisemblance (V1 Peu vraisemblable à V4 Quasi certain), reprises du guide avec leurs descriptions. On peut renommer, décrire, ajouter, déplacer et retirer des niveaux ; tout s'annule par Ctrl+Z. Les autres grilles (probabilité de succès, difficulté, dangerosité) s'ajouteront avec leurs ateliers.
- Les éléments renvoient à un niveau, pas à un numéro : déplacer un niveau change son numéro, pas le sens de ce qui le cite. Les calculs (gravité d'un scénario = la plus haute de ses événements) suivent l'ordre de l'échelle.
- Retirer un niveau utilisé est contrôlé : une question nomme ce qui l'utilise et propose de reporter ces valeurs sur le niveau le plus proche (ou un autre), ou de retirer sans reporter (les éléments n'ont plus de valeur ; une valeur forcée revient au calcul). « Annuler » est le bouton par défaut. Une échelle garde au moins un niveau.
- Une valeur calculée peut être forcée (EXI_M3_11, M3_22, M4_16, M5_09) : on choisit une autre valeur dans la liste. Elle est alors marquée partout : « Forcée – le calcul donne G3 » à côté du champ, « G4 (forcée) » en orange et gras dans les tableaux (le mot reste quand la couleur se perd, à l'impression ou à l'export). Une justification se saisit sous le champ. « Revenir au calcul » abandonne la valeur forcée et sa justification. Le calcul continue derrière la valeur forcée, et l'info-bulle dit ce qu'il donne.

## T28 – Moteur d'export : la page affichée, dans les trois formats, toujours avec la mention (J23)

- **Ce qui s'exporte** : ce que montre la page, au moment de l'export. Chaque page donne ses contenus (`contenusExport` : tableaux, textes, dessins). Un tableau donne ses colonnes visibles et ses lignes filtrées, dans l'ordre affiché ; s'il est filtré, une note le dit (« Phase = Rentrer – 6 sur 12 lignes »), pour qu'un extrait ne passe pas pour le tout (EXI_M5_02, export partiel).
- **Commande** : « Fichier > Exporter la page… » (Ctrl+E). Une boîte propose les formats possibles pour la page : « Document HTML » (toute la page), « Tableau CSV » et « Image PNG » (un contenu choisi), puis la boîte de fichier de l'application. Pas d'export tant que la mention n'est pas choisie (§3.2).
- **Mention et version (§3.2)** :
  - HTML : en tête de page à l'écran ; imprimé, dans les marges de chaque page avec le numéro (T17) ;
  - CSV : les premières lignes donnent la mention, l'étude, la version, la date, le tableau et son filtre, puis une ligne vide avant le tableau. L'import (J24) les reconnaîtra et les sautera ;
  - PNG : la mention (en rouge) et la ligne « étude – version – date » sont écrites au-dessus du dessin, car une image circule seule.
- **Firefox** (décision 4 du bilan J14) : il ignore les cases de marge. La page est découpée en blocs, chacun dans un tableau dont l'en-tête (mention, étude, version) est répété par le navigateur sur chaque page imprimée. Seul Firefox affiche cet en-tête : il est le seul à reconnaître `-moz-appearance` dans `@supports`. Les autres montrent les blocs tels quels, sans doubler la mention. Firefox n'a pas de numéro de page. Contrôle : `tout.sh` imprime aussi la page « comme Firefox » (sans cases de marge, en-tête forcé) avec Chromium. Firefox lui-même reste à essayer en W2.
- **Noms de fichiers proposés** : « étude – activité 1a – intitulé » pour une page, « étude – titre du contenu » pour un tableau ou une image ; les caractères interdits sous Windows sont remplacés par des espaces.

## T29 – Moteur d'import : un aperçu, puis une seule action annulable (J24)

- **Fichiers lus** :
  - CSV : UTF-8, avec ou sans BOM ; à défaut Windows-1252, l'encodage du « CSV (séparateur : point-virgule) » d'un Excel français. Le séparateur est celui que la première ligne emploie le plus (point-virgule, virgule ou tabulation), le point-virgule en cas d'égalité. Les fins de ligne CR LF, LF ou CR sont acceptées ; un champ entre guillemets peut contenir des séparateurs, des sauts de ligne et des guillemets doublés. L'apostrophe mise par l'export devant une formule (T17) est retirée. Les lignes d'en-tête d'un export de l'application (mention, étude, version, date, tableau, filtre) sont sautées ; l'aperçu les rappelle (« Fichier exporté de l'étude… filtré (Phase = Rentrer – 6 sur 12 lignes) »).
  - JSON : une liste d'objets, un objet par ligne de tableau, ses clés pour colonnes. Le lecteur reste celui des études (pas de STON, T9). Une valeur liste ou objet est une erreur sur sa ligne.
  - Au-delà de 20 Mo, le fichier est refusé.
- **Erreurs localisées** : chaque erreur donne la ligne du fichier, la colonne et le message de la règle de saisie du champ (les mêmes que dans les formulaires, T25) : « Ligne 4 : Probabilité : La valeur doit être comprise entre 1 et 4. » Pour un JSON, c'est la ligne où commence l'objet. Une ligne en erreur n'est pas importée ; les autres le sont. Un fichier illisible (guillemet jamais fermé, JSON invalide, colonne en double) est refusé en entier, avec sa ligne.
- **Colonnes** : reconnues sans casse ni accents, avec des synonymes (« Probabilité » pour « Pr »). Une colonne calculée par l'application (« Pr cumulée ») ou inconnue n'est pas importée, et l'aperçu le dit. Une colonne obligatoire absente empêche l'import.
- **Doublons** : une ligne dont la clé (le libellé, sans casse ni accents ni espaces superflus) existe déjà dans l'étude est un doublon. Identique, il n'y a rien à faire. Sinon, l'utilisateur choisit pour tout le fichier : garder l'élément de l'étude tel quel (par défaut) ou le mettre à jour avec les valeurs du fichier (fusion : une cellule vide ne change rien, et le libellé garde l'écriture de l'étude). Une ligne qui répète la clé d'une ligne précédente du fichier est ignorée.
- **Aperçu** : avant tout changement, chaque ligne avec son numéro, la suite donnée (« Ajoutée », « Mise à jour », « Gardée telle quelle », « Déjà présente », « Ignorée », « Non importée »), filtrable, et la raison (« Pr : 3 → 2 »). Le bouton « Importer » reste grisé s'il n'y a rien à faire.
- **Annulation** : l'import est une seule action du journal, nommée « Importer des actions élémentaires (fichier.csv) » ; un Ctrl+Z le retire en entier. Une erreur imprévue pendant l'import le défait entièrement (journal, T8).
- **Commande** : « Fichier > Importer dans la page… », sans raccourci (Ctrl+I reste libre pour l'italique). Chaque page décrit ce qu'elle importe (`modeleImport`) ; aucune page de la phase 2 n'importe encore. Premiers usages : référentiels (J28), sources de risque (J30), bases d'actions élémentaires (J41).

## T30 – Cadre de l'étude : des onglets sur la page 1a ; une saisie refusée n'est jamais perdue en silence (J25)

- **Page 1a** : en haut, le nom, la mention, puis sur une ligne les durées des cycles stratégique et opérationnel, en mois (1 à 240, vides tant qu'elles ne sont pas connues). En dessous, un onglet par partie du cadre (EXI_M1_01) :
  - « Objectifs » : les objectifs (texte mis en forme, T16) ;
  - « Participants » : un tableau, une ligne par participant (nom, fonction) et une colonne par atelier, avec la lettre R, A, C ou I (matrice RACI), ou rien. La lettre se tape en minuscule ou en majuscule ;
  - « Contraintes et hypothèses » : texte mis en forme ;
  - « Planning » : les étapes du projet (intitulé, date, atelier concerné, commentaire), rangées par date ; une étape sans date vient à la fin ;
  - « Échelles » : celles de J22.
  Les onglets évitent une page plus haute que la fenêtre minimale (1024 × 640, J19).
  **Pas de lignes de champs dans un onglet** : sous un vrai écran, des champs placés dans un onglet, sur des lignes à hauteur naturelle, coûtaient 5 à 7 s de mise en page à chaque arrivée sur la page (le coût double à chaque niveau de boîtes imbriquées ; 0,1 s une fois les cycles sortis des onglets). Un onglet contient un seul composant qui s'étend : un texte, un tableau avec ses boutons, l'éditeur d'échelles.
- **Ajouter, modifier, supprimer** (EXI_M1_02) : boutons « Ajouter… » et « Retirer… », Suppr dans les tableaux ; chaque changement est une action du journal. Rien ne renvoie à un participant ni à une étape : leur suppression ne pose pas de question.
- **Exporter** (EXI_M1_03) : « Exporter la page… » écrit tout le cadre : tableau du cadre (nom, mention, version, cycles), objectifs, participants avec la légende des lettres, contraintes et hypothèses, planning par date, puis les échelles.
- **Saisie refusée à la fermeture** (décision 1 du bilan de la phase 2) : fermer l'étude, en ouvrir une autre, en créer une ou quitter, alors qu'un champ ou une cellule garde une saisie refusée, pose d'abord une question qui cite la saisie et son message. « Revenir à la saisie » (par défaut) laisse tout en place ; « Abandonner la saisie » continue, et la question d'enregistrement vient ensuite si l'étude est modifiée.

## T31 – Périmètre métier et technique : trois listes reliées par références (J26)

- **Modèle** : missions (M1…), valeurs métier (VM1…) et biens supports (BS1…) sont trois listes de l'étude. Une valeur métier renvoie aux missions qu'elle sert ; un bien support renvoie aux valeurs métier qui reposent sur lui. Ce sont des liens, pas des appartenances : dans l'exemple du guide (p. 22-23), les serveurs bureautiques internes servent deux valeurs métier. Supprimer une mission ou une valeur métier retire les liens vers elle, après une question qui les cite ; les éléments liés restent.
- **Champs** (EXI_M1_04 à 06) : mission (nom, description) ; valeur métier (dénomination, nature Processus ou Information, description, responsable) ; bien support (dénomination, description, responsable). Le responsable est un texte libre : entité ou personne, interne ou externe (« DSI + Fournisseurs de matériel »).
- **Saisie des liens** : dans la cellule, les références séparées par des virgules, points-virgules ou espaces (« vm1, VM3 »), sans tenir compte de la casse. Une référence inconnue est refusée, avec la liste des références possibles. Les colonnes inverses (valeurs métier d'une mission, biens supports d'une valeur métier) sont calculées et ne se saisissent pas.
- **Descriptions** : texte simple dans une cellule, sur une ligne, en V1. Les descriptions à puces du guide s'écrivent en une phrase. Décision de fin de phase 3 (17/12/2026) : texte simple en V1, à revoir en J56 si l'usage le demande.
- **Page 1b** : un onglet par liste (liste filtrable de J21, boutons « Ajouter… » et « Retirer… »), et « Vue d'ensemble » : le tableau du guide, une ligne par couple valeur métier – bien support, en lecture seule.
- **Filtres** (EXI_M1_08) : nature et missions pour les valeurs métier ; responsable et valeurs métier pour les biens supports. Un critère peut porter sur plusieurs valeurs d'une ligne : choisir « VM2 » garde les biens supports qui servent VM2, entre autres.
- **Colonnes masquées** (reporté de J21 par le bilan de phase 2) : gardées dans les préférences, par liste.
- **Import** (EXI_M1_08) : « Importer dans la page… » remplit la liste de l'onglet courant ; la clé est la dénomination. Les liens s'importent par références ; « Réf. » et les colonnes calculées d'un export sont reconnues et ignorées.
- **Export** : les trois listes entières, puis la vue d'ensemble.
- **Mise en page** (révise T30) : la lenteur des onglets venait d'un défaut de Morphic. `Morph>>position:` remettait en page un sous-arbre invalide, et les champs de texte invalident leurs propriétaires pendant qu'on les place (bugs-amont/016). Le correctif est dans `EbiosRM-Correctifs`. Avec lui, la page 1b s'affiche en 0,1 à 0,2 s au lieu de 16 s, et le notebook de Spec convient. La règle « un seul composant par onglet » de T30 n'est plus nécessaire ; la page 1a garde sa disposition de J25.
- **Barre des listes** : avec des critères, ils passent sur une seconde ligne avec « Effacer les filtres ». La barre tient ainsi dans la fenêtre minimale (1 024 pixels).

## T32 – Événements redoutés : une liste, rangée par valeur métier (J27)

- **Modèle** : les événements redoutés (ER1…) forment une liste de l'étude. Chacun renvoie à une valeur métier, ou à aucune (EXI_M1_15 : risques non intentionnels, dont la vraisemblance sera estimée en mode express à l'atelier 4). Supprimer une valeur métier supprime ses événements, après une question qui les cite ; une seule annulation rétablit tout. Plusieurs événements par valeur métier (EXI_M1_10).
- **Impacts** (EXI_M1_12) : une liste de textes. La saisie complète d'après les sept impacts de l'exemple du guide (« financ » donne « Impacts financiers », sans tenir compte des accents ni de la casse) ; un autre texte est gardé tel quel, sans refus. Pas de liste fermée : le guide n'en donne pas, et chaque organisation a ses catégories.
- **Gravité** (EXI_M1_11, 13) : un niveau de l'échelle de gravité de l'étude (J22). On tape « 3 », « G3 » ou le début de l'intitulé (« grave »). L'échelle se modifie dans la page 1a (onglet « Échelles ») et se rappelle au-dessus de la liste ; retirer un niveau utilisé passe par la question de J22. La gravité n'est pas calculée : elle est choisie, donc pas de valeur « forcée ».
- **Justification** (EXI_M1_14) : un texte par événement, qui couvre ses impacts et sa gravité.
- **Page 1c** : une liste filtrable (valeur métier, impacts, gravité), rangée comme le tableau du guide (p. 27) : par valeur métier, dans leur ordre, puis les événements sans valeur métier. « Ajouter un événement redouté » le relie à la valeur métier choisie dans le filtre, s'il y en a une.
- **Export** (EXI_M1_16) : le tableau, puis l'échelle de gravité. **Import** : clé = libellé de l'événement ; valeur métier par référence, impacts séparés par des points-virgules, gravité comme à la saisie.
- **Non fait** : les couleurs de gravité du guide (rouge, orange…). Les niveaux n'ont pas encore de couleur ; ce sera avec la synthèse des risques (atelier 5), où la couleur compte le plus.

## T33 – Socle de sécurité : référentiels et exigences dans un seul tableau dépliable (J28)

- **Modèle** : les référentiels (RS1…) sont une liste de l'étude ; chacun possède ses exigences. Un référentiel a un type (les catégories du guide, p. 28, ou un autre texte), un nom, un état d'application et une justification. Une exigence a un libellé, une case « appliquée » et un « commentaire ou justification » (EXI_M1_21). Les « écarts » du guide sont les exigences non respectées : pas de champ séparé.
- **État d'application** (EXI_M1_20, 22) : calculé d'après les exigences. Toutes respectées : « Appliqué sans restriction » (vert) ; une partie : « avec restrictions » (orange) ; aucune : « Non appliqué » (rouge) ; pas d'exigence : pas d'état. L'utilisateur peut en choisir un autre dans la cellule (« non », « avec », « sans » suffisent) ; il est alors en gras, et « (choisi) » à l'export. Vider la cellule revient au calcul. Un état choisi égal au calcul n'est pas retenu comme choix.
- **Page 1d** : un seul tableau, chaque référentiel suivi de ses exigences. Un triangle déplie ou replie un référentiel en un clic (EXI_M1_19), avec « Tout déplier » et « Tout replier ». Le repli n'est pas enregistré dans l'étude. La case d'un référentiel coche ou décoche toutes ses exigences, et elle est à moitié cochée quand une partie seulement est respectée (EXI_M1_18). La barre d'espace coche les lignes choisies. Le tri par les en-têtes est désactivé : l'ordre a un sens.
- **Filtre** (EXI_M1_23, optionnel) : « Écarts seulement » garde les exigences non respectées et leurs référentiels.
- **Export** : d'abord le tableau du guide (pp. 28-29 : type, nom, état, écarts, justification des écarts, une ligne par écart), puis la liste des exigences (référentiel, exigence, appliquée oui/non, commentaire), réimportable. Avec le filtre, seulement les écarts, et une note le dit.
- **Import** (EXI_M1_17, optionnel) : dans le référentiel sélectionné, ou dans celui de l'exigence sélectionnée. Pour un nouveau référentiel, on l'ajoute, on le nomme, puis on importe. Colonnes : Exigence (clé), Appliquée (oui, non, x, 1, 0…), Commentaire ou justification. Sans sélection, le menu explique quoi faire.
- **Pas de référentiel fourni** : le guide d'hygiène de l'ANSSI (42 mesures) serait utile, mais il faut le reprendre du texte officiel, sous sa licence. **Décision de l'utilisateur (16/12/2026)** : bonne idée, à décider plus tard, avant la V2, après avoir évalué les effets des exigences de NIS2 et du CRA.
- **Tableaux** (socle commun) : une colonne peut montrer une icône par cellule et faire une action au clic (`EbiosRMColonne>>icone:`, `auClic:`, `aussiParEspace`, `sansTri`). Le choix parmi une liste accepte désormais un fragment qui ne désigne qu'une valeur (« avec », « proc »).

## T34 – Saisie au clavier dans les tableaux (J29)

Trouvé par la recette de l'atelier 1, saisie au clavier dans le paquet (`outils/recette-atelier1.sh`).

- **Ligne ajoutée** : la cellule s'ouvre avec son texte par défaut sélectionné (« Nouvelle mission ») ; ce qui est tapé le remplace.
- **Tab, Maj+Tab** : valident la cellule et ouvrent la cellule modifiable suivante ou précédente de la ligne, texte sélectionné, comme dans un formulaire. Après la dernière, le clavier revient au tableau. Une saisie refusée garde la cellule ouverte, encadrée de rouge.
- **Entrée sur une ligne** ouvre sa première cellule modifiable (comme F2). Spec réservait Entrée à « l'activation » de la liste, et ce raccourci passait avant.
- **Barre d'espace** : reconnue par sa touche ; un vrai clavier ne donne pas le caractère dans l'événement « touche enfoncée ».
- **Ligne ajoutée dans une liste à choix multiple** : elle devient la seule ligne choisie. Avant, elle s'ajoutait aux lignes déjà choisies, et la barre d'espace agissait sur toutes.
- **Boîtes d'export et d'import** : Entrée vaut « Exporter… » ou « Importer ».
- **Type d'un référentiel** : un début de mot qui ne désigne qu'un type du guide le complète (« hygiène ») ; tout autre texte est gardé (`EbiosRMRegleSaisie texteParmi:`).
- **Cellule vide** : son champ est vide, et non « nil ».

## T35 – Sources de risque : catégories modifiables, couples SR/OV, liste de choix dans les cellules (J30)

- **Guide de référence** : la v1.5 (septembre 2024), à laquelle renvoie le cahier des charges, remplace l'édition 2021 dans le dépôt (17/12/2026). Son exemple de l'atelier 2 (p. 37) fait foi.
- **Catégories** (EXI_M2_01, 02) : pour les sources de risque et pour les objectifs visés, chacune décrite (contenu : T69). Elles sont copiées dans chaque nouvelle étude, hors du journal (comme les échelles) : l'utilisateur les modifie pour son étude, sans toucher aux autres. Elles n'ont pas de référence : on les choisit par leur nom. En supprimer une laisse ses éléments sans catégorie, après une question qui les nomme.
- **Couple SR/OV** : un élément à part entière (OV1…), qui porte l'objectif visé en clair et sa catégorie. Il appartient à une source de risque et il est supprimé avec elle. Les critères de pertinence (J31) s'y ajouteront. Le couple est désigné « SR1 / OV2 ».
- **Une source a une catégorie, un objectif visé en a une aussi** : la fiche n° 4 classe les deux. Le tableau du guide (p. 37) ne montre que la source et l'objectif ; l'export y ajoute les deux catégories en fin de ligne.
- **Import et fusion** (EXI_M2_03, optionnel) : par le moteur d'import commun (J24). La clé est le nom de la catégorie. Avec « mettre à jour », une catégorie déjà présente prend la description du fichier ; les autres sont ajoutées.
- **Liste de choix dans les cellules** (décision 3 de fin de phase 3) : une règle de saisie dit ses valeurs possibles (`EbiosRMRegleSaisie>>propositions`, texte montré -> texte inséré : « VM1 Recherche & développement » -> « VM1 »). Toute cellule dont la règle en a les propose pendant la frappe (`EbiosRMCompletionCellule`). La flèche Bas entre dans la liste, Entrée choisit, puis Entrée valide. Pour plusieurs valeurs, seule la dernière est complétée. La règle reste juge : la liste aide, elle ne restreint rien de plus.

## T36 – Pertinence des couples SR/OV et couples retenus (J31)

- **Critères** (EXI_M2_04) : motivation, ressources et activité, chacune sur quatre niveaux : « Faible », « Modérée », « Significative », « Importante ». Ce sont les mots de l'exemple du guide v1.5 (p. 39), qui ne définit pas d'échelle. La fiche méthode n° 4 dit « Faible, Significative, Importante, Maximale ». Les niveaux sont fixes en V1 : la grille de calcul en dépend.
- **Pertinence** (EXI_M2_05) : « Faible », « Moyenne » ou « Élevée ». Elle est calculée d'après la motivation et les ressources, avec la grille de la fiche n° 4 (les quatre niveaux du guide à la place des siens, dans le même ordre). Cette grille redonne les quatre pertinences de l'exemple du guide. L'activité est notée, mais elle n'entre pas dans le calcul : la fiche propose la grille justement quand l'activité est mal connue. **Décision de l'utilisateur en fin de phase 4 (17/12/2026)** : l'activité reste hors du calcul ; elle sert à justifier une pertinence choisie.
- **Pertinence choisie** : comme l'état d'un référentiel (T33), l'utilisateur peut en choisir une autre ; elle est alors en gras, et « (choisie) » à l'export. Vider la cellule revient au calcul.
- **Justification** (EXI_M2_06) : un texte par couple, pour toute la cotation, comme les justifications du guide (p. 40).
- **Couples retenus** (EXI_M2_08) : une priorité par couple, en 2c, de « P1 » (la plus haute) à « P4 » ; un couple sans priorité n'est pas retenu. **Décision de l'utilisateur (17/12/2026)** : quatre niveaux plutôt qu'une case (la fiche n° 4 a P1 et P2, trop peu) ou qu'un rang numérique (ex aequo, renumérotation). Un bouton met d'un coup les pertinences élevées en P1 et les moyennes en P2, comme le guide les retient (p. 40), sans toucher un couple déjà retenu. Une ligne compte les couples retenus et rappelle les 3 à 6 du guide. **Motif du choix** (décision de l'utilisateur, 17/12/2026) : une colonne facultative, exportée, pour dire pourquoi un couple est retenu ou écarté, par exemple un couple de pertinence élevée laissé de côté. Le cahier des charges ne l'exige pas ; le guide motive ses choix (p. 40), et la justification de la cotation (2b) reste séparée.
- **Versions** : les critères comptent comme changements de l'activité 2b, la priorité et son motif comme changements de 2c.
- **Pages** : 2b, un tableau comme celui du guide, avec un critère de filtre par source, par niveau et par pertinence (EXI_M2_07, optionnel) ; 2c, les couples, leur priorité, leur pertinence, leurs catégories et le motif du choix ; l'export range les retenus par priorité. Les niveaux se trient dans leur ordre, et non par ordre alphabétique.

## T37 – Cartographie des couples SR/OV et rapprochement avec les événements redoutés (J32)

- **Rapprochement** (EXI_M2_10) : **décision de l'utilisateur (fin de phase 3, 17/12/2026)** : une grille des événements redoutés × couples SR/OV retenus, et non des objectifs visés. **Précision de l'utilisateur (17/12/2026)** : savoir si un couple peut provoquer un événement redouté suppose qu'un scénario existe ; ce rapprochement n'est donc qu'**a priori**. C'est ce que fait le guide (v1.5, p. 40) en fin d'atelier 2 : confronter les points de vue de l'attaquant et du défenseur, vérifier que chaque événement redouté est lié à un couple et réciproquement. Les scénarios stratégiques de l'atelier 3 établissent les liens, et la gravité d'un scénario découle de ses propres événements redoutés (p. 49-50). Dans l'outil : cases « susceptible de provoquer », gravité **pressentie** (la plus forte), ligne de contrôle (événements sans couple retenu, couples retenus sans événement), exportée. En J37, l'outil signalera les écarts entre cette grille et les scénarios ; en J38, la gravité viendra des scénarios. Tous les événements redoutés de l'atelier 1 figurent dans la grille : l'outil ne marque pas d'événement comme « retenu ».
- **Cartographie** (EXI_M2_09) : le radar de J06. Deux visions : par sources de risque (la fiche méthode n° 4) ou par objectifs visés. Pertinence élevée au centre. Couleur : retenu ou non. Filtres : retenus seulement, une catégorie. L'export donne la vision par sources, sans filtre.
- **Page** : le radar et la grille sont deux onglets de la page 2c, car le cahier des charges les range dans l'activité 2.3.

## T38 – Recette de l'atelier 2 et colonnes masquées par défaut (J33)

- **Recette** : `outils/recette-atelier2.sh` part de l'atelier 1 de l'exemple écrit par le code, et non de la saisie de la recette 1 : chaque recette reste indépendante et dure moins de cinq minutes. Elle compare les ateliers 1 et 2 pour vérifier que l'atelier 2 ne modifie pas l'atelier 1.
- **Colonnes masquées par défaut** : une liste peut masquer des colonnes tant que l'utilisateur n'a rien choisi pour elle ; c'est le cas des colonnes redondantes de 2b et 2c, qui privaient l'objectif visé de place sur un écran de 1 280 pixels.

## T39 – Écosystème : catégories et parties prenantes (J34)

- **Catégories par défaut** (EXI_M3_01) : externes puis internes (contenu : T69). Chacune a une **nature** (« Externe » ou « Interne ») : la fiche conseille des cartographies distinctes. Comme en 2a, elles sont modifiables, supprimables (les parties prenantes restent, sans catégorie) et importables avec fusion par nom (EXI_M3_02, EXI_M3_03).
- **Références par catégorie** : le guide (v1.5, p. 47) numérote les parties prenantes par catégorie : C1 à C3, P1 à P3, F1 à F3. Chaque catégorie a donc un **code** (une à trois lettres : C, P, F, ST, SM, FL par défaut) ; sans code, PP1, PP2… Changer la catégorie d'une partie prenante lui donne la référence suivante de la nouvelle ; changer le code d'une catégorie renumérote ses parties prenantes. Les liens tiennent à l'élément et non à sa référence : rien ne se casse. Pour cela, la référence suivante se calcule désormais sur tous les éléments de l'étude, quelle que soit leur classe.
- **Niveaux de dangerosité** (EXI_M3_05) : le plan les mettait en J34 ; ils arrivent avec leur calcul, l'initial en J35 et le résiduel en J39. Un champ vide en J34 n'aurait rien apporté.

## T40 – Dangerosité des parties prenantes (J35)

- **Critères et métriques** (EXI_M3_07, EXI_M3_08) : les quatre critères du guide (p. 45), sur quatre niveaux (définitions : T69). Chaque critère est une échelle : ses niveaux s'ajoutent, se renomment, se déplacent et se retirent comme ceux des échelles de l'atelier 1 ; un niveau utilisé ne se retire pas sans dire où vont ses utilisations. Le nombre de critères reste fixé à quatre : la formule du cahier des charges les nomme.
- **Formule** (EXI_M3_09) : (Dépendance × Pénétration) / (Maturité cyber × Confiance). La pondération est un **exposant** par critère (1 par défaut ; 0 retire le critère, comme la fiche le permet pour la confiance ; 2 double son effet en échelle logarithmique). Un poids autre que 1 est en gras. La formule affichée sur la page suit les poids.
- **Valeur exacte** : la dangerosité se calcule en fractions exactes et s'affiche arrondie à deux décimales (« 0,33 »). La fiche arrondit à une décimale (C1 : 0,3), sauf P3 (2,25). La zone se lit sur la valeur exacte : C2 (1/6 ≈ 0,17) est donc « Hors périmètre » avec le seuil de veille de 0,2, alors que la fiche affiche 0,2.
- **Forçage** (EXI_M3_11, EXI_M3_15) : comme la pertinence en 2b, une valeur tapée dans la cellule remplace le calcul et s'affiche en gras ; la vider rend le calcul.
- **Seuils** (EXI_M3_12) : ceux du guide par défaut (veille 0,2 ; contrôle 0,9 ; danger 2,5). Une valeur égale à un seuil est dans la zone de ce seuil. Les seuils doivent croître de la veille au danger, sinon la saisie est refusée.
- **Import** : les parties prenantes importées peuvent apporter leurs niveaux (une colonne par critère, par l'intitulé du niveau) et leur justification. L'import de bases de métriques (EXI_M3_08, optionnel) n'est pas fait : à reprendre avec les autres imports optionnels si le besoin se confirme.

## T41 – Cartographie de dangerosité initiale et parties prenantes critiques (J36)

- **Figure du guide** (EXI_M3_13, v1.5 p. 47) : un secteur par catégorie ; la distance au centre suit la dangerosité, la plus dangereuse au centre, par bandes égales entre les seuils (échelle logarithmique dans chaque bande, composant de J06) ; le diamètre d'un point dit l'exposition (dépendance × pénétration), sa couleur la fiabilité cyber (maturité × confiance), avec les classes de la légende du guide (exposition < 3, 3-6, 7-9, ≥ 10 ; fiabilité < 4, 4-5, 6-7, ≥ 8). Avec des poids, exposition et fiabilité sont les produits pondérés. Une valeur hors des bornes du radar élargit le radar.
- **Parties prenantes critiques** (EXI_M3_14) : un choix de l'utilisateur, pas un calcul. Le guide (p. 48) retient F3, P3 et F2 et écarte P1 et F1 pourtant en zone de contrôle. On retient une partie prenante par la case « Critique » de la grille, par un clic sur son point du radar, ou par le bouton « Retenir danger et contrôle » (conseil de la fiche n° 5), qui ne retire rien. Une partie prenante critique a un contour épais.
- **Filtres** (EXI_M3_17, optionnels) : nature (la fiche conseille une cartographie des externes et une des internes), catégorie, critiques seulement.
- **Export** : la cartographie complète ; deux cartographies, externes et internes, quand les deux natures sont placées.

## T42 – Scénarios stratégiques, chemins d'attaque et événements (J37)

- **Structure** (EXI_M3_18, EXI_M3_19) : un scénario stratégique (SS1…) a un nom, une description, un couple SR/OV et des chemins d'attaque (CA1…) ; un chemin a un nom, une description et une suite ordonnée d'événements (EV1…). Un événement porte soit sur une partie prenante (événement intermédiaire), soit sur un événement redouté de l'atelier 1, dont on affiche la valeur métier : le cahier des charges demande d'associer l'événement redouté à une valeur métier, et le guide (p. 49) demande de puiser les événements redoutés dans la liste de l'atelier 1, quitte à la compléter. Choisir l'un efface l'autre.
- **Couple** : seulement un couple retenu en 2c (« OV2 » ou « SR2 / OV2 » suffit). Un scénario dont le couple n'est plus retenu, ou sans couple, est signalé.
- **Saisie en tableaux** (décision de J09, sans glisser-déposer : EXI_M3_20 optionnel non fait) : onglet « Scénarios », onglet « Chemins d'attaque » avec, sous la liste, les événements du chemin choisi (ajout après l'événement choisi, Monter, Descendre). Le graphe vient en J38.
- **Déplacer un chemin** : changer la cellule « Scénario » d'un chemin le déplace, avec ses événements et sa référence, à la fin des chemins de l'autre scénario.
- **Écarts avec le rapprochement a priori** (J32) : sous la liste des scénarios, une ligne de contrôle signale un événement redouté lié a priori à un couple (2c) qu'aucun scénario du couple n'atteint, et un événement atteint par un scénario mais non lié a priori. Rien n'est corrigé d'office : en 2c, les liens a priori restent ce que l'utilisateur a coché. La gravité tirée des scénarios est pour J38.
- **Exemple biotech** : les deux scénarios du guide (p. 50-52). Le guide dessine les événements sans les nommer tous ; les noms viennent de ses figures. Sa seconde figure écrit « Prestataire informatique (F2) » : F2 est le fournisseur de matériel de production.

## T43 – Gravité, vraisemblance et restitution des scénarios stratégiques (J38)

- **Gravité** (EXI_M3_21, EXI_M3_22) : la plus élevée des gravités des événements redoutés atteints par les chemins du scénario, et non celle de la grille a priori de l'activité 2c (J32) ; dans l'exemple, ER5, coché a priori pour SR2 / OV2, n'entre pas dans la gravité de SS1. L'utilisateur peut la forcer avec une justification (mécanisme de J22) : valeur en orange et en gras, « (forcée) » dans la liste et l'export.
- **Cas du guide du Club EBIOS sur la gravité** : un chemin qui n'atteint que des événements moins graves que son scénario est signalé dans la ligne de contrôle, avec le conseil d'en faire un scénario à part (le déplacement de chemin de J37 le permet).
- **Vraisemblance sans atelier 4** (EXI_M3_16) : proposée d'après la pertinence du couple, rang pour rang sur l'échelle de vraisemblance de l'étude : Faible → V1, Moyenne → V2, Élevée → V3 ; V4 seulement en la forçant. **Point de méthode à trancher en J40** : une correspondance proportionnelle donnerait Élevée → V4. Réévaluable par forçage, avec justification.
- **Graphe** (EXI_M3_23) : celui du guide (p. 50-51), avec le composant de J08 : source de risque à gauche, bandes « Écosystème » (événements intermédiaires, avec la partie prenante) et « Objet de l'étude » (événements redoutés, avec l'événement redouté et la valeur métier), objectif visé à droite ; un chemin d'attaque par trajet, numéroté dans la légende (« Chemin d'attaque 1 »). Export : tableau de synthèse du guide (p. 52) avec gravité et vraisemblance, un graphe par scénario, puis les chemins et leurs événements.
- **Filtres** (optionnels) : couple, événements redoutés, gravité, vraisemblance (sur le niveau, forcé ou non).

## T44 – Mesures de sécurité sur l'écosystème et dangerosité résiduelle (J39)

- **Mesure** (EXI_M3_24) : un objet à part (ME1…), sur une partie prenante et sur des chemins d'attaque, avec une description : le tableau du guide (p. 54) en découle, une ligne par partie prenante.
- **Effet sur la dangerosité** : un niveau cible par critère, porté par la partie prenante et non par la mesure. Le guide exprime ainsi l'effet de plusieurs mesures (« la pénétration des fournisseurs de 3 à 2 »), et deux mesures sur un même critère ne s'additionnent pas. Saisi le niveau initial, ou rien, la cible disparaît.
- **Dangerosité résiduelle** (EXI_M3_25) : la même formule, poids compris, avec les niveaux cibles ; sans cible, la dangerosité initiale, forcée ou non. Une dangerosité forcée n'est pas reportée quand il y a une cible : le forçage ne dit rien de l'effet des mesures. L'exemple redonne le guide : F2 2 → 1,33, F3 3 → 2, P3 2,25 → 1,5.
- **Cartographie résiduelle** (EXI_M3_26, EXI_M3_27) : la cartographie de J36 en mode résiduel, mêmes seuils et mêmes bornes que l'initiale (les bornes couvrent les deux jeux de valeurs), avec les mêmes filtres ; on bascule de l'une à l'autre dans l'onglet. La bulle d'un point donne aussi la dangerosité initiale.
- **Mise en garde du guide** (p. 53, note 26) : rappelée sur la page ; l'outil ne vérifie pas que la mesure est appliquée.
- **Export** (EXI_M3_28) : le tableau de synthèse du guide (partie prenante, chemins, mesures, niveaux cibles, menace initiale et résiduelle), le détail des mesures, la cartographie résiduelle (une par nature si les deux sont placées).

## T45 – Recette de l'atelier 3 (J40)

- **Recette** : `outils/recette-atelier3.sh`, sur le modèle des deux premières ; comparaison par `EbiosRMExempleBiotech ecartsAtelier3Avec:` (ateliers 1 à 3, mesures et niveaux cibles compris).
- **Raccourcis dans les listes déroulantes** : la zone de texte d'une liste déroulante de Spec garde Ctrl+S, comme les champs avant J19 ; or le clavier y va quand on montre un onglet de cartographie. Les listes déroulantes des pages relaient désormais les raccourcis de la fenêtre (`EbiosRMPage>>newDropList`). Pas de fiche amont : c'est le comportement prévu de Rubric, déjà contourné pour les champs.
- **« É » au clavier** : Maj+é, dans un champ vidé (J19) ; `outils/saisie.sh` sait aussi taper « → ».

## T46 – Décisions de fin de phase 5 (20/12/2026)

- **Règle du ET** (J45) : la plus faible probabilité de succès et la plus forte difficulté des actions qui précèdent.
- **Chaînes d'environ dix étapes** : l'outil propose un niveau de vraisemblance de moins ; l'utilisateur l'applique ou non, et la trace est gardée.
- **Source de risque très déterminée** : un niveau de plus, par forçage manuel justifié.
- **Vraisemblance sans atelier 4** (T43) : rang pour rang confirmé (Faible V1, Moyenne V2, Élevée V3).
- **Dangerosité** (T40) : valeur exacte, sans arrondi avant la zone ; C2 reste hors périmètre.

## T47 – Base d'actions élémentaires (J41)

- **Source** : la fiche méthode de l'ANSSI « Élaborer des graphes d'attaque » (atelier 4), lue sur messervices.cyber.gouv.fr le 20/12/2026 : séquence d'attaque en quatre phases (Connaître, Rentrer, Trouver, Exploiter), sept catégories d'actions élémentaires et, pour chacune, les moyens et techniques couramment observés. Le guide v1.5 (p. 63) reprend la même séquence.
- **Base par défaut** (EXI_M4_03) : phases, catégories et actions numérotées AE1, AE2… Contenu : T69, qui remplace celui de la fiche.
- **Modèle** : la base est propre à l'étude. Une catégorie appartient à une phase ; une action appartient à une catégorie, et sa phase est celle de sa catégorie sauf si une autre lui est donnée (en gras) : on peut ainsi ajouter une phase et y mettre des actions existantes. Une seule phase par action : les graphes de J43 placent chaque action dans une colonne. L'ordre des phases est celui de la liste ; une nouvelle phase se place après la phase choisie.
- **Import et fusion** (EXI_M4_04) : par onglet (actions, catégories, phases), avec le mécanisme de J24, fusion par nom sans tenir compte de la casse ni des accents ; le CSV exporté d'un onglet se réimporte sans doublon. « Compléter la base » fusionne la base de la fiche dans toute étude (une étude d'avant J41 n'en a pas), sans toucher ce qui porte déjà le même nom.
- **Hors V1** : le glisser-déposer depuis la base (EXI_M4_02, optionnel, reporté en V2) ; les techniques MITRE ATT&CK et le sélecteur du Club EBIOS.

## T48 – Scénarios opérationnels, actions et modes opératoires (J42)

- **Structure** (EXI_M4_01) : un scénario opérationnel (SO1…) a un nom, une description, un scénario stratégique et, parmi les chemins de celui-ci, le chemin d'attaque qu'il détaille (le guide, p. 62, réalise « un premier scénario opérationnel correspondant à un chemin d'attaque stratégique »). Saisir le chemin donne aussi le scénario stratégique ; changer de scénario stratégique oublie un chemin qui n'est pas le sien. L'objectif visé est celui du couple du scénario stratégique.
- **Actions** (EXI_M4_05) : chaque action du scénario a un nom propre au scénario (« Intrusion via mail d'hameçonnage sur service RH »), l'action élémentaire de la base qu'elle applique (AE11), une phase (celle de l'action élémentaire, sauf si une autre est saisie : en gras), un bien support, et les numéros des actions qui la précèdent. Elles sont numérotées dans leur ordre (1, 2…), sans référence propre : c'est ainsi que la fiche 8 et le prototype de J09 les désignent. Une boucle est refusée, et la saisie refusée reste dans sa cellule (nouvelle vérification par ligne des colonnes, `EbiosRMColonne>>verifier:`). Une action sans bien support n'est pas refusée : la ligne de contrôle la signale.
- **Modes opératoires** (EXI_M4_01) : un nom, une description et les actions par lesquelles ils passent (« 1, 6, 13 »). Ils sont saisis, et non déduits du graphe : dans l'exemple de la p. 63, les trois modes partagent des actions et se distinguent par leur entrée.
- **Saisie en tableaux** (décision de J09, sans glisser-déposer : EXI_M4_02 optionnel non fait) : page 4a, onglets « Scénarios », « Actions des scénarios » et « Modes opératoires », avant ceux de la base. Les opérateurs ET et OU, et le graphe, sont pour J43.
- **Exemple biotech** (critère du jalon) : le graphe de la p. 63 sur CA1, 13 actions, leurs liens, et les trois modes opératoires de la p. 64. Le guide écrit « Instruction » pour « Intrusion ». Il ne nomme aucun bien support : ceux de l'exemple sont un choix de l'outil, avec quatre biens supports que le guide ne liste pas en atelier 1 (postes de travail, messagerie, réseaux internes, personnel) ; les deux reconnaissances externes restent sans bien support, et le contrôle les signale. La dernière action, « Vol et exploitation de données de R&D », est la case rouge de la figure ; le nœud de l'objectif visé viendra avec le graphe de J43.

## T49 – Opérateurs ET et OU, objectif visé et graphe des scénarios opérationnels (J43)

- **Opérateurs** (EXI_M4_06) : une action précédée de plusieurs actions les combine par OU (par défaut : une seule suffit) ou par ET (il les faut toutes). La cellule « Opérateur » ne se saisit qu'à partir de deux prédécesseurs ; l'opérateur s'efface quand il n'en reste qu'un. Le fichier garde le texte « et ».
- **Objectif visé** : un nœud à droite du graphe, comme dans la fiche 8, et non une action. Les actions qui l'atteignent se marquent dans la colonne « Vers l'objectif » (comme la ligne de l'objectif du prototype de J09) ; elles ne sont pas déduites des actions sans suite, pour qu'une action laissée en plan reste visible : la ligne de contrôle signale les actions qui ne mènent pas encore à l'objectif. Son nom est celui du couple SR/OV, ou un nom court saisi dans l'onglet « Scénarios » (« Vol et exploitation de données de R&D »). L'objectif se combine toujours par OU : un ET sur l'objectif n'est pas prévu.
- **Exemple biotech** : la case rouge de la p. 63 devient l'objectif visé ; le scénario a donc 12 actions (13 en J42), et les modes opératoires s'arrêtent aux actions 12, 6 et 8.
- **Graphe en direct** : sous le tableau des actions (partage réglable), redessiné à chaque modification et à chaque annulation, avec le composant de J08 : une colonne par phase de la base de l'étude, les actions numérotées comme dans le tableau, ET et OU aux convergences. La ligne choisie est encadrée dans le graphe ; un clic sur une action choisit sa ligne. Une action sans phase va dans la première colonne.
- **Modes opératoires** : ceux du scénario, dans leur ordre, et non plus déduits des liens vers l'objectif (`EbiosRMGrapheAttaque>>mode:noeuds:`) ; la légende donne leur nom.
- **Boucles** : refusées dès J42.
- **Exportation** : le graphe de chaque scénario qui a des actions, en paysage, après les tableaux.

## T50 – Méthodes de cotation, grilles et aide à la cotation (J44)

- **Source** : la fiche méthode n° 8 de l'ANSSI, relue le 22/12/2026 (grilles p. 2 et 3, exemple p. 6 et 7, éléments d'aide p. 8 à 12).
- **Une méthode pour toute l'étude** (EXI_M4_07, EXI_M4_08) : expresse, standard ou avancée, choisie en haut de la page 4b et changée à tout moment. Tant que rien n'est choisi, c'est la standard. Changer de méthode ne modifie que ce choix : les cotes de chaque méthode sont des attributs distincts (vraisemblance directe du scénario et des modes opératoires ; probabilité de succès ; difficulté technique), et l'écran montre celles de la méthode. La probabilité est commune à la standard et à l'avancée.
- **Expresse** (EXI_M4_09) : la vraisemblance du scénario et, si on le souhaite, celle de chaque mode opératoire. La variante de la fiche qui croise une probabilité et une difficulté globales n'est pas faite ; la matrice de croisement vient en J45 avec la méthode avancée.
- **Grilles** (EXI_M4_12) : quatre niveaux, Pr1 à Pr4 et Diff1 à Diff4, comme l'exemple de la fiche et comme l'échelle V1 à V4. La fiche en propose cinq, avec un niveau 0 (« Très faible », « Négligeable ») : on peut ajouter des niveaux, mais leur code part toujours de 1. La fiche demande autant de niveaux que pour la vraisemblance : un écart est signalé, sans être refusé.
- **Seuils** : des pourcentages modifiables, un par niveau de probabilité (valeurs : T69). Ils sont indicatifs, comme dans la fiche : aucun calcul ne s'en sert. L'échelle de vraisemblance et celle de difficulté peuvent aussi en recevoir.
- **Aide à la cotation** (EXI_M4_15) : des éléments reliés aux catégories d'actions de J41 (contenu : T69). Ceux de l'action choisie s'affichent sous le tableau des cotes.
- **Import** (EXI_M4_13, optionnel) : une grille à la fois, le niveau étant reconnu par son code (« Pr3 ») ; le code suivant le dernier ajoute un niveau. La base d'aide s'importe par nom d'élément.
- **Études d'avant J44** : le bouton « Compléter la base » leur donne les grilles et l'aide.
- **Exemple biotech** : les cotes de la fiche. Elle ne donne pas la probabilité des actions 2 et 8 ; 2 et 3 redonnent l'indice 2 de son tableau pour le troisième mode opératoire (choix de J08).

## T51 – Calcul de la vraisemblance des scénarios opérationnels (J45)

- **Indices** (EXI_M4_14) : ceux de la fiche méthode n° 8, d'action en action. Probabilité : la plus faible entre celle de l'action et la plus forte de celles qui y mènent. Difficulté : la plus forte entre celle de l'action et la plus faible de celles qui y mènent. Avec ET : la plus faible probabilité et la plus forte difficulté de celles qui y mènent (T46).
- **Standard** : l'indice de probabilité à l'objectif visé donne le niveau de vraisemblance de même rang. **Expresse** : la vraisemblance donnée au scénario, sinon la plus haute de celles données à ses modes opératoires.
- **Avancée, deux calculs au choix** : croiser les deux indices de chaque mode opératoire et garder le plus vraisemblable (celui que la fiche conseille, choisi au départ) ; ou croiser les indices globaux, qui peut surestimer parce qu'il mélange des modes différents (la fiche le dit, et l'exemple le montre : V3 au lieu de V2). La méthode standard n'a qu'un calcul.
- **Modes opératoires** : ceux que l'utilisateur a saisis. Une action qui atteint l'objectif sans être dans aucun mode compte comme une voie de plus, pour ne pas sous-estimer. Un mode qui n'atteint pas l'objectif ne compte pas. Sans mode saisi, il y a une voie par action qui atteint l'objectif. Le contrôle signale chacun de ces cas.
- **Cote manquante** : pas de résultat, plutôt qu'un résultat partiel. Une action qui ne mène pas à l'objectif n'empêche pas le calcul.
- **Grille de croisement** : celle de la fiche (p. 3), modifiable case par case. La fiche va de 0 à 4 ; avec quatre niveaux, comme dans son exemple, V1 tient aussi lieu de V0. Avec une échelle de cinq niveaux ou plus, V1 est le niveau 0 de la fiche et les rangs sont décalés d'un. Seules les cases changées sont enregistrées.
- **Forçage** (EXI_M4_16) : mécanisme de J22, avec justification. La valeur forcée reste quand la méthode change ; le contrôle dit ce que donne le calcul.
- **Longues chaînes** (T46) : à partir de dix actions à la suite dans tous les modes les plus vraisemblables, l'outil propose un niveau de moins. Le bouton « Retirer un niveau » l'applique comme une valeur forcée, avec sa justification : c'est la trace.
- **Source de risque très déterminée** (T46) : un niveau de plus, à la main, par forçage justifié.
- **Graphe de la page 4a** : les cotes de la méthode et, si aucune ne manque, les indices cumulés.
- **Hors de ce jalon** : la vraisemblance d'un scénario stratégique (3b) reste celle proposée sans atelier 4.

## T52 – Actions critiques et mode de moindre effort (J46)

- **Mode opératoire de moindre effort** (EXI_M4_17) : le plus vraisemblable. En avancée, quand plusieurs ont la même vraisemblance, celui dont la difficulté est la plus faible, puis dont la probabilité est la plus forte ; s'ils restent égaux, tous sont montrés. Sur l'exemple : le mode 1 en standard, comme l'écrit la fiche méthode n° 8 (p. 6) ; en avancée les trois modes sont V2, la fiche (p. 7) désigne les 2 et 3 comme les moins difficiles, et l'outil retient le 3, plus probable que le 2.
- **Chemin de moindre effort** : dans ce mode, les actions à enchaîner. Là où une seule action suffit (OU), celles qu'une autre dépasse sont écartées : aussi probable et aussi facile, et meilleure sur un des deux indices. Sur l'exemple, l'action 3 est écartée au profit de 4 et 5 ; la figure de la fiche, elle, colore tout le mode 1.
- **Actions les plus critiques** : parmi celles qui mènent à l'objectif, en standard les plus probables ; en avancée, celles que la grille de croisement classe le plus haut d'après leurs propres cotes. À égalité, toutes. Elles peuvent être hors du mode de moindre effort : ce sont les plus faciles une à une.
- **Cote manquante** : rien n'est désigné, comme pour la vraisemblance (T51). **Expresse** : seulement le mode opératoire le plus vraisemblable, s'ils sont cotés.
- **Sur le graphe** : page 4b, onglet « Points critiques », et à l'export. Traits épais pour le chemin ; cadre orange épais et mot « Critique » pour les actions, lisibles sans la couleur. Le graphe de la page 4a reste sans mise en évidence.
- **Correction de J45** : le dessin recalculait les indices cumulés même quand une cote manquait, et montrait alors un résultat que le calcul ne donne pas. Il ne montre plus que les cotes saisies.

## T53 – Synthèse et restitution de l'atelier 4 (J47)

- **Synthèse** (EXI_M4_18) : page 4b, onglet « Synthèse ». Le tableau de la p. 67 du guide (chemin d'attaque stratégique, vraisemblance globale), avec le scénario opérationnel et sa gravité, qui est celle du scénario stratégique (p. 65). Une vraisemblance forcée est marquée.
- **Modes opératoires, si on le souhaite** : une case les ajoute sous chaque scénario, avec leur propre vraisemblance.
- **Seuil** (optionnel) : « À partir de V3 » ne garde que les scénarios au moins aussi vraisemblables ; leurs modes opératoires suivent, quelle que soit leur vraisemblance. Un scénario sans vraisemblance n'est alors pas montré, et la note en donne le nombre. S'y ajoutent les filtres habituels (scénario stratégique, gravité, vraisemblance, recherche).
- **Export** : la synthèse s'exporte telle qu'affichée, et une note donne le seuil et les filtres (T28). Les autres tableaux de la page restent complets. Les scénarios eux-mêmes, leurs actions, leurs modes opératoires et leurs graphes s'exportent depuis la page 4a (J42, J43).
- **Exemple biotech** : cinq scénarios opérationnels, un par chemin d'attaque. Le guide ne représente pas les quatre derniers (p. 66) : ils n'ont ni actions ni modes opératoires, et leur vraisemblance est donnée directement, donc en méthode expresse. Le premier garde ses cotes, qui donnent aussi V3 en standard. Les noms des quatre derniers sont un choix de l'outil.

## T54 – Recette de l'atelier 4, clavier et graphe en direct (J48)

- **Recette** : `outils/recette-atelier4.sh`, sur le modèle des trois premières ; comparaison avec `EbiosRMExempleBiotech atelier4`, ateliers 1 à 4. Elle contrôle aussi que les graphes photographiés ne sont pas vides.
- **Le champ d'une cellule prend le clavier tout de suite** : la ligne est rendue visible et construite dans le même geste que le clic ou la touche Tab, sans attendre le dessin suivant. Si le tableau se redessine pendant la frappe, le nouveau champ reprend le texte et la place du curseur de l'ancien. Vaut pour tous les tableaux.
- **Graphe en direct, mais après la ligne** : en 4a, le graphe se redessine quand la saisie s'arrête (un quart de seconde sans changement, aucune cellule ouverte). Le dessiner à chaque cellule prenait jusqu'à une demi-seconde.
- **Une vue Roassal pas encore ouverte** ne doit pas être interrogée par `canvas`, qui crée un dessin vide que la vue garde : `currentCanvas`.
- **Un onglet dont la disposition change** contient un panneau intérieur, seul modifié : le composant d'onglets de Spec garde la première page construite.
- **Après W3** : des colonnes trop larges pour le tableau sont toutes réduites, jamais cachées (66 points au moins tant que la place le permet). Tab enchaîne les lignes et revient à la première. Une saisie refusée dit pourquoi sous sa case (`EbiosRMMessageSaisie`). La légende d'un mode opératoire donne les indices de ses seules actions, comme `EbiosRMCalculVraisemblance`.
- **Mode opératoire incomplet** : le calcul ignorait l'action manquante et le signalait. Remplacé par T58.

## T55 – Décisions de fin de phase 6 (22/12/2026)

- **Recette de l'atelier 4** (J48) : accord.
- **Action sans bien support** (EXI_M4_05) : signalée dans le contrôle, acceptée.
- **Mode de moindre effort à égalité**, méthode avancée : départagé par la difficulté la plus faible, puis la probabilité la plus forte.
- **Vraisemblance d'un scénario stratégique** : 3b garde la sienne ; la matrice de l'atelier 5 (J49) prend celle de l'atelier 4 quand elle existe.
- **Fiches amont 018, 019 et 020** : l'utilisateur les dépose quand il veut.

## T56 – Risques, cartographie et stratégie (J49)

- **Un risque par chemin d'attaque**, comme R1 à R5 dans l'exemple du guide (p. 72). Le texte du guide dit que les risques sont « de manière usuelle » décrits par leurs scénarios stratégiques, mais son exemple en tire trois d'un seul scénario. Remplacé par T62.
- **Les risques sont enregistrés**, pas recalculés : ils ont leur phrase, leur stratégie, et bientôt leurs mesures. Un bouton ajoute ceux qui manquent, et le contrôle les cite ; rien ne s'ajoute tout seul. Supprimer un chemin supprime son risque, après avertissement.
- **Gravité** : celle du scénario stratégique (T53). **Vraisemblance** : la plus haute des scénarios opérationnels du chemin, sinon celle de 3b (T55). Ni l'une ni l'autre ne se force ici : elles se changent dans leur atelier.
- **Risques non intentionnels** (guide, p. 71, note 35 ; EXI_M1_15) : sans chemin. Leur gravité est celle de l'événement redouté choisi, sinon elle est saisie ; leur vraisemblance est saisie.
- **Stratégie** : chaque case de la matrice a sa classe, celle de la figure du guide (p. 75) tant que l'utilisateur ne la change pas ; hors 4 × 4, la règle de J07. Un risque suit sa case, sauf décision propre, justifiée ; il porte alors sa couleur sur la carte. La note 38 du guide prévoit cette décision risque par risque.
- **Clic sur une case** : classe suivante, en boucle, annulable. Pas de menu : c'est la coloration « directement, par clic ».
- **Carte de 5a sans couleur** au départ, comme p. 72 ; une case à cocher montre la stratégie. La carte suit les filtres de la liste.
- **Couverture** : au-delà de 15 risques, l'écran liste les risques sans une colonne chacun ; l'export garde les colonnes.
- **Couleurs de gravité** : vert, jaune, orange, rouge, du plus bas au plus haut, réparties quand l'échelle n'a pas quatre niveaux. Seule la gravité en a.
- **Sauvegarde automatique** : l'attente d'une pause de frappe, ajoutée ici, a été retirée en J50. La lettre perdue venait des scripts d'essai, pas de l'application (fiche 009).

## T57 – Plan de traitement (J50)

- **Mesure** (MS1… ; « M » est déjà pris par les missions) : un objet de l'activité 5b, lié à un ou plusieurs risques et aux éléments concernés (valeurs métier, biens supports, parties prenantes). Colonnes du guide (p. 77), plus la catégorie, l'élément concerné, l'avancement et les commentaires du cahier des charges.
- **Catégories** : les quatre de la fiche méthode n° 9 (lue le 22/12/2026 sur messervices.cyber.gouv.fr). La liste de choix rappelle ce que la fiche y range.
- **Statut et avancement** : une seule colonne, « En cours (40 %) ». On y tape un statut ou un pourcentage ; 0 % donne « À lancer », 100 % « Terminé ». Ils ne peuvent pas se contredire.
- **Échéance** : une durée en mois, comme dans le guide, ou une date. Seule une date peut être signalée dépassée : l'étude ne connaît pas le départ du plan.
- **Coût** : « + » à « +++ » ou un montant libre. **Charge** : un nombre de jours. **Priorité** : P1 à P4, comme en 2c.
- **Mesures de l'activité 3c** : le guide (p. 76) veut les mesures de tous les ateliers dans le plan. Un bouton les y copie, avec les risques de leurs chemins d'attaque ; la copie vit ensuite sa vie. Le contrôle cite celles qui manquent. Rien ne vient encore des écarts du socle (1d) ni des actions critiques (4b).
- **Contrôle** : risques à traiter sans mesure (ceux que la stratégie n'accepte pas en l'état), échéances dépassées, mesures sans risque ; sans catégorie, responsable, coût ou échéance (le minimum de la fiche n° 9).
- **Export** : le tableau du guide, en paysage, un bandeau par catégorie ; les filtres et le tri de l'écran sont suivis. Trois colonnes sont masquées au départ faute de place, mais exportées si elles sont remplies. Dès que l'utilisateur choisit ses colonnes, seules les visibles sortent, et le document cite les absentes.
- **Exemple** : dans le guide, la ligne « Chiffrement des échanges » n'a pas de risque et son « +++ » est dans la colonne du responsable. Il est repris comme coût ; la mesure reste sans risque ni responsable, et le contrôle le dit.
- **Dans tous les tableaux** : un nombre dans un texte se trie comme un nombre (R2 avant R10) ; la liste de propositions d'une cellule étroite s'élargit pour rester lisible.

## T58 – Cohérence des modes opératoires (correction, 22/12/2026)

- **Décision de l'utilisateur** : tant qu'un mode opératoire est incohérent, la vraisemblance du scénario n'est pas calculée, comme lorsqu'une cote manque. Elle remplace la règle de T54.
- **Cohérent** : chaque action du mode est précédée d'une de celles qui y mènent (de toutes avec ET) et suivie d'une autre, jusqu'à l'objectif visé ; toutes sont reliées entre elles. Deux attaques séparées font deux modes, car leurs indices se mélangeraient.
- **La saisie n'est pas refusée** : un mode en cours de saisie est forcément incohérent. Un mode sans action n'est pas jugé ; il est signalé.
- **« Compléter »** n'ajoute que ce qui est certain : le seul prédécesseur, tous ceux d'un ET, la seule suite.

## T59 – Risque résiduel (J51)

- **Niveaux résiduels** : ceux du risque initial tant que l'utilisateur n'en donne pas d'autres. L'outil n'en calcule pas : le guide laisse cette estimation à l'analyste. Redonner le niveau initial, ou « Revenir au risque initial », annule la réévaluation.
- **Forcé** (EXI_M5_09) : un niveau que le plan de traitement n'explique pas, parce qu'aucune mesure ne porte sur le risque ou que le niveau est plus haut que l'initial. Il est accepté, marqué, et une justification est demandée.
- **Stratégie résiduelle** : celle de la case. Une décision propre au risque (5b) ne vaut que pour ses niveaux initiaux.
- **Toutes les mesures comptent**, quel que soit leur avancement : le risque résiduel est celui d'après le plan. Une cartographie par étape du plan (conseil du guide, p. 79) est laissée pour la V2.

## T60 – Risques résiduels documentés (J52)

- **Une fiche par risque**, RR1 pour R1, d'après le modèle du guide (p. 78). Le risque résiduel n'est pas un objet à part : c'est le même risque après le plan, avec son propre libellé si l'utilisateur en donne un (conseil du guide, p. 79).
- **Saisi** : libellé, description, vulnérabilités, facteurs aggravants, gestion du risque. **Repris de l'étude** : impacts, événements redoutés, mesures et leur statut, niveaux initiaux et résiduels.
- **Plusieurs vulnérabilités ou mesures de suivi** se séparent par « ; ». Dans la fiche exportée, celles de la gestion du risque deviennent une liste à puces.
- **Filtres** communs aux deux onglets de la page 5c et à l'export : gravité résiduelle à partir d'un niveau, catégorie d'impact (celles des événements redoutés, 1c).
- **Export** : les deux cartographies, la synthèse, la liste (un tableau, donc aussi en CSV), puis les fiches.

## T61 – Recette de l'atelier 5 et cadre de suivi (J53)

- **Recette** : `outils/recette-atelier5.sh`, sur le modèle des quatre premières ; comparaison avec `EbiosRMExempleBiotech atelier5`, ateliers 1 à 5.
- **Activité 5d** : aucune exigence du cahier des charges. La page suit le guide (p. 81 et sa note 41) : indicateurs calculés d'après l'étude (avancement du plan, retards, charge, écarts du socle, risques résiduels par niveau) et texte mis en forme, `cadreSuivi`. La trame du guide ne s'insère que si le texte est vide.
- **Chaque activité a sa page** : la page « à venir » est supprimée.

## T62 – Décisions de fin de phase 7 (23/12/2026)

- **Recette de l'atelier 5** (J53) : accord.
- **Un risque par scénario stratégique**, comme le dit le texte du guide (p. 71), et non plus par chemin d'attaque : remplace le premier point de T56.
  - Sa vraisemblance est la plus haute des scénarios opérationnels de tous ses chemins, sinon celle de 3b. Un chemin auquel l'atelier 4 ne donne pas de vraisemblance est signalé.
  - **Choix de l'outil** : la case « Un risque par chemin d'attaque » (5a), décochée au départ, détaille les scénarios. Sans elle, les figures des p. 72, 75 et 80, citées par le cahier des charges, ne pourraient pas être refaites : leurs R1 à R3 viennent d'un même scénario.
  - Un scénario déjà détaillé reçoit ses chemins manquants, quelle que soit la case. Pour changer de découpage, retirer les risques du scénario et les ajouter de nouveau.
- **Stratégie par case de la matrice**, avec une décision propre possible pour un risque : confirmée (T56).
- **Niveaux résiduels** estimés par l'analyste, « forcés » quand le plan ne les explique pas : confirmés (T59).

## T63 – Rapport complet (J54)

- **Le rapport réunit les exports des pages** : aucune mise en forme à part, donc un seul endroit à corriger. Les pages sont construites sans être montrées, puis oubliées ; l'étude ne change pas.
- **Tout ce qui est rempli y figure**, quels que soient les filtres, les tris et les colonnes masquées de l'écran. L'export d'une page, lui, suit toujours l'écran (T28).
- **Ordre** : versions de l'étude, ateliers et activités dans l'ordre de la méthode, puis annexes : exigences des référentiels, catégories, métriques, base d'actions, grilles et aide à la cotation.
- **Un contenu présent dans deux activités** (échelle de gravité, cartographie du risque initial) n'est écrit qu'une fois, dans la première.
- **Choix des sections** : une case par contenu, par activité et par atelier. Ce qui est vide est décoché au départ. Le choix n'est pas gardé d'une fois à l'autre.
- **La première page dit ce qui manque** : « Non renseigné dans l'étude » et « Laissé hors de ce rapport », pour qu'un extrait ne passe pas pour le tout.
- **Sommaire** : des liens, sans numéros de page, que les navigateurs ne savent pas calculer dans un sommaire. Chaque atelier commence une page.
- **Paquet livré** : les tests et les prototypes de la phase 1, démonstrateur compris, n'y sont plus. L'essai du paquet se fait dans la vraie fenêtre.

## T64 – Recette de conformité (J55)

- **Matrice** : `docs/conformite.md`, une ligne par exigence, avec l'endroit et les tests. `outils/verifier-conformite.sh`, lancé par `tout.sh`, vérifie que ces tests existent. Il ne dit pas s'ils suffisent : cela, c'est la relecture.
- **Incohérences** (`EbiosRMCoherenceEtude`) : chaque valeur est valable, mais pas l'ensemble. Comme pour T58, rien n'est refusé, tout est signalé, dans le contrôle de l'activité :
  - 1a : cycle opérationnel plus long que le cycle stratégique ;
  - 3b : scénario sans chemin ; chemin vide, sans événement redouté, ou qui continue après lui ; événement sans lien ; couple retenu sans scénario ;
  - 3c : partie prenante critique sans mesure ; mesure sur un chemin qui ne passe pas par elle ; cible sans mesure, ou qui augmente la dangerosité ;
  - 4a : action qui suit une action d'une phase plus avancée ;
  - 4b : seuils d'une grille ou croisement qui vont à l'envers ;
  - 5b : case de la matrice mieux acceptée qu'une case moins grave ou moins vraisemblable.
- **Pas de blocage du calcul** : à la différence des modes opératoires, aucun de ces cas ne fausse un résultat sans qu'on le voie.
- **Étude d'exemple** : celle du guide, livrée dans le dossier `exemples` et ouverte comme une étude jamais enregistrée. Le fichier livré n'est que lu. Son nom n'a pas d'accent, qu'une archive peut abîmer sous Windows.
- **Fenêtre du système** : son titre suit l'étude, avec « * » tant que des changements ne sont pas enregistrés ; son icône est une petite matrice de risque. L'icône du fichier `EBIOS RM.exe` reste celle de Pharo (J58).

## T65 – Ergonomie et robustesse (J56)

- **Valeurs calculées gardées jusqu'au prochain changement** (`EbiosRMJournal>>memoriser:pour:par:`) : toute écriture d'un attribut, annulation comprise, les oublie toutes. Rien à déclarer, donc rien à oublier de déclarer.
- **Un graphe identique n'est pas redessiné** : son empreinte est comparée à la précédente.
- **Rapport écrit par étapes** : une fenêtre montre l'avancée et permet d'arrêter ; aucun fichier ne reste alors. Images en paysage de 2 400 points au lieu de 3 000.
- **Fichier abîmé** : la nature de chaque valeur est vérifiée à l'ouverture (`EbiosRMFormatEtude>>natures`). Un fichier qui ne la respecte pas est refusé avec un message, plutôt que d'échouer plus tard dans une page. Seul ce que l'application remplit toujours est exigé ; un nom vide est accepté.
- **Raccourcis** : Ctrl+Maj+N ajoute un élément dans l'onglet affiché, Ctrl+Maj+D un détail (exigence, événement).
- **Annexe A 9** : l'éditeur, l'export et le rapport ne donnent que les grilles de la méthode choisie. L'onglet « Croisement » reste visible et dit s'il sert.
- **Fenêtre** : sa taille est reprise au lancement suivant.

## T66 – Corrections après la revue de code (J56)

- **Une case de la matrice ou de la grille de croisement disparaît avec un niveau qui la nomme.** Avant, elle restait sans niveau, et l'étude enregistrée ne se rouvrait plus.
- **Règle pour `EbiosRMFormatEtude>>obligatoires`** : jamais un lien que la suppression de sa cible peut vider. `EbiosRMSuppressionsTest` supprime des éléments de chaque type, enregistre et rouvre.
- **À l'ouverture**, les actions d'un scénario opérationnel doivent se suivre sans boucle, dans leur scénario ; sinon le fichier est refusé.
- **Deux règles restent écrites deux fois** : la stratégie par défaut et les ET/OU. Le paquet des dessins ne connaît pas le modèle (T56, J45) ; un test vérifie chaque fois que les deux copies s'accordent.

## T67 – Guide d'utilisation (J57)

- **Un seul texte** : `docs/guide/guide.md`, en Markdown. `outils/paquet.sh` en fait un fichier HTML unique, images comprises, avec pandoc.
- **Ouvert dans le navigateur** par « Aide > Guide d'utilisation ». Pharo ne sait pas si un navigateur s'est ouvert : un message donne aussi le fichier.
- **Le guide est essayé** : `outils/essai-guide.sh` suit les six étapes du chapitre 3 dans l'application livrée et compare l'étude obtenue à celle que le guide annonce. Ses images viennent de cet essai.
- **Étude d'initiation sans l'atelier 4**, avec la vraisemblance tirée de la pertinence (EXI_M3_16) : le plus court chemin complet jusqu'au rapport.
- **Depuis une image Pharo** : `README.md` donne le chargement par Metacello, à partir d'un clone. `github://` n'est pas possible tant que le dépôt est privé. Dans une image, la fenêtre a une croix : elle demande quoi faire des modifications, comme Ctrl+Q. `outils/essai-metacello.sh` exécute les commandes du README.
- **Contenus des fiches méthode** : réutilisation soumise à l'accord de l'ANSSI. Sans effet sur la mise au point ; à régler avant toute diffusion externe (D8, J58).
- **Données sensibles** : le guide dit que rien n'est chiffré, où l'application écrit, et comment protéger le poste.

## T68 – Options et copie de secours (J58, étape 1)

- **Copie de secours à côté de l'étude** (décision de l'utilisateur, 23/12/2026) : le dossier de réglages n'est peut-être pas chiffré, celui de l'étude a été choisi. Elle remplace T22 sur ce point.
- **Jamais de repli** : si l'écriture échoue, aucune copie ailleurs, et un avertissement en rouge. Une étude jamais enregistrée n'a donc pas de copie, et la barre d'état le dit.
- **Le dossier de réglages ne garde que des chemins et des dates**. La copie prend les droits d'accès du fichier de l'étude.
- **Nom** : `Biotech.secours-3k9f2a.ebiosrm`. La marque évite que deux postes écrivent la même copie sur un partage ; l'extension permet de l'ouvrir à la main depuis un autre poste.
- **Disque débranché** : la copie reste proposée, avec la mention « dossier inaccessible ».
- **Page « Options »**, trois parties selon l'endroit où le choix s'enregistre : l'étude, cette étude sur ce poste, le poste. L'emplacement de la copie n'est pas dans l'étude : un chemin n'a de sens que sur une machine, et la décrirait à ses lecteurs.
- **Découpage des risques enregistré avec l'étude** (`decoupageRisques`). Il ne change pas les risques déjà créés. Pas de choix « par mode opératoire » (décision de l'utilisateur).

## T69 – Base de connaissances (J58, étape 2)

- **Pourquoi** : le dépôt deviendra public, et la réutilisation des textes des fiches méthode demande l'accord de l'ANSSI. Le guide v1.5, lui, est sous Licence Ouverte.
- **Une base libre dans le code** (`EbiosRMBaseConnaissances class >> texteFourni`), au format d'un fichier de base. Toute autre base est un fichier JSON choisi par l'utilisateur (`docs/format-fichier.md`).
- **Copie, pas lien** : l'étude copie la base à sa création. Changer ou perdre le fichier ne change aucune étude.
- **Fusion par nom** : ce qui existe est gardé tel quel. Les critères et les grilles ne sont pas fusionnés : un autre texte pour un niveau changerait le sens des cotations déjà faites.
- **Fichier absent ou erroné** : refus avec l'endroit de l'erreur. Une nouvelle étude commence alors avec la base fournie, et l'application le dit.
- **Gardé des fiches** : les règles de calcul (pertinence, dangerosité, croisement, cumul), avec leur source citée. À faire confirmer si besoin : cette lecture du droit n'est pas celle d'un juriste.
- **Seuils des probabilités** : 25, 50 et 75 % dans la base fournie. Ils sont indicatifs et modifiables.

## T70 – Licences et dépôt public (J58, étape 3)

- **MIT**, comme Pharo (décision de l'utilisateur, 23/12/2026).
- **Nouveau dépôt, sans l'historique** : l'historique contient des PDF, les textes des fiches, des captures d'essai et des adresses électroniques. L'actuel reste privé.
- **Liste de ce qui est publié**, et non de ce qui est exclu : un fichier privé ajouté plus tard ne part pas par oubli.
- **Bibliothèques de Git et de chiffrement retirées des paquets** : l'application n'ouvre aucune connexion, et OpenSSL 1.0.2 et 1.1.1 ne sont plus corrigés par le projet OpenSSL.
- **cairo** (LGPL 2.1 ou MPL 1.1) reste une bibliothèque séparée, remplaçable par l'utilisateur.

## T71 – Version 1.0.0 (J58, étape 4)

- **Format figé** : le schéma 1 ne change plus. `outils/references/etude-schema-1.ebiosrm` remplit tous les attributs des 35 types ; `outils/essai-format.sh` l'ouvre à chaque série.
- **Études de la version 0.1.0** : pas de conversion. Aucune n'a été remise à un utilisateur ; elles servaient aux essais.
- **Contournements de Pharo gardés, tous les seize** : remettre la méthode d'origine fait échouer un test ou une recette, sauf pour `closeChooser`, vérifiable seulement à l'œil (W4). Ils visent la version figée de Pharo 14 ; à revoir au passage à Pharo 15.
- **Programme Windows** : l'icône et les propriétés de Pharo sont remplacées par les nôtres dans l'exécutable, qui n'est pas signé. Sans outil externe : `outils/identite-windows.py`.
- **Marge de 3 pixels autour des pages** : Pharo arrondit les boîtes emboîtées vers le haut, et l'accent de « Élaborer » était coupé dans le titre d'une page à graphe.

## T72 – Fin de la phase 8 (24/12/2026)

- **Échelle de gravité** : une seule par étude (EXI_M1_11), comme dans le guide.
- **Fiches méthode** : pas de demande à l'ANSSI. L'application garde la base fournie ; les textes des fiches restent dans le dépôt privé et ne sont jamais publiés. L'aide par robot conversationnel (V2) pourra compléter.
- **Dépôt public** : créé après l'essai Windows W4, sans l'ancien historique.
- **Branches fusionnées** : supprimées. Les étiquettes `w1` à `w4` restent.

## T73 – Pipeline GitHub et contrôle des dépendances (24/12/2026)

- **Décision de l'utilisateur** : ajouter un pipeline GitHub après W4 et avant le dépôt public (J59), avec un contrôle des dépendances obsolètes.
- **Pourquoi** : tester sous Windows à chaque poussée, construire sur une machine neuve, et ne plus livrer sans le savoir des bibliothèques périmées, comme OpenSSL de J12 à J57.
- **Correction chez Pharo, pas chez nous** (choix de l'utilisateur) : les bibliothèques viennent de la machine virtuelle Pharo, donc un retard donne une fiche amont, pas un remplacement dans nos paquets.
- **État chez Pharo** : mise à jour fusionnée le 22/12/2026, pas encore publiée. La 1.0.0 garde la v12.0.8-beta ; J59 adoptera la prochaine version publiée. Fiches 022 et 023.

## T74 – Corrections de W4, version 1.0.1 (27/12/2026)

- **Fenêtre recréée au déverrouillage de Windows** : nos réglages de fenêtre sont posés de nouveau, au lieu d'empêcher le redémarrage. Pharo le fait pour retrouver un affichage après le verrouillage ; je ne peux pas vérifier ici ce qui se passerait sans lui.
- **Une 17e méthode de Pharo corrigée**, `OSSDL2BackendWindow>>icon:` : sans elle, le programme peut planter au déverrouillage (`outils/essai-verrouillage.sh`, fiche amont 021).
- **Place de la fenêtre** : enregistrée avec la taille, puis ramenée dans l'écran. Les réglages de la 1.0.0, sans place, restent lisibles.
- **Tab dans une liste ouverte** : prend la valeur choisie, puis fait ce que Tab fait dans le champ.
- **Export d'une page à onglets** : propose le tableau de l'onglet affiché, reconnu par son titre ; à défaut, le premier, comme avant.
- **« Shift » dans les menus** : gardé, le guide l'explique. Le traduire demanderait de corriger une méthode de Pharo de plus.

## T75 – Suites de W4b, version 1.0.2 (28/12/2026)

- **Taille minimale retirée pendant le placement de la fenêtre** : calculée pour l'écran de départ, elle était trop grande sur un écran d'une autre échelle.
- **Une 18e méthode de Pharo corrigée**, `Morph>>layoutInBounds:` (fiche amont 025) : la marge de la page « Options » aurait masqué le décalage, pas supprimé.
- **Pas de nouvel essai Windows prévu pour ces deux défauts mineurs** : ils se verront à l'usage.

## T76 – Licence, dépendances et pipeline (J59, 28/12/2026)

- **Licence MIT au nom de l'utilisateur** (son choix). Claude n'est pas dans la ligne de copyright : un programme ne peut pas détenir de droits. Il est cité dans le README, et dans chaque commit auquel il a participé (`Co-Authored-By`).
- **HarfBuzz, SDL 3 et le bzip2 de Linux retirés des paquets** : aucune bibliothèque livrée ne les appelle, l'application ne les charge pas.
- **Deux bases de failles, NVD et OSV** : chacune en connaît que l'autre ignore. Une base injoignable, ou qui ne trouve plus les failles d'une très vieille version, est une erreur, jamais « aucune faille ».
- **67 failles connues dans les bibliothèques de Pharo, acceptées jusqu'au 31/03/2027**, raison par bibliothèque dans `outils/dependances.json`. En résumé : l'application ne leur confie aucun contenu venant d'une étude ou d'un import. Pharo a déjà mis ces bibliothèques à jour, mais pas encore publié.
- **Ce qui arrête quoi** : un test en échec ou un inventaire faux arrête toute poussée ; une faille non triée, seulement une version et le contrôle du lundi.
- **Pas de recette au clavier dans le pipeline**, ni de publication automatique : l'étiquette `v…` crée un brouillon, une personne le publie.

## T77 – Dépôt public au format Git SHA-1 (28/12/2026)

- **SHA-1, pas SHA-256** : la bibliothèque Git de Pharo (libgit2 1.4) ne lit pas les dépôts au format SHA-256. Un premier dépôt public, créé dans ce format, ne se chargeait pas depuis Pharo ; il a été recréé. Le format d'un dépôt existant ne se change pas.
- **Vérifié depuis le dépôt public** : `github://DEPOT:main/src` charge l'application dans une image neuve. L'adresse exacte est dans le `README.md`.

## T78 – Pharo 14 build 830 (J60, 29/12/2026)

- **Image** : build 830 du 22/12/2026. Il contient la refonte des dépréciations écartée en T4 ; nos tests passent avec elle.
- **Machine virtuelle** : toujours la 12.0.8-beta, dernière publiée. Les bibliothèques en retard et le tri des failles (31/03/2027) restent donc tels quels.
- **`EntryCompletion` n'est plus modifiée** : son plantage (fiche 014) est corrigé dans Pharo. Nos ajouts sont passés dans notre sous-classe `EbiosRMCompletion` : largeur, bord droit, effacement complet et placement. Pharo oublie le cadre de la liste quand il la raccourcit, et elle recouvre alors le haut du champ.
- **Restent 16 méthodes de Pharo corrigées** : leur texte d'origine est identique dans les builds 803 et 830.

## T79 – Fin de la phase 9 (J65, 29/12/2026)

- **Trois prototypes gardés** pour la V2 : échange avec un robot (J62), glisser-déposer (J63), rapport Word écrit par l'application (J64).
- **Pas de signature Windows, et pas de demande à SignPath** (choix de l'utilisateur) : le programme livré est celui de la machine virtuelle Pharo, un refus était probable. Le guide expliquera l'avertissement (J82).

## T80 – Import de plusieurs tableaux liés (J66, 29/12/2026)

- **Tout ou rien** : une erreur arrête l'import, car d'autres éléments peuvent dépendre de celui qui est refusé. L'import dans une page (J24) garde sa règle : les lignes justes passent.
- **Liens par nom** : un fichier écrit à la main ou par un robot ne connaît pas les références que l'étude donnera. Les références de l'étude ouverte sont admises aussi.
- **Ce qui est déjà dans l'étude ne change pas** : pas de choix « mettre à jour » pour l'instant ; l'import dans une page le propose.
- **Une seule description** (`EbiosRMSchemaLie`) pour lire et écrire : l'aller et retour sur l'exemple du guide vérifie les deux.
- **Même format que les réponses des robots** (J62).

## T81 – Imports des pages 1a, 2b, 2c, 3b, 3c, 5a et 5b (J67, 29/12/2026)

- **Le tableau est reconnu à ses colonnes**, pas à l'onglet affiché. Un tableau calculé (cadre, couverture, classes d'acceptation) est refusé, avec la liste de ceux que la page importe.
- **Une valeur calculée n'est jamais importée** : gravité, vraisemblance, pertinence ou stratégie ne le sont que suivies de « (forcée) » ou « (choisie) », comme l'export les écrit. L'aperçu le dit.
- **Rien n'est créé à moitié** : les évaluations, les priorités, les cibles et les stratégies complètent des éléments déjà dans l'étude ; une ligne qui n'en trouve pas est en erreur et dit dans quelle activité les importer. Pour ces tableaux, l'aperçu propose d'abord la mise à jour.
- **Le nom compte plus que la référence** : `SR1 / OV1` d'une autre étude est un autre couple. Quand le fichier donne le nom, il est vérifié. Une liste de références seules (`R1, R3`) ne peut pas l'être : pour passer d'une étude à une autre, l'import de plusieurs tableaux (T80) est plus sûr.
- **Clé à deux colonnes** quand le nom ne suffit pas : mesure et partie prenante (3c), étape et atelier (1a), scénario et objectif visé (3b). Une étape dont la date change reste la même.
- **Un seul risque par scénario ou par chemin** : un second, sous un autre nom, est refusé.
- **L'export des chemins (3b) donne le nom du scénario**, plus seulement sa référence.

## T82 – Préparer une demande à un robot (J68, 29/12/2026)

- **Rien de l'étude au départ**, pas même son nom ni l'échelle de gravité, que l'utilisateur peut avoir modifiée. Les descriptions ont leur propre case : elles en disent souvent plus que les noms.
- **La réponse demandée suit les cases** : sans les valeurs métier, le champ qui les désigne n'est pas demandé, sinon le robot inventerait des références. La fenêtre dit ce qui manquera.
- **Copier, c'est exporter** : dès qu'un élément de l'étude est dans le texte, la mention de protection le précède ; sans mention choisie, « Copier » est grisé.
- **Texte montré = texte copié**, non modifiable à la main ; un champ à part reçoit ce que l'utilisateur ajoute. Ce champ n'est pas enregistré dans l'étude.
- **Format de la réponse** : celui de l'import de plusieurs tableaux (T80). Un test relit le modèle donné au robot.
- **Une demande par activité**, décrite par une méthode : J69 et J70 ajoutent les autres.

## T83 – Demandes des ateliers 1 et 2 (J69, 29/12/2026)

- **Cinq activités** : 1b, 1c, 1d, 2a, 2b. Pas de demande en 1a (le cadre appartient à l'organisation) ni en 2c (le choix des couples est une décision de l'atelier).
- **Écarts du socle (1d)** : le robot ne peut pas les connaître. Il propose des exigences à vérifier, avec la question à poser, sans dire si elles sont appliquées, et sans recopier le texte d'un guide ou d'une norme.
- **Évaluation (2b)** : la pertinence n'est pas demandée, l'application la calcule.
- **Deux chemins de reprise** : l'import de plusieurs tableaux pour ce qui se crée (1b, 1c, 2a, 3b), l'import de la page pour ce qui complète (1d, 2b).
- **Étude d'essai inédite** : `EbiosRMExempleRegie`, une régie des eaux inventée. L'exemple du guide est public, un robot peut l'avoir lu.

## T84 – Demandes des ateliers 3 à 5 (J70, 29/12/2026)

- **Sept activités** : 3a, 3b, 3c, 4a, 4b, 5b, 5c. Pas de demande en 5a (les risques découlent des scénarios) ni en 5d (le cadre de suivi appartient à l'organisation).
- **Ce que l'application calcule n'est pas demandé** : niveau de dangerosité (3a), vraisemblance des scénarios (4b en méthodes standard et avancée), niveau de risque (5c).
- **4a reste au niveau de la méthode** : ce que fait l'attaquant, sans outil, commande ni procédure. Seuls les chemins sans scénario opérationnel sont proposés.
- **4b suit la méthode de l'étude** : probabilité seule (standard), probabilité et difficulté (avancée), vraisemblance des modes opératoires (expresse).
- **Deux imports ajoutés** pour reprendre ces réponses : la cotation (4b) et les niveaux résiduels avec les fiches (5c). Une action, un mode ou un risque absent de l'étude est refusé, rien n'est créé. Une case vide n'efface pas une cote.
- **Une règle du socle se lit comme un fait** : la demande la cite entre guillemets, suivie de « non respectée ou non vérifiée ».
- **Couples (3b)** : ceux qui sont retenus ; tous, si aucun ne l'est encore.

## T85 – Reprendre la réponse d'un robot (J71, 29/12/2026)

- **Schéma 2 du format** : l'étude garde la liste de ce qui reste à valider (`propositions`). Une étude de la 1.0 se convertit à l'ouverture ; la 1.0 refuse une étude enregistrée par la 1.1, avec un message.
- **Une marque à part, pas un champ de chaque élément** : elle vaut pour une activité (un couple proposé en 2a, puis évalué en 2b), part avec son élément, et n'apparaît pas dans les activités modifiées d'une version.
- **Une proposition en erreur n'arrête pas les autres**, à l'inverse de l'import d'un fichier (T80) : l'utilisateur choisit déjà ligne par ligne. Ce qui dépend d'une proposition écartée ou en erreur ne peut pas être repris.
- **Tolérant sur la forme** : texte autour du JSON, encadré de code, virgule de trop, espaces insécables. **Strict sur le contenu.** Une réponse coupée est refusée, jamais lue à moitié.
- **Modifier un élément ne le valide pas** : seule l'action « Valider » le fait.
- **Astérisque** à l'écran et dans les documents HTML ; un fichier CSV garde les références nues, pour se réimporter, et les nomme dans son en-tête. Une image PNG et la recopie d'un élément dans une autre activité ne portent pas la marque.
- **Nombre dans le bandeau** plutôt qu'un bouton : un bouton masqué puis montré ne reprend pas sa taille.

## T86 – Base de connaissances écrite depuis une étude (J72, 29/12/2026)

- **Tout ce qu'une nouvelle étude reprend** : listes, critères et grilles. Ni le nom de l'étude ni sa mention ; un message rappelle de relire les textes avant de diffuser le fichier.
- **Champ `phase` ajouté aux actions**, facultatif : sans lui, une action rangée dans une autre phase que sa catégorie la perdait. La version du fichier reste 1, car la 1.0 ignore ce champ.
- **Rien d'un robot sans validation** : un fichier de base ne porte pas de marque « à valider ». L'écriture est donc refusée tant qu'il reste des propositions dans ces listes.
- **Robot : même chemin que les autres demandes** (T82, T85), sur l'étude ouverte. L'import de plusieurs tableaux lit pour cela les listes de la base ; son export ne les écrit pas.
- **Textes originaux demandés au robot** : ni fiches méthode de l'ANSSI, ni norme, ni base publiée. Rien ne garantit qu'il obéisse : c'est à relire.

## T87 – Version 1.1.0 (J73, 29/12/2026)

- **Chapitre 6 du guide sur les robots**, avant « Protéger vos études » (devenu le chapitre 7) : la confidentialité vient en premier, les limites sont dites sans détour.
- **La demande collée à la place de la réponse est refusée** : elle reste dans le presse-papiers, et son exemple se lisait comme une réponse. Une conversation entière, demande et réponse, est acceptée.
- **Recette du robot sans robot** : la réponse est écrite dans le script. La qualité des réponses se juge à part (J69, J70).

## T88 – Demandes corrigées après les réponses des robots (J69, J70, 29/12/2026)

- **Consigne commune** : « Hypothèse : » pour un fait supposé vrai, « À préciser : » pour une information qui manque ; les robots confondaient les deux. Dans les phrases, le nom d'un élément et non sa référence, qui peut changer.
- **Aucun niveau dans le modèle de réponse** : un robot peut garder la valeur d'exemple. Un modèle recopié tel quel est maintenant refusé à l'import.
- **4a dit qui suit chaque chemin**, et dans quel but : sans cela, un ancien agent et un groupe de rançonneurs recevaient les mêmes actions.
- **3a donne la valeur à mettre quand on ne sait pas** (maturité 1, confiance 2) au lieu de « le niveau qui expose le plus », mal compris ; l'équipe qui exploite l'objet étudié n'est pas une partie prenante.
- **1b à 5c, règles précisées** : pas de recouvrement (1b), conséquences indirectes (1c), règle vérifiable (1d), objectif sans technique et tiers dont l'accès est volé (2a), un seul événement redouté par chemin (3b), critère nommé (3c), écart du socle (4b), mesure propre à chaque risque (5b), détection à temps (5c).
- **Base fournie** : la catégorie « Prestataire ou partenaire » ne dit plus « ou qu'il se fait voler ». Un tiers dont l'accès est volé est une partie prenante, pas une source de risque. Les études existantes gardent leur texte.
- **Import de plusieurs tableaux** : les espaces au début et à la fin des textes sont retirées.

## T89 – Corrections de W5 (J73, 29/12/2026)

- **Ce qu'une page exporte, elle le relit** : un niveau s'écrit « G3 – Grave » et se relit ainsi. Un test passe désormais par toutes les pages et tous les onglets qui importent.
- **Un raccourci valide la saisie en cours**, comme un clic ailleurs : Ctrl+S enregistre ce qui est à l'écran, dans un champ comme dans une cellule. Une saisie refusée reste en rouge, comme avant.
- **Un seul Ctrl+W par fenêtre** : celui de Pharo est retiré de la fenêtre principale. Deux raccourcis égaux au même endroit se départagent au hasard de la fabrication.

## T90 – Corrections de W5b (J73, 29/12/2026)

- **Une valeur forcée montre toujours ce que donne le calcul** : ce texte a sa propre ligne, sous la valeur, en 3b et en 4b. À côté, il était coupé à la taille de fenêtre par défaut.
- **Le tableau des versions passe à la ligne**, comme les autres tableaux.

## T91 – Événements redoutés non retenus (J74, 30/12/2026)

- **Case « Retenu » et motif, en 1c.** L'événement écarté reste dans la liste, en gris, dans le rapport et dans l'export. Sans motif, il est signalé, jamais bloqué.
- **Il ne compte plus ensuite** : ni dans la gravité d'un couple, d'un scénario ou d'un risque, ni dans le rapprochement (2c), la couverture (5a) et les demandes au robot des ateliers 2 et 3.
- **Ses liens sont gardés**, pour qu'un essai ne détruise rien : le retenir de nouveau rend tout. En attendant, 1c, 3b et 5a disent où il sert encore.
- **Une valeur métier dont tous les événements sont écartés n'est pas un angle mort** en 5a : l'étude dit pourquoi.
- **Le retenir de nouveau efface son motif**, qui ne voudrait plus rien dire.
- **Schéma 3 du format**, figé seulement à la livraison de la 1.2 : J75 à J77 pourront le compléter.
- **Ctrl+Z, Ctrl+Y et Ctrl+S marchent aussi depuis les textes de contrôle** : l'éditeur de Pharo les gardait, après un clic dans le texte, ou souris dessus quand rien n'avait le clavier. Trouvé par la recette du robot.

## T92 – Référentiels fournis (J75, 30/12/2026)

- **Deux référentiels, ajoutés à la demande en 1d**, en une seule action annulable : les 42 règles du guide d'hygiène de l'ANSSI et les 22 exigences de l'annexe I du CRA. Un même référentiel n'est proposé qu'une fois par étude.
- **Guide d'hygiène : une exigence par règle**, sans séparer les niveaux « standard » et « renforcé ». Seuls les titres sont repris, avec le chapitre et la page.
- **CRA : titre court de notre rédaction, texte officiel complet à côté.** Le texte entier dans le tableau donnait des lignes illisibles, et un résumé seul aurait perdu des conditions.
- **Nouveau champ `detail`** (schéma 3) : source d'un référentiel, texte d'une exigence. Affiché sous le tableau, exporté, et importable par la colonne « Texte », pour les autres référentiels.
- **Pas d'état « sans objet »** : une exigence qui ne s'applique pas se retire, ou se commente. *Changé en T96.*

## T93 – Techniques MITRE ATT&CK (J76, 30/12/2026)

- **L'étude garde les numéros seulement** (`T1566.001`) ; l'application affiche le nom. Un numéro absent de sa version est gardé et signalé.
- **Catalogue fourni** : ATT&CK Enterprise 20.2, 706 techniques, sans les descriptions. Noms en anglais, sans traduction maison. Les matrices « mobiles » et « systèmes industriels » n'y sont pas ; leurs numéros peuvent être saisis.
- **Phase et tactique** : ATT&CK ne connaît pas les phases du guide. La correspondance est la nôtre : Connaître (Reconnaissance, Resource Development), Rentrer (Initial Access), Exploiter (Collection, Exfiltration, Impact), Trouver (le reste). « Execution » sert aussi à Rentrer, « Command and Control » aussi à Exploiter.
- **Base fournie** : 24 de ses 26 actions ont leurs techniques. Corruption et vol d'équipement n'en ont pas.
- **« Compléter la base » remplit les techniques jamais choisies**, sans toucher à celles que l'utilisateur a changées ou vidées.
- **Pas demandées aux robots** : ils inventent volontiers des numéros.
- **Sélecteur du Club EBIOS écarté** (J61) : il date d'une version d'ATT&CK de 2021 ; la recherche et les filtres rendent ce service.
- **Case et texte sur la même ligne** dans tous les tableaux : dessous, le texte était coupé sur une ligne courte.

## T94 – Risques à chaque étape du plan (J77, 30/12/2026)

- **Une étape est un nombre de mois depuis T0**, comme dans le guide (p. 79 : « T0+3 mois, T0+6 mois »). La date de T0 est facultative ; elle date les étapes et fait compter les mesures dont l'échéance est une date.
- **Niveaux donnés par l'analyste**, comme le risque résiduel (T59). L'outil montre les mesures échues, il n'en déduit rien.
- **Un niveau non donné suit l'étape précédente** ; la première suit le risque initial. Changer une étape change donc les suivantes qui ne disent rien.
- **Le risque résiduel n'est pas une étape** : il reste donné à part, en fin de plan. Le contrôle signale une dernière étape déjà plus basse, ou pas encore au niveau résiduel quand toutes les mesures sont échues.
- **Mesure échue** : terminée, ou d'échéance atteinte. Sans échéance, elle n'entre dans aucune étape ; le contrôle la cite.
- **Aucun niveau « forcé »** aux étapes : le contrôle suffit, la justification reste celle du risque résiduel.
- **Sans étape, rien ne change** : ni carte, ni tableau de plus dans les exports.
- **Import** : par le fichier JSON de plusieurs tableaux, pas depuis un tableau CSV, dont le nombre de colonnes changerait avec les étapes.

## T95 – Version 1.2.0 (J78, 30/12/2026)

- **Une recette pour les nouveautés** (`outils/recette-complements.sh`) : événement écarté, référentiel fourni, technique, étape du plan, rapport, dans la même étude. Leurs effets se croisent : c'est ce qui a montré les défauts ci-dessous.
- **Risques absents de la carte d'une étape** : le contrôle les cite, comme pour le risque résiduel.
- **Une source n'est pas un filtre** : la mention de MITRE et la source des référentiels suivaient « Filtre : » dans les exports. Elles sont maintenant à part, « Remarque » dans un CSV.
- **Étapes du plan avant la synthèse** dans l'export de 5c : entre deux tableaux en paysage, elles prenaient une page presque vide.
- **Schéma 3 figé** à la publication de la 1.2.0 (J58) : tout nouvel attribut demandera un schéma 4.

## T96 – Fin de la phase 11 : exigence « sans objet » (30/12/2026)

- **Décisions de l'utilisateur** : ajouter « sans objet » avant de publier la 1.2 (revient sur T92) ; essai W6 avant la publication ; fusionner J74 à J78 et envoyer `main` sur le dépôt privé. Les relectures du CRA et d'ATT&CK se feront avec W6.
- **Un bouton « Sans objet »**, qui agit sur les exigences choisies et défait de même, plutôt qu'un troisième état de la case : la barre d'espace continue de cocher et de décocher.
- **Ni respectée, ni écart** : elle ne compte pas dans l'état du référentiel, les écarts, les indicateurs de 5d, ni la demande au robot. Un référentiel dont tout est sans objet n'a pas d'état.
- **Motif demandé, pas imposé** : la colonne « Commentaire ou justification » affiche « Motif à donner ».
- **CSV** : « Appliquée » accepte « sans objet », en plus de oui et non. Format : attribut `sansObjet` de `Exigence`, schéma 3.

## T97 – Corrections après l'essai W6 (30/12/2026)

- **Page 5c : ce qu'on remplit ici a un fond jaune pâle**, dans les trois onglets, avec une ligne qui le dit au-dessus. L'utilisateur ne distinguait plus la saisie de ce qui vient d'autres pages. La liste des étapes ne teinte que l'intitulé : sinon, on ne voyait plus l'étape choisie.
- **Fiche d'un risque résiduel en deux parties**, « À remplir ici » et « Repris de l'étude », avec la page d'origine. La fiche exportée garde l'ordre du guide.
- **Une bulle sur chaque titre de colonne** donne le titre entier, coupé quand la colonne est étroite, et parfois une explication. Un titre sur deux lignes aurait décalé toutes les pages.
- **Annexes du rapport** : un tableau de cinq colonnes ou plus passe en paysage.
- **Textes du CRA inchangés** : les deux fautes relevées sont dans le Journal officiel.
- **Après W6b** : dans « Étapes », la ligne d'explication suit l'étape choisie et dit l'effet du geste (« ce sera son niveau à T0+3 mois »). Avant la première étape, elle ne parle pas de glisser.
