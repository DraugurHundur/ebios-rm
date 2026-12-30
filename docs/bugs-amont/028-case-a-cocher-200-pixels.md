# 028 – Une case à cocher placée avec `expand: false` garde 200 pixels de large

- **Pour reproduire** : [028/reproduire.st](028/reproduire.st). Reproduit le 30/12/2026 dans deux images neuves de Pharo 14 (869e4afb96 et 5dfdbc739b). Pas essayé dans Pharo 15.
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-spec/Spec (`SpMorphicBoxAdapter`).
- **Doublons** : le 30/12/2026, « checkbox width » et « checkbox expand » dans Spec : aucun. Le n° 1846 (alignement de la case et de son texte) est voisin, à citer. La fiche [005](005-largeur-fixe-decale-contenu.md) touche le même endroit.
- **Contournement** : dans `EbiosRMPageRisques>>pageCarte`, la case remplit la moitié de sa ligne.
- **Trouvé** : essai W6. Le cadre du focus traversait le texte « Couleurs de la stratégie (activité 5b) ».

## Mécanisme

Avec `expand: false`, la case devient rigide dans le sens de la ligne et garde la largeur par défaut d'un `CheckboxMorph` (200 pixels), au lieu de prendre celle de son texte.

## Texte proposé (en anglais)

**Title**: A check box added with `expand: false` to a horizontal box is always 200 pixels wide

**Environment**: Pharo 14 (869e4afb96), Linux x86_64. Also seen on Windows 10.

Add a check box with `expand: false` to a left-to-right `SpBoxLayout`. Its width is 200 pixels whatever its label. A longer label is drawn out of its bounds, so the focus rectangle crosses the text, and the next widget may cover it.

The attached script prints the width of the morph and the one it needs. Expected: `OK`. Actual: `BUG: width 200.0, needed 353`.

**Cause**: `SpMorphicBoxAdapter>>#addConstraints:toChild:` makes a child that does not expand rigid in the direction of the box. A `CheckboxMorph` has no width of its own then: it keeps its default extent, 200@100.

(Attach `reproduire.st`.)
