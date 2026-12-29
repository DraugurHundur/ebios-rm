# 009 – Lettres accentuées perdues en frappe simulée (fiche close : pas un bug de Pharo)

- **Revue du 28/12/2026** : **Close**, ce n'était pas un défaut de Pharo.
- **Conclusion (22/12/2026, J50)** : rien à signaler, ni à Pharo, ni à SDL. Le défaut était dans nos scripts d'essai.
  - Xvfb se réinitialise quand son dernier client se termine. `setxkbmap fr`, lancé seul juste après lui, était donc annulé aussitôt : le clavier restait américain.
  - « é » n'ayant alors aucune touche, xdotool le branche sur une touche libre (code 8), l'envoie, puis la débranche. Un programme occupé lit la touche trop tard : elle ne donne plus rien.
- **Preuve**, avec la bibliothèque SDL2 de la machine virtuelle seule, sans Pharo (60 « é », programme occupé par tranches) :

| Clavier | occupé 0 ms | occupé 60 ms | occupé 200 ms |
| --- | --- | --- | --- |
| Américain, malgré `setxkbmap fr` | 59 et 60 | 12 | 3 |
| Français (Xvfb `-noreset`) | 60 | 60 | 60 |

- **Correction** : `clavier_francais` dans `outils/commun.sh`, et Xvfb lancé avec `-noreset`. L'absence de keyDown, inexpliquée plus bas, vient aussi de là : SDL ne connaît pas la touche 8.
- Les notes qui suivent sont gardées telles quelles ; leurs hypothèses sont fausses.

---

- **État** : méthode de détection décrite (J29), rien n'a été envoyé. À l'utilisateur de décider. W1 (Windows, vrai clavier) : aucune perte. Pas encore réduit à SDL seul.
- **Constaté** : J09, 15/12/2026, sous Xvfb (disposition « fr ») avec xdotool, Pharo 14 build 803, VM v12.0.8-beta, Linux x86_64.

## Observations

- « A1 éèàç B2 éèàç » tapé par `xdotool type --delay 40` (25 touches par seconde) dans un champ Spec : sur 5 essais, des lettres accentuées manquent ou sont doublées (« A1 éèçç B2 éàà », « A1 èàç B2 èç »…). Les lettres sans accent arrivent toujours.
- La trace de `OSWindowMorphicEventHandler>>visitTextInputEvent:` montre que les événements de texte de SDL sont déjà faux : le champ reçoit exactement ce que SDL transmet. Le défaut est donc sous l'image (machine virtuelle, SDL2 et sa méthode de saisie X11, ou xdotool et Xvfb).
- `xev`, au même rythme et dans le même Xvfb, reçoit toutes les lettres justes (mais il n'utilise pas de méthode de saisie).
- À 70, 100 et 150 ms entre deux touches : 15 essais justes sur 15.
- Les lettres accentuées passent par un autre chemin que les autres (`TextInputEvent`, puis `RubAbstractTextArea>>textInput:`), d'où la différence.
- Un « É », absent du clavier français, arrive en « é » même lentement ; xdotool remappe une touche pour l'envoyer, la cause peut être là.

## Mesure de J29 (16/12/2026)

La recette de l'atelier 1 (`outils/recette-atelier1.sh`) perdait environ une lettre accentuée sur trois exécutions. La perte tombait chaque fois à un endroit différent (« systmes », « conformit », «  reprendre »). Je l'ai mesurée par trois expériences, avec les mêmes versions qu'en J09.

### 1. Dans l'application (paquet Linux, écran virtuel 1 280 × 800, `setxkbmap fr`)

On tape 100 fois une touche dans le champ « Nom de l'étude », puis on compte les lettres reçues par la sonde de l'application (`EBIOSRM_SONDE`).

| Envoi par xdotool | « é » reçus | « a » reçus |
| --- | --- | --- |
| `xdotool type -- a; xdotool key eacute`, 100 fois, sans pause | 88 | 100 |
| `xdotool key eacute`, 100 fois | 78 | – |
| `xdotool key a eacute`, 100 fois (12 ms entre deux touches) | 76 | 100 |
| `xdotool type --delay 25 -- ab; sleep 0.08; xdotool key --delay 40 eacute; sleep 0.08`, 100 fois | 100 | 100 |

Aucun « a » n'est perdu. Avec une pause de 80 ms, la perte devient rare, sans disparaître : encore environ une lettre sur 300 dans la recette. La recette attend donc 150 ms.

### 2. Témoin : un client X ordinaire

[009/temoin-xev.sh](009/temoin-xev.sh) envoie les mêmes 100 « é » à `xev`, dans un Xvfb neuf avec `setxkbmap fr`. Résultat : 100 KeyPress, et 100 fois « XLookupString gives 2 bytes: (c3 a9) "é" ». Le serveur X et xdotool ne perdent donc rien. Réserve : `xev` n'ouvre pas de méthode de saisie (XIM), contrairement à SDL2.

### 3. Où se fait la perte dans Pharo : comptage à l'entrée de Morphic

On utilise l'image de développement (pas le paquet), avec `outils/capturer.sh` :

```
AVANT="$(cat docs/bugs-amont/009/compteur-evenements.st)" \
SCENARIO=docs/bugs-amont/009/frappe-100-e.sh \
  outils/capturer.sh SpTextInputFieldPresenter /tmp/evt.png 600x200
cat /tmp/evt.txt
```

- [009/compteur-evenements.st](009/compteur-evenements.st) pose un écouteur sur la main de Morphic (`HandMorph>>addEventListener:`). Il compte chaque événement de clavier et chaque `TextInputEvent`, puis le nombre de « é » dans le champ, et écrit le tout chaque seconde dans `/tmp/evt.txt`. Piège : la main garde ses écouteurs dans un `WeakArray`, il faut donc garder l'écouteur dans une variable globale.
- [009/frappe-100-e.sh](009/frappe-100-e.sh) clique dans le champ, puis envoie 100 `xdotool key eacute`.

Résultat de deux exécutions : `text é = 93` et `champ : 93`, puis 91 et 98 au champ sur d'autres exécutions. **La main reçoit déjà moins de 100 `TextInputEvent`**, et le champ garde tous ceux qu'il reçoit. Morphic, Rubric et Spec ne perdent rien : la perte se produit avant (SDL2 et XIM, la machine virtuelle, ou la lecture des événements par OSWindow, `OSWindowMorphicEventHandler>>visitTextInputEvent:`).

Point non expliqué : l'écouteur n'a compté **aucun** keyDown ni keyUp pour ces touches. Ce n'est pas une erreur de l'écouteur : son expression, essayée sur un `KeyboardEvent` keyDown de code 233, répond bien `#'keyDown 233'`. Les événements de touche de « é » n'arrivent donc pas à la main, ou pas sous cette forme. C'est à joindre au rapport, et à vérifier avec le programme SDL seul.

### Conséquence

Une personne tape bien moins vite (plus de 70 ms entre deux touches). W1, avec un vrai clavier sous Windows, n'a rien perdu. Les tests automatiques doivent marquer une pause autour des lettres accentuées.

## Complément de J49 (22/12/2026)

Une perte peut aussi survenir à un rythme lent quand l'image est occupée : la sauvegarde automatique (40 ms) coïncidait avec un « é » perdu, deux fois sur trois, au même endroit. En la retardant jusqu'à une pause de frappe : trois passages sans perte.
