# 027 – Après le glisser d'une ligne déjà choisie, la liste ignore le clic suivant

- **Pour reproduire** : [027/reproduire.st](027/reproduire.st). Reproduit le 29/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 371.
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo (`FTTableMorph`).
- **Doublons** : le 29/12/2026, « needToggleAtMouseUp » et « FTTableMorph drag selection » dans Pharo, « drag list selection » dans Spec : rien. Le n° 14168 (double clic sur deux lignes) touche la même méthode, mais décrit un autre défaut.
- **Contournement** : dans `EbiosRMPageGlisser>>initializeEtapes`, au début du glisser. L'application livrée n'est pas concernée : ses listes ne se glissent pas.
- **Trouvé** : J63, en déposant deux fois de suite la même action sur le graphe.

## Mécanisme

Un appui sur une ligne déjà choisie met `needToggleAtMouseUp` à vrai et laisse le relâchement décider. Si un glisser commence, le relâchement va à la cible du dépôt : la variable reste vraie, et `mouseDown:` ne fait plus rien au prochain appui.

## Texte proposé (en anglais)

**Title**: List ignores the next mouse press after dragging a row that was already selected

**Environment**: Pharo 14 builds 803 and 830, Pharo 15 build 371 (7e282f0ae1), Linux x86_64.

In a Spec list or table with `dragEnabled: true`, drag a row that is already selected and drop it anywhere. The next mouse press on the list does nothing: the row is not selected, and a drag cannot start. The one after works again.

The attached script sends the events through the hand. Expected: `selected row: 3`. Actual: `selected row: 1`.

**Cause**: `mouseDown:` sets `needToggleAtMouseUp := true` on a selected row, and only `mouseUp:` resets it. When a drag starts, the mouse up goes to the drop target, so the flag stays true, and the next `mouseDown:` returns at once.

**Possible fix**: in `FTTableMorph>>#startDrag:`, reset the flag just before the hand grabs the transfer morph. With it, the script answers 3 (tried in build 830).

```smalltalk
needToggleAtMouseUp := false.
event hand grabMorph: transferMorph
```

(Attach `reproduire.st`.)
