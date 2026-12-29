"A class file that does not parse is left out of the load without a word. Expected: some notification."
| directory names told |
directory := FileSystem memory root / 'src'.
(directory / 'MyPackage') ensureCreateDirectory.
(directory / 'MyPackage' / 'package.st') writeStreamDo: [ :s | s nextPutAll: 'Package { #name : ''MyPackage'' }' ].
(directory / 'MyPackage' / 'Foo.class.st') writeStreamDo: [ :s |
	s nextPutAll: 'Class { #name : ''Foo'', #superclass : ''Object'', #package : ''MyPackage'' }

{ #category : ''test'' }
Foo >> bar [
	^ [ 1
]
' ].
told := false.
names := [ (TonelReader on: directory fileName: 'MyPackage') definitions collect: #printString ]
	         on: Exception
	         do: [ :e |
		         told := true.
		         Stdio stdout << 'signalled: ' << e class name << ' ' << e messageText asString; lf.
		         e isResumable ifTrue: [ e resume ] ifFalse: [ e return: #(  ) ] ].
Stdio stdout << 'definitions: ' << names printString << (told ifTrue: [ ' OK' ] ifFalse: [ ' BUG' ]); lf
