"
I am an attack graph: the elementary actions of an operational scenario, linked in the order in which the attacker chains them, from the risk source to the targeted objective. I never hold a cycle. I do not draw: see EbiosRMGrapheDisposition and EbiosRMGrapheDessin.

	graphe := EbiosRMGrapheAttaque titre: 'Vol de données R&D'.
	a := graphe ajouter: (EbiosRMNoeudAttaque action: 'Reconnaissance externe' phase: 1).
	b := graphe ajouter: (EbiosRMNoeudAttaque action: 'Intrusion par hameçonnage' phase: 2).
	graphe relier: a a: b.

#cumuler computes the cumulated indices of fiche méthode 8.

The operating modes are found from the links to the objective (#modesOperatoires), unless they are given with #mode:noeuds:, in their order (J43: those entered in an operational scenario).

#chemin: is a way to bring out, that of least effort; its links are drawn thick (J46). #montrerMode:liensManquants: brings out one operating mode in the same way, the other nodes in grey, and the links that it misses in dashed orange.
"
Class {
	#name : 'EbiosRMGrapheAttaque',
	#superclass : 'Object',
	#instVars : [
		'titre',
		'phases',
		'noeuds',
		'arcs',
		'nomModes',
		'modesDonnes',
		'sansCumul',
		'chemin',
		'legendeChemin',
		'liensManquants'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'accessing' }
EbiosRMGrapheAttaque class >> phasesParDefaut [
	"The attack sequence of the guide (atelier 4)."

	^ #( 'Connaître' 'Rentrer' 'Trouver' 'Exploiter' )
]

{ #category : 'instance creation' }
EbiosRMGrapheAttaque class >> titre: aString [

	^ self titre: aString phases: self phasesParDefaut
]

{ #category : 'instance creation' }
EbiosRMGrapheAttaque class >> titre: aString phases: desLibelles [

	^ self new
		  setTitre: aString phases: desLibelles;
		  yourself
]

{ #category : 'adding' }
EbiosRMGrapheAttaque >> ajouter: unNoeud [
	"Answer unNoeud. The objective goes to the last phase."

	(noeuds identityIncludes: unNoeud) ifTrue: [ EbiosRMGrapheInvalide signal: unNoeud libelle , ' est déjà dans le graphe.' ].
	unNoeud estObjectif ifTrue: [ unNoeud phase: phases size ].
	(unNoeud phase isInteger and: [ unNoeud phase between: 1 and: phases size ]) ifFalse: [
		EbiosRMGrapheInvalide signal: unNoeud libelle asString , ' : phase inconnue.' ].
	noeuds add: unNoeud.
	^ unNoeud
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> arcs [
	"Answer the links, as Associations from a node to its successor."

	^ arcs
]

{ #category : 'computing' }
EbiosRMGrapheAttaque >> combiner: desValeurs par: unOperateur pourDifficulte: aBoolean [
	"How the cumulated indices of the predecessors combine. With #ou, the attacker takes the easiest way: the highest probability, the lowest difficulty. With #et, he needs all of them: the lowest probability, the highest difficulty (convention of the tool, fiche 8 only covers #ou)."

	| plusFacile |
	(desValeurs isEmpty or: [ desValeurs includes: nil ]) ifTrue: [ ^ nil ].
	plusFacile := unOperateur = #ou.
	aBoolean ifTrue: [ plusFacile := plusFacile not ].
	^ plusFacile
		  ifTrue: [ desValeurs max ]
		  ifFalse: [ desValeurs min ]
]

{ #category : 'computing' }
EbiosRMGrapheAttaque >> cumuler [
	"Compute the cumulated probability and difficulty of each node, from the sources to the objective (fiche méthode 8):
	probability = Min (own, Max (cumulated of the predecessors)); difficulty = Max (own, Min (cumulated of the predecessors)).
	A node without its own rating takes the combination of its predecessors; a missing rating makes the result unknown (nil)."

	sansCumul = true ifTrue: [ ^ self ].
	self ordreTopologique do: [ :noeud |
		| cumuls |
		cumuls := self cumulsDe: noeud apres: ((self predecesseursDe: noeud) collect: [ :p | { p probabiliteCumulee. p difficulteCumulee } ]).
		noeud
			probabiliteCumulee: cumuls first;
			difficulteCumulee: cumuls second ]
]

{ #category : 'private' }
EbiosRMGrapheAttaque >> cumulsDe: unNoeud apres: desPaires [
	"The cumulated probability and difficulty of unNoeud; desPaires: those of its predecessors."

	| p d |
	desPaires ifEmpty: [ ^ { unNoeud probabilite. unNoeud difficulte } ].
	p := self combiner: (desPaires collect: [ :each | each first ]) par: unNoeud operateur pourDifficulte: false.
	d := self combiner: (desPaires collect: [ :each | each second ]) par: unNoeud operateur pourDifficulte: true.
	unNoeud probabilite ifNotNil: [ :propre | p := p ifNotNil: [ p min: propre ] ].
	unNoeud difficulte ifNotNil: [ :propre | d := d ifNotNil: [ d max: propre ] ].
	^ { p. d }
]

{ #category : 'computing' }
EbiosRMGrapheAttaque >> cumulsDuMode: unNumero [
	"The cumulated probability and difficulty of an operating mode at the objective, passing only through its own nodes, as its likelihood is computed (EbiosRMCalculVraisemblance): the indices of its last action may come from another mode (W3). nil when they are not known, or when the mode does not reach the objective."

	| dans cumuls finales |
	sansCumul = true ifTrue: [ ^ nil ].
	dans := modesDonnes
		        ifNil: [ self ancetresDe: (self modesOperatoires at: unNumero) ]
		        ifNotNil: [ (modesDonnes at: unNumero) value ].
	cumuls := IdentityDictionary new.
	self ordreTopologique do: [ :noeud |
		(dans identityIncludes: noeud) ifTrue: [
			cumuls at: noeud put: (self cumulsDe: noeud apres: (((self predecesseursDe: noeud) select: [ :p | cumuls includesKey: p ]) collect: [ :p | cumuls at: p ])) ] ].
	finales := (arcs select: [ :arc | arc value estObjectif and: [ cumuls includesKey: arc key ] ]) collect: [ :arc | cumuls at: arc key ].
	finales := finales asArray.
	modesDonnes ifNil: [ finales := { (cumuls at: (self modesOperatoires at: unNumero)) } ].
	finales ifEmpty: [ ^ nil ].
	^ {
		  (self combiner: (finales collect: [ :each | each first ]) par: #ou pourDifficulte: false).
		  (self combiner: (finales collect: [ :each | each second ]) par: #ou pourDifficulte: true) }
]

{ #category : 'testing' }
EbiosRMGrapheAttaque >> mene: unNoeud a: unAutre [
	"Answer whether a path leads from unNoeud to unAutre."

	| vus aVoir |
	vus := IdentitySet new.
	aVoir := OrderedCollection with: unNoeud.
	[ aVoir isEmpty ] whileFalse: [
		| courant |
		courant := aVoir removeFirst.
		courant == unAutre ifTrue: [ ^ true ].
		(vus includes: courant) ifFalse: [
			vus add: courant.
			aVoir addAll: (self successeursDe: courant) ] ].
	^ false
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> ancetresDe: unNoeud [
	"unNoeud and all the nodes from which a path leads to it."

	| vus aVoir |
	vus := IdentitySet new.
	aVoir := OrderedCollection with: unNoeud.
	[ aVoir isEmpty ] whileFalse: [
		| courant |
		courant := aVoir removeFirst.
		(vus includes: courant) ifFalse: [
			vus add: courant.
			aVoir addAll: (self predecesseursDe: courant) ] ].
	^ vus
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> modesDe: unArc [
	"The numbers of the operating modes that use unArc, an Association from a node to its successor."

	| modes |
	modesDonnes ifNotNil: [
		^ (1 to: modesDonnes size) select: [ :m |
			  | dans |
			  dans := (modesDonnes at: m) value.
			  (unArc key estSource or: [ dans identityIncludes: unArc key ])
				  and: [ unArc value estObjectif or: [ dans identityIncludes: unArc value ] ] ] ].
	modes := self modesOperatoires.
	^ (1 to: modes size) select: [ :m |
		  | dernier |
		  dernier := modes at: m.
		  unArc value estObjectif
			  ifTrue: [ unArc key == dernier ]
			  ifFalse: [ (self ancetresDe: dernier) includes: unArc value ] ]
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> modesOperatoires [
	"Each operating mode ends with one of the actions that lead to the targeted objective, as in the examples of fiche méthode 8; it holds all the actions that lead to this last one. Answer these last actions, numbered in the order of their links to the objective."

	modesDonnes ifNotNil: [
		^ modesDonnes collect: [ :paire |
			  (self ordreTopologique select: [ :n | paire value identityIncludes: n ]) ifEmpty: [ nil ] ifNotEmpty: [ :desNoeuds | desNoeuds last ] ] ].
	^ ((arcs select: [ :each | each value estObjectif ]) collect: #key) asArray
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> libelleMode: unNumero [
	"The text of the legend after the number: the name of a mode given, else « jusqu'à « its last action » »."

	modesDonnes ifNotNil: [ ^ (modesDonnes at: unNumero) key ].
	^ 'jusqu''à « ' , ((self modesOperatoires at: unNumero) ifNil: [ '' ] ifNotNil: [ :n | n libelle ]) , ' »'
]

{ #category : 'adding' }
EbiosRMGrapheAttaque >> mode: unNom noeuds: desNoeuds [
	"Give an operating mode: its name and the nodes it goes through; the first one given is numbered 1. Once a mode is given, the modes are no longer found from the links."

	modesDonnes ifNil: [ modesDonnes := OrderedCollection new ].
	modesDonnes add: unNom -> desNoeuds asArray
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> noeuds [

	^ noeuds
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> ordreTopologique [
	"Each node after all its predecessors; otherwise in the order in which the nodes were added."

	| restants entrants ordre |
	entrants := IdentityDictionary new.
	noeuds do: [ :each | entrants at: each put: (self predecesseursDe: each) size ].
	restants := noeuds copy.
	ordre := OrderedCollection new.
	[ restants isEmpty ] whileFalse: [
		| pret |
		pret := restants detect: [ :each | (entrants at: each) = 0 ].
		restants remove: pret.
		ordre add: pret.
		(self successeursDe: pret) do: [ :each | entrants at: each put: (entrants at: each) - 1 ] ].
	^ ordre
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> phases [

	^ phases
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> predecesseursDe: unNoeud [

	^ (arcs select: [ :each | each value == unNoeud ]) collect: #key
]

{ #category : 'adding' }
EbiosRMGrapheAttaque >> relier: unNoeud a: unAutre [
	"Add the link from unNoeud to its successor unAutre."

	((noeuds identityIncludes: unNoeud) and: [ noeuds identityIncludes: unAutre ]) ifFalse: [
		EbiosRMGrapheInvalide signal: 'Les deux actions doivent appartenir au graphe.' ].
	unNoeud == unAutre ifTrue: [ EbiosRMGrapheInvalide signal: unNoeud libelle , ' ne peut pas se suivre lui-même.' ].
	(arcs anySatisfy: [ :each | each key == unNoeud and: [ each value == unAutre ] ]) ifTrue: [ ^ self ].
	(self mene: unAutre a: unNoeud) ifTrue: [
		EbiosRMGrapheInvalide signal: 'Ce lien fermerait une boucle : ' , unAutre libelle , ' mène déjà à ' , unNoeud libelle , '.' ].
	arcs add: unNoeud -> unAutre
]

{ #category : 'initialization' }
EbiosRMGrapheAttaque >> setTitre: aString phases: desLibelles [

	titre := aString.
	phases := desLibelles asArray.
	noeuds := OrderedCollection new.
	arcs := OrderedCollection new
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> successeursDe: unNoeud [

	^ (arcs select: [ :each | each key == unNoeud ]) collect: #value
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> titre [

	^ titre
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> nomModes [
	"Answer how the legend names the ways from the source to the objective: « Mode opératoire » for an operational scenario, « Chemin d'attaque » for a strategic one (J38)."

	^ nomModes ifNil: [ 'Mode opératoire' ]
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> nomModes: aString [

	nomModes := aString
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> chemin [
	"Answer the nodes of the way to bring out, empty by default."

	^ chemin ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> chemin: desNoeuds [

	chemin := desNoeuds asArray
]

{ #category : 'computing' }
EbiosRMGrapheAttaque >> sansCumul [
	"Never cumulate: a rating is missing, the graph must not show a result that is not known (J46)."

	sansCumul := true
]

{ #category : 'testing' }
EbiosRMGrapheAttaque >> surLeChemin: unArc [

	^ (self chemin identityIncludes: unArc key) and: [ self chemin identityIncludes: unArc value ]
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> legendeChemin [
	"What the thick links are."

	^ legendeChemin ifNil: [ 'Traits épais : le chemin de moindre effort' ]
]

{ #category : 'testing' }
EbiosRMGrapheAttaque >> manque: unArc [
	"Whether the operating mode shown should go through unArc, but does not."

	^ self liensManquants anySatisfy: [ :paire | paire key == unArc key and: [ paire value == unArc value ] ]
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> liensManquants [

	^ liensManquants ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMGrapheAttaque >> montrerMode: desNoeuds liensManquants: desArcs [
	"Bring out the way through desNoeuds; desArcs: associations between two of my nodes, a link of mine that this way misses."

	| dedans |
	dedans := desNoeuds asArray.
	chemin := dedans , (noeuds select: [ :n | n estObjectif ]) asArray.
	legendeChemin := 'Traits épais : le mode opératoire choisi'.
	liensManquants := desArcs asArray.
	noeuds do: [ :n | n estompe: (chemin identityIncludes: n) not ]
]

{ #category : 'comparing' }
EbiosRMGrapheAttaque >> empreinte [
	"Answer all that a drawing of me shows, as a flat Array: two graphs with equal prints give the same drawing (EbiosRMGraphePresenter, J56). Through my variables and those of my nodes, so that a new one counts too; the cumulated indices are left out, they are computed for the drawing."

	| rangs |
	rangs := IdentityDictionary new.
	noeuds doWithIndex: [ :n :i | rangs at: n put: i ].
	^ Array streamContents: [ :flux |
		  self class allInstVarNames do: [ :nom | self decrire: (self instVarNamed: nom) rangs: rangs sur: flux ].
		  noeuds do: [ :n |
			  (n class allInstVarNames reject: [ :nom | nom endsWith: 'Cumulee' ]) do: [ :nom | self decrire: (n instVarNamed: nom) rangs: rangs sur: flux ] ] ]
]

{ #category : 'private' }
EbiosRMGrapheAttaque >> decrire: uneValeur rangs: desRangs sur: unFlux [

	desRangs at: uneValeur ifPresent: [ :rang | ^ unFlux nextPut: #noeud; nextPut: rang ].
	(uneValeur isKindOf: Association) ifTrue: [
		self decrire: uneValeur key rangs: desRangs sur: unFlux.
		^ self decrire: uneValeur value rangs: desRangs sur: unFlux ].
	(uneValeur isCollection and: [ uneValeur isString not ]) ifTrue: [
		unFlux nextPut: #liste; nextPut: uneValeur size.
		^ uneValeur do: [ :x | self decrire: x rangs: desRangs sur: unFlux ] ].
	unFlux nextPut: uneValeur
]
