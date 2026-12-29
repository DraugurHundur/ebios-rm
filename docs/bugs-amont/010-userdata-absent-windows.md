# 010 – `FileLocator userData` ne se résout pas sous Windows ni macOS

- **Revue du 28/12/2026** : **Toujours pertinent.** Constaté le 28/12/2026 dans les mêmes trois images (Pharo 14 builds 803 et 830, Pharo 15 build 367), sous Linux : l'absence se voit sans Windows.
- **Pour reproduire** : [010/reproduire.st](010/reproduire.st).
- **État** : projet, rien n'a été envoyé. À l'utilisateur de décider.
- **Projet visé** : pharo-project/pharo (paquet FileSystem-Core, `PlatformResolver`).
- **Doublons** : recherche du 15/12/2026 (« FileLocator userData », « userData Windows », « userData WindowsResolver ») : aucun.
- **Constaté** : essai Windows W1 (J13), 15/12/2026. Le journal des erreurs, rangé dans `FileLocator userData / 'EbiosRM'`, ne s'écrivait jamais sous Windows. Lu dans l'image : l'origine `#userData` n'est définie que dans `UnixResolver`. Ni `WindowsResolver` ni `MacOSResolver` ne la définissent, et `PlatformResolver` non plus.
- **Contournement** : `EbiosRMJournalErreurs class>>dossierDonneesSelon:windows:` choisit le dossier lui-même : `%LOCALAPPDATA%`, sinon `%APPDATA%`, sinon `AppData\Local`, sous Windows ; `$XDG_DATA_HOME`, sinon `~/.local/share`, ailleurs. Il est couvert par `testDossierDesDonnees`, qui vérifie les deux systèmes.

## Texte proposé (en anglais)

**Title**: [FileSystem] `FileLocator userData` resolves to nil on Windows and macOS

Environment: found with Pharo 14 build 803 (5dfdbc739b) on Windows 10 22H2 x64. The method is also missing in Pharo 14 build 830 and Pharo 15 build 367.

`FileLocator class>>userData` refers to the origin `#userData`. It is implemented only in `UnixResolver>>userData` (`$XDG_DATA_HOME`, else `~/.local/share`). `WindowsResolver` and `MacOSResolver` do not define it, and neither does their superclass `PlatformResolver`. On those systems, `FileLocator userData resolve` answers nil. Any use of it then fails far from the cause, for instance `FileLocator userData / 'MyApp'` raises « receiver of "resolve:" is nil ».

Reproduce on Windows:

```smalltalk
FileLocator userData asFileReference
"Error: receiver of #resolve: is nil"
```

The missing method can be seen on any platform:

```smalltalk
{ UnixResolver. WindowsResolver. MacOSResolver } reject: [ :each | each canUnderstand: #userData ]
"{WindowsResolver. MacOSResolver}"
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
