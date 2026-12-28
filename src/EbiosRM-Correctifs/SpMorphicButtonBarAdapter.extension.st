Extension { #name : 'SpMorphicButtonBarAdapter' }

{ #category : '*EbiosRM-Correctifs' }
SpMorphicButtonBarAdapter >> addModelTo: panelMorph [
	"As in Spec, but a button is wide enough for its label: the width of 100 pixels cut « Ne pas enregistrer » (J19, bugs-amont/013)."

	self model items do: [ :each |
		| morph |
		self model focusOrder add: each.
		morph := each build.
		morph
			width: (self ebiosRMLargeurDe: morph pour: each);
			hResizing: #rigid.
		panelMorph addMorph: morph ]
]

{ #category : '*EbiosRM-Correctifs' }
SpMorphicButtonBarAdapter >> ebiosRMLargeurDe: unMorph pour: unBouton [
	"100 pixels, as in Spec, or the width of the label and of a margin of one « M » on each side."

	| police libelle |
	libelle := unBouton label ifNil: [ '' ] ifNotNil: [ :l | l asString ].
	police := (unMorph respondsTo: #font)
		          ifTrue: [ unMorph font ifNil: [ StandardFonts buttonFont ] ]
		          ifFalse: [ StandardFonts buttonFont ].
	^ 100 max: (police widthOfString: libelle) + (2 * (police widthOfString: 'M')) + (unBouton icon ifNil: [ 0 ] ifNotNil: [ :i | i width + 4 ])
]
