"
I am a scale of the study (EXI_M1_11, M3_07, M4_12): severity, likelihood… My levels (EbiosRMNiveau) are ordered from the lowest to the highest; the value of a level is its rank, from 1.

The elements of the study refer to a level itself, not to its number: after a level is added, moved or removed, they keep the meaning chosen by the user, and their number follows. Removing a level in use is controlled (EbiosRMRetraitNiveau): its uses are moved to another level, or left without value after a warning.

	etude echelleDe: 'gravite'.
	(etude echelleDe: 'gravite') niveau: 3.     ""G3 Grave""
"
Class {
	#name : 'EbiosRMEchelle',
	#superclass : 'EbiosRMElement',
	#instVars : [
		'#code => EbiosRMAttribut',
		'#nom => EbiosRMAttribut',
		'#prefixe => EbiosRMAttribut',
		'#niveaux => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'model' }
EbiosRMEchelle class >> composants [

	^ #( #niveaux )
]

{ #category : 'model' }
EbiosRMEchelle class >> estFeminin [

	^ true
]

{ #category : 'defaults' }
EbiosRMEchelle class >> gravite [
	"The severity scale of the guide (p. 26 of the 2021 guide, cahier des charges p. 26 of v1.5)."

	^ self
		  code: 'gravite'
		  nom: 'Gravité'
		  prefixe: 'G'
		  niveaux: {
				  ('Mineure'
				   ->
				   'Aucun impact opérationnel ni sur les performances de l''activité ni sur la sécurité des personnes et des biens. La société surmontera la situation sans trop de difficultés (consommation des marges).').
				  ('Significative'
				   ->
				   'Dégradation des performances de l''activité sans impact sur la sécurité des personnes et des biens. La société surmontera la situation malgré quelques difficultés (fonctionnement en mode dégradé).').
				  ('Grave'
				   ->
				   'Forte dégradation des performances de l''activité, avec d''éventuels impacts significatifs sur la sécurité des personnes et des biens. La société surmontera la situation avec de sérieuses difficultés (fonctionnement en mode très dégradé).').
				  ('Critique'
				   ->
				   'Incapacité pour la société d''assurer tout ou partie de son activité, avec d''éventuels impacts graves sur la sécurité des personnes et des biens. La société ne surmontera vraisemblablement pas la situation (sa survie est menacée).') }
]

{ #category : 'instance creation' }
EbiosRMEchelle class >> code: unCode nom: unNom prefixe: unPrefixe niveaux: desPaires [
	"desPaires: title -> description, from the lowest level."

	| echelle |
	echelle := self new.
	echelle setCode: unCode nom: unNom prefixe: unPrefixe.
	echelle setNiveaux: (desPaires collect: [ :paire | EbiosRMNiveau libelle: paire key description: paire value ]).
	^ echelle
]

{ #category : 'model' }
EbiosRMEchelle class >> nomType [

	^ 'échelle'
]

{ #category : 'defaults' }
EbiosRMEchelle class >> vraisemblance [
	"The likelihood scale of an operational scenario of the guide (p. 62 of the 2021 guide, p. 66 of v1.5)."

	^ self
		  code: 'vraisemblance'
		  nom: 'Vraisemblance'
		  prefixe: 'V'
		  niveaux: {
				  ('Peu vraisemblable'
				   ->
				   'La source de risque a peu de chance d''atteindre son objectif visé selon l''un des modes opératoires envisagés. La vraisemblance du scénario est faible.').
				  ('Vraisemblable'
				   ->
				   'La source de risque est susceptible d''atteindre son objectif visé selon l''un des modes opératoires envisagés. La vraisemblance du scénario est significative.').
				  ('Très vraisemblable'
				   ->
				   'La source de risque va probablement atteindre son objectif visé selon l''un des modes opératoires envisagés. La vraisemblance du scénario est élevée.').
				  ('Quasi certain'
				   ->
				   'La source de risque va certainement atteindre son objectif visé selon l''un des modes opératoires envisagés. La vraisemblance du scénario est très élevée.') }
]

{ #category : 'actions' }
EbiosRMEchelle >> ajouterNiveau: unLibelle [
	"Add a level above the highest one, as one action, and answer it."

	^ self executer: 'Ajouter un niveau à l''échelle « ' , nom , ' »' pendant: [
		  | niveau |
		  niveau := EbiosRMNiveau libelle: unLibelle description: ''.
		  niveau setEchelle: self.
		  niveaux := niveaux , { niveau }.
		  niveau ]
]

{ #category : 'accessing' }
EbiosRMEchelle >> code [
	"Answer the name of the scale for the program: 'gravite', 'vraisemblance'."

	^ code
]

{ #category : 'actions' }
EbiosRMEchelle >> deplacer: unNiveau de: unDecalage [
	"Move unNiveau up (+1) or down (-1), as one action. Answer whether it moved."

	| position cible |
	position := niveaux identityIndexOf: unNiveau.
	cible := position + unDecalage.
	(position = 0 or: [ cible < 1 or: [ cible > niveaux size ] ]) ifTrue: [ ^ false ].
	self executer: 'Déplacer le niveau « ' , unNiveau libelle , ' »' pendant: [
		| liste |
		liste := niveaux copy.
		liste swap: position with: cible.
		niveaux := liste ].
	^ true
]

{ #category : 'accessing' }
EbiosRMEchelle >> designation [

	^ 'l''échelle « ' , (nom ifNil: [ '' ]) , ' »'
]

{ #category : 'accessing' }
EbiosRMEchelle >> niveau: unRang [
	"Answer the level of value unRang, or nil."

	^ niveaux at: unRang ifAbsent: [ nil ]
]

{ #category : 'accessing' }
EbiosRMEchelle >> niveaux [
	"Answer my levels, from the lowest."

	^ niveaux ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMEchelle >> nom [

	^ nom
]

{ #category : 'accessing' }
EbiosRMEchelle >> nom: aString [

	nom := aString
]

{ #category : 'accessing' }
EbiosRMEchelle >> plusHaut: desNiveaux [
	"Answer the highest of desNiveaux (nil ignored), or nil: the severity of a scenario is the highest severity of its feared events (EXI_M3_21)."

	| presents |
	presents := desNiveaux reject: [ :each | each isNil ].
	presents ifEmpty: [ ^ nil ].
	^ presents inject: presents first into: [ :max :each | each valeur > max valeur ifTrue: [ each ] ifFalse: [ max ] ]
]

{ #category : 'accessing' }
EbiosRMEchelle >> plusBas: desNiveaux [
	"Answer the lowest of desNiveaux (nil ignored), or nil."

	| presents |
	presents := desNiveaux reject: [ :each | each isNil ].
	presents ifEmpty: [ ^ nil ].
	^ presents inject: presents first into: [ :min :each | each valeur < min valeur ifTrue: [ each ] ifFalse: [ min ] ]
]

{ #category : 'accessing' }
EbiosRMEchelle >> prefixe [
	"Answer the letter of the codes of my levels: G for G1, G2…"

	^ prefixe ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMEchelle >> rangDe: unNiveau [

	^ niveaux identityIndexOf: unNiveau
]

{ #category : 'initialization' }
EbiosRMEchelle >> setCode: unCode nom: unNom prefixe: unPrefixe [

	code := unCode.
	nom := unNom.
	prefixe := unPrefixe
]

{ #category : 'initialization' }
EbiosRMEchelle >> setNiveaux: desNiveaux [

	desNiveaux do: [ :each | each setEchelle: self ].
	niveaux := desNiveaux
]

{ #category : 'versions' }
EbiosRMEchelle class >> activite [
	"The scales are set when framing the study (page 1a)."

	^ '1a'
]
