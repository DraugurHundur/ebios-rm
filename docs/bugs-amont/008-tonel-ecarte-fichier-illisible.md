# 008 – Tonel écarte sans rien dire un fichier qu'il ne sait pas lire

- **Revue du 28/12/2026** : **Rien à déposer.** Le 28/12/2026 : le fichier illisible est signalé au build 367 de Pharo 15, toujours passé sous silence aux builds 803 et 830 de Pharo 14.
- **Pour reproduire** : [008/reproduire.st](008/reproduire.st).
- **État** : **corrigé en amont (Pharo 15)** ; rien à envoyer. Le contournement de `outils/preparer.sh` reste utile tant que nous sommes en Pharo 14.
- **Projet visé** : pharo-project/pharo (paquet Tonel-Core, `TonelReader`). À vérifier avant envoi : le dépôt pharo-vcs/tonel reçoit-il encore les tickets ?
- **Doublons** : **corrigé en amont.** pharo-vcs/tonel PR 131 (« Signal a notification when the reader skips a file », `TonelFileSkipped`) et PR 133 (nom de la méthode illisible), fusionnées dans la branche `Pharo15` le 30/11/2026. Rien à envoyer, sauf une éventuelle demande de report vers Pharo 14.
- **Constaté** : J08, 15/12/2026. Une méthode mal refermée (un `]` manquant) dans `EbiosRMGrapheDisposition.class.st` : Metacello charge tout sans erreur, la classe manque à l'image, et l'erreur n'apparaît qu'à l'exécution (« undeclared variable EbiosRMGrapheDisposition »).
- **Contournement** : `outils/preparer.sh` vérifie, après chargement, que chaque fichier `.class.st` du dépôt a donné sa classe, et s'arrête sinon en nommant les classes absentes. Essayé dans les deux sens le 15/12/2026.

## Texte proposé (en anglais)

**Title**: [Tonel] `TonelReader>>loadDefinitions` silently drops a file that does not parse

Environment: Pharo 14 build 803 (5dfdbc739b), Linux x86_64.

`TonelReader>>loadDefinitions` parses each file with `parseTonelFile: file onError: [ nil ]` and then rejects the nil results ("discard errored"). When a class file has a syntax error the parser cannot recover from (for instance a method body with a missing `]`), the whole class is left out of the load. Metacello reports a successful load, and the first sign of the problem is an undeclared variable at run time, far from its cause. In a headless build (CI), nothing at all is reported.

Reproduce:

1. In a Tonel repository, remove the closing `]` of one method in `Foo.class.st`.
2. Load the package with Metacello or `(TonelReader on: aDirectory fileName: 'MyPackage') snapshot install`.
3. The load succeeds; `Smalltalk hasClassNamed: #Foo` answers false; no warning, no log.

`TonelReader>>parseTonelFile:` (the variant that adds the file name and passes the error) already exists, but `loadDefinitions` does not use it.

Proposed change: signal a resumable warning carrying the file name, so that interactive users see it, headless builds log it, and tools that want the old behaviour can resume it:

```smalltalk
loadDefinitions
	| definitionOrders newDefinitions tagNames |
	definitionOrders := self class definitionOrders.

	newDefinitions := ((((self packageDirectory entries
		select: [ :file | self canBeLoaded: file ])
		collect: [ :file |
			self parseTonelFile: file onError: [ :error |
				TonelFileSkipped new
					file: file;
					error: error;
					signal.
				nil ] ]) flattened)
		reject: [ :file | file isNil "discard errored" ])
		sort: [ :a :b | (definitionOrders at: a class) < (definitionOrders at: b class) ].
	...
```

with `TonelFileSkipped` a subclass of `Warning` whose `messageText` is `'Tonel file skipped: ' , file basename , ': ' , error messageText`.

Test (to be adapted to the test fixtures of Tonel):

```smalltalk
testUnparsableFileIsReported
	| directory reader warned |
	directory := FileSystem memory root / 'src'.
	(directory / 'MyPackage') ensureCreateDirectory.
	(directory / 'MyPackage' / 'package.st') writeStreamDo: [ :s | s nextPutAll: 'Package { #name : ''MyPackage'' }' ].
	(directory / 'MyPackage' / 'Foo.class.st') writeStreamDo: [ :s |
		s nextPutAll: 'Class { #name : ''Foo'', #superclass : ''Object'', #package : ''MyPackage'' }
Foo >> bar [
	^ [ 1
]
' ].
	reader := TonelReader on: directory fileName: 'MyPackage'.
	warned := false.
	[ reader definitions ] on: TonelFileSkipped do: [ :w | warned := true. w resume ].
	self assert: warned
```
