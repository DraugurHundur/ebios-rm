"Nested deferUpdatesWhile: presents the window twice. Expected: 1 presentation."
| class renderer |
(OSSDL2FormRenderer << #ZZCountingRenderer slots: { #count }; package: 'ZZ') install.
class := Smalltalk at: #ZZCountingRenderer.
class compile: 'count ^ count ifNil: [ 0 ]'.
class compile: 'useDeferredUpdates count := self count + 1'.
renderer := class basicNew.
renderer instVarNamed: #deferUpdates put: false.
renderer deferUpdatesWhile: [ renderer deferUpdatesWhile: [  ] ].
Stdio stdout << 'presentations: ' << renderer count printString << (renderer count = 1 ifTrue: [ ' OK' ] ifFalse: [ ' BUG' ]); lf
