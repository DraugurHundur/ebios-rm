"
I build the map of the initial dangerousness of the stakeholders of a study (EXI_M3_13, EXI_M3_14, J36), as the guide shows it (v1.5, p. 47; fiche méthode n° 5): one sector per category; the dangerousness gives the distance to the centre through the thresholds of the study (EbiosRMEchelleSeuils), the most dangerous nearest; the diameter of a point tells its exposure (dependence × penetration), its colour its cyber reliability (cyber maturity × trust), darker when less reliable, both with the classes of the legend of the guide; a critical stakeholder has a thick border.

The filters (EXI_M3_17 option): #nature (« Externe », « Interne » or nil: the fiche advises a map for each), #categorie (the label of the only sector shown, or nil), #critiquesSeulement.
A stakeholder without dangerousness is not placed: #nonPlaces counts them.

With #residuelle: true (J39, EXI_M3_26, EXI_M3_27), the map of the residual dangerousness: the target levels of the measures on the ecosystem, with the same formula, the same thresholds and the same bounds as the initial map, so that both can be compared.

	(EbiosRMCartographieDangerosite etude: uneEtude) nature: 'Externe'; radar
"
Class {
	#name : 'EbiosRMCartographieDangerosite',
	#superclass : 'Object',
	#instVars : [
		'etude',
		'nature',
		'categorie',
		'critiquesSeulement',
		'residuelle'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'colours' }
EbiosRMCartographieDangerosite class >> couleurFiabilite: aNumber [
	"The classes of the guide (p. 47): less than 4, 4 to 5, 6 to 7, 8 and more; the less reliable, the darker."

	aNumber < 4 ifTrue: [ ^ Color fromHexString: '3F007D' ].
	aNumber < 6 ifTrue: [ ^ Color fromHexString: '6A51A3' ].
	aNumber < 8 ifTrue: [ ^ Color fromHexString: '9E9AC8' ].
	^ Color fromHexString: 'DADAEB'
]

{ #category : 'colours' }
EbiosRMCartographieDangerosite class >> diametreExposition: aNumber [
	"The classes of the guide (p. 47): less than 3, 3 to 6, 7 to 9, 10 and more."

	aNumber < 3 ifTrue: [ ^ 10 ].
	aNumber < 7 ifTrue: [ ^ 16 ].
	aNumber < 10 ifTrue: [ ^ 22 ].
	^ 28
]

{ #category : 'instance creation' }
EbiosRMCartographieDangerosite class >> etude: uneEtude [

	^ self new
		  setEtude: uneEtude;
		  yourself
]

{ #category : 'accessing' }
EbiosRMCartographieDangerosite class >> sansCategorie [

	^ 'Sans catégorie'
]

{ #category : 'accessing' }
EbiosRMCartographieDangerosite >> categorie [

	^ categorie
]

{ #category : 'accessing' }
EbiosRMCartographieDangerosite >> categorie: aStringOrNil [

	categorie := aStringOrNil
]

{ #category : 'private' }
EbiosRMCartographieDangerosite >> categorieDe: unePartie [

	| nom |
	nom := unePartie categorie ifNil: [ '' ] ifNotNil: [ :c | c libelle ifNil: [ '' ] ].
	^ nom isEmpty
		  ifTrue: [ self class sansCategorie ]
		  ifFalse: [ nom ]
]

{ #category : 'accessing' }
EbiosRMCartographieDangerosite >> categories [
	"Answer the labels of the sectors, in the order of the categories of the study, those without category last; only those with a stakeholder placed."

	| montres |
	montres := self partiesMontrees.
	^ ((etude categoriesPartiesPrenantes collect: [ :c | c libelle ifNil: [ '' ] ]) , { self class sansCategorie }) asOrderedCollection removeDuplicates
		  select: [ :nom | montres anySatisfy: [ :p | (self categorieDe: p) = nom ] ]
]

{ #category : 'accessing' }
EbiosRMCartographieDangerosite >> critiquesSeulement [

	^ critiquesSeulement
]

{ #category : 'accessing' }
EbiosRMCartographieDangerosite >> critiquesSeulement: aBoolean [

	critiquesSeulement := aBoolean
]

{ #category : 'accessing' }
EbiosRMCartographieDangerosite >> echelle [
	"The thresholds of the study; the bounds of the radar reach the most and the least dangerous stakeholders."

	| seuils echelle valeurs |
	seuils := etude seuilsDangerosite.
	echelle := EbiosRMEchelleSeuils danger: seuils first controle: seuils second veille: seuils third.
	valeurs := ((etude partiesPrenantes collect: [ :p | etude dangerositeDe: p ]) , (etude partiesPrenantes collect: [ :p | etude dangerositeResiduelleDe: p ]))
		           reject: [ :v | v isNil or: [ v <= 0 ] ].
	valeurs ifNotEmpty: [
		valeurs max >= echelle maximum ifTrue: [ echelle maximum: valeurs max * 1.25 ].
		valeurs min <= echelle minimum ifTrue: [ echelle minimum: valeurs min / 1.25 ] ].
	^ echelle
]

{ #category : 'private' }
EbiosRMCartographieDangerosite >> estMontree: unePartie [
	"Whatever the filter of category."

	(self dangerositeDe: unePartie) ifNil: [ ^ false ].
	^ (nature isNil or: [ unePartie nature = nature ]) and: [ critiquesSeulement not or: [ unePartie estCritique ] ]
]

{ #category : 'private' }
EbiosRMCartographieDangerosite >> exposition: unePartie [
	"Dependence × penetration, with the weights of the criteria; nil when a level is missing."

	^ self produit: unePartie exposition: true
]

{ #category : 'private' }
EbiosRMCartographieDangerosite >> fiabilite: unePartie [

	^ self produit: unePartie exposition: false
]

{ #category : 'initialization' }
EbiosRMCartographieDangerosite >> initialize [

	critiquesSeulement := false.
	residuelle := false
]

{ #category : 'private' }
EbiosRMCartographieDangerosite >> legendes: unRadar [

	(unRadar ajouterLegende: (EbiosRMRadarLegende titre: 'Exposition'))
		ajouter: 'moins de 3' couleur: Color gray diametre: 10;
		ajouter: '3 à 6' couleur: Color gray diametre: 16;
		ajouter: '7 à 9' couleur: Color gray diametre: 22;
		ajouter: '10 et plus' couleur: Color gray diametre: 28.
	(unRadar ajouterLegende: (EbiosRMRadarLegende titre: 'Fiabilité cyber'))
		ajouter: 'moins de 4' couleur: (self class couleurFiabilite: 1) diametre: 16;
		ajouter: '4 à 5' couleur: (self class couleurFiabilite: 4) diametre: 16;
		ajouter: '6 à 7' couleur: (self class couleurFiabilite: 6) diametre: 16;
		ajouter: '8 et plus' couleur: (self class couleurFiabilite: 8) diametre: 16.
	(unRadar ajouterLegende: (EbiosRMRadarLegende titre: 'Partie prenante'))
		ajouter: 'critique' couleur: Color white diametre: 16 critique: true
]

{ #category : 'accessing' }
EbiosRMCartographieDangerosite >> nature [

	^ nature
]

{ #category : 'accessing' }
EbiosRMCartographieDangerosite >> nature: aStringOrNil [

	nature := aStringOrNil
]

{ #category : 'accessing' }
EbiosRMCartographieDangerosite >> nonPlaces [
	"Answer how many stakeholders, kept by the filters of nature and criticality, have no dangerousness yet."

	^ (etude partiesPrenantes select: [ :p |
		   (self dangerositeDe: p) isNil and: [ (nature isNil or: [ p nature = nature ]) and: [ critiquesSeulement not or: [ p estCritique ] ] ] ]) size
]

{ #category : 'accessing' }
EbiosRMCartographieDangerosite >> partiesMontrees [
	"Answer the stakeholders placed on the radar, whatever the filter of category."

	^ etude partiesPrenantes select: [ :p | self estMontree: p ]
]

{ #category : 'private' }
EbiosRMCartographieDangerosite >> point: unePartie [

	| valeur exposition fiabilite |
	valeur := self dangerositeDe: unePartie.
	exposition := self exposition: unePartie.
	fiabilite := self fiabilite: unePartie.
	^ (EbiosRMRadarPoint libelle: (unePartie reference ifNil: [ '?' ]) secteur: (self categorieDe: unePartie) valeur: valeur)
		  diametre: (exposition ifNil: [ 16 ] ifNotNil: [ :e | self class diametreExposition: e ]);
		  couleur: (fiabilite ifNil: [ Color gray ] ifNotNil: [ :f | self class couleurFiabilite: f ]);
		  critique: unePartie estCritique;
		  objet: unePartie;
		  infobulle: (String streamContents: [ :flux |
					   flux nextPutAll: (unePartie reference ifNil: [ '' ]); nextPutAll: ' – '; nextPutAll: (unePartie libelle ifNil: [ '' ]); cr.
					   etude criteresDangerosite
						   do: [ :c |
							   flux nextPutAll: c nom; nextPutAll: ' '.
							   flux nextPutAll: ((self niveauDe: unePartie pour: c) ifNil: [ '–' ] ifNotNil: [ :n | n libelle ]) ]
						   separatedBy: [ flux nextPutAll: ', ' ].
					   flux cr; nextPutAll: 'Dangerosité '; nextPutAll: (EbiosRMRegleSaisie texteDeNombre: valeur).
					   (unePartie estForcee and: [ residuelle not or: [ unePartie aDesCibles not ] ]) ifTrue: [ flux nextPutAll: ' (forcée)' ].
					   (residuelle and: [ unePartie aDesCibles ]) ifTrue: [
						   flux nextPutAll: ' (initiale '; nextPutAll: (EbiosRMRegleSaisie texteDeNombre: (etude dangerositeDe: unePartie)); nextPutAll: ')' ].
					   flux nextPutAll: ', '; nextPutAll: (etude zoneDe: valeur) asLowercase.
					   unePartie estCritique ifTrue: [ flux nextPutAll: ', critique' ] ]);
		  yourself
]

{ #category : 'private' }
EbiosRMCartographieDangerosite >> produit: unePartie exposition: aBoolean [

	| produit |
	produit := 1.
	etude criteresDangerosite do: [ :c |
		(c estExposition = aBoolean and: [ c poids ~= 0 ]) ifTrue: [
			(self niveauDe: unePartie pour: c) ifNil: [ ^ nil ] ifNotNil: [ :n | produit := produit * (n valeur raisedTo: c poids) ] ] ].
	^ produit
]

{ #category : 'building' }
EbiosRMCartographieDangerosite >> radar [
	"Answer the radar (EbiosRMRadar), or nil when no stakeholder can be placed."

	| radar montres |
	montres := self partiesMontrees.
	montres ifEmpty: [ ^ nil ].
	radar := EbiosRMRadar titre: self titre echelle: self echelle.
	self categories do: [ :nom |
		radar ajouterSecteur: nom.
		(categorie notNil and: [ categorie ~= nom ]) ifTrue: [ radar masquerSecteur: nom ] ].
	montres do: [ :p | radar ajouterPoint: (self point: p) ].
	self legendes: radar.
	^ radar
]

{ #category : 'initialization' }
EbiosRMCartographieDangerosite >> setEtude: uneEtude [

	etude := uneEtude
]

{ #category : 'accessing' }
EbiosRMCartographieDangerosite >> titre [

	^ 'Cartographie de dangerosité ' , (residuelle ifTrue: [ 'résiduelle' ] ifFalse: [ 'initiale' ]) , (nature
		   ifNil: [ '' ]
		   ifNotNil: [ ' – parties prenantes ' , (nature = 'Interne' ifTrue: [ 'internes' ] ifFalse: [ 'externes' ]) ])
]

{ #category : 'private' }
EbiosRMCartographieDangerosite >> dangerositeDe: unePartie [

	^ residuelle
		  ifTrue: [ etude dangerositeResiduelleDe: unePartie ]
		  ifFalse: [ etude dangerositeDe: unePartie ]
]

{ #category : 'private' }
EbiosRMCartographieDangerosite >> niveauDe: unePartie pour: unCritere [

	^ residuelle
		  ifTrue: [ unePartie niveauResiduelPour: unCritere ]
		  ifFalse: [ unePartie niveauPour: unCritere ]
]

{ #category : 'accessing' }
EbiosRMCartographieDangerosite >> residuelle [

	^ residuelle
]

{ #category : 'accessing' }
EbiosRMCartographieDangerosite >> residuelle: aBoolean [

	residuelle := aBoolean
]

