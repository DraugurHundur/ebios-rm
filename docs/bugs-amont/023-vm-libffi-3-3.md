# 023 – La machine virtuelle livre toujours libffi 3.3

- **Revue du 28/12/2026** : **Peu utile, déconseillé de la déposer.** Ce n'est pas un défaut : rien à reproduire. Le 28/12/2026, `cmake/importLibFFI.cmake` demande toujours `v3.3-cmake`.
- **État** : rien à déposer, voir la revue. **Peu urgent.**
- **Projet visé** : pharo-project/pharo-vm, branche `pharo-12`.
- **Doublons** : recherche « libffi » le 24/12/2026, 14 résultats dans les tickets ; aucun titre ne demande cette mise à jour. Le n° 348 (clos en 2021) demandait de figer la version.
- **Contournement** : aucun nécessaire.
- **Trouvé** : préparation de J59. C'est la seule bibliothèque que la mise à jour du 22/12/2026 (n° 1244) laisse à une ancienne version. **Lu dans `cmake/importLibFFI.cmake`** ; aucun mauvais fonctionnement constaté.

## Texte proposé (en anglais)

**Title**: libffi is still 3.3 (2019) after the dependency update

#1244 updated the bundled libraries, but not libffi. `cmake/importLibFFI.cmake` still builds it from `pharo-project/libffi`, tag `v3.3-cmake`. Version 3.3 was released in November 2019; the latest release listed today is 3.8.3.

I have no malfunction to report: this is only to make sure it was left out on purpose. The fork already has a `v3.4.2-cmake` branch, so an update may have been started.

If 3.3 is kept for a reason, a comment in `importLibFFI.cmake` would help.
