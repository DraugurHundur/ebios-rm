"
I test the study file: round trip, conversion of old files, damaged files and interrupted saving.
"
Class {
	#name : 'EbiosRMFichierTest',
	#superclass : 'TestCase',
	#instVars : [
		'dossier',
		'reference',
		'etude'
	],
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'helpers' }
EbiosRMFichierTest >> empreinte: uneEtude [

	^ (EbiosRMEmpreinte de: uneEtude) texte
]

{ #category : 'helpers' }
EbiosRMFichierTest >> fichier [

	^ EbiosRMEssaiFichier sur: reference format: EbiosRMEssaiFormat new
]

{ #category : 'helpers' }
EbiosRMFichierTest >> refuse: aString parce: unExtrait [
	"The text must be refused with a message for the user, never with another error."

	reference writeStreamDo: [ :flux | flux nextPutAll: aString ].
	self
		should: [ self fichier lire ]
		raise: EbiosRMFichierIllisible
		withExceptionDo: [ :e | self assert: (e messageText includesSubstring: unExtrait) description: e messageText ].
	reference delete
]

{ #category : 'running' }
EbiosRMFichierTest >> setUp [

	super setUp.
	dossier := FileLocator temp / ('ebios-rm-' , UUID new asString36).
	dossier ensureCreateDirectory.
	reference := dossier / 'Étude d''essai.ebiosrm'.
	etude := EbiosRMEssaiEtude avecValeurs: 5 evenements: 20
]

{ #category : 'running' }
EbiosRMFichierTest >> tearDown [

	dossier ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
EbiosRMFichierTest >> testAllerRetour [

	| relue |
	self fichier enregistrer: etude.
	relue := self fichier lire.
	self assert: (self empreinte: relue) equals: (self empreinte: etude).
	self assert: (relue evenements collect: #identifiant) equals: (etude evenements collect: #identifiant).
	self assert: dossier children size equals: 1
]

{ #category : 'tests' }
EbiosRMFichierTest >> testAncienFormatConverti [

	| relue |
	reference writeStreamDo: [ :flux | flux nextPutAll: EbiosRMEssaiFormat fichierSchema1 ].
	relue := self fichier lire.
	self assert: (relue evenements collect: #gravite) equals: #( 3 4 nil ).
	self assert: relue evenements first valeur identicalTo: relue valeurs first.
	self assert: relue evenements second valeur nom equals: 'Fabriquer des vaccins'.
	self assert: relue evenements third valeur isNil.
	self assert: relue evenements third consequences second identicalTo: relue evenements second
]

{ #category : 'tests' }
EbiosRMFichierTest >> testAncienFormatGardeAvantLePremierEnregistrement [

	| fichier relue copie |
	reference writeStreamDo: [ :flux | flux nextPutAll: EbiosRMEssaiFormat fichierSchema1 ].
	fichier := self fichier.
	relue := fichier lire.
	fichier
		enregistrer: relue;
		enregistrer: relue.
	copie := dossier / (reference basename , '.format1').
	self assert: copie contents equals: EbiosRMEssaiFormat fichierSchema1.
	self assert: (self empreinte: self fichier lire) equals: (self empreinte: relue).
	self assert: dossier children size equals: 2
]

{ #category : 'tests' }
EbiosRMFichierTest >> testDroitsConserves [

	OSPlatform current isWindows ifTrue: [ ^ self skip ].
	self fichier enregistrer: etude.
	File file: reference fullName posixPermissions: 8r600.
	self fichier enregistrer: etude.
	self assert: ((File posixPermissions: reference fullName) bitAnd: 8r777) equals: 8r600
]

{ #category : 'tests' }
EbiosRMFichierTest >> testEcritureImpossible [

	| fichier |
	fichier := EbiosRMFichier sur: dossier / 'absent' / 'a.ebiosrm' format: EbiosRMEssaiFormat new.
	self should: [ fichier enregistrer: etude ] raise: EbiosRMEcritureImpossible
]

{ #category : 'tests' }
EbiosRMFichierTest >> testFichierAbsent [

	self should: [ self fichier lire ] raise: EbiosRMFichierIllisible
]

{ #category : 'tests' }
EbiosRMFichierTest >> testFichiersRefuses [

	| texte |
	self refuse: '' parce: 'endommagé'.
	self refuse: 'bonjour' parce: 'endommagé'.
	self refuse: '[]' parce: 'pas une étude'.
	self refuse: '{"format":"autre"}' parce: 'pas une étude'.
	self refuse: '{"format":"etude-ebios-rm"}' parce: 'endommagé'.
	self refuse: '{"format":"etude-ebios-rm","schema":4}' parce: 'plus récente'.
	self refuse: '{"format":"etude-ebios-rm","schema":1}' parce: 'conversion'.
	self refuse: '{"format":"etude-ebios-rm","schema":3}' parce: 'elements'.
	texte := EbiosRMEssaiFormat fichierSchema1.
	self refuse: texte , 'reste' parce: 'endommagé'.
	self refuse: (texte copyReplaceAll: '"gravite":"G3",' with: '') parce: 'conversion'.
	self refuse: (texte copyReplaceAll: '"intitule":"À' with: '"titre":"À') parce: 'intitule'.
	self refuse: (texte copyReplaceAll: '"nom":"F' with: '"couleur":1,"nom":"F') parce: 'attribut'.
	self refuse: (texte copyReplaceAll: '{"ref":"b"},{' with: '{"ref":"zz"},{') parce: 'lien'.
	self refuse: (texte copyReplaceAll: '"id":"b"' with: '"id":"a"') parce: 'identifiant'.
	self refuse: (texte copyReplaceAll: '"type":"Etude"' with: '"type":"Object"') parce: 'type'
]

{ #category : 'tests' }
EbiosRMFichierTest >> testInterruptionPendantLeRemplacement [
	"Whatever the step where the computer stops, the next opening finds a whole study: the old one or the new one."

	#( true false ) do: [ :refuse |
		0 to: 3 do: [ :etapes |
			| fichier lue ancienne nouvelle |
			dossier children do: [ :each | each delete ].
			self fichier enregistrer: etude.
			ancienne := self empreinte: etude.
			etude valeurs first nom: 'Nouveau nom ' , etapes asString.
			nouvelle := self empreinte: etude.
			fichier := self fichier.
			fichier etapesPermises: etapes.
			refuse ifTrue: [ fichier refuserDeRemplacer ].
			[ fichier enregistrer: etude ]
				on: EbiosRMArretBrutal
				do: [ :e | e return: nil ].
			lue := self empreinte: self fichier lire.
			self assert: lue equals: (etapes = 0
					 ifTrue: [ ancienne ]
					 ifFalse: [ nouvelle ]).
			self fichier enregistrer: etude.
			self assert: dossier children size equals: 1 ] ]
]

{ #category : 'tests' }
EbiosRMFichierTest >> testRemplacementRefuseParLeSysteme [

	| fichier |
	self fichier enregistrer: etude.
	etude valeurs first nom: 'Nouveau'.
	fichier := self fichier.
	fichier refuserDeRemplacer.
	fichier enregistrer: etude.
	self assert: (self empreinte: self fichier lire) equals: (self empreinte: etude).
	self assert: dossier children size equals: 1
]

{ #category : 'tests' }
EbiosRMFichierTest >> testSignatureDuFormat [
	"If I fail, the model changed: follow the steps of the comment of EbiosRMFormat before correcting me."

	self assert: EbiosRMEssaiFormat new schemaCourant equals: 3.
	self assert: EbiosRMEssaiFormat new signature equals: {
			('Etude' -> #( #valeurs #evenements )).
			('Evenement' -> #( #intitule #gravite #valeur #consequences )).
			('Valeur' -> #( #nom )) }
]

{ #category : 'tests' }
EbiosRMFichierTest >> testToutesLesValeurs [
	"Every kind of value is read back identically, with its class."

	| valeurs relues |
	valeurs := {
		           nil.
		           true.
		           false.
		           0.
		           -5.
		           (SmallInteger maxVal + 1).
		           (SmallInteger minVal - 1).
		           0.1.
		           1.0.
		           -2.5e-10.
		           1.0e200.
		           (0.1 + 0.2).
		           ''.
		           'guillemets " et \ et /'.
		           'Élève, œuvre, € et « »'.
		           (String with: (Character value: 128512) with: (Character value: 16r2028)).
		           (String withAll: ((0 to: 31) collect: #asCharacter)).
		           '{"ref":"x"}'.
		           (Date year: 2026 month: 12 day: 14).
		           (Date year: 2024 month: 2 day: 29).
		           #(  ).
		           #( 1 #( 'a' nil ) ) }.
	etude valeurs first nom: valeurs.
	self fichier enregistrer: etude.
	relues := self fichier lire valeurs first nom.
	self assert: relues equals: valeurs.
	valeurs with: relues do: [ :a :b | a isNumber ifTrue: [ self assert: b class equals: a class ] ]
]

{ #category : 'tests' }
EbiosRMFichierTest >> testValeurNonEnregistrableRefusee [
	"An error when saving is better than a value lost."

	{
		#symbole.
		(1 / 3).
		Float nan.
		Object new } do: [ :each |
		etude valeurs first nom: each.
		self should: [ EbiosRMEssaiFormat new texteDe: etude ] raise: Error ]
]
