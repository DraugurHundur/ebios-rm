# 017 – Un raccourci ajouté à un champ Spec sur Tab (ou Échap, ou Entrée d'une liste) cohabite avec la liaison de Spec : un ensemble décide lequel s'exécute

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367 : de 14 à 16 champs sur 30 selon l'image.
- **Pour reproduire** : [017/reproduire.st](017/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider (décision 6 du bilan de phase 3 : fiche écrite).
- **Projet visé** : pharo-spec/Spec (paquet Spec2-Adapters-Morphic). Vérifié dans Pharo 15 le 28/12/2026.
- **Doublons** : recherches « addFocusRotationKeyBindings » et « addShortcutWith Tab » dans les tickets de pharo-spec/Spec le 28/12/2026 : aucun ne décrit ce défaut.
- **Contournement** : `EbiosRMTableauCellule>>remplacer:dans:par:` retire du `kmDispatcher` du morph toutes les liaisons de la combinaison, puis lie la sienne par `adapter bindKeyCombination:toAction:`. Testé par la recette au clavier (`outils/recette-atelier1.sh`) ; `EbiosRMFenetrePrincipaleTest>>testTabDansUnTableau` teste la logique sans événements.
- **Trouvé** : J29, recette de l'atelier 1 au clavier. Dans une cellule de tableau, Tab devait passer à la cellule suivante. Selon la cellule, il le faisait, ou il passait au composant suivant de la fenêtre (l'arborescence, un bouton).

## Reproduction (Pharo 14 build 803, sans écran)

Les deux scripts sont dans [017/](017/). On les lance avec `pharo Pharo.image st --quit <script>`.

- [017/liaisons-tab.st](017/liaisons-tab.st) ajoute à un `SpTextInputFieldPresenter`, par `addShortcutWith:`, une action sur Tab, ouvre le champ et liste les liaisons de Tab de son morph :

  ```
  Tab bindings: 2
  #SpRubTextFieldMorph nil on TAB do [ ] in SpKMCategoryBuilder>>#visitCommand:
  #SpRubTextFieldMorph nil on TAB do [ ] in SpAbstractMorphicAdapter>>#addFocusRotationKeyBindings
  ```

- [017/reproduire.st](017/reproduire.st) fait de même pour 30 champs, envoie à chacun un keyDown de Tab par `kmDispatcher dispatchKeystroke:`, et compte les champs où l'action ajoutée s'exécute :

  ```
  own Tab action run in 14 fields out of 30 BUG
  ```

  Le nombre varie d'une image à l'autre (de 11 à 16). Dans les autres champs, c'est la rotation du focus de Spec qui s'exécute.

## Mécanisme

- `SpAbstractMorphicAdapter>>addFocusRotationKeyBindings` lie Tab et Maj+Tab de chaque morph au composant suivant et au précédent.
- `SpMorphicBaseTextAdapter>>addKeyBindingsTo:` lie Échap dans les champs de texte.
- `SpAbstractMorphicListAdapter>>addActivationKeyBindings:` lie Entrée à l'activation des listes et des tables. Ce raccourci passe avant `keyDown:` du morph.
- Le cas minimal ne montre que Tab ; Échap et Entrée ont posé le même problème dans l'application.
- Les raccourcis du présentateur (`addShortcutWith:`, via `SpKMCategoryBuilder>>visitCommand:`) sont ajoutés **à côté**, dans les mêmes `directKeymaps`. Rien ne retire la liaison de Spec de même combinaison, et le répartiteur prend la première entrée trouvée dans un ensemble. Le résultat varie donc d'un champ à l'autre, et il ne dépend pas de l'application.

Correctif possible : quand un présentateur lie une combinaison, retirer la liaison par défaut de l'adaptateur pour cette combinaison, ou ne pas poser les liaisons par défaut sur les combinaisons que le présentateur lie lui-même. Un ordre de priorité explicite (raccourcis du présentateur d'abord) conviendrait aussi.

## Texte proposé (en anglais)

**Title**: [Morphic adapters] A shortcut added with `addShortcutWith:` on Tab (or Escape) coexists with the adapter's own binding; which one runs is decided by the order of a Set

Environment: Pharo 14 builds 803 (5dfdbc739b) and 830 (869e4afb96), Pharo 15 build 367 (c295508672), Linux x86_64, Spec 2 with Morphic.

When a presenter binds Tab with `addShortcutWith:`, its morph ends up with two bindings for Tab in `kmDispatcher directKeymaps`: the presenter's one (`SpKMCategoryBuilder>>#visitCommand:`) and the focus rotation added by `SpAbstractMorphicAdapter>>#addFocusRotationKeyBindings`. Escape in text fields (`SpMorphicBaseTextAdapter>>#addKeyBindingsTo:`) and Enter in lists (`SpAbstractMorphicListAdapter>>#addActivationKeyBindings:`) are bound the same way; we met the same conflict with them in our application, but the attached scripts only show Tab.

Which binding runs depends on the iteration order of a Set: with the attached script, the presenter's action runs in 14 to 16 text fields out of 30, depending on the image, and focus moves to the next widget in the others.

Expected: the presenter's own shortcut replaces the default binding of the same key combination (or at least always takes precedence).

Workaround: remove every entry of the combination from `morph kmDispatcher directKeymaps`, then `adapter bindKeyCombination:toAction:`.

(Attach `liaisons-tab.st` and `reproduire.st`.)
