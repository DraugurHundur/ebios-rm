"
I am the process of the method: the five workshops and their activities, as named by the guide of the ANSSI (« Les étapes de l'atelier », a to d).

An activity has a code: '1b' is the activity b of workshop 1. The types of the model declare theirs (EbiosRMElement class>>#activite and #activiteDe:), so that the versions of a study can tell which activities changed (cahier des charges §3.4), and the main window can lead to each one (J19).
"
Class {
	#name : 'EbiosRMProcessus',
	#superclass : 'Object',
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'accessing' }
EbiosRMProcessus class >> activites [
	"Answer code -> title, in the order of the method."

	^ OrderedDictionary newFromPairs: {
			  '1a'. 'Définir le cadre de l''étude'.
			  '1b'. 'Définir le périmètre métier et technique'.
			  '1c'. 'Identifier les événements redoutés et évaluer leur gravité'.
			  '1d'. 'Déterminer le socle de sécurité'.
			  '2a'. 'Identifier les sources de risque et les objectifs visés'.
			  '2b'. 'Évaluer les couples SR/OV'.
			  '2c'. 'Sélectionner les couples SR/OV prioritaires'.
			  '3a'. 'Construire la cartographie de menace numérique de l''écosystème et sélectionner les parties prenantes critiques'.
			  '3b'. 'Élaborer des scénarios stratégiques'.
			  '3c'. 'Définir des mesures de sécurité sur l''écosystème'.
			  '4a'. 'Élaborer les scénarios opérationnels'.
			  '4b'. 'Évaluer la vraisemblance des scénarios opérationnels'.
			  '5a'. 'Réaliser la synthèse des scénarios de risque'.
			  '5b'. 'Définir la stratégie de traitement du risque et les mesures de sécurité'.
			  '5c'. 'Évaluer et documenter les risques résiduels'.
			  '5d'. 'Mettre en place le cadre de suivi des risques' }
]

{ #category : 'accessing' }
EbiosRMProcessus class >> activitesDeLAtelier: unNumero [

	^ self activites keys select: [ :each | each first digitValue = unNumero ]
]

{ #category : 'accessing' }
EbiosRMProcessus class >> atelierDe: unCode [

	^ unCode first digitValue
]

{ #category : 'accessing' }
EbiosRMProcessus class >> ateliers [
	"Answer number -> title."

	^ OrderedDictionary newFromPairs: {
			  1. 'Cadrage et socle de sécurité'.
			  2. 'Sources de risque'.
			  3. 'Scénarios stratégiques'.
			  4. 'Scénarios opérationnels'.
			  5. 'Traitement du risque' }
]

{ #category : 'accessing' }
EbiosRMProcessus class >> libelleActivite: unCode [
	"« Atelier 1, activité b : Définir le périmètre métier et technique »."

	^ 'Atelier ' , unCode first asString , ', activité ' , unCode second asString , ' : ' , (self activites at: unCode)
]

{ #category : 'accessing' }
EbiosRMProcessus class >> libelleAtelier: unNumero [

	^ 'Atelier ' , unNumero printString , ' – ' , (self ateliers at: unNumero)
]

{ #category : 'accessing' }
EbiosRMProcessus class >> resume: unTexte [
	"'1b:2:1:0' -> « 1.b : 2 ajouts, 1 modification »."

	| parties libelles |
	parties := unTexte substrings: ':'.
	libelles := OrderedCollection new.
	{ 'ajout'. 'modification'. 'suppression' } doWithIndex: [ :nom :i |
		| n |
		n := (parties at: i + 1) asInteger.
		n > 0 ifTrue: [ libelles add: n printString , ' ' , nom , (n > 1 ifTrue: [ 's' ] ifFalse: [ '' ]) ] ].
	^ (parties first first: 1) , '.' , (parties first last: 1) , ' : ' , (', ' join: libelles)
]
