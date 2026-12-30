"
I import a file of linked tables (EbiosRMSchemaLie, J66) into a study.

	import := EbiosRMImportLie texte: leTexte etude: etude.
	import analyser.
	import erreurs.		""""« Ligne 12, scenariosStrategiques 2 (« Vol »), chemins 1, evenements 3, partiePrenante : aucun élément ne s'appelle « F9 ». »""""
	import lignes.		""""the preview: each element with what becomes of it""""
	import importer.	""""one action of the journal: one undo takes it all back""""

It is all or nothing: with one error, nothing is imported, since other elements may refer to the one in error. An element whose name is already in the study is kept as it is, and the links of the file go to it; so a file can be imported twice, or complete a study.
A link gives the name of an element of the study or of the file, or the reference of an element of the study (« VM1 », « VM1 – Recherche »). A name without case nor accents is enough.

I build the new elements outside the study, then add them. I answer what the preview (EbiosRMDemandeImport) asks to an EbiosRMImport: #donnees and #modele are myself.
"
Class {
	#name : 'EbiosRMImportLie',
	#superclass : 'Object',
	#instVars : [
		'reponse',
		'ecartes',
		'objets',
		'texte',
		'etude',
		'nomFichier',
		'schema',
		'lignes',
		'erreurs',
		'avertissements',
		'nouveaux',
		'aAjouter',
		'cadreAEcrire',
		'positions',
		'erreursCourantes',
		'proprietaireDuChemin',
		'cles',
		'numeros',
		'finsDeLigne'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'accessing' }
EbiosRMImportLie class >> format [

	^ 'import-ebios-rm'
]

{ #category : 'instance creation' }
EbiosRMImportLie class >> texte: unTexte etude: uneEtude [

	^ self new setTexte: unTexte etude: uneEtude
]

{ #category : 'instance creation' }
EbiosRMImportLie class >> lireFichier: aFileReference etude: uneEtude [

	"Signal EbiosRMFichierIllisible if the file is not readable JSON."

	aFileReference size > EbiosRMDonneesImport tailleMaximale ifTrue: [ EbiosRMFichierIllisible signal: 'Ce fichier est trop volumineux pour un import.' ].
	^ (self texte: (EbiosRMLecteurCsv decoder: (aFileReference binaryReadStreamDo: [ :s | s upToEnd ])) etude: uneEtude)
		  nomFichier: aFileReference basename;
		  yourself
]

{ #category : 'initialization' }
EbiosRMImportLie >> setTexte: unTexte etude: uneEtude [

	texte := unTexte withUnixLineEndings.
	etude := uneEtude.
	schema := EbiosRMSchemaLie pour: uneEtude.
	reponse := false.
	ecartes := Set new.
	self vider
]

{ #category : 'initialization' }
EbiosRMImportLie >> vider [

	objets := IdentityDictionary new.
	lignes := OrderedCollection new.
	erreurs := OrderedCollection new.
	avertissements := OrderedCollection new.
	nouveaux := Dictionary new.
	aAjouter := OrderedCollection new.
	cadreAEcrire := OrderedCollection new.
	proprietaireDuChemin := IdentityDictionary new.
	cles := IdentityDictionary new.
	erreursCourantes := OrderedCollection new
]

{ #category : 'accessing' }
EbiosRMImportLie >> nomFichier [

	^ nomFichier ifNil: [ 'fichier' ]
]

{ #category : 'accessing' }
EbiosRMImportLie >> nomFichier: unNom [

	nomFichier := unNom
]

{ #category : 'accessing' }
EbiosRMImportLie >> lignes [

	^ lignes
]

{ #category : 'accessing' }
EbiosRMImportLie >> erreurs [

	^ erreurs
]

{ #category : 'accessing' }
EbiosRMImportLie >> avertissements [

	^ avertissements
]

{ #category : 'preview' }
EbiosRMImportLie >> donnees [

	^ self
]

{ #category : 'preview' }
EbiosRMImportLie >> modele [

	^ self
]

{ #category : 'preview' }
EbiosRMImportLie >> titre [

	^ 'Importer plusieurs tableaux'
]

{ #category : 'preview' }
EbiosRMImportLie >> colonnes [

	^ #( 'Tableau' 'Élément' )
]

{ #category : 'preview' }
EbiosRMImportLie >> provenance [

	^ #(  )
]

{ #category : 'preview' }
EbiosRMImportLie >> politique [

	"Only #conserver: what is in the study stays as it is."

	^ #conserver
]

{ #category : 'preview' }
EbiosRMImportLie >> actionDe: uneLigne [

	uneLigne statut = #ecartee ifTrue: [ ^ 'Écarté' ].
	uneLigne statut = #erreur ifTrue: [ ^ self estReponse ifTrue: [ 'Non importé' ] ifFalse: [ 'En erreur' ] ].
	uneLigne statut = #identique ifTrue: [ ^ 'Déjà présent, gardé' ].
	^ erreurs ifEmpty: [ 'Ajouté' ] ifNotEmpty: [ 'En attente' ]
]

{ #category : 'preview' }
EbiosRMImportLie >> phraseNonImportees: unNombre [

	self estReponse ifTrue: [ ^ unNombre printString , ' proposition(s) en erreur ne seront pas importées : la colonne « Remarque » dit pourquoi.' ].
	^ 'Rien ne sera importé tant qu''il reste une erreur : corrigez le fichier, puis recommencez.'
]

{ #category : 'preview' }
EbiosRMImportLie >> bilan [

	| compte parties |
	compte := [ :statut | lignes count: [ :each | each statut = statut ] ].
	parties := OrderedCollection new.
	{ (#nouvelle -> (erreurs ifEmpty: [ ' ajouté(s)' ] ifNotEmpty: [ ' en attente' ])).
	  (#identique -> ' déjà présent(s), gardé(s) tel(s) quel(s)').
	  (#ecartee -> ' écarté(s)').
	  (#erreur -> ' en erreur') } do: [ :paire |
		(compte value: paire key) > 0 ifTrue: [ parties add: (compte value: paire key) printString , paire value ] ].
	^ lignes size printString , (lignes size > 1 ifTrue: [ ' éléments lus' ] ifFalse: [ ' élément lu' ])
	  , (parties ifEmpty: [ '' ] ifNotEmpty: [ ' : ' , (', ' join: parties) ]) , '.'
]

{ #category : 'actions' }
EbiosRMImportLie >> numeroter: unElement [
	"The study looks for the next free reference among all its elements: here, only once for each prefix."

	| prefixe numero |
	(unElement isKindOf: EbiosRMObjet) ifFalse: [ ^ self ].
	prefixe := unElement prefixeReference.
	numero := numeros
		          at: prefixe
		          ifPresent: [ :n | n + 1 ]
		          ifAbsent: [ ((etude prochaineReference: prefixe) allButFirst: prefixe size) asInteger ].
	numeros at: prefixe put: numero.
	unElement reference: prefixe , numero printString
]

{ #category : 'actions' }
EbiosRMImportLie >> peutImporter [

	^ erreurs isEmpty and: [ aAjouter notEmpty or: [ cadreAEcrire notEmpty ] ]
]

{ #category : 'actions' }
EbiosRMImportLie >> importer [

	"Do the import as one action, and answer the number of elements added."

	self peutImporter ifFalse: [ self error: 'Import impossible : ' , (erreurs ifEmpty: [ 'rien à importer' ] ifNotEmpty: [ erreurs first ]) ].
	numeros := Dictionary new.
	etude executer: (self estReponse ifTrue: [ 'Reprendre la réponse d''un robot' ] ifFalse: [ self titre , ' (' , self nomFichier , ')' ]) pendant: [
		cadreAEcrire do: [ :paire | paire key ecrire: paire value dans: etude ].
		aAjouter do: [ :paire | self ajouter: paire value dans: paire key de: etude ].
		self estReponse ifTrue: [
			(aAjouter collect: [ :paire | paire value ]) do: [ :e | etude proposer: { e } activite: e class activite ] ] ].
	^ aAjouter size
]

{ #category : 'actions' }
EbiosRMImportLie >> ajouter: unElement dans: uneListe de: unProprietaire [

	"The components are added one by one after their owner, so that each one gets its reference."

	| composants |
	composants := unElement class composants collect: [ :nom |
		              | attribut liste |
		              attribut := unElement class slotNamed: nom.
		              liste := (attribut read: unElement) ifNil: [ #(  ) ].
		              attribut write: #(  ) to: unElement.
		              nom -> liste ].
	self numeroter: unElement.
	unProprietaire ajouter: unElement dans: uneListe.
	composants do: [ :paire | paire value do: [ :each | self ajouter: each dans: paire key de: unElement ] ]
]

{ #category : 'analysing' }
EbiosRMImportLie >> analyser [

	| document inconnues |
	self vider.
	document := self lireDocument.
	document isDictionary ifFalse: [ ^ erreurs add: 'Le fichier doit contenir un objet JSON, entre accolades, avec une liste par tableau.' ].
	((document at: 'format' ifAbsent: [ self class format ]) = self class format and: [ (document at: 'version' ifAbsent: [ 1 ]) = 1 ]) ifFalse: [
		^ erreurs add: 'Ce fichier n''est pas un import de plusieurs tableaux, ou il vient d''une version plus récente de l''application.' ].
	inconnues := document keys reject: [ :cle | ((self estReponse ifTrue: [ #( 'format' 'version' ) ] ifFalse: [ #( 'format' 'version' 'cadre' ) ]) includes: cle) or: [ EbiosRMSchemaLie toutesLesSections includes: cle asSymbol ] ].
	inconnues do: [ :cle | avertissements add: '« ' , cle , ' » n''est pas un tableau connu : il n''est pas importé.' ].
	document size - inconnues size - (#( 'format' 'version' ) count: [ :cle | document includesKey: cle ]) = 0 ifTrue: [
		^ erreurs add: 'Le fichier ne contient aucun tableau connu.' ].
	self estReponse ifFalse: [ document at: 'cadre' ifPresent: [ :objet | self analyserCadre: objet ] ].
	EbiosRMSchemaLie toutesLesSections do: [ :nom | document at: nom asString ifPresent: [ :liste | self analyserSection: nom liste: liste ] ]
]

{ #category : 'analysing' }
EbiosRMImportLie >> lireDocument [

	| lecteur |
	lecteur := [ EbiosRMLecteurJson lireTableau: texte ]
		           on: STONReaderError
		           do: [ :e |
			           EbiosRMFichierIllisible signal: (e streamPosition
					            ifNil: [ 'Ce fichier n''est pas du JSON valide.' ]
					            ifNotNil: [ :position | 'Ligne ' , (self ligneDe: position) printString , ' : ce fichier n''est pas du JSON valide à cet endroit.' ]) ].
	positions := lecteur positions.
	^ lecteur document
]

{ #category : 'analysing' }
EbiosRMImportLie >> ligneDe: unePosition [

	^ EbiosRMDonneesImport ligneDe: unePosition dans: texte
]

{ #category : 'analysing' }
EbiosRMImportLie >> numeroDe: unObjet [

	"Counting the lines from the start of the text for each element would be slow in a long file."

	| position |
	position := positions at: unObjet ifAbsent: [ 0 ].
	finsDeLigne ifNil: [ finsDeLigne := (1 to: texte size) select: [ :i | (texte at: i) = Character lf ] ].
	^ (finsDeLigne findLast: [ :i | i <= position ]) + 1
]

{ #category : 'analysing' }
EbiosRMImportLie >> analyserCadre: unObjet [

	"A field of the frame that the study already gives stays as it is."

	| ligne avant |
	erreursCourantes := OrderedCollection new.
	unObjet isDictionary ifFalse: [ ^ erreurs add: '« cadre » doit être un objet, entre accolades.' ].
	self signalerInconnus: unObjet champs: schema cadre dans: 'cadre'.
	avant := OrderedCollection new.
	schema cadre do: [ :champ |
		| valeur actuelle |
		valeur := self valeur: champ de: unObjet lieu: ''.
		actuelle := champ lire: etude.
		(self estVide: valeur) ifFalse: [
			(self estVide: actuelle)
				ifTrue: [ cadreAEcrire add: champ -> valeur ]
				ifFalse: [ actuelle = valeur ifFalse: [ avant add: champ nom ] ] ] ].
	ligne := self ligne: 'cadre' nom: '' objet: unObjet.
	erreursCourantes ifNotEmpty: [ ^ self refuser: ligne lieu: 'cadre' ].
	ligne
		setStatut: (cadreAEcrire ifEmpty: [ #identique ] ifNotEmpty: [ #nouvelle ])
		element: etude
		remarque: (avant ifEmpty: [ '' ] ifNotEmpty: [ 'Déjà renseigné dans l''étude, gardé : ' , (', ' join: avant) ])
]

{ #category : 'analysing' }
EbiosRMImportLie >> analyserSection: unNom liste: uneListe [

	| type vus |
	uneListe isArray ifFalse: [ ^ erreurs add: '« ' , unNom , ' » doit être une liste, entre crochets.' ].
	type := schema type: unNom.
	vus := Dictionary new.
	uneListe doWithIndex: [ :objet :i |
		| element ligne lieu existant |
		erreursCourantes := OrderedCollection new.
		lieu := unNom , ' ' , i printString.
		objet isDictionary
			ifFalse: [
				ligne := self ligne: unNom nom: '' objet: objet.
				erreursCourantes add: ' : un objet entre accolades est attendu' ]
			ifTrue: [
				self signalerInconnus: objet champs: type champs dans: unNom.
				element := self element: type depuis: objet lieu: ''.
				ligne := self ligne: unNom nom: (type nomDe: element) objet: objet.
				(ecartes includes: unNom -> i) ifFalse: [ vus at: (self cleDe: element type: type) ifPresent: [ :rang |
					(type nomDe: element) ifNotEmpty: [ erreursCourantes add: ' : même nom que l''élément ' , rang printString , ' de ce tableau' ] ].
					vus at: (self cleDe: element type: type) ifAbsentPut: [ i ] ].
				lieu := lieu , ((type nomDe: element) ifEmpty: [ '' ] ifNotEmpty: [ :nom | ' (« ' , nom , ' »)' ]).
				existant := type candidats detect: [ :e | (self cleDe: e type: type) = (self cleDe: element type: type) ] ifNone: [ nil ] ].
		(ecartes includes: unNom -> i) ifTrue: [
			erreursCourantes := OrderedCollection new.
			ligne setStatut: #ecartee element: nil remarque: '' ] ifFalse: [ erreursCourantes
			ifNotEmpty: [
				(element notNil and: [ self estReponse not ]) ifTrue: [ existant ifNil: [ self retenir: element type: unNom ] ].
				self refuser: ligne lieu: lieu ]
			ifEmpty: [
				existant
					ifNotNil: [ ligne setStatut: #identique element: existant remarque: 'Cet élément garde ses valeurs actuelles' ]
					ifNil: [
						self retenir: element type: unNom.
						aAjouter add: unNom -> element.
						ligne setStatut: #nouvelle element: element remarque: (self contenuDe: element).
						self estReponse ifTrue: [ self avertirDesCitations: element ligne: ligne ] ] ] ].
		objets at: ligne put: { unNom -> i. objet } ]
]

{ #category : 'analysing' }
EbiosRMImportLie >> cleDe: unElement type: unType [

	"A targeted objective may be that of several risk origins."

	| nom |
	nom := self nomNormalise: unElement type: unType.
	^ unType nom = #couples ifTrue: [ { nom. unElement source } ] ifFalse: [ { nom } ]
]

{ #category : 'analysing' }
EbiosRMImportLie >> nomNormalise: unElement type: unType [
	"Kept: each link looks at the names of a whole table. The names do not change during an analysis."

	^ cles at: unElement ifAbsentPut: [ EbiosRMColonneImport normaliser: (unType nomDe: unElement) ]
]

{ #category : 'analysing' }
EbiosRMImportLie >> retenir: unElement type: unNom [

	"From now on, a link of the file can designate unElement, and its components."

	(nouveaux at: unNom ifAbsentPut: [ OrderedCollection new ]) add: unElement.
	unNom = #scenariosStrategiques ifTrue: [
		unElement chemins do: [ :c |
			proprietaireDuChemin at: c put: unElement.
			(nouveaux at: #chemins ifAbsentPut: [ OrderedCollection new ]) add: c ] ]
]

{ #category : 'analysing' }
EbiosRMImportLie >> contenuDe: unElement [

	"« 2 chemin(s), 3 … », for the preview."

	| comptes |
	comptes := unElement class composants
		           collect: [ :nom | nom -> (((unElement class slotNamed: nom) read: unElement) ifNil: [ #(  ) ]) size ]
		           thenReject: [ :paire | paire value = 0 ].
	^ ', ' join: (comptes collect: [ :paire | paire value printString , ' ' , (paire value = 1 ifTrue: [ paire key allButLast ] ifFalse: [ paire key asString ]) ])
]

{ #category : 'analysing' }
EbiosRMImportLie >> ligne: unTableau nom: unNom objet: unObjet [

	| ligne |
	ligne := EbiosRMLigneImport numero: (self numeroDe: unObjet).
	ligne valeurs at: 'Tableau' put: (EbiosRMSchemaLie titreDe: unTableau); at: 'Élément' put: unNom.
	^ lignes add: ligne
]

{ #category : 'analysing' }
EbiosRMImportLie >> refuser: uneLigne lieu: unLieu [

	uneLigne setStatut: #erreur element: nil remarque: (' ; ' join: (erreursCourantes collect: [ :e | (e trimLeft: [ :c | ' ,:' includes: c ]) ])).
	self estReponse ifTrue: [ ^ self ].
	erreursCourantes do: [ :e | erreurs add: 'Ligne ' , uneLigne numero printString , ', ' , unLieu , e , '.' ]
]

{ #category : 'analysing' }
EbiosRMImportLie >> signalerInconnus: unObjet champs: desChamps dans: unNom [

	unObjet keysDo: [ :cle |
		(desChamps anySatisfy: [ :c | c nom = cle ]) ifFalse: [
			| message |
			message := '« ' , cle , ' » n''est pas un champ de « ' , unNom , ' » : il n''est pas importé.'.
			(avertissements includes: message) ifFalse: [ avertissements add: message ] ] ]
]

{ #category : 'elements' }
EbiosRMImportLie >> element: unType depuis: unObjet lieu: unLieu [

	"Answer a new element, outside the study. What is wrong goes to erreursCourantes."

	| element |
	element := unType classe new.
	unType champs do: [ :champ |
		| valeur |
		valeur := champ genre = #composants
			          ifTrue: [ self composants: champ de: unObjet proprietaire: element lieu: unLieu ]
			          ifFalse: [
				          champ genre = #freres
					          ifTrue: [ (element respondsTo: #modes) ifTrue: [ self freres: champ de: unObjet parmi: element actions lieu: unLieu ] ifFalse: [ nil ] ]
					          ifFalse: [ self valeur: champ de: unObjet lieu: unLieu ] ].
		(self estVide: valeur) ifFalse: [ champ ecrire: valeur dans: element ] ].
	self verifier: element lieu: unLieu.
	^ element
]

{ #category : 'elements' }
EbiosRMImportLie >> composants: unChamp de: unObjet proprietaire: unElement lieu: unLieu [

	| objets type elements |
	objets := unObjet at: unChamp nom ifAbsent: [ ^ nil ].
	objets ifNil: [ ^ nil ].
	(objets isArray and: [ objets allSatisfy: [ :o | o isDictionary ] ]) ifFalse: [
		erreursCourantes add: unLieu , ', ' , unChamp nom , ' : une liste d''objets est attendue'.
		^ nil ].
	type := schema type: unChamp cible.
	objets do: [ :o | self signalerInconnus: o champs: type champs dans: unChamp nom ].
	elements := objets withIndexCollect: [ :o :i | self element: type depuis: o lieu: unLieu , ', ' , unChamp nom , ' ' , i printString ].
	(unElement isKindOf: EbiosRMReferentiel) ifTrue: [ elements do: [ :e | e setReferentiel: unElement ] ].
	(unElement isKindOf: EbiosRMScenarioOperationnel) ifTrue: [ self relier: elements de: unElement champ: unChamp objets: objets lieu: unLieu ].
	^ elements asArray
]

{ #category : 'elements' }
EbiosRMImportLie >> relier: desElements de: unScenario champ: unChamp objets: desObjets lieu: unLieu [

	"The components of an operational scenario refer to its actions, once these are all read."

	| actions |
	unChamp nom = 'actions' ifTrue: [ unChamp ecrire: desElements asArray dans: unScenario ].
	actions := unScenario actions.
	(schema type: unChamp cible) champs select: [ :c | c genre = #freres ] thenDo: [ :c |
		desElements with: desObjets do: [ :element :objet |
			| lieu liste |
			lieu := unLieu , ', ' , unChamp nom , ' ' , (desElements identityIndexOf: element) printString.
			liste := (self freres: c de: objet parmi: actions lieu: lieu) ifNil: [ #(  ) ].
			c nom = 'predecesseurs'
				ifFalse: [ c ecrire: liste dans: element ]
				ifTrue: [
					[ unScenario predecesseursDe: element sont: liste ]
						on: EbiosRMSaisieInvalide
						do: [ :e | erreursCourantes add: lieu , ', predecesseurs : ' , (self sansPoint: e messageText) ] ] ] ]
]

{ #category : 'elements' }
EbiosRMImportLie >> verifier: unElement lieu: unLieu [

	"What no rule of a single field tells."

	(unElement isKindOf: EbiosRMScenarioOperationnel) ifTrue: [ ^ self verifierChemin: unElement attribut: #scenarioStrategique garder: true lieu: unLieu ].
	(unElement isKindOf: EbiosRMRisque) ifTrue: [
		unElement estIntentionnel ifTrue: [
			{ (#graviteDirecte -> 'gravite'). (#vraisemblanceDirecte -> 'vraisemblance') } do: [ :paire |
				((unElement class slotNamed: paire key) read: unElement) ifNotNil: [
					erreursCourantes add: unLieu , ', ' , paire value , ' : celle d''un scénario ou d''un chemin se calcule' ] ] ].
		^ self verifierChemin: unElement attribut: #scenario garder: false lieu: unLieu ].
	(unElement isKindOf: EbiosRMCouple) ifTrue: [
		(unElement source isNil and: [ erreursCourantes isEmpty ]) ifTrue: [ erreursCourantes add: unLieu , ', source : ce champ est obligatoire' ] ].
	(unElement isKindOf: EbiosRMPositionRisque) ifTrue: [
		(unElement risque isNil and: [ erreursCourantes isEmpty ]) ifTrue: [ erreursCourantes add: unLieu , ', risque : ce champ est obligatoire' ] ].
	(unElement isKindOf: EbiosRMMesure) ifTrue: [
		(((unElement class slotNamed: #avancement) read: unElement) notNil and: [ unElement statut ~= 'En cours' ]) ifTrue: [
			erreursCourantes add: unLieu , ', avancement : il ne se donne que pour une mesure « En cours »' ] ].
	(unElement isKindOf: EbiosRMEvenementStrategique) ifTrue: [
		(unElement partiePrenante notNil and: [ unElement evenementRedoute notNil ]) ifTrue: [
			erreursCourantes add: unLieu , ' : une partie prenante ou un événement redouté, pas les deux' ] ]
]

{ #category : 'elements' }
EbiosRMImportLie >> verifierChemin: unElement attribut: unNom garder: aBoolean lieu: unLieu [

	"A path belongs to one scenario. An operational scenario keeps both, a risk only one of them."

	| attribut scenario proprietaire |
	unElement chemin ifNil: [ ^ self ].
	attribut := unElement class slotNamed: unNom.
	scenario := attribut read: unElement.
	proprietaire := self scenarioDe: unElement chemin.
	(scenario notNil and: [ scenario ~~ proprietaire ]) ifTrue: [
		^ erreursCourantes add: unLieu , ', chemin : il n''appartient pas au scénario « ' , scenario libelle , ' »' ].
	attribut write: (aBoolean ifTrue: [ proprietaire ] ifFalse: [ nil ]) to: unElement
]

{ #category : 'elements' }
EbiosRMImportLie >> scenarioDe: unChemin [

	^ proprietaireDuChemin at: unChemin ifAbsent: [ etude scenarioDe: unChemin ]
]

{ #category : 'values' }
EbiosRMImportLie >> estVide: uneValeur [

	^ uneValeur isNil or: [ uneValeur isCollection and: [ uneValeur isEmpty ] ]
]

{ #category : 'values' }
EbiosRMImportLie >> sansPoint: unTexte [

	^ (unTexte endsWith: '.') ifTrue: [ unTexte allButLast ] ifFalse: [ unTexte ]
]

{ #category : 'values' }
EbiosRMImportLie >> valeur: unChamp de: unObjet lieu: unLieu [

	| brut lieu |
	lieu := unLieu , ', ' , unChamp nom.
	brut := unObjet at: unChamp nom ifAbsent: [ nil ].
	unChamp genre = #valeur ifTrue: [ ^ self lire: brut regle: unChamp regle lieu: lieu ].
	brut ifNil: [ ^ nil ].
	unChamp genre = #lien ifTrue: [ ^ self lien: brut type: unChamp cible lieu: lieu objet: unObjet ].
	unChamp genre = #roles ifTrue: [ ^ self roles: brut lieu: lieu ].
	brut isString ifTrue: [ brut := brut trimBoth ifEmpty: [ #(  ) ] ifNotEmpty: [ :t | { t } ] ].
	brut isArray ifFalse: [
		erreursCourantes add: lieu , ' : une liste est attendue, entre crochets'.
		^ nil ].
	unChamp genre = #textes ifTrue: [ ^ ((brut collect: [ :t | self lire: t regle: unChamp regle lieu: lieu ]) reject: [ :t | self estVide: t ]) asOrderedCollection removeDuplicates; asArray ].
	^ ((brut collect: [ :t | self lien: t type: unChamp cible lieu: lieu objet: unObjet ]) reject: [ :e | e isNil ]) asOrderedCollection removeDuplicates; asArray
]

{ #category : 'values' }
EbiosRMImportLie >> lire: uneValeur regle: uneRegle lieu: unLieu [

	| lu |
	lu := EbiosRMDonneesImport texteJson: uneValeur ifInvalide: [
		      erreursCourantes add: unLieu , ' : un texte ou un nombre est attendu, pas une liste ni un objet'.
		      ^ nil ].
	"A robot left a space before a name (J70)."
	lu isString ifTrue: [ lu := lu trimBoth ].
	^ [ uneRegle analyser: lu ] on: EbiosRMSaisieInvalide do: [ :e |
		  erreursCourantes add: unLieu , ' : ' , (self sansPoint: e messageText).
		  nil ]
]

{ #category : 'values' }
EbiosRMImportLie >> roles: uneListe lieu: unLieu [

	"Five letters, one per workshop; an empty text for none."

	| roles |
	((uneListe isArray and: [ uneListe size = 5 ]) and: [ uneListe allSatisfy: [ :r | r isNil or: [ r isString ] ] ]) ifFalse: [
		erreursCourantes add: unLieu , ' : cinq valeurs sont attendues, une par atelier (R, A, C, I ou un texte vide)'.
		^ nil ].
	roles := uneListe collect: [ :r | (r ifNil: [ '' ]) trimBoth asUppercase ].
	roles do: [ :r |
		(r isEmpty or: [ EbiosRMParticipant roles includesKey: r ]) ifFalse: [
			erreursCourantes add: unLieu , ' : « ' , r , ' » n''est ni R, ni A, ni C, ni I'.
			^ nil ] ].
	(roles allSatisfy: [ :r | r isEmpty ]) ifTrue: [ ^ nil ].
	^ roles collect: [ :r | r ifEmpty: [ nil ] ]
]

{ #category : 'links' }
EbiosRMImportLie >> lien: uneValeur type: unType lieu: unLieu objet: unObjet [

	| nom type candidats trouves |
	uneValeur ifNil: [ ^ nil ].
	uneValeur isString ifFalse: [
		erreursCourantes add: unLieu , ' : le nom d''un élément est attendu'.
		^ nil ].
	nom := uneValeur trimBoth.
	nom ifEmpty: [ ^ nil ].
	type := schema type: unType.
	candidats := self candidats: unType.
	unType = #chemins ifTrue: [ candidats := self chemins: candidats nommesPar: nom objet: unObjet ].
	trouves := self trouver: nom type: type parmi: candidats.
	trouves size = 1 ifTrue: [ ^ trouves first ].
	erreursCourantes add: unLieu , (trouves isEmpty
			 ifTrue: [ ' : aucun élément ne s''appelle « ' , nom , ' »' ]
			 ifFalse: [ ' : plusieurs éléments s''appellent « ' , nom , ' »' , (unType = #chemins ifTrue: [ ' ; écrivez « scénario > chemin »' ] ifFalse: [ ' ; donnez la référence' ]) ]).
	^ nil
]

{ #category : 'links' }
EbiosRMImportLie >> candidats: unType [

	| autres |
	autres := unType = #elements
		          ifTrue: [ #( #valeursMetier #biensSupports #partiesPrenantes ) flatCollect: [ :t | nouveaux at: t ifAbsent: [ #(  ) ] ] ]
		          ifFalse: [ nouveaux at: unType ifAbsent: [ #(  ) ] ].
	^ (schema type: unType) candidats asArray , autres asArray
]

{ #category : 'links' }
EbiosRMImportLie >> chemins: desChemins nommesPar: unNom objet: unObjet [

	"Two scenarios may have paths of the same name: the scenario given beside the path decides."

	| nomScenario cle |
	nomScenario := (unNom includesSubstring: ' > ')
		               ifTrue: [ unNom copyFrom: 1 to: (unNom indexOfSubCollection: ' > ') - 1 ]
		               ifFalse: [ unObjet at: 'scenarioStrategique' ifAbsent: [ unObjet at: 'scenario' ifAbsent: [ nil ] ] ].
	nomScenario isString ifFalse: [ ^ desChemins ].
	cle := self trouver: nomScenario type: (schema type: #scenariosStrategiques) parmi: (self candidats: #scenariosStrategiques).
	cle size = 1 ifFalse: [ ^ desChemins ].
	^ desChemins select: [ :c | (self scenarioDe: c) == cle first ]
]

{ #category : 'links' }
EbiosRMImportLie >> trouver: unNom type: unType parmi: desElements [

	"By the name; else by the reference that starts the text: « VM1 », « VM1 – Recherche », « SR1 / OV2 »."

	| cle trouves court mots |
	cle := EbiosRMColonneImport normaliser: unNom.
	trouves := desElements select: [ :e | (self nomNormalise: e type: unType) = cle ].
	trouves ifNotEmpty: [ ^ trouves ].
	(unType nom = #chemins and: [ unNom includesSubstring: ' > ' ]) ifTrue: [
		court := EbiosRMColonneImport normaliser: (unNom copyFrom: (unNom indexOfSubCollection: ' > ') + 3 to: unNom size).
		^ desElements select: [ :e | (self nomNormalise: e type: unType) = court ] ].
	mots := (cle substrings: ' /:-–—(),') asOrderedCollection.
	mots := mots first: ((mots findFirst: [ :mot | (self estReference: mot) not ]) in: [ :rang | rang = 0 ifTrue: [ mots size ] ifFalse: [ rang - 1 ] ]).
	^ desElements select: [ :e | (e respondsTo: #reference) and: [ e reference notNil and: [ mots includes: (EbiosRMColonneImport normaliser: e reference) ] ] ]
]

{ #category : 'links' }
EbiosRMImportLie >> estReference: unMot [
	"« vm1 »: letters, then digits."

	| lettres |
	lettres := unMot copyWithoutAll: '0123456789'.
	^ lettres notEmpty and: [ lettres size < unMot size and: [ (unMot beginsWith: lettres) and: [ lettres allSatisfy: [ :c | c isLetter ] ] ] ]
]

{ #category : 'links' }
EbiosRMImportLie >> freres: unChamp de: unObjet parmi: desActions lieu: unLieu [
	"Actions of the same scenario, by their names or their ranks."

	| liste lieu type |
	liste := unObjet at: unChamp nom ifAbsent: [ nil ].
	liste ifNil: [ ^ nil ].
	lieu := unLieu , ', ' , unChamp nom.
	(liste isString or: [ liste isInteger ]) ifTrue: [ liste := { liste } ].
	liste isArray ifFalse: [
		erreursCourantes add: lieu , ' : une liste est attendue, entre crochets'.
		^ nil ].
	type := schema type: #actions.
	liste := liste collect: [ :each |
		         | trouves |
		         trouves := each isInteger
			                    ifTrue: [ (each between: 1 and: desActions size) ifTrue: [ { (desActions at: each) } ] ifFalse: [ #(  ) ] ]
			                    ifFalse: [ each isString ifTrue: [ self trouver: each type: type parmi: desActions ] ifFalse: [ #(  ) ] ].
		         trouves size = 1
			         ifTrue: [ trouves first ]
			         ifFalse: [
				         erreursCourantes add: lieu , ' : ' , (trouves isEmpty
						          ifTrue: [ 'aucune action du scénario ne correspond à « ' , each asString , ' »' ]
						          ifFalse: [ 'plusieurs actions s''appellent « ' , each asString , ' » ; donnez leur rang' ]).
				         nil ] ].
	^ (liste reject: [ :each | each isNil ]) asOrderedCollection removeDuplicates; asArray
]

{ #category : 'preview' }
EbiosRMImportLie >> peutMettreAJour [
	"What is in the study stays as it is (T80)."

	^ false
]

{ #category : 'robot' }
EbiosRMImportLie >> proposeParRobot [
	"The text is the answer of a robot (J71): the user takes or leaves each element, one in error does not stop the others, and what is imported is marked « à valider ». Without this, a file is imported whole or not at all (T80)."

	reponse := true
]

{ #category : 'robot' }
EbiosRMImportLie >> estReponse [

	^ reponse
]

{ #category : 'robot' }
EbiosRMImportLie >> choixDe: uneLigne [
	"true: taken, false: left out by the user, nil: nothing to choose."

	uneLigne statut = #ecartee ifTrue: [ ^ false ].
	^ uneLigne statut = #nouvelle ifTrue: [ true ] ifFalse: [ nil ]
]

{ #category : 'robot' }
EbiosRMImportLie >> basculer: uneLigne [
	"The analysis starts again: an element linked to one left out cannot be imported either. The rows are new ones, in the same order."

	| cle |
	(self choixDe: uneLigne) ifNil: [ ^ self ].
	cle := (objets at: uneLigne) first.
	(ecartes includes: cle) ifTrue: [ ecartes remove: cle ] ifFalse: [ ecartes add: cle ].
	self analyser
]

{ #category : 'robot' }
EbiosRMImportLie >> detailDe: uneLigne [
	"The whole proposition, to read before taking it."

	^ String streamContents: [ :s | self ecrire: (objets at: uneLigne) second retrait: 0 sur: s ]
]

{ #category : 'robot' }
EbiosRMImportLie >> ecrire: uneValeur retrait: unNombre sur: s [
	"One line for each field; the objects of a list are numbered."

	uneValeur isDictionary ifFalse: [ ^ s nextPutAll: uneValeur asString ].
	(uneValeur associations sorted: [ :a :b | (self rangDe: a) <= (self rangDe: b) ]) do: [ :a |
		| valeur |
		valeur := a value.
		(self estVide: valeur) ifFalse: [
			unNombre timesRepeat: [ s nextPutAll: '    ' ].
			s nextPutAll: a key; nextPutAll: ' : '.
			(valeur isArray and: [ valeur anySatisfy: [ :v | v isDictionary ] ])
				ifFalse: [ s nextPutAll: (valeur isArray ifTrue: [ ', ' join: (valeur collect: [ :v | v asString ]) ] ifFalse: [ valeur asString ]); cr ]
				ifTrue: [
					s cr.
					valeur withIndexDo: [ :v :i |
						unNombre + 1 timesRepeat: [ s nextPutAll: '    ' ].
						s print: i; nextPutAll: '.'; cr.
						self ecrire: v retrait: unNombre + 2 sur: s ] ] ] ]
]

{ #category : 'robot' }
EbiosRMImportLie >> avertirDesCitations: unElement ligne: uneLigne [
	"A robot may announce in the texts of a strategic scenario an event or a stakeholder that none of its paths goes through (seen in J62)."

	| mots utilises absents |
	(unElement isKindOf: EbiosRMScenarioStrategique) ifFalse: [ ^ self ].
	mots := ((' ' join: ({ unElement libelle. unElement description } , (unElement chemins flatCollect: [ :c | { c libelle. c description } ]) reject: [ :t | t isNil ]))
		         collect: [ :c | c isAlphaNumeric ifTrue: [ c ] ifFalse: [ Character space ] ]) substrings.
	utilises := unElement chemins flatCollect: [ :c | c evenements collect: [ :e | e evenementRedoute ifNil: [ e partiePrenante ] ] ].
	absents := etude evenementsRedoutes , etude partiesPrenantes select: [ :e | (mots includes: e reference) and: [ (utilises includes: e) not ] ].
	absents ifNotEmpty: [
		uneLigne ajouterRemarque: 'À relire : le texte cite ' , (', ' join: (absents collect: [ :e | e reference ])) , ', mais aucun chemin n''y passe' ]
]

{ #category : 'robot' }
EbiosRMImportLie >> rangDe: uneAssociation [
	"The name first, the lists of objects last: the order of a dictionary means nothing."

	| imbrique |
	uneAssociation key = 'libelle' ifTrue: [ ^ '0' ].
	imbrique := uneAssociation value isArray and: [ uneAssociation value anySatisfy: [ :v | v isDictionary ] ].
	^ (imbrique ifTrue: [ '2' ] ifFalse: [ '1' ]) , uneAssociation key
]
