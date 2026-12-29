# 001 – VM 10.3.13 : entiers négatifs de 64 bits relus faux

- **Revue du 28/12/2026** : **Toujours pertinent.** Le correctif n'est toujours pas dans `pharo-10` (dernière version : v10.3.13). Reproduit le 28/12/2026 avec cette machine virtuelle, sur les builds 803 et 830 de Pharo 14.
- **Pour reproduire** : [001/reproduire.st](001/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo-vm, branche `pharo-10`
- **Nature** : correctif existant (PR 1066, fusionnée dans `pharo-12`), absent de `pharo-10`. Demande de report.
- **Doublons** : recherche du 15/12/2026 dans pharo-project/pharo-vm, aucune demande de report de la PR 1066. Correctif voisin trouvé : PR 1122 (« Signed 64-bit JIT reads corrupt values outside the SmallInteger range »), fusionnée dans `pharo-12` le 01/12/2026. À citer dans la demande.
- **Effet pour nous** : aucun, nous utilisons la 12.0.8-beta.

## Texte proposé (en anglais)

**Title**: [P10] Backport #1066: wrong values when reading large negative 64-bit integers

VM v10.3.13 (b3d41c1), Linux x86_64, silently answers wrong values when reading some negative signed 64-bit integers from a `ByteArray` or an `ExternalAddress`. This is pharo-project/pharo#9931, fixed by #1066 in `pharo-12`. The fix is not in `pharo-10`.

```smalltalk
| bytes |
bytes := ByteArray new: 8.
bytes signedLongLongAt: 1 put: -4611686018427387905.
bytes signedLongLongAt: 1 "-13835058055282163711"
```

| Written | Read with v10.3.13 | Read with v12.0.8-beta |
| --- | --- | --- |
| -1152921504606846977 | 1152921504606846975 | -1152921504606846977 |
| -4611686018427387905 | -13835058055282163711 | -4611686018427387905 |

The first value is read correctly the first two times, then wrongly (998 reads out of 1000 in a loop), probably once the method is compiled by the JIT. The second one is always wrong.

The stored bytes are correct; only the read is wrong. Reproduced with Pharo 13 (build 755) and Pharo 14 (builds 786, 803 and 830). With Pharo 14, `FFITypesTest>>testSignedLongLong` fails on this VM.

Merge commit 1d88ed5f97 cherry-picks onto `pharo-10` (b3d41c1ad) without conflict, and brings its own tests:

    git cherry-pick -m 1 1d88ed5f97

I have not built a VM from that cherry-pick nor run the VMMaker tests on it.
