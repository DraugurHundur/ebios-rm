"The #userData origin exists on Linux only. Can be checked on any platform. Expected: every resolver answers."
| missing |
missing := { UnixResolver. WindowsResolver. MacOSResolver } reject: [ :each | each canUnderstand: #userData ].
Stdio stdout << 'without userData: ' << missing printString << (missing isEmpty ifTrue: [ ' OK' ] ifFalse: [ ' BUG' ]); lf
