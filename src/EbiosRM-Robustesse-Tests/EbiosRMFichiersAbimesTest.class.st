"
I damage the file of the example in many ways (J56): cut short, bytes changed, a line lost, a value replaced by one of another nature. Opening it either says that the file cannot be read (EbiosRMFichierIllisible), or gives a study that every page can show, export and write again: never an error later, in the middle of the work.

The damages are drawn at random from a fixed seed: each run does the same.
"
Class {
	#name : 'EbiosRMFichiersAbimesTest',
	#superclass : 'EbiosRMTestFenetre',
	#instVars : [
		'format',
		'texte',
		'hasard',
		'dossier',
		'refus',
		'ouverts'
	],
	#category : 'EbiosRM-Robustesse-Tests',
	#package : 'EbiosRM-Robustesse-Tests'
}

{ #category : 'accessing' }
EbiosRMFichiersAbimesTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'private' }
EbiosRMFichiersAbimesTest >> essayer: desOctets [
	"An error other than the refusal goes up to the test."

	| fichier etude |
	fichier := dossier / 'abime.ebiosrm'.
	fichier ensureDelete.
	fichier binaryWriteStreamDo: [ :s | s nextPutAll: desOctets ].
	etude := [ EbiosRMSession lire: fichier format: format ]
		         on: EbiosRMFichierIllisible
		         do: [ :e |
			         self assert: e messageText notEmpty.
			         refus := refus + 1.
			         ^ self ].
	ouverts := ouverts + 1.
	EbiosRMJournal sur: etude.
	EbiosRMProcessus activites keys do: [ :code |
		| page |
		page := EbiosRMPage pour: code session: (EbiosRMSession etude: etude format: format fichier: nil).
		page contenusExport.
		page liberer ].
	format texteDe: etude
]

{ #category : 'running' }
EbiosRMFichiersAbimesTest >> setUp [

	super setUp.
	EbiosRMPreferences oublier.
	format := EbiosRMFormatEtude new.
	texte := format texteDe: EbiosRMExempleBiotech atelier5.
	hasard := Random seed: 56.
	refus := 0.
	ouverts := 0.
	dossier := (FileLocator temp / ('ebiosrm-abimes-' , UUID new asString36)) asFileReference.
	dossier ensureCreateDirectory
]

{ #category : 'running' }
EbiosRMFichiersAbimesTest >> tearDown [

	dossier ensureDeleteAll.
	EbiosRMPreferences oublier.
	super tearDown
]

{ #category : 'tests' }
EbiosRMFichiersAbimesTest >> testAutreChoseQuUneEtude [

	{ #[  ]. #[ 0 255 254 3 ]. '{"a":1}' asByteArray. '[1,2]' asByteArray. 'null' asByteArray. '"x"' asByteArray } do: [ :octets | self essayer: octets ].
	self assert: refus equals: 6
]

{ #category : 'tests' }
EbiosRMFichiersAbimesTest >> testFichierCoupe [

	| octets |
	octets := texte utf8Encoded.
	20 timesRepeat: [ self essayer: (octets first: (hasard nextInteger: octets size - 10)) ].
	self assert: refus equals: 20
]

{ #category : 'tests' }
EbiosRMFichiersAbimesTest >> testLignesPerdues [

	| lignes |
	lignes := texte lines asOrderedCollection.
	40 timesRepeat: [
		| reste |
		reste := lignes copy.
		reste removeAt: (hasard nextInteger: reste size).
		self essayer: (String lf join: reste) utf8Encoded ].
	self assert: refus + ouverts equals: 40
]

{ #category : 'tests' }
EbiosRMFichiersAbimesTest >> testOctetsChanges [

	40 timesRepeat: [
		| octets |
		octets := texte utf8Encoded copy.
		(hasard nextInteger: 3) timesRepeat: [ octets at: (hasard nextInteger: octets size) put: (hasard nextInteger: 255) ].
		self essayer: octets ].
	self assert: refus + ouverts equals: 40
]

{ #category : 'tests' }
EbiosRMFichiersAbimesTest >> testValeursDUneAutreNature [
	"The value after a colon taken at random becomes another one."

	| lignes essais |
	lignes := texte lines.
	essais := 0.
	[ essais < 150 ] whileTrue: [
		| rang ligne places |
		rang := hasard nextInteger: lignes size.
		ligne := lignes at: rang.
		places := ligne allRangesOfSubstring: '":'.
		places ifNotEmpty: [
			| debut longueur abime |
			debut := (places at: (hasard nextInteger: places size)) last.
			longueur := (ligne allButFirst: debut) indexOfAnyOf: ',}'.
			longueur = 0 ifTrue: [ longueur := ligne size - debut + 1 ].
			abime := lignes copy.
			abime at: rang put: (ligne first: debut) , (#( 'null' '"x"' '12' '-3' '[]' '{}' 'true' '["x"]' '""' ) atRandom: hasard) , (ligne allButFirst: debut + longueur - 1).
			self essayer: (String lf join: abime) utf8Encoded.
			essais := essais + 1 ] ].
	self assert: refus > ouverts
]
