"Run before opening the window (AVANT of outils/capturer.sh). Counts, at the HandMorph, every keyboard
event and every TextInputEvent, and how many é the text fields hold; writes it to /tmp/evt.txt each second.
The listener is kept in a global: HandMorph keeps its listeners in a WeakArray."
(Object << #CompteurEvt package: 'Essai') install.
(Smalltalk at: #CompteurEvt) compile: 'handleListenEvent: e
	| k |
	k := e isTextInputEvent
		ifTrue: [ ''text '' , e text ]
		ifFalse: [ e isKeyboard ifTrue: [ e type , '' '' , e keyValue printString ] ifFalse: [ nil ] ].
	k ifNotNil: [ (Smalltalk at: #Compte) at: k put: ((Smalltalk at: #Compte) at: k ifAbsent: [ 0 ]) + 1 ]'.
Smalltalk at: #Compte put: Dictionary new.
[ 2 seconds wait. Smalltalk at: #Ecouteur put: (Smalltalk at: #CompteurEvt) new. World activeHand addEventListener: (Smalltalk at: #Ecouteur). ] fork.
[ [ 1 second wait.
   '/tmp/evt.txt' asFileReference ensureDelete; writeStreamDo: [ :s |
     (Smalltalk at: #Compte) keysAndValuesDo: [ :k :v | s nextPutAll: k; nextPutAll: ' = '; print: v; lf ].
     s nextPutAll: World activeHand eventListeners printString; lf; nextPutAll: (Smalltalk at: #CompteurEvt) selectors printString; lf.
     (World allMorphs select: [ :m | m isKindOf: RubAbstractTextArea ]) do: [ :m | s nextPutAll: 'champ : '; print: (m text asString occurrencesOf: (Character value: 233)); lf ] ] ] repeat ] fork.
