# 021 – Changer l'icône de la fenêtre libère deux fois la même image : plantage possible

- **Revue du 28/12/2026** : **Toujours pertinent, à déposer en priorité.** Le 28/12/2026 : la machine virtuelle s'est arrêtée 1 fois sur 3 au build 803 de Pharo 14 et 1 fois sur 1 au build 367 de Pharo 15. Pas d'arrêt sur un seul essai au build 830, où le code est identique.
- **Pour reproduire** : [021/reproduire.st](021/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider. **À déposer de préférence bientôt** : la machine virtuelle s'arrête d'un coup.
- **Projet visé** : pharo-project/pharo (paquet OSWindow-SDL2). Code identique dans les branches `Pharo14` et `Pharo15` le 27/12/2026.
- **Doublons** : recherches « iconSurface », « SDL_FreeSurface » et « double free surface » dans les tickets le 27/12/2026 : 0 résultat.
- **Contournement** : méthode corrigée dans `EbiosRM-Correctifs`. Sans elle, l'application plantait dans `outils/essai-verrouillage.sh`.
- **Trouvé** : J55, en lisant le code. **Reproduit** le 27/12/2026 après W4, dans une image Pharo 14 neuve, sous Linux : un plantage sur deux essais avec 20 changements d'icône, aucun sur un essai sans.
- **Correction de cette fiche** : elle disait que l'application n'était pas touchée, car elle ne pose son icône qu'une fois. C'était faux : Pharo pose d'abord la sienne.

## Mécanisme

`OSSDL2BackendWindow>>icon:` garde la dernière image dans `iconSurface`. À partir du deuxième appel, il libère l'image qu'il vient de créer, puis la garde. Quand cet objet n'est plus utilisé, le ramasse-miettes la libère une seconde fois.

## Texte proposé (en anglais)

**Title**: OSSDL2BackendWindow>>icon: frees the new surface, which is freed again at finalization (VM crash)

Pharo 14 build 803 and Pharo 15 build 367, VM v12.0.8-beta, Linux x86_64. The code is also the same in Pharo 14 build 830. Package OSWindow-SDL2.

`OSSDL2BackendWindow>>#icon:` ends with:

```smalltalk
iconSurface ifNotNil: [ SDL2 freeSurface: surface ].
iconSurface := surface
```

From the second call on, the surface just created is freed explicitly. Its handle is not cleared, so `SDL_Surface class>>#finalizeResourceData:` frees it again when the object is garbage collected. This is a double free, and the VM may crash.

An application that sets its own icon is concerned: Pharo has already set its icon when it created the window.

To reproduce, in a fresh image. It does not crash each time (about 1 run out of 2 here), and it needs a real window:

```smalltalk
| window |
window := World worldState worldRenderer osWindow backendWindow.
20 timesRepeat: [ window icon: (Form extent: 32 @ 32 depth: 32) ].
10 timesRepeat: [ Smalltalk garbageCollect. (Delay forMilliseconds: 200) wait ].
```

```
Segmentation fault
  SDL_Surface class>freeSurface:
  SDL_Surface class>finalizeResourceData:
  FFIExternalResourceExecutor>finalize
```

Proposed fix: remove the explicit free, since the garbage collector already does it, and SDL keeps its own copy of the icon.

```smalltalk
sdl2Window icon: surface.
iconSurface := surface
```

We use this version in our application: the crash is gone.
