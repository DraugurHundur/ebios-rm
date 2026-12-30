# Licences

EBIOS RM est distribué sous licence MIT (fichier `LICENSE`). Les paquets contiennent aussi les composants suivants, chacun sous sa propre licence. Leurs textes sont dans ce dossier.

| Composant | Rôle | Licence | Texte |
| --- | --- | --- | --- |
| Pharo 14, avec Spec, Roassal et Microdown | Langage et bibliothèques, dans l'image | MIT, certaines parties Apache 2.0 | `pharo-image.txt` |
| Icônes et polices de l'image Pharo | Affichage | Voir le texte : CC BY 2.5, EPL 1.0, OFL 1.1, Apache 2.0, Bitstream Vera | `pharo-image.txt`, `source-sans.txt` |
| Machine virtuelle Pharo 10 | Exécution | MIT | `pharo-vm.txt` |
| SDL 2 | Fenêtre, clavier, souris | zlib | `sdl.txt` |
| cairo | Dessin | LGPL 2.1 ou MPL 1.1 | `cairo.txt`, `lgpl-2.1.txt`, `mpl-1.1.txt` |
| pixman | Dessin | MIT | `pixman.txt` |
| FreeType | Polices | FreeType License | `freetype.txt` |
| Fontconfig | Polices | MIT | `fontconfig.txt` |
| Expat | XML, pour Fontconfig | MIT | `expat.txt` |
| libpng | Images | libpng | `libpng.txt` |
| zlib | Compression | zlib | `zlib.txt` |
| bzip2 (Windows) | Compression | BSD | `bzip2.txt` |
| libffi | Appels de bibliothèques | MIT | `libffi.txt` |
| win-iconv (Windows) | Encodages | Domaine public | `win-iconv.txt` |
| libgcc (Windows) | Exécution | GPL 3 avec exception | `gpl-3.txt`, `gcc-exception.txt` |
| winpthreads (Windows) | Exécution | MIT et BSD | `winpthread.txt` |

- **cairo** est une bibliothèque séparée, non modifiée : vous pouvez la remplacer par votre propre version. Ses sources sont sur <https://cairographics.org/releases/>.
- **FreeType** : des parties de ce logiciel sont sous copyright © The FreeType Project (<https://freetype.org>). Tous droits réservés.
- **Méthodes de Pharo adaptées** : le paquet `EbiosRM-Correctifs` contient des méthodes de Pharo, Spec, Rubric et Roassal corrigées. Elles restent sous la licence MIT de ces projets.

## Contenus

- **La méthode EBIOS Risk Manager – Le guide**, version 1.5, septembre 2024, ANSSI, sous Licence Ouverte (Etalab, v1) : échelles, exemple de la société de biotechnologie, noms des étapes. L'ANSSI n'a ni approuvé ni évalué cette application.
- **Guide d'hygiène informatique**, version 2.0, septembre 2017, ANSSI, sous Licence Ouverte (Etalab, v1) : titres des 42 mesures.
- **Règlement (UE) 2024/2847**, annexe I, Journal officiel de l'Union européenne du 20.11.2024, © Union européenne, sous CC BY 4.0 : texte des exigences, avec des titres courts écrits pour ce projet. Seul le texte du Journal officiel fait foi.
- **MITRE ATT&CK® Enterprise**, version 20.2 : numéros, noms et tactiques des techniques, sans leurs descriptions. © 2026 The MITRE Corporation. This work is reproduced and distributed with the permission of The MITRE Corporation. Texte : `attack.txt`. Le lien entre tactiques et phases, et celui entre actions et techniques, sont de ce projet, pas de MITRE.
- **Base de connaissances fournie** : rédigée pour ce projet, sous licence MIT. Elle ne reprend pas les textes des fiches méthode de l'ANSSI.
