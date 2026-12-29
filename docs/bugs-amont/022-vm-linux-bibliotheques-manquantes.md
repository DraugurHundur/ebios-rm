# 022 – Nouvelle machine virtuelle Linux : deux bibliothèques nécessaires ne sont pas livrées

- **Revue du 28/12/2026** : **Toujours pertinent**, mais en commentaire du ticket n° 1260 (voir plus bas). Point 1 reproduit de nouveau le 28/12/2026 ; pas de machine virtuelle plus récente à cette date. Le point 2 (Expat) n'a pas été rejoué.
- **Pour reproduire** : la commande est dans le texte proposé.
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo-vm, branche `pharo-12`, après la fusion de la demande n° 1244 (22/12/2026).
- **Doublons** : le 24/12/2026, recherches « libpcre » (0 résultat) et « fontconfig expat » (0), et titres des 15 tickets ouverts depuis le 15/12.
- **Depuis** : le ticket n° 1260, ouvert le 26/12/2026 par une autre personne, signale le point 1 (`libpcre.so.3`). Relevé le 28/12/2026 : à déposer plutôt **en commentaire de ce ticket**, pour ajouter Expat (point 2), l'essai sous Debian 13 avec la machine virtuelle déjà construite, et la correction proposée.
- **Contournement** : aucun nécessaire, l'application reste sur la v12.0.8-beta, qui n'a pas ce défaut.
- **Trouvé** : préparation de J59, en cherchant si les bibliothèques en retard étaient déjà mises à jour. **Reproduit** dans une image Pharo 14 neuve, sous Debian 13.
- **À signaler vite** : la version corrigée n'est pas encore publiée ; le défaut peut être évité avant.

## Ce que j'ai vérifié

| Essai (image neuve, sans notre code) | v12.0.8-beta | v12.0.8-beta+58.bba6d0ed7 |
| --- | --- | --- |
| Lancer l'image, Debian 13 | Normal | `SymbolNotFoundError` sur `git_libgit2_init` au démarrage |
| Même essai avec `libpcre.so.3` fournie à part | – | Normal |
| Dessiner avec cairo, Expat du système masqué | Normal | `SymbolNotFoundError` sur `cairo_image_surface_create` |

Avec `libpcre.so.3` fournie à part, nos 557 tests réussissent sur cette nouvelle machine virtuelle.

L'absence d'Expat est simulée : presque tous les Linux de bureau l'ont. Elle touche surtout les conteneurs réduits.

## Texte proposé (en anglais)

**Title**: Linux x86_64 bundle no longer self-contained: libgit2 needs libpcre.so.3, fontconfig needs libexpat.so.1

Thanks for #1244, the dependency update is very welcome. Two of the new Linux libraries depend on libraries that are not in the bundle.

**Environment**: `PharoVM-v12.0.8-beta+58.bba6d0ed7-Linux-x86_64-bin.zip`, fresh Pharo 14 image (build 803), Debian 13 x86_64. The released v12.0.8-beta is not affected.

**1. libgit2 needs PCRE 1**

```
$ ./pharo --headless Pharo.image eval "3+4"
SymbolNotFoundError: Could not find symbol named: #git_libgit2_init searching in module: '.../lib/libgit2.so.1.9'
...
LGitLibrary class>>startUp:
```

The symbol is there; the library cannot be loaded:

```
$ ldd lib/libgit2.so.1.9 | grep "not found"
	libpcre.so.3 => not found
```

Debian 13 no longer packages PCRE 1 (`libpcre3`), so users cannot simply install it. With `libpcre.so.3` taken from an older Debian package and put in `LD_LIBRARY_PATH`, the image starts normally.

Probable cause: when `REGEX_BACKEND` is not set and PCRE is found on the build machine, libgit2 links to it (`cmake/SelectRegex.cmake`).

Proposed fix: build libgit2 with `-DREGEX_BACKEND=builtin`, which uses the PCRE copy included in libgit2. I have not rebuilt the library myself.

**2. fontconfig needs Expat**

`lib/libfontconfig.so.1` needs `libexpat.so.1`. The archive `fontconfig-2.13.1.zip` contained it; `fontconfig-2.18.4-20261215.zip` does not. On a system without Expat, such as a minimal container, fontconfig cannot be loaded, nor can cairo, which depends on it:

```
SymbolNotFoundError: Could not find symbol named: #cairo_image_surface_create searching in module: '.../lib/libcairo.so.2'
```

I reproduced this by hiding the system `libexpat.so.1`. The released v12.0.8-beta works in the same conditions.

Proposed fix: ship Expat again on Linux, as the Windows bundle does.

**Possible check for the CI**: list what the bundled libraries need and the bundle does not provide, then compare with a short list of accepted system libraries.

```bash
cd lib
for f in *.so*; do
  [ -L "$f" ] && continue
  readelf -d "$f" | sed -n 's/.*NEEDED.*\[\(.*\)\]/\1/p' | while read -r n; do
    [ -e "$n" ] || echo "$n <- $f"
  done
done | sort
```

Today it also lists `liblzma.so.5` (needed by libarchive) and `libuuid.so.1`, besides the C library.

## Commentaire proposé pour le ticket n° 1260 (en anglais)

I can confirm this on Debian 13 with the binary published on files.pharo.org (`PharoVM-v12.0.8-beta+58.bba6d0ed7-Linux-x86_64-bin.zip`): Pharo 14 and Pharo 15 images fail at startup with the same error. So the published Linux builds are affected too. Debian 13 no longer packages PCRE 1, so installing `libpcre3` is not an option there.

A possible fix is to build libgit2 with `-DREGEX_BACKEND=builtin`, which uses the PCRE copy included in libgit2. I have not rebuilt the library myself.

The same build has a second missing library: `lib/libfontconfig.so.1` needs `libexpat.so.1`, which `fontconfig-2.13.1.zip` contained and `fontconfig-2.18.4-20261215.zip` does not. On a system without Expat, such as a minimal container, cairo cannot be loaded:

```
SymbolNotFoundError: Could not find symbol named: #cairo_image_surface_create searching in module: '.../lib/libcairo.so.2'
```

I reproduced this second point by hiding the system `libexpat.so.1`.
