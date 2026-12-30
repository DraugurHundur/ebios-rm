# Format du fichier d'étude

Texte JSON en UTF-8, un élément par ligne. Extension : `.ebiosrm`.

```json
{"format":"etude-ebios-rm","schema":3,"application":"1.2.0","racine":"e","elements":[
{"id":"e","type":"Etude","attributs":{"valeurs":[{"ref":"v1"}],"evenements":[{"ref":"a"}]}},
{"id":"v1","type":"Valeur","attributs":{"nom":"Recherche et développement"}},
{"id":"a","type":"Evenement","attributs":{"intitule":"Fuite des informations","gravite":3,"valeur":{"ref":"v1"},"consequences":[]}}
]}
```

| Champ | Rôle |
| --- | --- |
| `schema` | Numéro du format. Augmente à chaque changement de contenu |
| `racine` | Identifiant de l'étude |
| `id` | Identifiant de l'élément. Ne change jamais : il servira à comparer deux versions (§3.4) |
| `type` | Nom propre au format, indépendant des classes Pharo |

**Valeurs admises** : texte, nombre, vrai/faux, vide (`null`), liste, date (`{"date":"2026-12-14"}`), lien vers un élément (`{"ref":"v1"}`). Toute autre valeur est refusée à l'enregistrement.

## Types de l'étude

**Un schéma livré ne change plus** (J58) : le 1 est celui de la version 1.0, le 2 celui de la version 1.1, qui ajoute `propositions` (J71), le 3 celui de la version 1.2, qui ajoute `nonRetenu` et `motifNonRetenu` (J74), puis `detail` aux référentiels et aux exigences (J75), `techniques` aux actions élémentaires (J76), `etapesPlan` et `debutPlan` (J77), `sansObjet` aux exigences (J78) ; il peut encore changer tant que la 1.2 n'est pas livrée. Une étude d'un schéma plus ancien s'ouvre et se convertit ; une fois enregistrée, elle ne s'ouvre plus avec l'ancienne version. Tout changement demande un nouveau schéma et sa conversion (« Faire évoluer le format »). Les fichiers des versions 0.1.0, d'avant ce gel, ne sont pas garantis.

| Type | Attributs | Depuis |
| --- | --- | --- |
| `Etude` | `nom`, `mention`, `versionMajeure`, `versionMineure`, `misesAJour`, `releve`, `echelles` ; cadre : `objectifs` et `contraintes` (textes mis en forme), `cycleStrategique` et `cycleOperationnel` (durées en mois, ou vides), `participants`, `planning` (listes) ; périmètre : `missions`, `valeursMetier`, `biensSupports` (listes) ; `evenementsRedoutes` (liste) ; `referentiels` (liste) ; sources de risque : `categoriesSources`, `categoriesObjectifs`, `sourcesRisque`, `couples` (listes) ; écosystème : `categoriesPartiesPrenantes`, `partiesPrenantes`, `criteresDangerosite` (listes), `seuilsDangerosite` (danger, contrôle, veille : trois nombres, ou vide : 2,5, 0,9 et 0,2) ; scénarios : `scenariosStrategiques` (liste) ; `mesuresEcosysteme` (liste) ; base d'actions élémentaires : `phasesAttaque` (dans l'ordre de la séquence), `categoriesActions`, `actionsElementaires` (listes) ; `scenariosOperationnels` (liste) ; cotation : `methodeVraisemblance` (`"expresse"`, `"standard"`, `"avancee"` ; vide : standard), `grillesCotation`, `elementsCotation`, `croisements` (listes), `algorithmeVraisemblance` (`"modes"`, `"global"` ; vide : modes) ; atelier 5 : `risques`, `casesStrategie`, `mesures` (listes), `cadreSuivi` (texte mis en forme), `decoupageRisques` (`"scenario"`, `"chemin"` ; vide : scenario) ; `propositions` (liste) ; étapes du plan : `etapesPlan` (liste), `debutPlan` (date, ou vide) | J15 à J22, J25 à J28, J30, J34, J35, J37, J39, J41, J42, J44, J45, J49, J50, J53, J58, J71, J77 |
| `MiseAJour` | `version`, `cycle`, `date`, `modifications`, `ateliers`, `activites` | J18 |
| `Echelle` | `code` (`gravite`, `vraisemblance`), `nom`, `prefixe` (G, V), `niveaux` (liste, du plus bas au plus haut) | J22 |
| `Niveau` | `echelle` (lien), `libelle`, `description`, `seuil` (nombre ou vide) | J22 |
| `Participant` | `nom`, `fonction`, `roles` (cinq valeurs, une par atelier : `R`, `A`, `C`, `I` ou vide) | J25 |
| `EtapePlanning` | `intitule`, `date` (ou vide), `atelier` (1 à 5, ou vide), `commentaire` | J25 |
| `Mission` | `reference` (M1…), `libelle`, `description` | J26 |
| `ValeurMetier` | `reference` (VM1…), `libelle`, `nature` (`Processus`, `Information` ou vide), `description`, `proprietaire` (nommé `responsable` jusqu'au 17/12/2026), `missions` (liste de liens) | J26 |
| `BienSupport` | `reference` (BS1…), `libelle`, `description`, `proprietaire` (idem), `valeursMetier` (liste de liens) | J26 |
| `EvenementRedoute` | `reference` (ER1…), `libelle`, `valeurMetier` (lien, ou vide : événement sans valeur métier), `impacts` (liste de textes), `gravite` (lien vers un `Niveau` de l'échelle de gravité, ou vide), `justification`, `nonRetenu` (`true` si écarté de la suite, sinon vide), `motifNonRetenu` | J27, J74 |
| `Referentiel` | `reference` (RS1…), `libelle` (nom), `type`, `exigences` (liste de composants `Exigence`), `etatForce` (état choisi par l'utilisateur, ou vide : calculé d'après les exigences), `justification`, `detail` (source, version et licence d'un référentiel fourni, ou vide) | J28, J75 |
| `Exigence` | `referentiel` (lien vers son propriétaire), `libelle`, `respectee` (booléen), `justification` (commentaire ou justification de l'écart), `detail` (texte complet, ou endroit où le lire, ou vide), `sansObjet` (vrai si elle ne s'applique pas à l'objet de l'étude, sinon vide) | J28, J75, J78 |
| `CategorieSource`, `CategorieObjectif` | `libelle` (nom), `description` ; sans référence | J30 |
| `CategoriePartiePrenante` | `libelle` (nom), `description`, `nature` (`Externe`, `Interne`, ou vide), `code` (début des références de ses parties prenantes : `C` pour C1 ; une à trois lettres, ou vide) ; sans référence | J34 |
| `PartiePrenante` | `reference` (code de sa catégorie suivi d'un numéro : C1, F3 ; PP1 sans code), `libelle` (le nom), `categorie` (lien vers une `CategoriePartiePrenante`, ou vide), `description` ; dangerosité : `dependance`, `penetration`, `maturite`, `confiance` (liens vers un `Niveau` du `Critere` de même code, ou vides), `justification`, `dangerositeForcee` (nombre, ou vide : calculée), `critique` (`true` si retenue comme critique, sinon vide) ; niveaux cibles des mesures : `dependanceCible`, `penetrationCible`, `maturiteCible`, `confianceCible` (liens vers un `Niveau`, ou vides : inchangé) | J34 à J36, J39 |
| `Critere` | comme `Echelle` (`code` : `dependance`, `penetration`, `maturite` ou `confiance` ; `nom`, `prefixe`, `niveaux`), plus `poids` (exposant du niveau dans la formule, vide : 1) | J35 |
| `ScenarioStrategique` | `reference` (SS1…), `libelle`, `couple` (lien vers un `Couple`, ou vide), `description`, `chemins` (liste de `CheminAttaque`, dans leur ordre) ; `graviteForcee` et `vraisemblanceForcee` (liens vers un `Niveau`, ou vides : calculées), `graviteJustification`, `vraisemblanceJustification` | J37, J38 |
| `CheminAttaque` | `reference` (CA1…), `libelle`, `description`, `evenements` (liste d'`EvenementStrategique`, dans l'ordre de la suite) | J37 |
| `EvenementStrategique` | `reference` (EV1…), `libelle`, `partiePrenante` (lien : événement intermédiaire) ou `evenementRedoute` (lien : événement redouté), l'un ou l'autre, ou aucun | J37 |
| `PhaseAttaque` | `libelle` (nom), `description` ; sans référence | J41 |
| `CategorieAction` | `libelle` (nom), `description`, `phase` (lien vers une `PhaseAttaque`, ou vide) ; sans référence | J41 |
| `ActionElementaire` | `reference` (AE1…), `libelle`, `categorie` (lien vers une `CategorieAction`, ou vide), `phase` (lien vers une `PhaseAttaque` ; vide : celle de la catégorie), `techniques` (numéros MITRE ATT&CK, comme `"T1566.001"` ; vide : jamais choisies, une base peut les compléter), `description` | J41 |
| `ScenarioOperationnel` | `reference` (SO1…), `libelle`, `scenarioStrategique` (lien vers un `ScenarioStrategique`, ou vide), `chemin` (lien vers un `CheminAttaque` de ce scénario, ou vide), `description`, `actions` (liste d'`ActionScenario`, dans l'ordre de leurs numéros), `modes` (liste de `ModeOperatoire`), `versObjectif` (liens vers les `ActionScenario` qui atteignent l'objectif visé), `libelleObjectif` (texte, ou vide : l'objectif du couple), `vraisemblanceDirecte` (lien vers un `Niveau` de l'échelle de vraisemblance, ou vide : méthode expresse), `vraisemblanceForcee` (lien vers un `Niveau`, ou vide) et `vraisemblanceJustification` | J42 à J45 |
| `ActionScenario` | `libelle`, `actionElementaire` (lien vers une `ActionElementaire`, ou vide), `phase` (lien vers une `PhaseAttaque` ; vide : celle de l'action élémentaire), `bienSupport` (lien vers un `BienSupport`, ou vide), `predecesseurs` (liens vers des `ActionScenario` du même scénario, sans boucle), `operateur` (`"et"`, ou vide : OU), `description`, `probabilite` et `difficulte` (liens vers un `Niveau` de la grille du même code, ou vides) ; sans référence | J42 à J44 |
| `ModeOperatoire` | `libelle`, `description`, `actions` (liens vers des `ActionScenario` du même scénario), `vraisemblanceDirecte` (comme pour le scénario) ; sans référence | J42, J44 |
| `GrilleCotation` | comme `Echelle` ; `code` : `"probabilite"` ou `"difficulte"` ; le `seuil` de ses niveaux est un pourcentage, ou vide | J44 |
| `Croisement` | `probabilite`, `difficulte`, `vraisemblance` (liens vers des `Niveau`) : une case de la grille de croisement changée par l'utilisateur ; sans référence | J45 |
| `Risque` | `reference` (R1…), `libelle`, `description`, `scenario` (lien vers un `ScenarioStrategique` : le risque du scénario entier) ou `chemin` (lien vers un `CheminAttaque` : celui d'un seul de ses chemins) ; les deux vides : risque non intentionnel, `evenement` (lien vers un `EvenementRedoute`, ou vide), `graviteDirecte` et `vraisemblanceDirecte` (liens vers un `Niveau`, ou vides ; sans scénario ni chemin seulement), `strategieForcee` (`Acceptable en l'état`, `Tolérable sous contrôle`, `Inacceptable` ; vide : celle de la case) et `strategieJustification` ; risque résiduel : `graviteReevaluee`, `vraisemblanceReevaluee` (liens vers un `Niveau` ; vides : comme le risque initial), `justificationResiduelle` ; fiche du risque résiduel : `libelleResiduel` (vide : le libellé du risque), `descriptionResiduelle`, `vulnerabilitesResiduelles`, `facteursAggravants`, `suiviResiduel` (textes) | J49, J51, J52, T62 |
| `CaseStrategie` | `gravite`, `vraisemblance` (liens vers des `Niveau`), `strategie` (comme pour le risque) : une case de la matrice changée par l'utilisateur ; sans référence | J49 |
| `Mesure` | `reference` (MS1…), `libelle`, `categorie` (`Gouvernance`, `Protection`, `Défense`, `Résilience`, ou vide), `risques` (liens vers des `Risque`), `elements` (liens vers des `ValeurMetier`, `BienSupport` ou `PartiePrenante`), `responsable`, `freins`, `cout` (textes ; `+`, `++`, `+++` ou un montant), `charge` (nombre de jours, ou vide), `echeance` (nombre entier de mois, date, ou vide), `priorite` (`P1` à `P4`, ou vide), `statut` (`À lancer`, `En cours`, `Terminé` ; vide : à lancer), `avancement` (1 à 99, ou vide ; lu seulement si la mesure est en cours), `commentaires`, `mesureEcosysteme` (lien vers la `MesureEcosysteme` reprise, ou vide) | J50 |
| `Proposition` | `element` (lien vers n'importe quel élément), `activite` (`1c`…) : proposé ou complété par un robot, pas encore validé ; sans référence | J71 |
| `EtapePlan` | `mois` (entier, depuis le début du plan), `intitule`, `positions` (liste de composants `PositionRisque`) ; sans référence | J77 |
| `PositionRisque` | `risque` (lien vers un `Risque`), `gravite`, `vraisemblance` (liens vers des `Niveau` ; vide : celui de l'étape précédente) ; sans référence | J77 |
| `ElementCotation` | `libelle` (nom), `description`, `theme`, `categories` (liens vers des `CategorieAction`) ; sans référence | J44 |
| `MesureEcosysteme` | `reference` (ME1…), `libelle`, `partiePrenante` (lien, ou vide), `chemins` (liste de liens vers des `CheminAttaque`), `description` | J39 |
| `SourceRisque` | `reference` (SR1…), `libelle`, `categorie` (lien vers une `CategorieSource`, ou vide), `description` | J30 |
| `Couple` | `reference` (OV1…), `libelle` (l'objectif visé), `source` (lien vers sa `SourceRisque`), `categorie` (lien vers une `CategorieObjectif`, ou vide) ; évaluation : `motivation`, `ressources`, `activite` (`Faible`, `Modérée`, `Significative`, `Importante`, ou vide), `pertinenceForcee` (`Faible`, `Moyenne`, `Élevée`, ou vide : calculée), `justification` ; `priorite` (`P1` à `P4`, ou vide : non retenu), `motifChoix` (texte, facultatif) ; `evenements` (liste de liens vers des `EvenementRedoute`) | J30 à J32 |

La valeur d'un niveau n'est pas enregistrée : c'est son rang dans `niveaux`. Les éléments renvoient au niveau lui-même (`{"ref":…}`).

**Valeur calculée ou forcée** (J22) : pour une valeur `x` (par exemple `gravite`), l'élément enregistre `xForcee` (vide quand la valeur suit le calcul) et `xJustification`. La valeur calculée n'est pas enregistrée : elle se recalcule à l'ouverture.

## Faire évoluer le format

1. Augmenter `schemaCourant` dans la sous-classe de `EbiosRMFormat`.
2. Écrire `migrerDepuisN:`, qui transforme les données avant la création des éléments. Les conversions s'enchaînent de N en N+1.
3. Garder pour toujours l'étude de l'ancien schéma dans `outils/references`, et y ajouter celle du nouveau, qui remplit tous les attributs.

`testSignatureDuFormat` échoue si le modèle change sans ces étapes, et `outils/essai-format.sh` ouvre chaque étude de référence.

## Enregistrer sans risque

1. Écrire `étude.ebiosrm.nouveau`, avec les droits d'accès de l'ancien fichier.
2. Le forcer sur le disque, puis le relire et comparer.
3. Le mettre à la place de l'ancien.
4. Forcer le dossier sur le disque.

Si le système refuse de remplacer un fichier existant, l'ancien est d'abord mis de côté (`.precedent`). Une interruption entre les deux renommages est réparée à l'ouverture suivante.

Une étude d'un ancien format est convertie à l'ouverture. Avant le premier enregistrement, l'original est copié dans `étude.ebiosrm.formatN`.

## Fichier de base de connaissances (J58)

Fichier JSON à part, choisi dans la page « Options », écrit à la main ou depuis une étude (« Écrire une base… », J72). Exemple :

```json
{ "format": "base-ebios-rm", "version": 1, "nom": "Base du secteur", "source": "Rédigée par nous",
  "categoriesSources": [ { "libelle": "Saboteur", "description": "Cherche à détruire." } ] }
```

| Section | Champs de chaque élément |
| --- | --- |
| `categoriesSources`, `categoriesObjectifs`, `phases` | `libelle`, `description` |
| `categoriesPartiesPrenantes` | `libelle`, `description`, `nature` (`Externe` ou `Interne`), `code` (trois lettres au plus) |
| `criteres` | `code` (`dependance`, `penetration`, `maturite`, `confiance`), `nom`, `prefixe`, `niveaux` |
| `grilles` | `code` (`probabilite`, `difficulte`), `nom`, `prefixe`, `niveaux` |
| `categoriesActions` | `libelle`, `description`, `phase` (nom) |
| `actions` | `libelle`, `description`, `categorie` (nom), `phase` (nom ; seulement si elle diffère de celle de la catégorie, J72), `techniques` (liste de numéros ATT&CK, J76) |
| `elementsCotation` | `libelle`, `description`, `theme`, `categories` (liste de noms) |

- Un niveau a un `libelle`, une `description` et, pour les probabilités, un `seuil` en pourcentage. Deux niveaux au moins.
- Seul le premier champ est obligatoire, sauf pour `criteres` et `grilles`, où `code`, `nom`, `prefixe` et `niveaux` le sont.
- Une section absente est celle de la base fournie ; une liste vide reste vide. Un critère ou une grille qui manque est celui de la base fournie.
- Les noms sont comparés sans tenir compte des majuscules ni des accents.

## Fichier de plusieurs tableaux (J66)

Fichier JSON lu par **Fichier > Importer plusieurs tableaux…**. Il ajoute à l'étude ouverte des éléments de plusieurs tableaux, avec leurs liens. Exemple :

```json
{
  "missions": [ { "libelle": "Fabriquer des vaccins" } ],
  "valeursMetier": [
    { "libelle": "Production", "nature": "Processus", "missions": [ "Fabriquer des vaccins" ] },
    { "libelle": "Traçabilité des lots", "nature": "Information", "missions": [ "Fabriquer des vaccins" ] }
  ],
  "biensSupports": [ { "libelle": "Automates", "valeursMetier": [ "Production" ] } ],
  "evenementsRedoutes": [
    { "libelle": "Arrêt de la production", "valeurMetier": "Production", "gravite": "G4" },
    { "libelle": "Lots introuvables", "valeurMetier": "Traçabilité des lots", "gravite": "G3" }
  ]
}
```

- **Liens** : le nom d'un élément du fichier ou de l'étude, sans tenir compte des majuscules ni des accents, ou la référence d'un élément de l'étude (`VM1`, `VM1 – Production`). Si deux scénarios ont un chemin du même nom, écrire `scénario > chemin`. Les actions d'un scénario opérationnel se désignent aussi par leur rang (`[1, 3]`).
- **Tout ou rien** : s'il y a une erreur, rien n'est importé. Chaque erreur donne sa ligne et son champ. Un import s'annule d'un seul coup.
- **Déjà dans l'étude** : un élément de même nom garde ses valeurs, et les liens du fichier mènent à lui. Pour un couple, l'objectif et la source comptent.
- **Valeurs** : les mêmes qu'à l'écran. Un niveau s'écrit `"G3"`, `3` ou `"Grave"` ; une date `"30/06/2027"` ; une échéance `6` (mois) ou une date ; `roles` est une liste de cinq textes, `R`, `A`, `C`, `I` ou vide.
- **Champs** : seuls ceux marqués * sont obligatoires, avec `source` pour un couple. Un champ inconnu est signalé et laissé de côté.
- `"format": "import-ebios-rm"` et `"version": 1` sont facultatifs.
- **Pas dans ce fichier** : les échelles, les critères, les grilles, les cases modifiées de la matrice et les versions. Les listes de la base de connaissances s'y lisent (J72), mais l'application ne les y écrit pas : elles ont leur propre fichier.

| Tableau | Champs |
| --- | --- |
| `cadre` | `objectifs`, `contraintes`, `cycleStrategique`, `cycleOperationnel`, `methodeVraisemblance`, `algorithmeVraisemblance`, `decoupageRisques`, `cadreSuivi`, `debutPlan` |
| `categoriesSources`, `categoriesObjectifs`, `phasesAttaque` | `libelle` *, `description` |
| `categoriesPartiesPrenantes` | `libelle` *, `description`, `nature`, `code` |
| `categoriesActions` | `libelle` *, `description`, `phase` (→ phasesAttaque) |
| `actionsElementaires` | `libelle` *, `description`, `categorie` (→ categoriesActions), `phase` (→ phasesAttaque), `techniques` (liste de numéros ATT&CK : `"T1566"`) |
| `elementsCotation` | `libelle` *, `description`, `theme`, `categories` (→ liste, categoriesActions) |
| `participants` | `nom` *, `fonction`, `roles` (liste) |
| `planning` | `intitule` *, `date`, `atelier`, `commentaire` |
| `missions` | `libelle` *, `description` |
| `valeursMetier` | `libelle` *, `nature`, `description`, `proprietaire`, `missions` (→ liste, missions) |
| `biensSupports` | `libelle` *, `description`, `proprietaire`, `valeursMetier` (→ liste, valeursMetier) |
| `evenementsRedoutes` | `libelle` *, `valeurMetier` (→ valeursMetier), `impacts` (liste), `gravite`, `justification`, `nonRetenu` (oui ou non), `motifNonRetenu` |
| `referentiels` | `libelle` *, `type`, `etat`, `justification`, `detail`, `exigences` (liste d'objets) |
| `referentiels`, `exigences` | `libelle` *, `respectee`, `sansObjet`, `justification`, `detail` |
| `sourcesRisque` | `libelle` *, `categorie` (→ categoriesSources), `description` |
| `couples` | `source` (→ sourcesRisque), `libelle` *, `categorie` (→ categoriesObjectifs), `motivation`, `ressources`, `activite`, `pertinence`, `justification`, `priorite`, `motifChoix`, `evenements` (→ liste, evenementsRedoutes) |
| `partiesPrenantes` | `libelle` *, `categorie` (→ categoriesPartiesPrenantes), `description`, `dependance`, `dependanceCible`, `penetration`, `penetrationCible`, `maturite`, `maturiteCible`, `confiance`, `confianceCible`, `dangerosite`, `justification`, `critique` |
| `scenariosStrategiques` | `libelle` *, `couple` (→ couples), `description`, `chemins` (liste d'objets), `gravite`, `graviteJustification`, `vraisemblance`, `vraisemblanceJustification` |
| `scenariosStrategiques`, `chemins` | `libelle` *, `description`, `evenements` (liste d'objets) |
| `scenariosStrategiques`, `chemins`, `evenements` | `libelle` *, `partiePrenante` (→ partiesPrenantes), `evenementRedoute` (→ evenementsRedoutes) |
| `mesuresEcosysteme` | `libelle` *, `partiePrenante` (→ partiesPrenantes), `chemins` (→ liste, chemins), `description` |
| `scenariosOperationnels` | `libelle` *, `scenarioStrategique` (→ scenariosStrategiques), `chemin` (→ chemins), `description`, `libelleObjectif`, `actions` (liste d'objets), `versObjectif` (→ liste, actions du scénario), `modes` (liste d'objets), `vraisemblanceDirecte`, `vraisemblance`, `vraisemblanceJustification` |
| `scenariosOperationnels`, `actions` | `libelle` *, `actionElementaire` (→ actionsElementaires), `phase` (→ phasesAttaque), `bienSupport` (→ biensSupports), `predecesseurs` (→ liste, actions du scénario), `operateur`, `description`, `probabilite`, `difficulte` |
| `scenariosOperationnels`, `modes` | `libelle` *, `description`, `actions` (→ liste, actions du scénario), `vraisemblanceDirecte` |
| `risques` | `libelle` *, `description`, `scenario` (→ scenariosStrategiques), `chemin` (→ chemins), `evenement` (→ evenementsRedoutes), `gravite`, `vraisemblance`, `strategie`, `strategieJustification`, `graviteResiduelle`, `vraisemblanceResiduelle`, `justificationResiduelle`, `libelleResiduel`, `descriptionResiduelle`, `vulnerabilitesResiduelles`, `facteursAggravants`, `suiviResiduel` |
| `mesures` | `libelle` *, `categorie`, `risques` (→ liste, risques), `elements` (→ liste, elements), `responsable`, `freins`, `cout`, `charge`, `echeance`, `priorite`, `statut`, `avancement`, `commentaires`, `mesureEcosysteme` (→ mesuresEcosysteme) |
| `etapesPlan` | `mois` *, `intitule`, `positions` (liste d'objets : `risque` * → risques, `gravite`, `vraisemblance`) |

`gravite`, `vraisemblance`, `pertinence`, `dangerosite`, `etat` et `strategie` remplacent la valeur calculée ; les laisser de côté pour garder le calcul. Un risque lié à un scénario ou à un chemin n'accepte ni `gravite` ni `vraisemblance`.

Le tableau ci-dessus suit `EbiosRMSchemaLie`, qui sert à lire (`EbiosRMImportLie`) et à écrire (`EbiosRMExportLie`).
