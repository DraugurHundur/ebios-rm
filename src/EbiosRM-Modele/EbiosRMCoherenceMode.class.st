"
I check that an operating mode (EbiosRMModeOperatoire) of an operational scenario is a real way to the targeted objective through the links of the scenario:

- before each action, one of those that lead to it is in the mode, all of them with ET (#predecesseursManquants);
- after each action, another one of the mode follows, unless it reaches the objective (#actionsSansSuite);
- all its actions hold together: « 1, 6 » and « 2, 7, 8 » are two attacks, so two modes (#parties).

#messages says in words what is wrong, empty when the mode is coherent. #complements are the actions to add where the links of the scenario leave no choice.

While a mode is not coherent, the likelihood of its scenario is not computed (EbiosRMCalculVraisemblance): « 1, 6, 8 » without 7 made the third mode of the example of the guide look more likely than it is.

A mode without any action is not judged: it is still to be entered.
"
Class {
	#name : 'EbiosRMCoherenceMode',
	#superclass : 'Object',
	#instVars : [
		'scenario',
		'actions'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMCoherenceMode class >> scenario: unScenario actions: desActions [

	^ self new
		  setScenario: unScenario actions: desActions;
		  yourself
]

{ #category : 'accessing' }
EbiosRMCoherenceMode >> actionsSansSuite [
	"The actions after which the mode stops before the objective."

	^ actions reject: [ :a |
		  (scenario versObjectif identityIncludes: a) or: [ (scenario successeursDe: a) anySatisfy: [ :s | actions identityIncludes: s ] ] ]
]

{ #category : 'accessing' }
EbiosRMCoherenceMode >> complements [
	"The actions to add, in the order of the scenario: the only one that leads to an action of the mode, or that follows it, again and again. Where there is a choice, it is left to the user."

	| tous nombre |
	tous := actions asOrderedCollection.
	[
	nombre := tous size.
	tous copy do: [ :a |
		| avant apres |
		avant := a predecesseurs reject: [ :p | tous identityIncludes: p ].
		(a estEt or: [ a predecesseurs size = 1 ]) ifTrue: [ tous addAll: avant ].
		apres := scenario successeursDe: a.
		((scenario versObjectif identityIncludes: a) not and: [ apres size = 1 and: [ (tous identityIncludes: apres first) not ] ]) ifTrue: [ tous add: apres first ] ].
	tous size > nombre ] whileTrue.
	^ scenario actions select: [ :a | (tous identityIncludes: a) and: [ (actions identityIncludes: a) not ] ]
]

{ #category : 'testing' }
EbiosRMCoherenceMode >> estCoherent [

	^ self messages isEmpty
]

{ #category : 'accessing' }
EbiosRMCoherenceMode >> messages [
	"What is wrong, each one a sentence without its capital letter."

	| textes numeros |
	numeros := [ :desActions | scenario texteNumeros: desActions ].
	textes := OrderedCollection new.
	self predecesseursManquants do: [ :paire |
		textes add: 'l''action ' , (numeros value: { paire key }) , ' doit être précédée de ' , ((paire key estEt or: [ paire value size = 1 ])
				 ifTrue: [ (numeros value: paire value) , ', absente' , (paire value size > 1 ifTrue: [ 's' ] ifFalse: [ '' ]) , ' du mode' ]
				 ifFalse: [ 'l''une des actions ' , (numeros value: paire value) , ', absentes du mode' ]) ].
	self actionsSansSuite do: [ :a |
		| apres |
		apres := scenario successeursDe: a.
		textes add: 'l''action ' , (numeros value: { a }) , ' s''arrête avant l''objectif visé : ' , (apres
				 ifEmpty: [ 'aucune action ne la suit dans le scénario' ]
				 ifNotEmpty: [ 'il manque la suite (' , (apres size > 1 ifTrue: [ 'l''une des actions ' ] ifFalse: [ 'action ' ]) , (numeros value: apres) , ')' ]) ].
	self parties size > 1 ifTrue: [
		self parties detect: [ :each | (self class scenario: scenario actions: each) estCoherent ] ifFound: [ :complete |
				textes add: 'les actions ' , (numeros value: complete) , ' forment déjà une attaque complète, sans lien avec '
					, (numeros value: (actions reject: [ :a | complete identityIncludes: a ])) , ' : séparez-les en deux modes opératoires' ] ].
	^ textes asArray
]

{ #category : 'accessing' }
EbiosRMCoherenceMode >> parties [
	"The groups of actions linked to each other, in the order of the scenario."

	| restantes resultat |
	restantes := actions asOrderedCollection.
	resultat := OrderedCollection new.
	[ restantes isEmpty ] whileFalse: [
		| groupe aVoir |
		groupe := IdentitySet new.
		aVoir := OrderedCollection with: restantes first.
		[ aVoir isEmpty ] whileFalse: [
			| a |
			a := aVoir removeFirst.
			(groupe includes: a) ifFalse: [
				groupe add: a.
				aVoir addAll: (actions select: [ :b | (a predecesseurs identityIncludes: b) or: [ b predecesseurs identityIncludes: a ] ]) ] ].
		restantes := restantes reject: [ :a | groupe includes: a ].
		resultat add: (actions select: [ :a | groupe includes: a ]) asArray ].
	^ resultat asArray
]

{ #category : 'accessing' }
EbiosRMCoherenceMode >> predecesseursManquants [
	"Associations: an action -> those that lead to it and that the mode misses."

	| resultat |
	resultat := OrderedCollection new.
	actions do: [ :a |
		| absents |
		absents := a predecesseurs reject: [ :p | actions identityIncludes: p ].
		(absents notEmpty and: [ a estEt or: [ absents size = a predecesseurs size ] ]) ifTrue: [ resultat add: a -> absents asArray ] ].
	^ resultat asArray
]

{ #category : 'initialization' }
EbiosRMCoherenceMode >> setScenario: unScenario actions: desActions [

	scenario := unScenario.
	actions := unScenario actions select: [ :a | desActions identityIncludes: a ]
]
