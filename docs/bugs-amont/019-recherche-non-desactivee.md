# 019 – `disableSearch` avant l'affichage n'a pas d'effet sur les listes et tableaux Spec

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367.
- **Pour reproduire** : [019/reproduire.st](019/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-spec/Spec (paquet Spec2-Adapters-Morphic). Branche `Pharo14` relue le 22/12/2026 : `updateSearch` n'y est toujours appelé que sur changement. Vérifié dans Pharo 15 le 28/12/2026.
- **Doublons** : recherche « disableSearch » dans les tickets le 22/12/2026 : un seul résultat, fermé, « Remove fast table search by default » ; lu par son titre seulement.
- **Contournement** : `EbiosRMTableauAdapter>>buildWidget` appelle `updateSearch`. Vérifié par `EbiosRMTableauTest>>testPasDeRechercheEnTapant`.
- **Trouvé** : J48, en vérifiant les corrections de W3. Des lettres tapées sur une ligne ouvraient un champ de recherche sous le tableau, alors que `EbiosRMTableau` appelle `disableSearch` depuis J21.

## Reproduction (Pharo 14 build 803)

[019/reproduire.st](019/reproduire.st) : après `disableSearch` puis `build`, `isSearchEnabled` répond `false`, mais le widget a encore une `FTSearchFunction`.

## Mécanisme

`SpMorphicTableAdapter>>addModelTo:` et `SpMorphicListAdapter>>buildWidget` s'abonnent aux changements (`whenSearchEnabledChangedDo:`), sans appliquer l'état de départ. Le widget commence avec la recherche. Les arbres ne sont pas touchés.

Correctif possible : appeler aussi `self updateSearch` une fois à la construction. Essayé dans notre adaptateur de tableau seulement.

## Texte proposé (en anglais)

**Title**: `disableSearch` sent before the widget is built is ignored by SpListPresenter and SpTablePresenter

Environment: Pharo 14 builds 803 (5dfdbc739b) and 830 (869e4afb96), Pharo 15 build 367 (c295508672), Linux x86_64, Spec 2 with Morphic.

`SpMorphicTableAdapter>>#addModelTo:` and `SpMorphicListAdapter>>#buildWidget` register `whenSearchEnabledChangedDo: [ self updateSearch ]` but never apply the initial value. A presenter that sends `disableSearch` in its initialization answers `false` to `isSearchEnabled`, yet typing on a row still opens the search field. The attached script shows it.

Expected: the widget has no search function.

Possible fix: also send `self updateSearch` once when the widget is built. I tried it in a subclass of the table adapter only.

(Attach `reproduire.st`.)
