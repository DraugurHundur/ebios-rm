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
		'avertissements',
		'activite',
		'ecartees'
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

	(ecartees includes: uneLigne) ifTrue: [ ^ 'Écartée' ].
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

	| index vues colonnesCle |
	self analyserColonnes.
	index := Dictionary new.
	colonnesCle := self colonnesCle.
	modele existants do: [ :each |
		index at: (self cleDe: [ :colonne | colonne lire: each ] colonnes: colonnesCle) ifAbsentPut: [ each ] ].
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
	cle := self cleDe: [ :colonne | uneLigne lues at: colonne ] colonnes: self colonnesCle.
	desClesVues at: cle ifPresent: [ :numero |
		^ uneLigne setStatut: #repetee element: nil remarque: 'Même ' , (' et même ' join: (self colonnesCle collect: [ :each | each nom ])) , ' que la ligne ' , numero printString ].
	desClesVues at: cle put: uneLigne numero.
	existant := unIndex at: cle ifAbsent: [
		            ^ (modele refusDe: (self valeursParNom: uneLigne))
			              ifNil: [ uneLigne setStatut: #nouvelle element: nil remarque: '' ]
			              ifNotNil: [ :raison | self refuser: uneLigne pour: raison ] ].
	uneLigne lues keysAndValuesDo: [ :colonne :valeur |
		(colonne estVerification and: [ (colonne verifie: valeur dans: existant) not ]) ifTrue: [
			^ self refuser: uneLigne pour: colonne nom , ' : « ' , (colonne lire: existant) asString , ' » dans l''étude. Ce n''est pas le même élément.' ] ].
	modele colonnes do: [ :colonne |
		uneLigne lues at: colonne ifPresent: [ :valeur |
			((self colonnesCle includes: colonne) not and: [
				 colonne estVerification not and: [
					 (self estVide: valeur) not and: [ (colonne estModifiableDans: existant) and: [ (colonne lire: existant) ~= valeur ] ] ] ]) ifTrue: [
				uneLigne changements at: colonne put: valeur ] ] ].
	uneLigne changements ifEmpty: [ ^ uneLigne setStatut: #identique element: existant remarque: 'Identique dans l''étude' ].
	uneLigne setStatut: #doublon element: existant remarque: (', ' join: (uneLigne changements associations collect: [ :paire |
				  paire key nom , ' : ' , (paire key texteDe: (paire key lire: existant)) , ' → ' , (paire key texteDe: paire value) ]))
]

{ #category : 'analysing' }
EbiosRMImport >> analyserColonnes [

	correspondances := OrderedDictionary new.
	erreurs := OrderedCollection new.
	avertissements := modele notes asOrderedCollection.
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
	compte := [ :unStatut | (donnees lignes count: [ :each | each statut = unStatut and: [ (ecartees includes: each) not ] ]) ].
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
	ecartees ifNotEmpty: [ parties add: ecartees size printString , ' écartée(s)' ].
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
				ifTrue: [ ligne element: (self ajouter: ligne) ]
				ifFalse: [ ligne changements keysAndValuesDo: [ :colonne :valeur | colonne ecrire: valeur dans: ligne element ] ] ].
		activite ifNotNil: [ modele racine proposer: (aFaire collect: [ :ligne | ligne element ]) activite: activite ] ].
	^ aFaire size
]

{ #category : 'private' }
EbiosRMImport >> ajouter: uneLigne [

	| element |
	element := modele creer.
	"In the order of the model: a column may depend on an earlier one, whatever the order of the file."
	modele colonnes do: [ :colonne | uneLigne lues at: colonne ifPresent: [ :valeur | colonne ecrire: valeur dans: element ] ].
	modele ajouter: element.
	^ element
]

{ #category : 'initialization' }
EbiosRMImport >> initialize [

	super initialize.
	politique := #conserver.
	ecartees := IdentitySet new.
	erreurs := OrderedCollection new.
	avertissements := OrderedCollection new
]

{ #category : 'accessing' }
EbiosRMImport >> libelle [
	"Answer the name of the action in the journal: « Importer des actions élémentaires (actions.csv) »."

	self estReponse ifTrue: [ ^ 'Reprendre la réponse d''un robot' ].
	^ modele titre , ' (' , donnees nomFichier , ')'
]

{ #category : 'accessing' }
EbiosRMImport >> lignes [

	^ donnees lignes
]

{ #category : 'accessing' }
EbiosRMImport >> lignesAImporter [

	^ donnees lignes select: [ :each | (ecartees includes: each) not and: [ self estImportable: each ] ]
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
	modele := unModele choisirPour: desDonnees colonnes.
	politique := modele politiqueInitiale
]

{ #category : 'accessing' }
EbiosRMImport >> phraseNonImportees: unNombre [
	"What the preview tells when unNombre rows are in error."

	^ unNombre printString , ' ligne(s) en erreur ne seront pas importées : filtrez « Suite donnée » sur « Non importée » pour les voir.'
]

{ #category : 'accessing' }
EbiosRMImport >> peutMettreAJour [
	"Whether the user chooses what becomes of the elements already in the study."

	^ true
]

{ #category : 'private' }
EbiosRMImport >> cleDe: unBlocDeLecture colonnes: desColonnes [
	"The key of an element or of a row: unBlocDeLecture answers the value of a column."

	^ String streamContents: [ :s |
		  desColonnes withIndexDo: [ :colonne :i |
			  | valeur |
			  valeur := unBlocDeLecture value: colonne.
			  i > 1 ifTrue: [ s nextPut: Character lf ].
			  s nextPutAll: (EbiosRMColonneImport normaliser: (i = 1 ifTrue: [ valeur asString ] ifFalse: [ colonne texteDe: valeur ])) ] ]
]

{ #category : 'private' }
EbiosRMImport >> colonnesCle [
	"The columns of the key that the file has; the main one is there, or nothing is imported."

	^ modele colonnesCle select: [ :each | each == modele cle or: [ correspondances includes: each ] ]
]

{ #category : 'private' }
EbiosRMImport >> refuser: uneLigne pour: uneRaison [

	uneLigne ajouterErreur: uneRaison.
	uneLigne setStatut: #erreur element: nil remarque: uneRaison
]

{ #category : 'private' }
EbiosRMImport >> valeursParNom: uneLigne [

	| valeurs |
	valeurs := Dictionary new.
	uneLigne lues keysAndValuesDo: [ :colonne :valeur | valeurs at: colonne nom put: valeur ].
	^ valeurs
]

{ #category : 'robot' }
EbiosRMImport >> proposeParRobot: unCode [
	"The file is the answer of a robot for the activity unCode (J71): the user takes or leaves each row, and what is imported is marked « à valider »."

	activite := unCode
]

{ #category : 'robot' }
EbiosRMImport >> estReponse [

	^ activite notNil
]

{ #category : 'robot' }
EbiosRMImport >> estImportable: uneLigne [

	^ uneLigne statut = #nouvelle or: [ uneLigne statut = #doublon and: [ politique = #mettreAJour ] ]
]

{ #category : 'robot' }
EbiosRMImport >> choixDe: uneLigne [
	"true: taken, false: left out by the user, nil: nothing to choose."

	(ecartees includes: uneLigne) ifTrue: [ ^ false ].
	^ (self estImportable: uneLigne) ifTrue: [ true ] ifFalse: [ nil ]
]

{ #category : 'robot' }
EbiosRMImport >> basculer: uneLigne [

	(self choixDe: uneLigne) ifNil: [ ^ self ].
	(ecartees includes: uneLigne) ifTrue: [ ecartees remove: uneLigne ] ifFalse: [ ecartees add: uneLigne ]
]

{ #category : 'robot' }
EbiosRMImport >> detailDe: uneLigne [
	"The whole row, to read before taking it."

	^ String cr join: (uneLigne valeurs associations reject: [ :a | a value isEmpty ] thenCollect: [ :a | a key , ' : ' , a value ])
]
