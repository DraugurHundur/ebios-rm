# 010 – `FileLocator userData` ne se résout pas sous Windows ni macOS

- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo (paquet FileSystem-Core, `PlatformResolver`).
- **Doublons** : recherche du 15/12/2026 (« FileLocator userData », « userData Windows », « userData WindowsResolver ») : aucun.
- **Constaté** : essai Windows W1 (J13), 15/12/2026. Le journal des erreurs, rangé dans `FileLocator userData / 'EbiosRM'`, ne s'écrivait jamais sous Windows. Lu dans l'image : l'origine `#userData` n'est définie que dans `UnixResolver`. Ni `WindowsResolver` ni `MacOSResolver` ne la définissent, et `PlatformResolver` non plus.
- **Contournement** : `EbiosRMJournalErreurs class>>dossierDonneesSelon:windows:` choisit le dossier lui-même : `%LOCALAPPDATA%`, sinon `%APPDATA%`, sinon `AppData\Local`, sous Windows ; `$XDG_DATA_HOME`, sinon `~/.local/share`, ailleurs. Il est couvert par `testDossierDesDonnees`, qui vérifie les deux systèmes.

## Texte proposé (en anglais)

**Title**: [FileSystem] `FileLocator userData` resolves to nil on Windows and macOS

Environment: Pharo 14 build 803 (5dfdbc739b), Windows 10 22H2 x64; read in the image on Linux.

`FileLocator class>>userData` refers to the origin `#userData`. It is implemented only in `UnixResolver>>userData` (`$XDG_DATA_HOME`, else `~/.local/share`). `WindowsResolver` and `MacOSResolver` do not define it, and neither does their superclass `PlatformResolver`. On those systems, `FileLocator userData resolve` answers nil. Any use of it then fails far from the cause, for instance `FileLocator userData / 'MyApp'` raises « receiver of "resolve:" is nil ».

Reproduce on Windows:

```smalltalk
FileLocator userData asFileReference
"Error: receiver of #resolve: is nil"
```

Proposed change: define the origin on the two other platforms, following their conventions:

```smalltalk
WindowsResolver >> userData
	<origin>
	^ self directoryFromEnvVariableNamed: 'LOCALAPPDATA' or: [ self home / 'AppData' / 'Local' ]

MacOSResolver >> userData
	<origin>
	^ self userApplicationSupport
```

Test (in `PlatformResolverTest` or similar):

```smalltalk
testUserDataIsResolvedOnEveryPlatform
	self assert: FileLocator userData resolve notNil
```

The same check would be worth making for every origin declared on `FileLocator class` (`desktop`, `documents`, `downloads`, `preferences`, `userData`…), on each of the three resolvers.
