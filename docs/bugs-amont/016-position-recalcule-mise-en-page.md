# 016 – `Morph>>position:` recalcule la mise en page d'un sous-arbre invalide : coût exponentiel avec des champs de texte imbriqués

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367, pour le mécanisme : déplacer un morph invalide remet son contenu en page. Le coût exponentiel n'est toujours pas réduit à un exemple court (un essai de plus le 28/12/2026, sans succès).
- **Pour reproduire** : [016/reproduire.st](016/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo (paquet Morphic-Core). Vérifié dans Pharo 15 le 28/12/2026.
- **Doublons** : le code de Pharo cite lui-même pharo-project/pharo#12502 dans `Morph>>computeFullBounds` (« turn off error handler to track down… »). Notre cas en est sans doute une cause : `fullBounds` y vaut nil pendant une mise en page réentrante (erreur `translateBy:` envoyé à nil, vue en J25). Lu le 28/12/2026 : ce ticket est clos et traite d'échecs des tests ; **mieux vaut un ticket neuf qui le cite**. Autres recherches le même jour : rien sur ce sujet.
- **Contournement** : `EbiosRM-Correctifs`, `Morph>>position:` (une ligne), testé par `EbiosRMPositionTest`. `testDeplacerNeRecalculePasLaMiseEnPage` échoue sans le correctif.
- **Trouvé** : J25 et J26. L'essai du paquet attendait 6 s la page 1a. La page 1b, une liste filtrable dans un onglet, mettait 16 s à s'afficher.
- **Reproduction du coût exponentiel** : **à compléter** ; le mécanisme, lui, se reproduit. Le phénomène apparaît dans la fenêtre de l'application, avec un vrai écran (Xvfb), mais pas dans une image sans écran. Trois exemples réduits (notebook, champ avec texte d'indication, jusqu'à 10 niveaux de boîtes, `vAlignCenter`) ne l'ont pas reproduit. Les mesures ci-dessous viennent de l'application.

## Mesures (application, Xvfb 1024 × 640, Pharo 14 build 803)

On compte les appels de `Morph>>doLayoutIn:` pendant une seule arrivée sur la page 1b :

| | Durée | `SpRubTextFieldMorph` | `RubTextScrollPane` | `RubGhostTextDisplayer` |
| --- | --- | --- | --- | --- |
| Sans correctif | 16 s | 32 785 | 32 808 | 32 787 |
| Avec correctif | 0,2 s | 33 | 52 | – |

On relève aussi l'origine de ces appels. Le champ est remis en page par `minExtent` (8 193 et 8 196 fois) et par `submorphBounds` (16 395 fois). Chaque niveau redemande deux fois `fullBounds` à son enfant, et le champ ne garde jamais le sien : 2¹⁵ ≈ 32 768.

## Mécanisme

1. Une boîte place ses enfants : `layoutInBounds:` → `bounds:` → `position:` puis `extent:`.
2. Un champ de texte Rubric, même quand on ne fait que le déplacer, envoie `layoutChanged` à lui-même et à ses propriétaires. Plusieurs méthodes le font :
   - `RubScrolledTextMorph>>position:` et `extent:` → `manageLayout` → `layoutChanged` ;
   - `RubSegmentMorph>>computeBounds`, depuis `RubTextSegmentMorph>>privateMoveBy:` ;
   - `SpRubTextFieldMorph>>extent:` → `updateTextAreaMarginsWith:`.

   Tous ses ancêtres perdent alors leur `fullBounds`.
3. Quand un ancêtre est déplacé par son propre propriétaire, `Morph>>position:` appelle `self fullBounds` pour connaître la zone à redessiner. Ce `fullBounds` est nil : tout le sous-arbre est remis en page, champ compris, qui invalide de nouveau ses ancêtres.
4. À chaque niveau, le travail double.

Corriger les sources du point 2 une à une ne suffit pas : en en neutralisant trois, il restait 16 391 mises en page. Le point 3 est le seul où le coût double.

## Texte proposé (en anglais)

**Title**: [Morphic] `Morph>>position:` lays out again a subtree whose layout is invalid, making nested text fields exponentially slow

Environment: Pharo 14 builds 803 (5dfdbc739b) and 830 (869e4afb96), Pharo 15 build 367 (c295508672), VM v12.0.8-beta, Linux x86_64, Spec 2 with Morphic.

`Morph>>position:` computes the area to redraw with `box := self fullBounds`. When the receiver's layout is invalid (`fullBounds` is nil), this lays out the whole subtree again, only to know what to redraw.

Rubric text fields send `layoutChanged` while their owner lays them out, even for a mere move. Examples: `RubScrolledTextMorph>>position:` → `manageLayout`; `RubTextSegmentMorph>>privateMoveBy:` → `computeBounds`; `SpRubTextFieldMorph>>extent:` → `updateTextAreaMarginsWith:`. This invalidates every owner. Then, when an owner is moved by its own owner, `position:` lays its subtree out again, which invalidates the owners again. The work doubles at each level of nesting.

In our application, a filterable list in a notebook tab has a search field and two criteria fields, and it is about 15 levels deep. During one display:
- the search field was laid out 32 785 times;
- showing the page took 16 s.

With the change below: 33 layouts and 0.2 s. `fullBounds` may also answer nil in the middle of such a layout, which is probably one cause of #12502 (`translateBy:` sent to nil in `Morph>>position:`).

The root cause is easy to show (no window needed). Moving a morph whose layout is invalid lays out its whole subtree at once:

```smalltalk
| outer inner |
outer := Morph new.
inner := Morph new.
outer addMorph: inner.
outer fullBounds.
inner layoutChanged.
outer position: 50 @ 40.
(outer instVarNamed: 'fullBounds') notNil "true, expected false"
```

We could not yet reduce the slowness itself to a short script: the blow-up shows with a real display (OSWorldRenderer under Xvfb), not in a headless image, and our reduced examples stayed fast. The measures above come from the application.

Proposed change: an invalid layout will be computed, and its area redrawn, anyway; use `bounds` for the area to redraw.

```smalltalk
position: aPoint
	"Change the position of this morph and all of its submorphs."

	| delta box |
	delta := aPoint asNonFractionalPoint - bounds topLeft.
	(delta x = 0 and: [ delta y = 0 ]) ifTrue: [ ^ self ].
	box := fullBounds ifNil: [ bounds ].
	(delta dotProduct: delta) > 100
		ifTrue: [
			self invalidRect: box.
			self invalidRect: (box translateBy: delta) ]
		ifFalse: [ self invalidRect: (box merge: (box translateBy: delta)) ].
	self privateFullMoveBy: delta.
	owner ifNotNil: [ owner layoutChanged ]
```

Test:

```smalltalk
testMoveDoesNotLayOutAnInvalidSubtree

	| outer inner |
	outer := Morph new.
	inner := Morph new.
	outer addMorph: inner.
	outer fullBounds.
	inner layoutChanged.
	outer position: 50 @ 40.
	self assert: inner position equals: 50 @ 40.
	self assert: (outer instVarNamed: 'fullBounds') isNil
```

## Avant envoi

- Faire passer la suite de tests Morphic de Pharo avec le correctif.
- Tenter encore une reproduction courte, avec un vrai écran.
