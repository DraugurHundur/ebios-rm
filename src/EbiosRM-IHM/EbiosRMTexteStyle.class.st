"
I set the bullets and numbers of the lists in the preview of a formatted text, level after level: `•`, `◦`, `▪` and `1.`, `a.`, `i.`. The HTML export uses the same ones (EbiosRMTexteHtml class>>#feuilleDeStyle); Microdown's own styler uses others (`-`, `A)`).
"
Class {
	#name : 'EbiosRMTexteStyle',
	#superclass : 'MicTextStyler',
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'composing' }
EbiosRMTexteStyle >> bulletForLevel: level [

	^ ('•◦▪' at: level - 1 \\ 3 + 1) asString asText
]

{ #category : 'composing' }
EbiosRMTexteStyle >> counterFor: counter atLevel: level [

	| kind |
	kind := level - 1 \\ 3.
	kind = 0 ifTrue: [ ^ (counter printString , '.') asText ].
	kind = 1 ifTrue: [ ^ ((Character value: $a asInteger + counter - 1) asString , '.') asText ].
	^ (counter printStringRoman asLowercase , '.') asText
]
