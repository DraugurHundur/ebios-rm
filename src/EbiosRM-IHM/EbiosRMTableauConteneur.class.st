"
I lay out the visible rows of an EbiosRMTableau.

My superclass supports rows of different heights, but computes the end of the scrolling as if they were all equal: the last row could stay out of reach. I compute it from the real heights.
"
Class {
	#name : 'EbiosRMTableauConteneur',
	#superclass : 'FTTableContainerRowNotHomogeneousMorph',
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'private' }
EbiosRMTableauConteneur >> calculateExactVisibleRows [
	"Number of rows to draw from the first visible one; the last one may be partial."

	| hauteur debut index disponible |
	self table hasDataSource ifFalse: [ ^ super calculateExactVisibleRows ].
	disponible := self hauteurDisponible.
	debut := self premiereLigneAffichee.
	index := debut.
	hauteur := 0.
	[ hauteur < disponible and: [ index <= self table numberOfRows ] ] whileTrue: [
		hauteur := hauteur + (self hauteurOccupee: index).
		index := index + 1 ].
	^ index - debut
]

{ #category : 'private' }
EbiosRMTableauConteneur >> calculateMinVisibleRows [
	"Number of rows entirely visible when the table is scrolled to its end: the scrollbar relies on it."

	self table hasDataSource ifFalse: [ ^ super calculateMinVisibleRows ].
	^ self table numberOfRows - self dernierePremiereLigne + 1
]

{ #category : 'private' }
EbiosRMTableauConteneur >> calculateStartIndexWhenShowing: visibleRows [

	| ancien debut |
	ancien := self table showIndex.
	debut := self premiereLigneAffichee.
	self table basicMoveShowIndexTo: debut.
	self table announceScrollChangedFrom: ancien to: debut.
	^ debut
]

{ #category : 'accessing' }
EbiosRMTableauConteneur >> dernierePremiereLigne [
	"Answer the first row to show so that the last one is entirely visible."

	^ self premiereLigneMontrant: self table numberOfRows
]

{ #category : 'private' }
EbiosRMTableauConteneur >> hauteurDisponible [

	^ self height - (self table isShowColumnHeaders
		   ifTrue: [ self table rowHeight rounded + self table intercellSpacing y ]
		   ifFalse: [ 0 ])
]

{ #category : 'private' }
EbiosRMTableauConteneur >> hauteurOccupee: rowIndex [

	^ (self table dataSource rowHeight: rowIndex) + self table intercellSpacing y
]

{ #category : 'testing' }
EbiosRMTableauConteneur >> isRowIndexExceding: rowIndex [

	^ rowIndex < self table showIndex or: [ (self premiereLigneMontrant: rowIndex) > (self table showIndex max: 1) ]
]

{ #category : 'accessing' }
EbiosRMTableauConteneur >> premiereLigneAffichee [
	"The list may have become shorter, or its rows smaller, since the last scroll."

	^ (self table showIndex min: self dernierePremiereLigne) max: 1
]

{ #category : 'accessing' }
EbiosRMTableauConteneur >> premiereLigneMontrant: rowIndex [
	"Answer the smallest first row such that rowIndex is entirely visible."

	| reste index |
	reste := self hauteurDisponible.
	index := rowIndex.
	[ index >= 1 and: [ (reste := reste - (self hauteurOccupee: index)) >= 0 ] ] whileTrue: [ index := index - 1 ].
	^ (index + 1 min: rowIndex) max: 1
]

{ #category : 'private' }
EbiosRMTableauConteneur >> calculateColumnWidths [
	"As my superclass when the columns fit. Else it gave the last ones no width at all: they could not be seen, and nothing told so (W3: « Vraisemblance globale » in a small window). Then all are reduced, the widest ones the most, so that each one stays in sight."

	| disponible souhaits planchers reste |
	disponible := self table width - self table verticalScrollBarWidth.
	souhaits := (self table columns collect: [ :each | each width ifNil: [ (each model isKindOf: EbiosRMColonne) ifTrue: [ each model largeurLibre ] ifFalse: [ self class largeurMinimaleLibre ] ] ]) asArray.
	(souhaits isEmpty or: [ disponible <= 0 or: [ souhaits sum <= disponible ] ]) ifTrue: [ ^ super calculateColumnWidths ].
	planchers := souhaits with: self table columns asArray collect: [ :souhait :colonne |
		             ((colonne model isKindOf: EbiosRMColonne) and: [ colonne model estInsecable ])
			             ifTrue: [ souhait ]
			             ifFalse: [ souhait min: self class largeurPlancher ] ].
	planchers sum >= disponible ifTrue: [ ^ souhaits collect: [ :each | (each * disponible / souhaits sum) floor ] ].
	reste := (disponible - planchers sum) / (souhaits sum - planchers sum).
	^ souhaits with: planchers collect: [ :souhait :plancher | (plancher + (souhait - plancher * reste)) floor ]
]

{ #category : 'updating' }
EbiosRMTableauConteneur >> updateHeaderRow [
	"A narrow column cuts its title: the balloon gives it whole (W6)."

	| colonnes |
	super updateHeaderRow.
	headerRow ifNil: [ ^ self ].
	colonnes := self table columns select: [ :each | each model isKindOf: EbiosRMColonne ].
	colonnes size = self table columns size ifFalse: [ ^ self ].
	headerRow submorphs withIndexDo: [ :entete :index |
		(colonnes at: index ifAbsent: [ nil ]) ifNotNil: [ :colonne |
			colonne model title ifNotEmpty: [ entete setBalloonText: colonne model aide ] ] ]
]

{ #category : 'accessing' }
EbiosRMTableauConteneur class >> largeurMinimaleLibre [
	"What a column without width gets at least when the table is too narrow."

	^ 100
]

{ #category : 'accessing' }
EbiosRMTableauConteneur class >> largeurPlancher [
	"The columns are not reduced below this width, as long as they all fit."

	^ 66
]
