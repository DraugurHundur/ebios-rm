"
I look for what is valid value by value, but not as a whole, in a study (J55): a path that reaches no feared event, a target level that raises the dangerousness, a map where a more severe risk is better accepted… The remark of the user on the operating modes (T58) showed that such an entry can go unseen; EbiosRMCoherenceMode does the same for one operating mode.

I refuse nothing: a study being entered is always incomplete, and some of these cases are choices. Each of my methods answers sentences for the user, without a bullet; the page of the activity shows them with its own check.

	(EbiosRMCoherenceEtude de: uneEtude) scenarios
"
Class {
	#name : 'EbiosRMCoherenceEtude',
	#superclass : 'Object',
	#instVars : [
		'etude'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMCoherenceEtude class >> de: uneEtude [

	^ self new setEtude: uneEtude
]

{ #category : 'checks' }
EbiosRMCoherenceEtude >> cadre [
	"Activity 1a: the operational cycle takes place inside the strategic one (guide v1.5, p. 6-7)."

	| strategique operationnel |
	strategique := etude cycleStrategique ifNil: [ ^ #(  ) ].
	operationnel := etude cycleOperationnel ifNil: [ ^ #(  ) ].
	operationnel <= strategique ifTrue: [ ^ #(  ) ].
	^ { ('Le cycle opérationnel (' , operationnel printString , ' mois) est plus long que le cycle stratégique (' , strategique printString , ' mois).') }
]

{ #category : 'checks' }
EbiosRMCoherenceEtude >> evenementsRedoutes [
	"Activity 1c: the feared events left out without a reason, or still used (J74)."

	| lignes |
	lignes := OrderedCollection new.
	(etude evenementsParValeurMetier reject: [ :e | e retenu ]) do: [ :e |
		e motifNonRetenu isEmpty ifTrue: [ lignes add: e reference , ' : non retenu, sans motif.' ].
		(etude liesA: e) ifNotEmpty: [ :lies |
			lignes add: e reference , ' : non retenu, mais encore lié à ' , (', ' join: (lies collect: [ :x | self designation: x ]))
				, '. Ces liens ne comptent plus.' ] ].
	^ lignes asArray
]

{ #category : 'private' }
EbiosRMCoherenceEtude >> designation: unObjet [
	"« SR1 / OV2 (2c) », « CA1 (3b) », « R4 (5a) »."

	(unObjet isKindOf: EbiosRMCouple) ifTrue: [ ^ unObjet designationCourte , ' (2c)' ].
	(unObjet isKindOf: EbiosRMCheminAttaque) ifTrue: [ ^ unObjet reference , ' (3b)' ].
	^ unObjet reference , ' (5a)'
]

{ #category : 'checks' }
EbiosRMCoherenceEtude >> scenarios [
	"Activity 3b: what does not go from a risk origin to a feared event."

	| lignes |
	lignes := OrderedCollection new.
	etude scenariosStrategiques do: [ :s |
		s chemins ifEmpty: [ lignes add: s reference , ' : aucun chemin d''attaque.' ].
		s chemins do: [ :c | self chemin: c dans: lignes ] ].
	etude scenariosStrategiques ifNotEmpty: [
		(etude couples select: [ :c | c retenu and: [ etude scenariosStrategiques noneSatisfy: [ :s | s couple == c ] ] ]) do: [ :c |
			lignes add: c designationCourte , ' : retenu en 2c, sans scénario stratégique.' ] ].
	^ lignes asArray
]

{ #category : 'private' }
EbiosRMCoherenceEtude >> chemin: unChemin dans: desLignes [

	| sansLien |
	unChemin evenements ifEmpty: [ ^ desLignes add: unChemin reference , ' : aucun événement.' ].
	sansLien := unChemin evenements select: [ :e | e partiePrenante isNil and: [ e evenementRedoute isNil ] ].
	sansLien ifNotEmpty: [
		desLignes add: unChemin reference , ' : sans partie prenante ni événement redouté : ' , (', ' join: (sansLien collect: [ :e | '« ' , (e libelle ifNil: [ '' ]) , ' »' ])) , '.' ].
	unChemin evenementsRedoutes do: [ :e |
		e retenu ifFalse: [ desLignes add: unChemin reference , ' : ' , e reference , ' n''est pas retenu en 1c ; il ne compte pas dans la gravité.' ] ].
	(unChemin evenementsRetenus isEmpty and: [ unChemin evenementsRedoutes notEmpty ]) ifTrue: [ ^ self ].
	unChemin evenementsRedoutes ifEmpty: [
		^ desLignes add: unChemin reference , ' : n''atteint aucun événement redouté ; il ne compte pas dans la gravité de son scénario.' ].
	unChemin evenements last evenementRedoute ifNil: [
		desLignes add: unChemin reference , ' : continue après son dernier événement redouté ; vérifiez l''ordre.' ]
]

{ #category : 'checks' }
EbiosRMCoherenceEtude >> mesuresEcosysteme [
	"Activity 3c: the critical stakeholders left aside, measures without effect on their path, targets that go the wrong way."

	| lignes sans |
	lignes := OrderedCollection new.
	sans := etude partiesPrenantes select: [ :p | p estCritique and: [ (etude mesuresDe: p) isEmpty ] ].
	sans ifNotEmpty: [ lignes add: 'Parties prenantes critiques sans mesure : ' , (self references: sans) , '.' ].
	etude mesuresEcosysteme do: [ :m |
		| ailleurs |
		m partiePrenante
			ifNil: [ lignes add: m reference , ' : sans partie prenante.' ]
			ifNotNil: [ :p |
				ailleurs := m chemins reject: [ :c | c partiesPrenantes identityIncludes: p ].
				ailleurs ifNotEmpty: [
					lignes add: m reference , ' : ' , (self references: ailleurs) , ' ne passe' , (ailleurs size > 1 ifTrue: [ 'nt' ] ifFalse: [ '' ]) , ' pas par ' , p reference , '.' ] ] ].
	etude partiesPrenantes do: [ :p | self cibles: p dans: lignes ].
	^ lignes asArray
]

{ #category : 'private' }
EbiosRMCoherenceEtude >> cibles: unePartie dans: desLignes [

	| contraires initiale residuelle |
	unePartie aDesCibles ifFalse: [ ^ self ].
	(etude mesuresDe: unePartie) ifEmpty: [ desLignes add: unePartie reference , ' : un niveau cible, mais aucune mesure pour l''atteindre.' ].
	contraires := etude criteresDangerosite select: [ :critere | self augmente: critere pour: unePartie ].
	contraires ifNotEmpty: [
		^ desLignes add: unePartie reference , ' : niveau cible qui augmente la dangerosité : ' , (', ' join: (contraires collect: [ :c |
				   c nom , ' ' , (unePartie niveauPour: c) valeur printString , ' → ' , (unePartie ciblePour: c) valeur printString ])) , '.' ].
	initiale := etude dangerositeDe: unePartie.
	residuelle := etude dangerositeResiduelleDe: unePartie.
	(initiale notNil and: [ residuelle notNil and: [ residuelle > initiale ] ]) ifTrue: [
		desLignes add: unePartie reference , ' : dangerosité résiduelle plus haute que l''initiale, forcée en 3a.' ]
]

{ #category : 'private' }
EbiosRMCoherenceEtude >> augmente: unCritere pour: unePartie [

	| cible initial |
	cible := (unePartie ciblePour: unCritere) ifNil: [ ^ false ].
	initial := (unePartie niveauPour: unCritere) ifNil: [ ^ false ].
	^ unCritere estExposition
		  ifTrue: [ cible valeur > initial valeur ]
		  ifFalse: [ cible valeur < initial valeur ]
]

{ #category : 'checks' }
EbiosRMCoherenceEtude >> actions [
	"Activity 4a: an action that follows one of a later phase of the attack sequence."

	| lignes phases |
	lignes := OrderedCollection new.
	phases := etude phasesAttaque.
	etude scenariosOperationnels do: [ :s |
		s actions do: [ :a |
			a predecesseurs do: [ :p |
				(a phase notNil and: [ p phase notNil and: [ (phases identityIndexOf: p phase) > (phases identityIndexOf: a phase) ] ]) ifTrue: [
					lignes add: s reference , ' : l''action ' , (s numeroDe: a) printString , ' (' , a phase libelle , ') suit l''action ' , (s numeroDe: p) printString , ' (' , p phase libelle , '), d''une phase plus avancée.' ] ] ] ].
	^ lignes asArray
]

{ #category : 'checks' }
EbiosRMCoherenceEtude >> grilles [
	"Activity 4b: thresholds that do not grow, a crossing where a more likely or easier action gives less."

	| lignes |
	lignes := OrderedCollection new.
	etude grillesCotation do: [ :g |
		| seuils |
		seuils := g niveaux collect: [ :n | n seuil ] thenSelect: [ :x | x notNil ].
		seuils overlappingPairsDo: [ :a :b | b > a ifFalse: [
				(lignes includes: (self texteSeuils: g)) ifFalse: [ lignes add: (self texteSeuils: g) ] ] ] ].
	self croisementContraire ifNotNil: [ :texte | lignes add: texte ].
	^ lignes asArray
]

{ #category : 'private' }
EbiosRMCoherenceEtude >> texteSeuils: uneGrille [

	^ 'Grille « ' , uneGrille nom , ' » : les seuils ne croissent pas d''un niveau au suivant.'
]

{ #category : 'private' }
EbiosRMCoherenceEtude >> croisementContraire [
	"The first pair of cells of the likelihood grid that goes the wrong way, in words, or nil."

	| pr diff valeur |
	pr := (etude grilleCotation: 'probabilite') ifNil: [ ^ nil ].
	diff := (etude grilleCotation: 'difficulte') ifNil: [ ^ nil ].
	valeur := [ :p :d | (etude vraisemblancePour: p difficulte: d) ifNotNil: [ :n | n valeur ] ].
	pr niveaux doWithIndex: [ :np :p |
		diff niveaux doWithIndex: [ :nd :d |
			| ici |
			ici := valeur value: p value: d.
			(p < pr niveaux size and: [ self est: (valeur value: p + 1 value: d) inferieurA: ici ]) ifTrue: [
				^ 'Croisement : ' , (pr niveau: p + 1) texte , ' × ' , nd texte , ' donne moins que ' , np texte , ' × ' , nd texte , '.' ].
			(d < diff niveaux size and: [ self est: ici inferieurA: (valeur value: p value: d + 1) ]) ifTrue: [
				^ 'Croisement : ' , np texte , ' × ' , nd texte , ' donne moins que ' , np texte , ' × ' , (diff niveau: d + 1) texte , ', plus difficile.' ] ] ].
	^ nil
]

{ #category : 'private' }
EbiosRMCoherenceEtude >> est: unNombre inferieurA: unAutre [

	^ unNombre notNil and: [ unAutre notNil and: [ unNombre < unAutre ] ]
]

{ #category : 'checks' }
EbiosRMCoherenceEtude >> strategies [
	"Activity 5b: a cell of the map better accepted than a less severe or less likely one. The first one is enough."

	| gravite vraisemblance rang |
	gravite := (etude echelleDe: 'gravite') ifNil: [ ^ #(  ) ].
	vraisemblance := (etude echelleDe: 'vraisemblance') ifNil: [ ^ #(  ) ].
	rang := [ :g :v | EbiosRMStrategie toutes indexOf: (etude strategieGravite: g vraisemblance: v) ].
	gravite niveaux doWithIndex: [ :g :ig |
		vraisemblance niveaux doWithIndex: [ :v :iv |
			| plusHautes |
			plusHautes := OrderedCollection new.
			ig < gravite niveaux size ifTrue: [ plusHautes add: (gravite niveaux at: ig + 1) -> v ].
			iv < vraisemblance niveaux size ifTrue: [ plusHautes add: g -> (vraisemblance niveaux at: iv + 1) ].
			plusHautes do: [ :case |
				(rang value: case key value: case value) < (rang value: g value: v) ifTrue: [
					^ { ('La case ' , case key texte , ' × ' , case value texte , ' est mieux acceptée que ' , g texte , ' × ' , v texte , ', moins grave ou moins vraisemblable.') } ] ] ] ].
	^ #(  )
]

{ #category : 'private' }
EbiosRMCoherenceEtude >> references: desObjets [

	^ ', ' join: (desObjets collect: [ :x | x reference ifNil: [ '?' ] ])
]

{ #category : 'checking' }
EbiosRMCoherenceEtude >> etapesDuPlan [
	"J77: what the steps of the treatment plan say that the plan or the residual risk does not. One line each."

	| lignes etapes citer derniere |
	lignes := OrderedCollection new.
	etapes := etude etapesDuPlan.
	etapes ifEmpty: [ ^ #(  ) ].
	citer := [ :debut :desObjets :fin | desObjets ifNotEmpty: [ lignes add: debut , (self references: desObjets) , fin ] ].
	etapes doWithIndex: [ :e :i | (i > 1 and: [ (etapes at: i - 1) mois = e mois ]) ifTrue: [ lignes add: 'Deux étapes à ' , e nom , '.' ] ].
	etapes do: [ :e |
		| baissent montent |
		baissent := etude risques select: [ :r | (self est: (e graviteDe: r) sous: (e graviteAvant: r)) or: [ self est: (e vraisemblanceDe: r) sous: (e vraisemblanceAvant: r) ] ].
		montent := etude risques select: [ :r | (self est: (e graviteAvant: r) sous: (e graviteDe: r)) or: [ self est: (e vraisemblanceAvant: r) sous: (e vraisemblanceDe: r) ] ].
		citer value: e nom , ', baisse sans mesure échue : ' value: (baissent select: [ :r | (e mesuresEchuesPour: r) isEmpty ]) value: '.'.
		citer value: e nom , ', plus haut qu''à l''étape précédente : ' value: montent value: '.' ].
	derniere := etapes last.
	citer
		value: derniere nom , ', déjà plus bas que le risque résiduel : '
		value: (etude risques select: [ :r | (self est: (derniere graviteDe: r) sous: r graviteResiduelle) or: [ self est: (derniere vraisemblanceDe: r) sous: r vraisemblanceResiduelle ] ])
		value: '.'.
	citer
		value: derniere nom , ', toutes les mesures échues, mais pas encore au niveau résiduel : '
		value: (etude risques select: [ :r |
				 r mesures notEmpty and: [
					 (derniere mesuresEchuesPour: r) size = r mesures size and: [
						 (self est: r graviteResiduelle sous: (derniere graviteDe: r)) or: [ self est: r vraisemblanceResiduelle sous: (derniere vraisemblanceDe: r) ] ] ] ])
		value: '.'.
	citer value: 'Mesures sans échéance, absentes des étapes : ' value: (etude mesuresHorsEtapes select: [ :m | m echeance isNil ]) value: '.'.
	citer value: 'Mesures datées, absentes des étapes tant que le début du plan n''est pas donné : ' value: (etude mesuresHorsEtapes reject: [ :m | m echeance isNil ]) value: '.'.
	^ lignes asArray
]

{ #category : 'private' }
EbiosRMCoherenceEtude >> est: unNiveau sous: unAutre [

	^ unNiveau notNil and: [ unAutre notNil and: [ unNiveau valeur < unAutre valeur ] ]
]

{ #category : 'initialization' }
EbiosRMCoherenceEtude >> setEtude: uneEtude [

	etude := uneEtude
]
