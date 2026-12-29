"
I read the answer of a conversational robot to an EbiosRMDemandeRobot (J62, J71), and give the import that shows it before anything enters the study.

	reponse := EbiosRMReponseRobot texte: leTexteColle etude: etude.
	reponse estPourUnePage.	""a list: the import of the page of the activity asked must read it""
	reponse import.	""an EbiosRMImportLie, analysed""
	reponse importDans: page modeleImport activite: '4b'.	""an EbiosRMImport, analysed""

I am tolerant about the form: text around the JSON, code fence or not, no-break spaces, commas left before a closing bracket. The imports are strict about the content. A text without readable JSON signals EbiosRMFichierIllisible, whose message tells what to do.
"
Class {
	#name : 'EbiosRMReponseRobot',
	#superclass : 'Object',
	#instVars : [
		'texte',
		'etude',
		'json',
		'document'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'instance creation' }
EbiosRMReponseRobot class >> texte: unTexte etude: uneEtude [

	^ self new setTexte: unTexte etude: uneEtude
]

{ #category : 'accessing' }
EbiosRMReponseRobot class >> nomFichier [
	"What the preview and the journal show in place of the name of a file."

	^ 'réponse d''un robot'
]

{ #category : 'initialization' }
EbiosRMReponseRobot >> setTexte: unTexte etude: uneEtude [

	texte := unTexte asString withUnixLineEndings.
	etude := uneEtude
]

{ #category : 'accessing' }
EbiosRMReponseRobot >> import [

	^ (EbiosRMImportLie texte: self json etude: etude)
		  nomFichier: self class nomFichier;
		  proposeParRobot;
		  analyser;
		  yourself
]

{ #category : 'accessing' }
EbiosRMReponseRobot >> importDans: unModele activite: unCode [

	| donnees |
	donnees := EbiosRMDonneesImport json: self json.
	donnees nomFichier: self class nomFichier.
	^ (EbiosRMImport donnees: donnees modele: unModele)
		  proposeParRobot: unCode;
		  analyser;
		  yourself
]

{ #category : 'testing' }
EbiosRMReponseRobot >> estPourUnePage [

	self json.
	^ document isArray
]

{ #category : 'reading' }
EbiosRMReponseRobot >> json [
	"The JSON of the answer, readable, or signal EbiosRMFichierIllisible."

	json ifNotNil: [ ^ json ].
	self estLaDemande ifTrue: [ ^ EbiosRMFichierIllisible signal: 'Ce texte est la demande, pas la réponse : collez-la dans votre robot, puis copiez ici ce qu''il répond.' ].
	self extraits do: [ :extrait |
		{ extrait. self reparer: extrait } do: [ :candidat |
			[
			document := EbiosRMLecteurJson lire: candidat.
			^ json := candidat ]
				on: Error
				do: [ :e |  ] ] ].
	^ EbiosRMFichierIllisible signal: (self extraits isEmpty
			   ifTrue: [ 'Ce texte ne contient aucun JSON : copiez toute la réponse du robot, avec ses accolades ou ses crochets.' ]
			   ifFalse: [ 'Le JSON de cette réponse n''est pas valide, ou il est incomplet. Copiez-la en entier, ou demandez au robot de la corriger.' ])
]

{ #category : 'reading' }
EbiosRMReponseRobot >> extraits [
	"The texts that may be the JSON, the likeliest first: the longest code fence, then what goes from the first brace or bracket to the last one."

	| cadres |
	cadres := OrderedCollection new.
	(self morceauxEntreCadres: texte) do: [ :m | cadres add: m ].
	cadres := (cadres asSortedCollection: [ :a :b | a size >= b size ]) asOrderedCollection.
	cadres add: texte.
	^ (cadres flatCollect: [ :m |
		   | accolade crochet |
		   accolade := m indexOf: ${.
		   crochet := m indexOf: $[.
		   "A list inside an object cut short is not the answer."
		   (crochet > 0 and: [ accolade = 0 or: [ crochet < accolade ] ])
			   ifTrue: [ { self entre: $[ et: $] dans: m. self entre: ${ et: $} dans: m } ]
			   ifFalse: [ { self entre: ${ et: $} dans: m } ] ]) reject: [ :m | m isEmpty ]
]

{ #category : 'reading' }
EbiosRMReponseRobot >> morceauxEntreCadres: unTexte [

	| morceaux |
	morceaux := unTexte splitOn: '```'.
	^ (2 to: morceaux size - 1 by: 2) collect: [ :i | morceaux at: i ]
]

{ #category : 'reading' }
EbiosRMReponseRobot >> entre: unCaractere et: unAutre dans: unTexte [

	| debut fin |
	debut := unTexte indexOf: unCaractere.
	fin := unTexte lastIndexOf: unAutre.
	^ (debut > 0 and: [ fin > debut ]) ifTrue: [ unTexte copyFrom: debut to: fin ] ifFalse: [ '' ]
]

{ #category : 'reading' }
EbiosRMReponseRobot >> reparer: unTexte [
	"Outside the texts only: no-break spaces, and commas left before a closing bracket. Tried when the text cannot be read as it is."

	| dansTexte echappe attente |
	dansTexte := echappe := false.
	attente := nil.
	^ String streamContents: [ :s |
		  unTexte do: [ :c |
			  | car |
			  car := (dansTexte not and: [ #( 160 16r202F 16rFEFF ) includes: c codePoint ]) ifTrue: [ Character space ] ifFalse: [ c ].
			  attente ifNotNil: [
				  car isSeparator ifFalse: [
					  ('}]' includes: car) ifFalse: [ s nextPut: $, ].
					  attente := nil ] ].
			  (car = $, and: [ dansTexte not ])
				  ifTrue: [ attente := true ]
				  ifFalse: [ s nextPut: car ].
			  echappe
				  ifTrue: [ echappe := false ]
				  ifFalse: [
					  dansTexte ifTrue: [ echappe := car = $\ ].
					  car = $" ifTrue: [ dansTexte := dansTexte not ] ] ] ]
]

{ #category : 'testing' }
EbiosRMReponseRobot >> estLaDemande [
	"The clipboard still holds the request, and its example can be read as an answer. A whole conversation, request and answer, is accepted: there is JSON after the request."

	| fin |
	fin := texte findString: EbiosRMDemandeRobot consigneFinale.
	^ fin > 0 and: [ (texte copyFrom: fin to: texte size) noneSatisfy: [ :c | c = ${ or: [ c = $[ ] ] ]
]
