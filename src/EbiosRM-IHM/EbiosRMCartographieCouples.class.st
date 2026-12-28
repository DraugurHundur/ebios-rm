"
I build the radar of the risk source / targeted objective couples of a study (EXI_M2_09, J32), as the guide shows it (fiche méthode 4): the relevance gives the distance to the centre, Élevée nearest; a couple kept is red, the others green.

#vision is #sources (sectors: the categories of the risk sources, sub-sectors: the risk sources, points labelled with the objective) or #objectifs (sectors: the categories of the objectives, points labelled with the risk source).
The filters (EXI_M2_09 option): #retenusSeulement, and #categorie, the label of the only sector shown (nil: all).
A couple without relevance is not placed: #nonPlaces counts them.

	(EbiosRMCartographieCouples etude: uneEtude) vision: #objectifs; radar
"
Class {
	#name : 'EbiosRMCartographieCouples',
	#superclass : 'Object',
	#instVars : [
		'etude',
		'vision',
		'retenusSeulement',
		'categorie'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'colours' }
EbiosRMCartographieCouples class >> couleurRetenu: aBoolean [

	^ aBoolean
		  ifTrue: [ Color r: 0.86 g: 0.13 b: 0.15 ]
		  ifFalse: [ Color r: 0.55 g: 0.75 b: 0.36 ]
]

{ #category : 'instance creation' }
EbiosRMCartographieCouples class >> etude: uneEtude [

	^ self new
		  setEtude: uneEtude;
		  yourself
]

{ #category : 'accessing' }
EbiosRMCartographieCouples class >> sansCategorie [

	^ 'Sans catégorie'
]

{ #category : 'accessing' }
EbiosRMCartographieCouples >> categorie [

	^ categorie
]

{ #category : 'accessing' }
EbiosRMCartographieCouples >> categorie: aStringOrNil [

	categorie := aStringOrNil
]

{ #category : 'accessing' }
EbiosRMCartographieCouples >> categories [
	"Answer the labels of the sectors, in the order of the categories of the study, those without category last."

	| toutes nom |
	toutes := vision = #sources
		          ifTrue: [ etude categoriesSources ]
		          ifFalse: [ etude categoriesObjectifs ].
	nom := [ :x | self nomDe: x ].
	^ (Array streamContents: [ :flux |
		   toutes do: [ :each | flux nextPut: (nom value: each) ].
		   flux nextPut: self class sansCategorie ]) asOrderedCollection removeDuplicates
		  select: [ :each | self couplesMontres anySatisfy: [ :c | (self categorieDe: c) = each ] ]
]

{ #category : 'private' }
EbiosRMCartographieCouples >> categorieDe: unCouple [

	^ self nomDe: (vision = #sources
			   ifTrue: [ unCouple source ifNotNil: [ :s | s categorie ] ]
			   ifFalse: [ unCouple categorie ])
]

{ #category : 'accessing' }
EbiosRMCartographieCouples >> couplesMontres [
	"Answer the couples placed on the radar, whatever the filter of category."

	^ etude couples select: [ :c | c rangPertinence > 0 and: [ retenusSeulement not or: [ c retenu ] ] ]
]

{ #category : 'initialization' }
EbiosRMCartographieCouples >> initialize [

	vision := #sources.
	retenusSeulement := false
]

{ #category : 'accessing' }
EbiosRMCartographieCouples >> nonPlaces [
	"Answer how many couples, kept by the filter, have no relevance yet."

	^ (etude couples select: [ :c | c rangPertinence = 0 and: [ retenusSeulement not or: [ c retenu ] ] ]) size
]

{ #category : 'private' }
EbiosRMCartographieCouples >> nomDe: uneCategorie [

	| nom |
	nom := uneCategorie ifNil: [ '' ] ifNotNil: [ uneCategorie libelle ifNil: [ '' ] ].
	^ nom isEmpty
		  ifTrue: [ self class sansCategorie ]
		  ifFalse: [ nom ]
]

{ #category : 'private' }
EbiosRMCartographieCouples >> point: unCouple [

	| sr ov |
	sr := unCouple source ifNil: [ '?' ] ifNotNil: [ :s | s reference ifNil: [ '?' ] ].
	ov := unCouple reference ifNil: [ '?' ].
	^ (EbiosRMRadarPoint
		   libelle: (vision = #sources ifTrue: [ ov ] ifFalse: [ sr ])
		   secteur: (self categorieDe: unCouple)
		   valeur: unCouple rangPertinence)
		  sousSecteur: (vision = #sources ifTrue: [ sr ] ifFalse: [ nil ]);
		  diametre: 24;
		  couleur: (self class couleurRetenu: unCouple retenu);
		  objet: unCouple;
		  infobulle: ('<1s><n><2s><n>Pertinence <3s>, <4s>' expandMacrosWithArguments: {
						   (EbiosRMPageSources texteDeSource: unCouple source).
						   (ov , ' ' , (unCouple libelle ifNil: [ '' ])).
						   unCouple pertinence.
						   (unCouple priorite
							    ifNil: [ 'non retenu' ]
							    ifNotNil: [ :p | 'retenu en ' , p ]) });
		  yourself
]

{ #category : 'building' }
EbiosRMCartographieCouples >> radar [
	"Answer the radar (EbiosRMRadar), or nil when no couple can be placed."

	| radar montres |
	montres := self couplesMontres.
	montres ifEmpty: [ ^ nil ].
	radar := EbiosRMRadar
		         titre: (vision = #sources
				          ifTrue: [ 'Couples SR/OV, vision par sources de risque' ]
				          ifFalse: [ 'Couples SR/OV, vision par objectifs visés' ])
		         echelle: (EbiosRMEchelleNiveaux libelles: EbiosRMCouple pertinences).
	radar libellesDedans: true.
	self categories do: [ :nom |
		radar ajouterSecteur: nom sousSecteurs: (vision = #sources
				 ifTrue: [
					 ((montres select: [ :c | (self categorieDe: c) = nom ]) collect: [ :c | c source ifNil: [ '?' ] ifNotNil: [ :s | s reference ifNil: [ '?' ] ] ])
						 asOrderedCollection removeDuplicates asArray ]
				 ifFalse: [ #(  ) ]).
		(categorie notNil and: [ categorie ~= nom ]) ifTrue: [ radar masquerSecteur: nom ] ].
	montres do: [ :c | radar ajouterPoint: (self point: c) ].
	(radar ajouterLegende: (EbiosRMRadarLegende titre: 'Couples SR/OV'))
		ajouter: 'Retenu' couleur: (self class couleurRetenu: true) diametre: 18;
		ajouter: 'Non retenu' couleur: (self class couleurRetenu: false) diametre: 18.
	(radar ajouterLegende: (EbiosRMRadarLegende titre: 'Pertinence'))
		ajouter: 'Élevée au centre, faible au bord' couleur: Color transparent diametre: 0.
	^ radar
]

{ #category : 'accessing' }
EbiosRMCartographieCouples >> retenusSeulement [

	^ retenusSeulement
]

{ #category : 'accessing' }
EbiosRMCartographieCouples >> retenusSeulement: aBoolean [

	retenusSeulement := aBoolean
]

{ #category : 'initialization' }
EbiosRMCartographieCouples >> setEtude: uneEtude [

	etude := uneEtude
]

{ #category : 'accessing' }
EbiosRMCartographieCouples >> vision [

	^ vision
]

{ #category : 'accessing' }
EbiosRMCartographieCouples >> vision: aSymbol [
	"#sources or #objectifs."

	vision := aSymbol
]
