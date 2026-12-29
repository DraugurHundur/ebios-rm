# 018 – Un tableau Spec réaffiché dans une autre disposition perd ses lignes alternées

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367.
- **Pour reproduire** : [018/reproduire.st](018/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-spec/Spec (paquets Spec2-Core et Spec2-Adapters-Morphic). Vérifié dans Pharo 15 le 28/12/2026.
- **Doublons** : recherche « alternateRowsColor » dans les tickets le 22/12/2026 : trois résultats (1261 pour Gtk, 1458 et 1775), d'après leurs titres aucun ne décrit ce défaut.
- **Contournement** : `EbiosRMTableauAdapter>>buildWidget` pose les couleurs à chaque construction. Vérifié par `EbiosRMFenetrePrincipaleTest>>testCotation`.
- **Trouvé** : J44. Sur la page 4b, changer de méthode change la disposition ; le tableau déjà affiché une fois revenait avec des lignes de couleur unie.

## Reproduction (Pharo 14 build 803)

[018/reproduire.st](018/reproduire.st) affiche un `SpTablePresenter` après `alternateRowsColor`, puis change la disposition de son parent. Le résultat : `Alternate colours, first layout: 2, second layout: 0 BUG`.

## Mécanisme

`SpTablePresenter>>alternateRowsColor` passe par `withAdapterPerformOrDefer:` : l'action est faite sur l'adaptateur présent, ou une seule fois quand il arrive. Changer la disposition construit un nouveau widget, et rien ne garde le choix dans le présentateur. `SpTreeTablePresenter`, `SpColumnViewPresenter` et `SpTreeListViewPresenter` ont le même code ; ils n'ont pas été essayés.

Correctif possible (non essayé) : garder le choix dans une variable du présentateur, et l'appliquer dans `SpMorphicTableAdapter>>buildWidget`, comme pour les autres propriétés du tableau.

## Texte proposé (en anglais)

**Title**: `alternateRowsColor` is lost when a SpTablePresenter is shown again in another layout

Environment: Pharo 14 builds 803 (5dfdbc739b) and 830 (869e4afb96), Pharo 15 build 367 (c295508672), Linux x86_64, Spec 2 with Morphic.

`SpTablePresenter>>#alternateRowsColor` uses `withAdapterPerformOrDefer:`, so it only reaches the first widget. When the parent presenter gets a new layout that holds the same table, a new widget is built and its rows all have the same colour. With the attached script, the container has two row colours after the first layout and none after the second.

Expected: the setting belongs to the presenter and applies to every widget built for it.

`SpTreeTablePresenter`, `SpColumnViewPresenter` and `SpTreeListViewPresenter` share the same code; I did not test them.

Workaround: send `alternateRowsColor: true` to the widget in the adapter's `buildWidget`.

(Attach `reproduire.st`.)
