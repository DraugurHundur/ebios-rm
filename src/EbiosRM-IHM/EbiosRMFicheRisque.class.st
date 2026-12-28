"
I am the sheet of a residual risk, after the model of the guide (v1.5, p. 78, EXI_M5_12, J52): the texts for its rows on the screen (#rubriques), and the sheet to export (#contenuExport).

A text of vulnerabilities, factors or follow-up may name several things separated by semicolons: they make a bulleted list in the sheet.
"
Class {
	#name : 'EbiosRMFicheRisque',
	#superclass : 'Object',
	#instVars : [
		'risque'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMFicheRisque class >> de: unRisque [

	^ self new setRisque: unRisque
]

{ #category : 'accessing' }
EbiosRMFicheRisque class >> rubriques [
	"The rows of the sheet on the screen, in the order of the guide."

	| lire |
	lire := [ :titre :bloc | EbiosRMRubriqueFiche titre: titre lire: [ :r | bloc value: (self de: r) ] ].
	^ {
		  ((EbiosRMRubriqueFiche titre: 'Libellé du risque résiduel' lire: [ :r | r libelleResiduel ])
			   ecrire: [ :r :t | r libelleResiduel: t ] action: 'Renommer le risque résiduel' aide: 'Vide : le libellé du risque';
			   yourself).
		  ((EbiosRMRubriqueFiche titre: 'Description sommaire' lire: [ :r | r descriptionResiduelle ])
			   ecrire: [ :r :t | r descriptionResiduelle: t ] action: 'Décrire le risque résiduel' aide: 'Description sommaire, dont les impacts à craindre';
			   yourself).
		  ((EbiosRMRubriqueFiche titre: 'Vulnérabilités résiduelles' lire: [ :r | r vulnerabilitesResiduelles ])
			   ecrire: [ :r :t | r vulnerabilitesResiduelles: t ] action: 'Changer les vulnérabilités résiduelles' aide: 'Encore exploitables par la source de risque ; séparées par « ; »';
			   yourself).
		  ((EbiosRMRubriqueFiche titre: 'Autres causes ou facteurs aggravants' lire: [ :r | r facteursAggravants ])
			   ecrire: [ :r :t | r facteursAggravants: t ] action: 'Changer les facteurs aggravants' aide: 'Négligence, erreur, concours de circonstances… séparés par « ; »';
			   yourself).
		  (lire value: 'Événements redoutés concernés' value: [ :fiche | String cr join: fiche evenements ]).
		  (lire value: 'Mesures de traitement' value: [ :fiche | String cr join: fiche mesures ]).
		  (lire value: 'Risque initial' value: [ :fiche | ' ; ' join: (fiche estimation first allButFirst reject: [ :t | t isEmpty ]) ]).
		  (lire value: 'Risque résiduel' value: [ :fiche | ' ; ' join: (fiche estimation second allButFirst reject: [ :t | t isEmpty ]) ]).
		  ((EbiosRMRubriqueFiche titre: 'Gestion du risque résiduel' lire: [ :r | r suiviResiduel ])
			   ecrire: [ :r :t | r suiviResiduel: t ] action: 'Changer la gestion du risque résiduel' aide: 'Mesures de suivi et de contrôle ; séparées par « ; »';
			   yourself) }
]

{ #category : 'exporting' }
EbiosRMFicheRisque >> contenuExport [

	^ EbiosRMContenuFiche titre: self titre sections: {
			  ('Description et analyse du risque résiduel' -> self description).
			  ('Événements redoutés concernés' -> self evenements).
			  ('Mesures de traitement du risque existantes et complémentaires' -> self mesures).
			  ('Estimation du risque résiduel' -> (#tableau -> self estimation)).
			  ('Gestion du risque résiduel' -> (self liste: risque suiviResiduel)) }
]

{ #category : 'accessing' }
EbiosRMFicheRisque >> description [
	"The three points of the guide, those that are filled in."

	| points |
	points := OrderedCollection new.
	risque descriptionResiduelle trimBoth ifNotEmpty: [ :t | points add: t ].
	risque impacts ifNotEmpty: [ :desImpacts | points add: 'Impacts à craindre : ' , ('; ' join: desImpacts) ].
	risque vulnerabilitesResiduelles trimBoth ifNotEmpty: [ :t | points add: (self point: 'Vulnérabilités résiduelles' texte: t) ].
	risque facteursAggravants trimBoth ifNotEmpty: [ :t | points add: (self point: 'Autres causes ou facteurs aggravants' texte: t) ].
	risque justificationResiduelle trimBoth ifNotEmpty: [ :t | points add: 'Justification du niveau résiduel : ' , t ].
	^ points asArray
]

{ #category : 'accessing' }
EbiosRMFicheRisque >> estimation [
	"Two rows: initial, residual."

	| texte |
	texte := [ :debut :niveau | niveau ifNil: [ debut , 'non évaluée' ] ifNotNil: [ debut , niveau titre ] ].
	^ {
		  { 'Initial'. (texte value: 'Gravité ' value: risque gravite). (texte value: 'Vraisemblance ' value: risque vraisemblance). (self niveau: risque niveauDeRisque) }.
		  { 'Résiduel'. (texte value: 'Gravité ' value: risque graviteResiduelle). (texte value: 'Vraisemblance ' value: risque vraisemblanceResiduelle). (self niveau: risque niveauResiduel) } }
]

{ #category : 'accessing' }
EbiosRMFicheRisque >> evenements [

	^ (risque evenementsRedoutes collect: [ :e | EbiosRMPageScenarios texteDeLien: e ]) asArray
]

{ #category : 'private' }
EbiosRMFicheRisque >> liste: unTexte [
	"The parts between semicolons; one part alone stays a paragraph."

	| parties |
	parties := ((unTexte substrings: ';') collect: [ :t | t trimBoth ]) reject: [ :t | t isEmpty ].
	^ parties size > 1 ifTrue: [ parties asArray ] ifFalse: [ unTexte trimBoth ]
]

{ #category : 'accessing' }
EbiosRMFicheRisque >> mesures [
	"« MS1 Sensibilisation… (En cours) »."

	^ (risque mesures collect: [ :m | (EbiosRMPageScenarios texteDeLien: m) , ' (' , m texteStatut , ')' ]) asArray
]

{ #category : 'private' }
EbiosRMFicheRisque >> niveau: unTexte [

	^ unTexte ifEmpty: [ '' ] ifNotEmpty: [ 'Niveau de risque ' , unTexte asLowercase ]
]

{ #category : 'initialization' }
EbiosRMFicheRisque >> setRisque: unRisque [

	risque := unRisque
]

{ #category : 'accessing' }
EbiosRMFicheRisque >> titre [

	^ risque referenceResiduelle , ' — ' , risque libelleResiduel
]

{ #category : 'private' }
EbiosRMFicheRisque >> point: unTitre texte: unTexte [
	"« Titre : texte », or each part between semicolons on its own line."

	| parties |
	parties := self liste: unTexte.
	parties isString ifTrue: [ ^ unTitre , ' : ' , parties ].
	^ unTitre , ' :' , (String empty join: (parties collect: [ :p | String lf , '– ' , p ]))
]
