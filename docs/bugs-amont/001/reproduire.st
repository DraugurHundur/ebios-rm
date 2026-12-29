"Large negative 64-bit integers are read back wrong. Run with the VM 10.3.x."
| bytes wrong |
wrong := 0.
#( -1152921504606846977 -4611686018427387905 ) do: [ :written |
	bytes := ByteArray new: 8.
	bytes signedLongLongAt: 1 put: written.
	Stdio stdout << 'written ' << written printString << ', read ' << (bytes signedLongLongAt: 1) printString; lf.
	(bytes signedLongLongAt: 1) = written ifFalse: [ wrong := wrong + 1 ] ].
Stdio stdout << (wrong = 0 ifTrue: [ 'OK' ] ifFalse: [ 'BUG' ]); lf
