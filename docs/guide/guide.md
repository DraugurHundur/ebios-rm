---
title: "EBIOS RM – Guide d'utilisation"
lang: fr
---

Ce guide permet d'installer EBIOS RM, de mener une première étude et de la protéger. Il suppose que vous connaissez les grandes lignes de la méthode EBIOS Risk Manager. Sinon, lisez d'abord le [guide de l'ANSSI](https://messervices.cyber.gouv.fr/guides/la-methode-ebios-risk-manager-le-guide).

# 1. Installer et lancer

L'application n'a pas d'installeur : vous décompressez une archive, puis vous lancez le programme. Elle n'a besoin ni de droits d'administrateur, ni de connexion à Internet.

**Écran** : 1 024 × 640 points au minimum. Sur un écran réglé à 125 %, cela fait environ 1 300 × 850 pixels.

## Sous Windows (64 bits)

Essayée sous Windows 10.

1. Copiez `ebiosrm-…-windows-x86_64.zip` dans un dossier à vous, par exemple `Documents`.
2. Clic droit sur le fichier, **Extraire tout…**, puis **Extraire**. Un autre outil de décompression convient aussi.
3. Ouvrez le dossier obtenu et double-cliquez sur **EBIOS RM.exe**.

Au premier lancement, Windows peut afficher « **Windows a protégé votre ordinateur** », car le programme n'est pas signé. Vérifiez que l'archive vient bien de la personne qui devait vous la fournir, puis cliquez sur **Informations complémentaires** et **Exécuter quand même**. Si ce bouton reste sans effet, fermez la fenêtre et relancez. Ce premier lancement peut prendre une minute.

## Sous Linux (64 bits, avec un bureau graphique)

```
tar -xzf ebiosrm-…-linux-x86_64.tar.gz
cd ebiosrm-…-linux-x86_64
./ebiosrm
```

## Depuis une image Pharo (développeurs)

Avec Pharo 14 et le code source, l'application se charge aussi par Metacello, dans une image à part. La marche à suivre est dans le fichier `README.md` du code source.

## Vérifier l'archive

Le fichier `SHA256SUMS` fourni avec les archives donne leur empreinte. Une empreinte différente signale une archive incomplète ou modifiée.

- Windows, dans PowerShell : `Get-FileHash .\ebiosrm-…-windows-x86_64.zip`
- Linux : `sha256sum ebiosrm-…-linux-x86_64.tar.gz`

## Mettre à jour ou désinstaller

Pour mettre à jour, décompressez la nouvelle archive dans un autre dossier. Vos études ne sont pas dans le dossier de l'application : elles restent où vous les avez enregistrées.

Pour désinstaller, supprimez le dossier de l'application, puis le dossier de réglages indiqué au [chapitre 7](#protéger-vos-études).

# 2. Se repérer

![L'accueil, au premier lancement](images/accueil.png)

- **En haut**, le bandeau rappelle la mention de protection, le nom et la version de l'étude. En dessous, les cinq ateliers.
- **À gauche**, toutes les activités de la méthode. Vous pouvez aller de l'une à l'autre à tout moment, dans l'ordre que vous voulez.
- **Au centre**, la page de l'activité, souvent en plusieurs onglets.
- **En bas**, les boutons **Annuler** et **Rétablir**, et l'état de l'enregistrement.

**Pour découvrir l'outil sans rien saisir**, cliquez sur **Ouvrir l'étude d'exemple**. C'est l'exemple complet du guide de l'ANSSI. Vous pouvez le modifier sans crainte : l'original ne change pas.

## Remplir un tableau

- Un clic sur une cellule l'ouvre. **Entrée** valide, **Échap** abandonne, **Tab** valide et passe à la cellule suivante.
- Pour relier deux éléments, tapez la **référence** : `VM1` pour la première valeur métier, `ER1` pour le premier événement redouté. Des propositions s'affichent pendant la frappe ; la **flèche du bas** les montre toutes et les parcourt, puis **Tab** prend celle qui est choisie.
- Pour un niveau, le chiffre suffit : `3` donne « G3 ».
- Une saisie refusée reste affichée en rouge, avec la raison. Corrigez-la, ou annulez avec **Ctrl+Z**.
- La référence d'un élément (VM1, R3…) est donnée par l'application.

## Lire les contrôles

Sous beaucoup de tableaux, un cadre « Contrôle » signale ce qui manque ou ne concorde pas. **Il ne bloque jamais** : une étude en cours est toujours incomplète.

# 3. Votre première étude

Comptez une vingtaine de minutes. L'exemple est une boutique en ligne fictive.

Il suit la méthode au plus court, **sans l'atelier 4** : la vraisemblance vient alors de la pertinence de la source de risque. C'est la voie d'une étude préliminaire.

## Étape 1 – Créer l'étude (1a)

1. Cliquez sur **Nouvelle étude**.
2. Tapez le nom, `Boutique en ligne`, puis **Entrée**.
3. Dans **Mention de protection**, tapez `restreinte`, puis **Entrée**. La mention est obligatoire : elle figurera sur chaque écran et chaque document.
4. Enregistrez avec **Ctrl+S** : choisissez le dossier, puis **Enregistrer**.

Ensuite, l'application garde une copie de secours chaque minute, à côté de l'étude. Avant ce premier enregistrement, il n'y en a aucune.

## Étape 2 – Dire ce qui compte (1b, 1c)

1. À gauche, cliquez sur **b. Définir le périmètre métier et technique**, puis sur l'onglet **Valeurs métier**.
2. **Ajouter une valeur métier** : tapez `Vente en ligne`, **Tab**, `Processus`, **Entrée**. Elle reçoit la référence VM1.
3. Onglet **Biens supports**, **Ajouter un bien support** : `Site de vente`, **Entrée**.
4. À gauche, cliquez sur **c. Identifier les événements redoutés et évaluer leur gravité**.
5. **Ajouter un événement redouté** : tapez `Site indisponible plusieurs jours`, puis **Entrée**.
6. Dans la même ligne, donnez la **Valeur métier** `VM1` et la **Gravité** `3`.

![L'événement redouté, avec sa gravité](images/evenement.png)

L'échelle de gravité est rappelée au-dessus du tableau.

**Écarter un événement redouté** : décochez **Retenu**, puis donnez le **Motif**. L'événement reste dans la liste et dans le rapport, mais ne compte plus dans la suite. S'il servait déjà plus loin, le texte sous le tableau dit où.

## Étape 3 – Choisir qui pourrait attaquer (2a, 2b, 2c)

1. Atelier 2, **a.**, **Ajouter une source de risque** : `Rançonneur`, **Tab**, `Groupe criminel`, **Entrée**.
2. Onglet **Couples SR/OV**, **Ajouter un couple SR/OV** : `Obtenir une rançon en bloquant le site`, **Entrée**. La source SR1 est remplie d'avance.
3. **b. Évaluer les couples SR/OV** : donnez la motivation `Importante`, les ressources `Significative` et l'activité `Significative`. L'application calcule une pertinence **Élevée**.
4. **c. Sélectionner les couples SR/OV prioritaires** : cliquez sur **Retenir les pertinences moyennes et élevées**. Le couple passe en priorité P1.

![Le couple retenu](images/couple.png)

## Étape 4 – Raconter l'attaque (3b)

1. Atelier 3, **b. Élaborer des scénarios stratégiques**, **Ajouter un scénario** : `Blocage du site contre rançon`, **Tab**, `OV1`, **Entrée**.
2. Onglet **Chemins d'attaque**, **Ajouter un chemin d'attaque** : `Attaque directe du site`, **Entrée**.
3. En dessous, **Ajouter un événement** : `Chiffrement des serveurs du site`, **Entrée**. Puis donnez l'**Événement redouté** `ER1`.
4. L'onglet **Graphe** dessine le scénario.

![Le graphe du scénario](images/graphe.png)

L'activité **a.** de cet atelier sert à étudier les parties prenantes : fournisseurs, clients, partenaires. Une attaque passe souvent par l'une d'elles.

## Étape 5 – Traiter le risque (5a, 5b, 5c)

1. Atelier 5, **a.**, cliquez sur **Ajouter les risques des scénarios**. Le risque R1 apparaît, en gravité G3 et vraisemblance V3.
2. **b.**, l'onglet **Stratégie** montre la case rouge : un risque inacceptable.
3. Onglet **Plan de traitement**, **Ajouter une mesure** : `Sauvegardes hors ligne testées chaque mois`, **Entrée**. Puis donnez les **Risques** `R1`.
4. **c. Évaluer et documenter les risques résiduels** : faites glisser R1 d'une case vers la gauche, ou tapez `2` dans **Vraisemblance résiduelle**. Le risque passe à « Moyen ». Dans cette page, un fond jaune montre ce qui se remplit ici ; le reste vient d'autres pages.

![Le risque avant et après la mesure](images/residuel.png)

## Étape 6 – Produire le rapport

1. **Fichier > Exporter le rapport de l'étude…** (Ctrl+Maj+E).
2. Gardez les cases cochées et cliquez sur **Exporter…**, puis **Enregistrer**.
3. Ouvrez le fichier dans un navigateur. Vous pouvez l'imprimer ou en faire un PDF.

Votre première étude est terminée. Enregistrez-la avec **Ctrl+S**.

# 4. Aller plus loin

| Pour… | Où |
| --- | --- |
| Noter le socle de sécurité et ses écarts | 1d. Cochez les exigences respectées ; **Référentiel fourni…** évite de les saisir |
| Étudier les parties prenantes et leur dangerosité | 3a, puis les mesures en 3c |
| Détailler une attaque action par action | 4a |
| Évaluer sa vraisemblance | 4b. Trois méthodes, de la plus simple à la plus précise ; en changer ne perd aucune cote |
| Montrer l'évolution des risques pendant le plan | 5c, onglet « Étapes » |
| Suivre l'avancement des mesures | 5b, colonne « Statut » |
| Écrire le cadre de suivi | 5d |

## Montrer l'évolution des risques

Pour présenter le plan à une direction, donnez une carte des risques à chaque jalon : dans trois mois, dans six mois…

1. En 5c, onglet **Étapes**, cliquez sur **Reprendre les échéances** : une étape par échéance du plan. **Ajouter une étape** en crée une autre.
2. Choisissez une étape. Le tableau montre les mesures échues à cette date.
3. Faites glisser les risques sur la carte, ou tapez leurs niveaux. Un risque que vous ne placez pas reste où l'étape précédente l'a laissé.

L'application ne calcule pas ces niveaux : c'est votre estimation. Le contrôle signale ce qui ne concorde pas avec le plan. **Début du plan (T0)** donne une date à chaque étape. L'export ajoute une carte par étape et un tableau de l'évolution.

## Rattacher les actions à MITRE ATT&CK

En 4a, onglet **Actions élémentaires**, chaque action peut porter une ou plusieurs techniques de MITRE ATT&CK, utiles pour parler avec une équipe de détection. Les actions de la base fournie en ont déjà quand une technique convient.

- **Techniques ATT&CK…** ouvre le catalogue sur la phase de l'action choisie. Cherchez par nom ou numéro, en anglais comme chez MITRE, puis cochez.
- Dans la cellule, vous pouvez aussi écrire les numéros : `T1566; T1204`.
- Étude d'une version antérieure : **Compléter la base** remplit les actions qui portent le même nom que dans la base.

Les descriptions des techniques sont sur <https://attack.mitre.org>.

## Partir d'un référentiel fourni

En 1d, **Référentiel fourni…** ajoute d'un coup toutes les exigences d'un référentiel :

- **Guide d'hygiène informatique de l'ANSSI**, version 2.0 : 42 règles. Seuls leurs titres sont repris ; la page du guide est indiquée.
- **Annexe I du règlement européen sur la cyberrésilience (CRA)** : 22 exigences, si l'objet de l'étude est un produit numérique. Le texte officiel de l'exigence choisie s'affiche sous le tableau.

Aucune n'est cochée au départ : cochez celles que vous respectez. Si une exigence ne s'applique pas à l'objet de l'étude, choisissez-la, cliquez sur **Sans objet**, puis dites pourquoi dans le commentaire : elle ne compte plus comme un écart.

Pour un autre référentiel, ajoutez-le, puis importez ses exigences depuis un fichier CSV. Seule la colonne « Exigence » est nécessaire ; la colonne « Texte » donne le texte affiché sous le tableau.

## Imposer une valeur calculée

Gravité, vraisemblance, dangerosité ou stratégie : vous pouvez remplacer le calcul par votre propre choix. La valeur s'affiche alors avec « (forcée) » ou en gras. Écrivez pourquoi dans la justification. **Revenir au calcul** ou une cellule vidée rétablit le calcul.

## Régler l'étude et le poste

**Options**, en bas à gauche ou dans le menu **Étude**, rassemble les réglages :

- **De l'étude**, enregistrés dans son fichier : un risque par scénario stratégique ou par chemin d'attaque, méthode d'évaluation de la vraisemblance, calcul de la méthode avancée. Les deux premiers se changent aussi en 5a et 4b.
- **De cette étude sur ce poste** : le dossier de la copie de secours.
- **Du poste** : intervalle entre deux copies, affichage, base des nouvelles études.

### Utiliser votre propre base de connaissances

Une base est un fichier JSON : catégories, actions élémentaires, aide à la cotation, critères et grilles. Votre organisme peut la préparer une fois pour toutes ses études.

- **Choisir une base…** : les nouvelles études de ce poste commencent avec elle. **Base fournie** revient à celle de l'application.
- **Ajouter une base…** : complète l'étude ouverte. Ce qui porte déjà le même nom est gardé ; les critères et les grilles ne changent pas.
- **Écrire une base…** : enregistre les listes, les critères et les grilles de l'étude ouverte, pour d'autres études. Ni le nom de l'étude ni sa mention n'y figurent, mais vos textes si : relisez-la avant de la diffuser.
- **Avec un robot** (menu Étude > Demander à un robot) : trois demandes complètent les catégories (2a), les actions élémentaires (4a) et l'aide à la cotation (4b). Reprenez la réponse, validez ce que vous gardez, puis écrivez la base.
- **Compléter la base**, en 4a et 4b : ajoute les actions ou l'aide à la cotation qui manquent.

## Faire évoluer l'étude

À l'ouverture d'une étude, l'application demande si vous poursuivez la version en cours ou si vous en commencez une nouvelle : cycle opérationnel (1.0 → 1.1) ou stratégique (1.0 → 2.0). **Versions de l'étude**, à gauche, montre ce qui a changé dans chacune.

# 5. Échanger avec d'autres outils

- **Exporter la page** (Ctrl+E) : en HTML pour lire et imprimer, en CSV pour un tableur, en PNG pour les cartes et les graphes. L'export suit les filtres et les colonnes affichés, et le dit.
- **Importer dans la page** (menu Fichier) : un fichier CSV ou JSON, dont les colonnes portent les mêmes titres que l'export. Un aperçu montre ce qui sera ajouté, modifié ou refusé avant toute modification. Presque tous les tableaux de saisie s'importent ainsi, dont le plan de traitement (5b) ; l'application reconnaît le tableau à ses colonnes. Les valeurs calculées sont ignorées. Une colonne qui ne contient que des références (`R1, R3`) suppose que ce sont celles de l'étude ouverte.
- **Importer plusieurs tableaux** (menu Fichier) : un seul fichier JSON remplit plusieurs pages, avec les liens entre leurs éléments. S'il contient une erreur, rien n'est importé, et l'aperçu dit où elle est. Ce qui est déjà dans l'étude ne change pas. Le format est décrit dans `docs/format-fichier.md`, avec les sources du projet.
- **Imprimer** : préférez **Edge** ou **Chrome**. Firefox imprime aussi la mention sur chaque page, mais pas les numéros.

# 6. Se faire aider par un robot conversationnel

Un robot conversationnel (ChatGPT, Claude, Copilot, Gemini, Le Chat, Lumo…) peut proposer des événements redoutés, des scénarios ou des mesures. L'application prépare la question et reprend la réponse. **Elle n'est reliée à aucun robot et n'envoie rien** : c'est vous qui copiez et collez. Vous pouvez très bien vous en passer.

## Avant de commencer : la confidentialité

> **Ce que vous collez dans un robot en ligne sort de votre organisme.** Une étude décrit vos points faibles. Vérifiez que votre organisme autorise ce robot pour la mention de protection de l'étude ; dans le doute, ne lui donnez rien de l'étude.

- **Au départ, la demande ne contient rien de votre étude**, pas même son nom. Vous cochez ce que vous donnez, et la fenêtre montre le texte exact qui sera copié. Relisez-le.
- Donnez le minimum : « une entreprise de distribution de 200 personnes » suffit souvent. Évitez les noms de personnes, de clients, de produits et de lieux.
- Un robot installé sur vos propres serveurs évite cette sortie, si votre organisme en propose un.

## Demander

1. Menu **Étude > Demander à un robot…**, puis choisissez la demande : biens supports, événements redoutés, règles du socle, sources de risque, parties prenantes, scénarios, cotation, mesures, risques résiduels.
2. Cochez les éléments à donner et décrivez le contexte en quelques lignes. La fenêtre dit ce que la réponse perdra sans les éléments laissés de côté.
3. **Copier**, puis collez dans une **nouvelle conversation** de votre robot.

Trois autres demandes complètent la base de connaissances : catégories (2a), actions élémentaires (4a) et aide à la cotation (4b).

## Reprendre la réponse

1. Copiez toute la réponse du robot. Le texte qui entoure le JSON ne gêne pas.
2. Menu **Étude > Reprendre la réponse d'un robot…**, vérifiez la demande choisie en haut, puis **Coller** et **Lire la réponse**.
3. Lisez chaque proposition en entier sous le tableau, et décochez celles que vous écartez. Celles qui sont en erreur ne seront pas importées : la colonne « Remarque » dit pourquoi.
4. **Importer**. **Annuler** (Ctrl+Z) retire tout d'un seul coup.

Si la réponse est coupée ou illisible, l'application le dit. Demandez au robot de la refaire, avec moins d'éléments.

## Valider

Ce qui vient d'un robot porte un astérisque dans les tableaux, les exports CSV le nomment dans leur en-tête, et le rapport dit combien de propositions restent à valider. L'astérisque ne disparaît que lorsque vous validez : menu **Étude > Propositions à valider…**. Corriger une proposition ne la valide pas.

## Ce qu'il faut savoir

- **Un robot se trompe avec assurance.** Il peut inventer un accès, un contrat ou une vulnérabilité. Les demandes lui font écrire « Hypothèse : » devant ce qu'il suppose et « À préciser : » devant ce qu'il faut demander, mais il l'oublie parfois.
- **Il propose ce qui est courant.** Ce qui est propre à votre organisme, donc souvent le plus important, viendra des participants. Montrez-leur ses propositions après leurs propres idées, pas avant.
- **La gravité, la cotation et la stratégie de traitement sont des décisions.** Prenez ses valeurs pour des points de départ, et sachez les expliquer. La cotation des actions (4b) arrive sans explication : demandez-la au robot dans la même conversation.
- La même demande donne des réponses différentes d'un robot et d'un jour à l'autre.
- Ses textes peuvent reprendre ceux d'autrui : relisez-les avant de diffuser une base de connaissances.

# 7. Protéger vos études {#protéger-vos-études}

Une étude décrit vos points faibles. Traitez-la comme un document sensible, selon les règles de votre organisme et la mention que vous avez choisie.

> **Les fichiers d'étude et les exports ne sont pas chiffrés.** Toute personne qui obtient le fichier peut le lire. La mention de protection informe le lecteur : elle n'empêche rien.

L'application n'a ni compte ni mot de passe, et n'envoie rien sur le réseau. C'est donc votre poste qui protège l'étude :

- **Chiffrez le disque** : BitLocker sous Windows, LUKS sous Linux.
- **Rangez les études** dans un dossier dont vous contrôlez l'accès, pas dans un dossier synchronisé avec un service en ligne non autorisé.
- **Pour transmettre une étude ou un rapport**, chiffrez le fichier avec un outil admis par votre organisme.
- **Verrouillez votre session** quand vous quittez votre poste.
- **Sauvegardez** : l'application ne garde qu'une copie de secours, pas d'historique.
- Pour une information **classifiée** ou soumise à une réglementation particulière, demandez d'abord à votre responsable de la sécurité si cet outil et ce poste conviennent.

## Ce que l'application écrit sur votre poste

| Quoi | Où |
| --- | --- |
| Votre étude, `….ebiosrm` | Le dossier que vous choisissez |
| Copie de secours, tant que des modifications ne sont pas enregistrées : `….secours-xxxxxx.ebiosrm` | Le dossier de l'étude, ou celui choisi dans **Options** |
| Emplacement de l'étude ouverte et de sa copie | Dossier de réglages, `reprise` |
| Réglages : dernier dossier, dossiers des copies, colonnes, fenêtre | Dossier de réglages, `preferences.json` |
| Erreurs imprévues, s'il y en a | Dossier de réglages, `journal.log` |

Le **dossier de réglages** est `%LOCALAPPDATA%\EbiosRM` sous Windows, `~/.local/share/EbiosRM` sous Linux.

La copie de secours contient toute l'étude, sans chiffrement. Elle disparaît quand vous enregistrez ou fermez normalement l'étude. **Si son dossier refuse l'écriture, aucune copie n'est faite ailleurs** : le bas de la fenêtre l'écrit en rouge. Enregistrez alors l'étude, ou choisissez un autre dossier dans **Options**.

Le dossier de réglages ne contient rien de vos études, hormis des noms de fichiers et de dossiers. Relisez le journal avant de l'envoyer à quelqu'un : un message d'erreur peut citer un nom de fichier.

# 8. En cas de problème

| Situation | Que faire |
| --- | --- |
| L'application ou l'ordinateur s'est arrêté brutalement | Relancez : l'application propose de reprendre la dernière copie de secours. Si celle-ci est sur un disque débranché, branchez-le d'abord |
| « PAS DE COPIE DE SECOURS », en rouge | Le dossier de la copie refuse l'écriture. Enregistrez l'étude, ou changez de dossier dans **Options** |
| « Le fichier est endommagé » | Le fichier a été abîmé ou modifié par un autre programme. Reprenez votre dernière sauvegarde |
| « L'étude est déjà ouverte » | Fermez l'autre fenêtre de l'application |
| Une valeur ne se calcule pas | Lisez le « Contrôle » de la page : il dit ce qui manque |
| Une ligne a disparu | Un filtre est actif : **Effacer les filtres** |
| Le texte est flou ou l'affichage lent | Menu **Affichage** |
| Un message d'erreur imprévu | Enregistrez votre étude, puis transmettez `journal.log` à la personne qui vous a fourni l'application |

# 9. Raccourcis clavier

| Touches | Action |
| --- | --- |
| Ctrl+N, Ctrl+O, Ctrl+S, Ctrl+W | Nouvelle étude, ouvrir, enregistrer, fermer |
| Ctrl+Maj+S | Enregistrer sous un autre nom |
| Ctrl+Z, Ctrl+Y | Annuler, rétablir |
| Ctrl+1 à Ctrl+5 | Aller à un atelier |
| Ctrl+Maj+N | Ajouter un élément dans l'onglet affiché |
| Ctrl+Maj+D | Ajouter un détail : une exigence, un événement |
| Ctrl+E, Ctrl+Maj+E | Exporter la page, exporter le rapport |
| Suppr | Retirer les lignes choisies |
| Ctrl+G, Ctrl+I, Ctrl+K | Dans un texte : gras, italique, lien |
| Ctrl+Q | Quitter |

Dans les menus, la touche Maj est écrite « Shift ».

# 10. Sources et limites

Les contenus fournis ont plusieurs origines :

- **La méthode EBIOS Risk Manager – Le guide**, version 1.5, septembre 2024 : échelles, exemple de la société de biotechnologie, stratégie de traitement. Document sous Licence Ouverte (Etalab, v1).
- **Base de connaissances fournie** (catégories, critères de dangerosité, actions élémentaires, grilles et aide à la cotation) : textes rédigés pour l'application.
- **Fiches méthode de l'ANSSI** : seulement leurs règles de calcul (n° 4, 5 et 8). Leurs textes ne sont pas fournis, car leur réutilisation demande l'accord de l'ANSSI.
- **Référentiels au choix** : titres des 42 règles du guide d'hygiène informatique de l'ANSSI, et annexe I du règlement (UE) 2024/2847 sur la cyberrésilience, dont seul le texte du Journal officiel fait foi.
- **MITRE ATT&CK® Enterprise**, version 20.2 : numéros, noms et tactiques des techniques. © 2026 The MITRE Corporation, reproduit avec sa permission. Le lien avec les phases et les actions est de l'application.

Vous pouvez modifier ces contenus dans chaque étude, ou utiliser votre propre base (chapitre 4, « Régler l'étude et le poste »).

L'application suit le cahier des charges du label EBIOS Risk Manager v3.1, mais **elle n'est pas labellisée**, et l'ANSSI ne l'a pas évaluée. Elle aide à mener l'analyse ; les choix et leur validation restent les vôtres.

Le programme est un logiciel libre, sous licence MIT, écrit en [Pharo](https://pharo.org). Les licences des composants livrés sont dans le dossier `licences`, à côté de l'application.
