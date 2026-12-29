# 020 – La liste de propositions d'un champ se ferme dès que la mise en page est recalculée

- **Revue du 28/12/2026** : **Toujours pertinent.** Reproduit le 28/12/2026 dans trois images neuves : Pharo 14 builds 803 et 830, Pharo 15 build 367.
- **Pour reproduire** : [020/reproduire.st](020/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo (paquet Rubric). Code identique dans la branche `Pharo14` le 22/12/2026. Vérifié dans Pharo 15 le 28/12/2026.
- **Doublons** : recherches « closeChooser » (0 résultat) et « EntryCompletion » (9) dans les tickets le 22/12/2026 ; d'après leurs titres, aucun ne décrit ce défaut.
- **Contournement** : `RubTextFieldMorph>>manageLayoutInBounds:` et `EntryCompletion>>closeChooser` dans `EbiosRM-Correctifs`. Vérifié par `EbiosRMFenetrePrincipaleTest>>testMessageSousLaCellule`.
- **Trouvé** : essai Windows W3 (étape B) : un morceau de la liste des phases restait dessiné sur le graphe.

## Reproduction (image Pharo 14 build 803 d'origine)

[020/reproduire.st](020/reproduire.st) ouvre la liste, puis demande la même mise en page. Résultat : `Open: true, after the same layout: false BUG`.

## Mécanisme

`RubTextFieldMorph>>manageLayoutInBounds:` ferme toujours la liste, même quand le cadre n'a pas changé. Dans une cellule de tableau, effacer le texte fait recalculer la mise en page juste après l'ouverture de la liste : elle est retirée du monde aussitôt. Constaté à l'écran : l'image de la liste restait affichée, sans plus répondre. Pourquoi cette zone n'est pas repeinte n'a pas été établi.

Correctif essayé : ne fermer la liste que si le cadre reçu diffère du précédent. En plus, chez nous, redessiner la place de la liste au cycle suivant.

## Texte proposé (en anglais)

**Title**: RubTextFieldMorph closes its completion list on every layout, even when nothing moved

Environment: Pharo 14 builds 803 (5dfdbc739b) and 830 (869e4afb96), Pharo 15 build 367 (c295508672), Linux x86_64 and Windows 10.

`RubTextFieldMorph>>#manageLayoutInBounds:` always sends `closeChooser`. Any layout computation closes the list, even with the same bounds. With the attached script, the list is open, `manageLayout` is sent, and the list is gone.

In a field inside a table cell, erasing the text triggers a layout just after the list opens. The list is removed from the world at once, but its picture stays on the screen.

Expected: the list closes only when the field moves or is resized.

Possible fix: remember the last bounds received and send `closeChooser` only when they change. It works in our application.

(Attach `reproduire.st`.)
