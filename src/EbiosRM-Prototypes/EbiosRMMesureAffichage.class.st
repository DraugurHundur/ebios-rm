"
I measure how long the table of EbiosRMEcranType takes to scroll, drawing included, on the current computer.

With the window opened: `EbiosRMMesureAffichage rapport`; with an EbiosRMEcranTableau, `EbiosRMMesureAffichage mesurerTableau` (outils/mesurer-tableau.sh, J21).
The same measure must be taken on Windows (W1, J13).
"
Class {
	#name : 'EbiosRMMesureAffichage',
	#superclass : 'Object',
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'measuring' }
EbiosRMMesureAffichage class >> durees [
	"Scroll by 5 rows, 50 times. Answer the durations in milliseconds. To be run in the UI process."

	| tableau |
	tableau := World allMorphs detect: [ :each | each isKindOf: EbiosRMTableauMorph ].
	^ (1 to: 250 by: 5) collect: [ :i |
		  [
		  tableau moveShowIndexTo: i.
		  World displayWorldSafely ] timeToRun asMilliSeconds ]
]

{ #category : 'measuring' }
EbiosRMMesureAffichage class >> rapport [

	| durees |
	durees := self durees sorted.
	^ 'fenêtre {1}, rendu x{2} : défilement médian {3} ms, maximum {4} ms' format: {
			  World extent.
			  OSWorldRenderer canvasScaleFactor.
			  (durees at: durees size // 2).
			  durees last }
]

{ #category : 'measuring' }
EbiosRMMesureAffichage class >> dureeDe: aBlock [
	"aBlock, then the drawing of the world, in milliseconds."

	^ [
	  aBlock value.
	  World displayWorldSafely ] timeToRun asMilliSeconds
]

{ #category : 'measuring' }
EbiosRMMesureAffichage class >> mesurerTableau [
	"With an EbiosRMEcranTableau opened (1 000 rows), measure, drawing included: scrolling by 5 rows, each key typed or erased in the search, a criterion, a sort. To be run in the UI process. Answer the report, one line per measure: median and maximum in milliseconds."

	| liste morph mot defilement frappe critere tri |
	morph := World allMorphs detect: [ :each | (each isKindOf: EbiosRMTableauMorph) and: [ each dataSource model owner isKindOf: EbiosRMListe ] ].
	liste := morph dataSource model owner.
	mot := 'fuite concurrent'.
	defilement := (1 to: 250 by: 5) collect: [ :i | self dureeDe: [ morph moveShowIndexTo: i ] ].
	frappe := ((1 to: mot size) , (mot size - 1 to: 0 by: -1)) collect: [ :n | self dureeDe: [ liste recherche text: (mot first: n) ] ].
	critere := #( '4' '3' '' ) collect: [ :texte | self dureeDe: [ (liste critereDe: liste colonnesVisibles last) choisirLibelle: texte ] ].
	tri := (1 to: 4) collect: [ :i | self dureeDe: [ morph dataSource sortByColumn: morph columns first ] ].
	^ String streamContents: [ :s |
		  s
			  nextPutAll: ('fenêtre {1}, rendu x{2}, {3} lignes' format: {
						   World extent.
						   OSWorldRenderer canvasScaleFactor.
						   liste elements size });
			  lf.
		  {
			  ('défilement de 5 lignes' -> defilement).
			  ('touche tapée ou effacée dans la recherche' -> frappe).
			  ('critère choisi' -> critere).
			  ('tri par une colonne' -> tri) } do: [ :paire |
			  | triees |
			  triees := paire value asSortedCollection asArray.
			  s
				  nextPutAll: ('{1} : médiane {2} ms, maximum {3} ms ({4} mesures)' format: {
							   paire key.
							   triees at: triees size + 1 // 2.
							   triees last.
							   triees size });
				  lf ] ]
]
