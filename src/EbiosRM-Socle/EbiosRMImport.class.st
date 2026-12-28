"
I am an import of a table read from a file (EbiosRMDonneesImport) into a study, as EbiosRMModeleImport describes it.

	import := EbiosRMImport donnees: (EbiosRMDonneesImport lireFichier: fichier) modele: modele.
	import analyser.
	import lignes.		""the preview: each row with its status and its remark""
	import messages.		""« Ligne 12 : Pr : La valeur doit être comprise entre 1 et 4. »""
	import politique: #mettreAJour; analyser.
	import importer.		""one action of the journal: one undo takes it all back""

A row whose key is already in the study is a duplicate. With the policy #conserver (the default), the element of the study stays as it is; with #mettreAJour, it takes the values of the file that differ, an empty cell of the file changing nothing (merge). The key itself keeps the spelling of the study.
A row with an error is not imported; the others are. A row with the key of an earlier row is ignored.
"
Class {
	#name : 'EbiosRMImport',
	#superclass : 'Object',
	#instVars : [
		'donnees',
		'modele',
		'politique',
		'correspondances',
		'erreurs',
		'avertissements'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMImport class >> donnees: desDonnees modele: unModele [

	^ self new
		  setDonnees: desDonnees modele: unModele;
		  yourself
]

{ #category : 'accessing' }
EbiosRMImport >> actionDe: uneLigne [
	"Answer what the import will do with uneLigne, for the user."

	(uneLigne statut isNil or: [ uneLigne statut = #erreur ]) ifTrue: [ ^ 'Non importée' ].
	uneLigne statut = #nouvelle ifTrue: [ ^ 'Ajoutée' ].
	uneLigne statut = #identique ifTrue: [ ^ 'Déjà présente' ].
	uneLigne statut = #repetee ifTrue: [ ^ 'Ignorée' ].
	^ politique = #mettreAJour
		  ifTrue: [ 'Mise à jour' ]
		  ifFalse: [ 'Gardée telle quelle' ]
]

{ #category : 'analysing' }
EbiosRMImport >> analyser [
	"Find the columns, then the status of each row."

	| index vues |
	self analyserColonnes.
	index := Dictionary new.
	modele existants do: [ :each |
		index at: (EbiosRMColonneImport normaliser: (modele cle lire: each) asString) ifAbsentPut: [ each ] ].
	vues := Dictionary new.
	donnees lignes do: [ :ligne |
		ligne reinitialiser.
		erreurs isEmpty ifTrue: [ self analyser: ligne index: index vues: vues ] ]
]

{ #category : 'analysing' }
EbiosRMImport >> analyser: uneLigne index: unIndex vues: desClesVues [

	| cle existant |
	uneLigne estEnErreur ifFalse: [
		correspondances keysAndValuesDo: [ :nomFichier :colonne |
			[ uneLigne lues at: colonne put: (colonne regle analyser: (uneLigne valeurs at: nomFichier ifAbsent: [ '' ])) ]
				on: EbiosRMSaisieInvalide
				do: [ :e | uneLigne ajouterErreur: nomFichier , ' : ' , e messageText ] ] ].
	uneLigne estEnErreur ifTrue: [ ^ uneLigne setStatut: #erreur element: nil remarque: (' ; ' join: uneLigne erreurs) ].
	cle := EbiosRMColonneImport normaliser: (uneLigne lues at: modele cle) asString.
	desClesVues at: cle ifPresent: [ :numero |
		^ uneLigne setStatut: #repetee element: nil remarque: 'Même ' , modele cle nom , ' que la ligne ' , numero printString ].
	desClesVues at: cle put: uneLigne numero.
	existant := unIndex at: cle ifAbsent: [ ^ uneLigne setStatut: #nouvelle element: nil remarque: '' ].
	uneLigne lues keysAndValuesDo: [ :colonne :valeur |
		(colonne ~~ modele cle and: [ (self estVide: valeur) not and: [ (colonne lire: existant) ~= valeur ] ]) ifTrue: [
			uneLigne changements at: colonne put: valeur ] ].
	uneLigne changements ifEmpty: [ ^ uneLigne setStatut: #identique element: existant remarque: 'Identique dans l''étude' ].
	uneLigne setStatut: #doublon element: existant remarque: (', ' join: (uneLigne changements associations collect: [ :paire |
				  paire key nom , ' : ' , (paire key texteDe: (paire key lire: existant)) , ' → ' , (paire key texteDe: paire value) ]))
]

{ #category : 'analysing' }
EbiosRMImport >> analyserColonnes [

	correspondances := OrderedDictionary new.
	erreurs := OrderedCollection new.
	avertissements := OrderedCollection new.
	donnees colonnes do: [ :nom |
		(modele colonnePour: nom)
			ifNil: [
				avertissements add: ((modele estIgnoree: nom)
						 ifTrue: [ 'Colonne « ' , nom , ' » calculée par l''application : elle n''est pas importée.' ]
						 ifFalse: [ 'Colonne « ' , nom , ' » inconnue : elle n''est pas importée.' ]) ]
			ifNotNil: [ :colonne |
				(correspondances includes: colonne)
					ifTrue: [ erreurs add: 'Les colonnes « ' , (correspondances keyAtValue: colonne) , ' » et « ' , nom , ' » désignent toutes deux « ' , colonne nom , ' ».' ]
					ifFalse: [ correspondances at: nom put: colonne ] ] ].
	modele colonnes do: [ :colonne |
		((correspondances includes: colonne) not and: [ colonne estObligatoire or: [ colonne == modele cle ] ]) ifTrue: [
			erreurs add: 'La colonne « ' , colonne nom , ' » manque : elle est obligatoire. Colonnes du fichier : '
				, (', ' join: donnees colonnes) , '.' ] ]
]

{ #category : 'accessing' }
EbiosRMImport >> avertissements [
	"Answer what the user should know but that does not stop the import: columns not imported."

	^ avertissements
]

{ #category : 'accessing' }
EbiosRMImport >> bilan [
	"Answer what the import does, in a sentence: « 12 lignes lues : 3 ajoutées, 2 en erreur. »"

	| parties compte |
	compte := [ :unStatut | (donnees lignes count: [ :each | each statut = unStatut ]) ].
	parties := OrderedCollection new.
	{
		(#nouvelle -> ' ajoutée(s)').
		(#doublon -> (politique = #mettreAJour
			  ifTrue: [ ' mise(s) à jour' ]
			  ifFalse: [ ' déjà dans l''étude, gardée(s) telle(s) quelle(s)' ])).
		(#identique -> ' déjà présente(s), identique(s)').
		(#repetee -> ' répétée(s) dans le fichier, ignorée(s)').
		(#erreur -> ' en erreur, non importée(s)') } do: [ :paire |
		(compte value: paire key) > 0 ifTrue: [ parties add: (compte value: paire key) printString , paire value ] ].
	^ donnees lignes size printString , (donnees lignes size > 1 ifTrue: [ ' lignes lues' ] ifFalse: [ ' ligne lue' ])
	  , (parties ifEmpty: [ '' ] ifNotEmpty: [ ' : ' , (', ' join: parties) ]) , '.'
]

{ #category : 'accessing' }
EbiosRMImport >> donnees [

	^ donnees
]

{ #category : 'accessing' }
EbiosRMImport >> erreurs [
	"Answer the errors that stop the whole import, such as a missing column."

	^ erreurs
]

{ #category : 'private' }
EbiosRMImport >> estVide: uneValeur [

	^ uneValeur isNil or: [ uneValeur isString and: [ uneValeur trimBoth isEmpty ] ]
]

{ #category : 'actions' }
EbiosRMImport >> importer [
	"Do the import as one action of the journal of the study, and answer the number of elements added or changed."

	| aFaire |
	self peutImporter ifFalse: [ self error: 'Import impossible : ' , (erreurs ifEmpty: [ 'rien à importer' ] ifNotEmpty: [ erreurs first ]) ].
	aFaire := self lignesAImporter.
	modele racine executer: self libelle pendant: [
		aFaire do: [ :ligne |
			ligne statut = #nouvelle
				ifTrue: [ self ajouter: ligne ]
				ifFalse: [ ligne changements keysAndValuesDo: [ :colonne :valeur | colonne ecrire: valeur dans: ligne element ] ] ] ].
	^ aFaire size
]

{ #category : 'private' }
EbiosRMImport >> ajouter: uneLigne [

	| element |
	element := modele creer.
	uneLigne lues keysAndValuesDo: [ :colonne :valeur | colonne ecrire: valeur dans: element ].
	modele ajouter: element
]

{ #category : 'initialization' }
EbiosRMImport >> initialize [

	super initialize.
	politique := #conserver.
	erreurs := OrderedCollection new.
	avertissements := OrderedCollection new
]

{ #category : 'accessing' }
EbiosRMImport >> libelle [
	"Answer the name of the action in the journal: « Importer des actions élémentaires (actions.csv) »."

	^ modele titre , ' (' , donnees nomFichier , ')'
]

{ #category : 'accessing' }
EbiosRMImport >> lignes [

	^ donnees lignes
]

{ #category : 'accessing' }
EbiosRMImport >> lignesAImporter [

	^ donnees lignes select: [ :each | each statut = #nouvelle or: [ each statut = #doublon and: [ politique = #mettreAJour ] ] ]
]

{ #category : 'accessing' }
EbiosRMImport >> messages [
	"Answer the errors of the import, then of each row, located: « Ligne 12 : … »."

	^ erreurs asArray , (donnees lignes flatCollect: [ :each | each messages ]) asArray
]

{ #category : 'accessing' }
EbiosRMImport >> modele [

	^ modele
]

{ #category : 'testing' }
EbiosRMImport >> peutImporter [

	^ erreurs isEmpty and: [ self lignesAImporter notEmpty ]
]

{ #category : 'accessing' }
EbiosRMImport >> politique [

	^ politique
]

{ #category : 'accessing' }
EbiosRMImport >> politique: unSymbole [
	"#conserver or #mettreAJour: what becomes of an element of the study that a row duplicates with other values."

	politique := unSymbole
]

{ #category : 'initialization' }
EbiosRMImport >> setDonnees: desDonnees modele: unModele [

	donnees := desDonnees.
	modele := unModele
]
