# Fiches amont

Défauts trouvés dans Pharo, ses bibliothèques ou sa machine virtuelle. **Revue du 28/12/2026** : chaque défaut rejoué dans des images neuves (Pharo 14 builds 803 et 830, Pharo 15 build 367, machine virtuelle v12.0.8-beta sauf mention contraire), et doublons recherchés. **Rien n'a été envoyé** : c'est à l'utilisateur de déposer.

## À déposer, dans cet ordre conseillé

| Fiche | Sujet | Où |
| --- | --- | --- |
| [021](021-icone-surface-liberee.md) | Changer l'icône peut arrêter la machine virtuelle | pharo-project/pharo, nouveau ticket |
| [022](022-vm-linux-bibliotheques-manquantes.md) | Bibliothèques absentes de la nouvelle machine virtuelle Linux | pharo-project/pharo-vm, commentaire du n° 1260 |
| [024](024-fenetre-recreee-reglages-perdus.md) | Réglages de la fenêtre perdus au déverrouillage de Windows | pharo-project/pharo, commentaire du n° 20671 |
| [004](004-derniere-ligne-inaccessible.md) | Dernière ligne d'un tableau inaccessible : corrigé dans Pharo 15, report à demander | pharo-project/pharo, commentaire du n° 20568 |
| [001](001-vm10-entiers-64-bits.md) | Entiers négatifs relus faux par la machine virtuelle 10 | pharo-project/pharo-vm, nouveau ticket |
| [006](006-texte-change-pendant-perte-focus.md) | Erreur quand le texte change pendant la perte de focus | pharo-project/pharo, nouveau ticket |
| [012](012-ctrl-chiffre-tape-le-chiffre.md) | Ctrl+1 tape « 1 » sous Linux | pharo-project/pharo, nouveau ticket |
| [010](010-userdata-absent-windows.md) | `FileLocator userData` absent sous Windows et macOS | pharo-project/pharo, nouveau ticket |
| [016](016-position-recalcule-mise-en-page.md) | Mise en page très lente avec des champs imbriqués | pharo-project/pharo, nouveau ticket |
| [002](002-double-presentation.md), [003](003-echelle-fractionnaire-floue.md), [015](015-parenthese-encadree-sans-focus.md), [020](020-liste-fermee-sans-raison.md), [025](025-boites-decalees-d-un-pixel.md) | Affichage et champs de texte | pharo-project/pharo, un ticket chacun |
| [005](005-largeur-fixe-decale-contenu.md), [013](013-boutons-dialogue-largeur-fixe.md), [017](017-raccourci-double-spec.md), [018](018-lignes-alternees-perdues.md), [019](019-recherche-non-desactivee.md) | Composants Spec | pharo-spec/Spec, un ticket chacun |
| [027](027-clic-ignore-apres-glisser.md) | Clic ignoré après le glisser d'une ligne déjà choisie (ajoutée le 29/12/2026) | pharo-project/pharo, nouveau ticket |
| [028](028-case-a-cocher-200-pixels.md) | Case à cocher toujours large de 200 pixels (ajoutée le 30/12/2026) | pharo-spec/Spec, nouveau ticket |
| [011](011-roassal-zoom-sans-position-souris.md) | Zoom à la molette | pharo-graphics/Roassal, nouveau ticket |
| [026](026-git-sha256.md) | Dépôts Git au format SHA-256 | pharo-vcs/iceberg, nouveau ticket |

## Rien à déposer

| Fiche | Raison |
| --- | --- |
| [007](007-texte-cairo-lettres-superposees.md) | Pas de cas reproductible |
| [008](008-tonel-ecarte-fichier-illisible.md) | Corrigé dans Pharo 15 |
| [009](009-accents-perdus-frappe-rapide.md) | Défaut de nos scripts, pas de Pharo |
| [014](014-liste-completion-bas-ecran.md) | Corrigé dans Pharo 14 et 15 |
| [023](023-vm-libffi-3-3.md) | Version ancienne, sans défaut constaté |

## Rejouer un script

Chaque dossier numéroté contient `reproduire.st` ou `reproduire.sh`. Il affiche `BUG` tant que le défaut existe, `OK` sinon ; la 021 arrête la machine virtuelle, une fois sur deux environ. À lancer dans une image **neuve**, qui n'est pas enregistrée :

```
./pharo --headless Pharo.image st --quit docs/bugs-amont/005/reproduire.st
```

- **001** : avec la machine virtuelle 10.3.13.
- **021 et 024** : avec un écran, `./pharo Pharo.image --interactive st --no-source …/reproduire.st`.
- **012 et 026** : `PHARO=./pharo …/reproduire.sh Pharo.image`.
