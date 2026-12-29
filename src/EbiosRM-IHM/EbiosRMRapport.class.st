"
I am the report of a whole study (J54, §3.1): one HTML document with the five workshops, read on the screen or printed.

I hold no layout of my own: each page of the main window knows what to export (#contenusExport), so I build them all, unseen, and take their pieces. I arrange them (EbiosRMPartieRapport): the versions of the study, the workshops with their activities, then the annexes, that is the bases and grids that the pages mark #enAnnexe. A piece found under the same title in two activities is kept in the first one. The lists give every column that holds something, whatever is hidden on the screen; filters and sorts of the screen do not count.

The user unticks what they do not want (EbiosRMDemandeRapport). The first page says what is left out, so that an extract is not taken for the whole.

	(EbiosRMRapport session: uneSession) ecrireDans: aFileReference
"
Class {
	#name : 'EbiosRMRapport',
	#superclass : 'Object',
	#instVars : [
		'session',
		'date',
		'parties'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'instance creation' }
EbiosRMRapport class >> session: uneSession [

	^ self new setSession: uneSession
]

{ #category : 'accessing' }
EbiosRMRapport class >> titresDesAnnexes [
	"Activity -> title of its annex."

	^ OrderedDictionary newFromPairs: {
			  '1d'. 'Exigences des référentiels'.
			  '2a'. 'Catégories de sources de risque et d''objectifs visés'.
			  '3a'. 'Catégories et métriques des parties prenantes'.
			  '4a'. 'Base d''actions élémentaires'.
			  '4b'. 'Grilles et aide à la cotation' }
]

{ #category : 'accessing' }
EbiosRMRapport >> annexes [

	^ parties last
]

{ #category : 'accessing' }
EbiosRMRapport >> date: aDate [

	date := aDate
]

{ #category : 'accessing' }
EbiosRMRapport >> choisies [
	"The pieces of the report."

	^ parties flatCollect: [ :p | p choisies ]
]

{ #category : 'private' }
EbiosRMRapport >> contenusDe: unCode [
	"The pieces of the page of an activity, built for this and dropped."

	| page |
	page := EbiosRMPage pour: unCode session: session.
	^ [
	  page listesExportees do: [ :liste | liste montrerColonnesRemplies ].
	  page contenusExportMarques ] ensure: [ page liberer ]
]

{ #category : 'writing' }
EbiosRMRapport >> ecrireDans: aFileReference [

	self html ecrireDans: aFileReference
]

{ #category : 'accessing' }
EbiosRMRapport >> etude [

	^ session etude
]

{ #category : 'writing' }
EbiosRMRapport >> html [

	| export |
	export := self nouvelExport.
	(self etapesDans: export) do: [ :etape | etape value value ].
	^ export
]

{ #category : 'private' }
EbiosRMRapport >> nouvelExport [

	^ (EbiosRMExportHtml titre: self titre mention: (self etude mention ifNil: [ '' ]) version: self etude version)
		  date: date;
		  avecSommaire: self presentation;
		  yourself
]

{ #category : 'writing' }
EbiosRMRapport >> etapesDans: unExport [
	"The document as steps, title -> block, to be evaluated in this order: the screen lives between two of them (EbiosRMEcritureRapport, J56)."

	^ Array streamContents: [ :flux | parties do: [ :racine | self etapesDe: racine dans: unExport sur: flux ] ]
]

{ #category : 'private' }
EbiosRMRapport >> etapesDe: unePartie dans: unExport sur: unFlux [
	"A workshop begins a page. A part without any piece chosen is left out."

	unePartie choisies ifEmpty: [ ^ self ].
	unePartie contenu ifNotNil: [ :contenu |
		^ unFlux nextPut: unePartie titre -> [
				  unExport niveauTitres: unePartie niveau + 1.
				  contenu ajouterA: unExport ] ].
	unFlux nextPut: unePartie titre -> [
			unExport ajouterPartie: unePartie titre niveau: unePartie niveau + 1 nouvellePage: (unePartie niveau = 1 and: [ unePartie ~~ parties first ]) ].
	unePartie enfants do: [ :e | self etapesDe: e dans: unExport sur: unFlux ]
]

{ #category : 'accessing' }
EbiosRMRapport >> nomDeFichier [

	^ EbiosRMDemandeExport nomDeFichier: self titre
]

{ #category : 'accessing' }
EbiosRMRapport >> parties [
	"The roots: the versions, the five workshops, the annexes."

	^ parties
]

{ #category : 'private' }
EbiosRMRapport >> presentation [
	"The lines under the title: the method, the version, the marking, then what is not in the document."

	| lignes vides ecartees |
	lignes := OrderedCollection new.
	lignes add: 'Méthode EBIOS Risk Manager (ANSSI) – étude en version ' , self etude version , ', rapport du ' , (EbiosRMRegleSaisie texteDeDate: date) , '.'.
	lignes add: 'Mention de protection : ' , (self etude mention ifNil: [ 'à choisir' ]) , '.'.
	self etude propositions ifNotEmpty: [ :toutes | lignes add: 'Proposé par un robot, pas encore validé : ' , toutes size printString , ' élément(s), marqués * et listés dans chaque activité.' ].
	vides := self titresDe: [ :f | f contenu estVide and: [ f etat not ] ].
	ecartees := self titresDe: [ :f | f contenu estVide not and: [ f etat not ] ].
	vides ifNotEmpty: [ lignes add: 'Non renseigné dans l''étude : ' , (' ; ' join: vides) , '.' ].
	ecartees ifNotEmpty: [ lignes add: 'Laissé hors de ce rapport : ' , (' ; ' join: ecartees) , '.' ].
	^ lignes
]

{ #category : 'initialization' }
EbiosRMRapport >> setSession: uneSession [

	| annexes ateliers dejaVus |
	session := uneSession.
	date := Date today.
	annexes := OrderedCollection new.
	dejaVus := Set new.
	ateliers := EbiosRMProcessus ateliers keys collect: [ :numero |
		            EbiosRMPartieRapport
			            titre: (EbiosRMProcessus libelleAtelier: numero)
			            enfants: (((EbiosRMProcessus activitesDeLAtelier: numero) collect: [ :code |
					             | contenus feuilles annexe |
					             contenus := (self contenusDe: code) select: [ :c | (dejaVus includes: c titre) not ].
					             contenus do: [ :c | dejaVus add: c titre ].
					             feuilles := [ :desContenus | desContenus collect: [ :c | EbiosRMPartieRapport contenu: c ] ].
					             annexe := contenus select: [ :c | c estAnnexe ].
					             annexe ifNotEmpty: [
						             annexes add: (EbiosRMPartieRapport titre: (self class titresDesAnnexes at: code) enfants: (feuilles value: annexe)) ].
					             EbiosRMPartieRapport
						             titre: numero printString , (code last: 1) , '. ' , (EbiosRMProcessus activites at: code)
						             enfants: (feuilles value: (contenus reject: [ :c | c estAnnexe ])) ]) reject: [ :p | p enfants isEmpty ]) ].
	parties := {
		           (EbiosRMPartieRapport titre: 'Versions de l''étude' enfants: ((self contenusDe: 'versions') collect: [ :c | EbiosRMPartieRapport contenu: c ])) } , ateliers asArray , {
		           (EbiosRMPartieRapport titre: 'Annexes' enfants: annexes) }
]

{ #category : 'accessing' }
EbiosRMRapport >> titre [

	^ (self etude nom ifNil: [ 'Étude sans nom' ] ifNotNil: [ :nom | nom ifEmpty: [ 'Étude sans nom' ] ]) , ' – Rapport d''analyse de risque'
]

{ #category : 'private' }
EbiosRMRapport >> titresDe: unBloc [
	"The titles of the leaves that unBloc keeps; those of a whole part become its own title."

	| titres visiter |
	titres := OrderedCollection new.
	visiter := nil.
	visiter := [ :partie |
	           (partie feuilles allSatisfy: unBloc)
		           ifTrue: [ titres add: partie titre ]
		           ifFalse: [ partie enfants do: [ :e | visiter value: e ] ] ].
	parties do: visiter.
	^ titres
]
