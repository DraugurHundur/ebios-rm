# EBIOS RM

Application libre d'analyse de risque selon la méthode [EBIOS Risk Manager](https://messervices.cyber.gouv.fr/guides/la-methode-ebios-risk-manager-le-guide) de l'ANSSI. Elle couvre les cinq ateliers, du cadrage au traitement du risque, sur votre poste et sans connexion à Internet. Pour Windows et Linux, en français.

![Le graphe d'un scénario stratégique](docs/guide/images/graphe.png)

- **Saisie guidée** des cinq ateliers, avec des contrôles qui signalent ce qui manque sans jamais bloquer.
- **Graphes et cartographies** tirés de la saisie.
- **Exports** en HTML, CSV et PNG, dont un rapport complet. Pas d'export Word.
- **Aide d'un robot conversationnel**, si vous le voulez : l'application prépare la question et reprend la réponse, à relire et à valider. Elle n'est reliée à aucun robot et n'envoie rien.
- **Référentiels fournis**, si vous le voulez : guide d'hygiène de l'ANSSI, exigences du règlement européen sur la cyberrésilience, techniques MITRE ATT&CK.
- **Imports** CSV et JSON, dont un fichier qui remplit plusieurs tableaux.
- **Étude d'exemple** fournie : la société de biotechnologie du guide de l'ANSSI.

## Installer

1. Téléchargez l'archive de votre système dans les [versions publiées](../../releases) : `.zip` pour Windows, `.tar.gz` pour Linux (64 bits).
2. Décompressez-la dans un dossier à vous. Il n'y a pas d'installeur, et aucun droit d'administrateur n'est nécessaire.
3. Lancez **EBIOS RM.exe** sous Windows, `./ebiosrm` sous Linux.

Le programme n'est pas signé : Windows peut afficher un avertissement au premier lancement. Le [guide d'utilisation](docs/guide/guide.md) dit comment vérifier l'archive et passer cet avertissement, puis accompagne une première étude en une vingtaine de minutes.

## À savoir avant de l'utiliser

- **Les études ne sont pas chiffrées.** Une étude décrit vos points faibles : lisez le chapitre 7 du [guide](docs/guide/guide.md), « Protéger vos études ».
- **L'application n'est pas labellisée**, et l'ANSSI ne l'a ni approuvée ni évaluée. Elle vise le cahier des charges du label v3.1 ; la [matrice de conformité](docs/conformite.md) donne l'état de chaque exigence et les écarts.
- **Les textes des fiches méthode de l'ANSSI ne sont pas fournis**, car leur réutilisation demande son accord. Une base de connaissances rédigée pour l'application les remplace.
- Elle est essayée sous Windows 10 et sous Linux (Debian). C'est un outil pour un poste : pas de travail à plusieurs sur la même étude.

## Signaler un problème

Ouvrez un [ticket](../../issues) avec la version, le système et les étapes. **Un ticket est public : n'y joignez jamais une vraie étude**, et relisez `journal.log` avant de le copier, car il peut citer des noms de fichiers.

Pour une **faille de sécurité**, pas de ticket : utilisez le [signalement privé](../../security/advisories/new).

## Construire et comprendre

L'application est écrite en [Pharo](https://pharo.org) 14.

- [Outils](outils/LISEZMOI.md) : construire les paquets et lancer les tests.
- [Décisions](docs/decisions.md) : choix de conception, au fil du projet.
- [Format des fichiers](docs/format-fichier.md) d'étude.
- [Idées pour la suite](docs/v2.md), et [problèmes trouvés dans Pharo](docs/bugs-amont).

## Lancer depuis une image Pharo

Pour lire ou modifier le code, ou si Pharo est déjà installé. Pour un simple usage, préférez l'archive : tout y est réglé.

**Il faut Pharo 14.** Les corrections de Pharo contenues dans le projet visent cette version. Elles s'appliquent à toute l'image : chargez l'application dans une image à part, pas dans celle de votre travail courant.

1. Clonez le dépôt :

   ```
   git clone https://github.com/DraugurHundur/ebios-rm.git
   ```

2. Dans l'image, ouvrez un Playground et exécutez, avec le chemin complet du clone :

   ```smalltalk
   Metacello new
     baseline: 'EbiosRM';
     repository: 'tonel:///chemin/du/clone/src';
     load: 'Application'.
   ```

   Sous Windows : `'tonel:///C:/chemin/du/clone/src'`.

3. Ouvrez l'application :

   ```smalltalk
   EbiosRMFenetrePrincipale new open maximize.
   ```

Enregistrez l'image pour ne pas recharger le code la fois suivante. **Fermez d'abord l'étude** (Ctrl+W) : une image enregistrée avec une étude ouverte en garde une copie.

`load: 'Application'` ne charge que l'application. `load: 'default'` ajoute les tests et les prototypes.

### Différences avec l'application livrée

- L'étude d'exemple et le guide ne sont pas à côté de l'image : les deux entrées du menu Aide disent qu'ils manquent. Avec `load: 'default'`, `EbiosRMExempleBiotech ecrireAtelier5Dans: '/chemin/exemple.ebiosrm' asFileReference` écrit l'exemple.
- Une erreur imprévue ouvre le débogueur de Pharo, au lieu d'un message et du journal.
- Ctrl+Q ferme l'application, pas Pharo.
- N'appelez pas `EbiosRMDeploiement fermerSur:` : il ferme l'image à tout usage de Pharo. Il sert à fabriquer les paquets, dans une copie.

### Charger sans cloner

Remplacez l'étape 1 et l'adresse par `repository: 'github://DraugurHundur/ebios-rm:main/src'`. Pharo essaie d'abord SSH : sans clé, il affiche « authentication error », puis passe de lui-même en HTTPS.

## Auteurs

Pierre BLANCHET SIMONET : conception, choix de méthode, essais sous Windows. Code, tests et documentation écrits avec Claude (Anthropic), un assistant d'intelligence artificielle.

## Licence

[MIT](LICENSE), © 2026 Pierre BLANCHET SIMONET. Les paquets contiennent d'autres logiciels libres, listés dans [licences](licences/LISEZMOI.md). L'exemple et les échelles viennent du guide EBIOS Risk Manager v1.5 de l'ANSSI, sous Licence Ouverte.
