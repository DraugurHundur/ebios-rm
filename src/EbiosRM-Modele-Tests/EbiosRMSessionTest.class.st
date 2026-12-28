"
I test the files of a study (J17): new, open, save, automatic backup, recovery after an abrupt stop, a study opened twice, a symbolic link, an incoherent file.

The folder of the application's data is a temporary one.
"
Class {
	#name : 'EbiosRMSessionTest',
	#superclass : 'TestCase',
	#instVars : [
		'dossier',
		'sessions'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMSessionTest >> abandonner: uneSession [
	"As if the application had stopped abruptly: the process of its description is dead."

	| fichier donnees |
	uneSession arreterSauvegardeAuto.
	fichier := EbiosRMReprise descriptionDe: uneSession identifiant.
	donnees := EbiosRMLecteurJson lire: fichier contents.
	donnees at: 'processus' put: self processusMort.
	fichier ensureDelete.
	fichier writeStreamDo: [ :flux | flux nextPutAll: (STONJSON toString: donnees) ].
	sessions remove: uneSession
]

{ #category : 'private' }
EbiosRMSessionTest >> ajouter: aString dans: uneSession [

	^ uneSession etude ajouter: (EbiosRMEssaiValeurMetier libelle: aString) dans: #valeurs
]

{ #category : 'private' }
EbiosRMSessionTest >> format [

	^ EbiosRMEssaiModeleFormat new
]

{ #category : 'private' }
EbiosRMSessionTest >> nouvelle [

	^ sessions add: (EbiosRMSession nouvelle: EbiosRMEssaiModeleEtude format: self format)
]

{ #category : 'private' }
EbiosRMSessionTest >> ouvrir: aFileReference [

	^ sessions add: (EbiosRMSession ouvrir: aFileReference format: self format)
]

{ #category : 'private' }
EbiosRMSessionTest >> processusMort [

	^ (2000000 to: 2100000) detect: [ :each | (EbiosRMSysteme estVivant: each) not ]
]

{ #category : 'running' }
EbiosRMSessionTest >> setUp [

	super setUp.
	dossier := (FileLocator temp / ('ebiosrm-session-' , UUID new asString36)) asFileReference.
	dossier ensureCreateDirectory.
	EbiosRMSysteme dossierDonnees: dossier / 'donnees'.
	EbiosRMPreferences oublier.
	sessions := OrderedCollection new
]

{ #category : 'running' }
EbiosRMSessionTest >> tearDown [

	sessions do: [ :each | each fermer ].
	EbiosRMSysteme dossierDonnees: nil.
	EbiosRMPreferences oublier.
	dossier ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
EbiosRMSessionTest >> testDejaOuverte [

	| f premiere |
	f := dossier / 'étude.ebiosrm'.
	self nouvelle enregistrerSous: f.
	sessions first fermer.
	sessions removeAll.
	premiere := self ouvrir: f.
	self should: [ self ouvrir: f ] raise: EbiosRMDejaOuverte.
	self should: [ self nouvelle enregistrerSous: f ] raise: EbiosRMDejaOuverte.
	premiere fermer.
	sessions remove: premiere.
	self shouldnt: [ self ouvrir: f ] raise: Error
]

{ #category : 'tests' }
EbiosRMSessionTest >> testEnregistrerPuisRouvrir [

	| session f relue |
	session := self nouvelle.
	self assert: session titre equals: 'Nouvelle étude'.
	self deny: session estModifiee.
	self ajouter: 'Recherche' dans: session.
	self assert: session estModifiee.
	f := dossier / 'Biotech é.ebiosrm'.
	session enregistrerSous: f.
	self deny: session estModifiee.
	self assert: session titre equals: 'Biotech é'.
	session fermer.
	sessions remove: session.
	relue := self ouvrir: f.
	self assert: (EbiosRMEmpreinte de: relue etude) texte equals: (EbiosRMEmpreinte de: session etude) texte.
	self deny: relue estModifiee.
	self assert: EbiosRMReprise toutes size equals: 1
]

{ #category : 'tests' }
EbiosRMSessionTest >> testFichierIncoherent [
	"A file changed by hand: an event refers to a business asset that belongs to nobody."

	| etude evenement f |
	etude := EbiosRMEssaiModeleEtude nouvelle.
	evenement := etude ajouter: EbiosRMEssaiEvenementRedoute new dans: #evenements.
	etude journal executer: 'Lier' pendant: [ evenement valeur: (EbiosRMEssaiValeurMetier libelle: 'Orpheline') ].
	f := dossier / 'incoherent.ebiosrm'.
	(EbiosRMFichier sur: f format: self format) enregistrer: etude.
	self should: [ self ouvrir: f ] raise: EbiosRMFichierIllisible
]

{ #category : 'tests' }
EbiosRMSessionTest >> testLienSymbolique [
	"Saving through a link changes the file, and keeps the link."

	| vrai lien session |
	OSPlatform current isWindows ifTrue: [ ^ self skip ].
	vrai := dossier / 'vraie étude.ebiosrm'.
	lien := dossier / 'lien.ebiosrm'.
	self nouvelle enregistrerSous: vrai.
	sessions first fermer.
	sessions removeAll.
	LibC runCommand: 'ln -s ''' , vrai fullName , ''' ''' , lien fullName , ''''.
	self assert: lien isSymlink.
	session := self ouvrir: lien.
	self assert: session fichier equals: vrai.
	self ajouter: 'Recherche' dans: session.
	session enregistrer.
	self assert: lien isSymlink.
	self assert: ((EbiosRMFichier sur: vrai format: self format) lire valeurs size) equals: 1
]

{ #category : 'tests' }
EbiosRMSessionTest >> testRepriseApresArret [
	"The criterion of J17: after an abrupt stop, the last automatic backup is offered."

	| session f abandonnees reprise empreinte |
	session := self nouvelle.
	f := dossier / 'biotech.ebiosrm'.
	session enregistrerSous: f.
	self ajouter: 'Recherche' dans: session.
	self assert: session sauvegarderAutomatiquement.
	self ajouter: 'Production' dans: session.
	self assert: session sauvegarderAutomatiquement.
	empreinte := (EbiosRMEmpreinte de: session etude) texte.
	self assert: EbiosRMReprise abandonnees isEmpty.
	self abandonner: session.
	abandonnees := EbiosRMReprise abandonnees.
	self assert: abandonnees size equals: 1.
	self assert: (abandonnees first libelle beginsWith: '« biotech » (' , f fullName , '), copie de secours du ').
	reprise := sessions add: (abandonnees first reprendreAvec: self format).
	self assert: (EbiosRMEmpreinte de: reprise etude) texte equals: empreinte.
	self assert: reprise fichier equals: f.
	self assert: reprise estModifiee.
	self assert: EbiosRMReprise abandonnees isEmpty.
	self assert: self copies equals: { reprise copie basename }.
	self assert: ((EbiosRMFichier sur: f format: self format) lire valeurs) isNil.
	reprise enregistrer.
	self assert: ((EbiosRMFichier sur: f format: self format) lire valeurs size) equals: 2.
	self assert: self copies isEmpty
]

{ #category : 'tests' }
EbiosRMSessionTest >> testSansSauvegardeRienAProposer [

	| session |
	session := self nouvelle.
	session enregistrerSous: dossier / 'biotech.ebiosrm'.
	self abandonner: session.
	self assert: EbiosRMReprise abandonnees isEmpty.
	self assert: EbiosRMReprise toutes isEmpty
]

{ #category : 'tests' }
EbiosRMSessionTest >> testSauvegardeAutoSeulementSiModifiee [

	| session |
	session := self nouvelle.
	session enregistrerSous: dossier / 'd.ebiosrm'.
	self deny: session sauvegarderAutomatiquement.
	self ajouter: 'Recherche' dans: session.
	self assert: session sauvegarderAutomatiquement.
	self assert: self copies equals: { session copie basename }.
	self deny: session sauvegarderAutomatiquement.
	session etude journal annuler.
	self deny: session sauvegarderAutomatiquement description: 'Back to the saved state: nothing to back up'.
	session etude journal retablir.
	session enregistrerSous: dossier / 'e.ebiosrm'.
	self assert: self copies isEmpty.
	self deny: session sauvegarderAutomatiquement
]

{ #category : 'private' }
EbiosRMSessionTest >> copies [
	"The names of the backups anywhere under my folder, data of the application included."

	^ ((dossier allChildrenMatching: '*.secours-*') collect: [ :each | each basename ]) sorted asArray
]

{ #category : 'private' }
EbiosRMSessionTest >> droits: aFileReference mettre: unMode [

	File file: aFileReference fullName posixPermissions: unMode
]

{ #category : 'private' }
EbiosRMSessionTest >> modifiee [
	"A study with a file and a change not saved."

	| session |
	session := self nouvelle.
	session enregistrerSous: dossier / 'biotech.ebiosrm'.
	self ajouter: 'Recherche' dans: session.
	^ session
]

{ #category : 'tests - backup' }
EbiosRMSessionTest >> testCopieACoteDeLEtude [
	"J58: the backup is beside the study; the folder of the application holds nothing of the study."

	| session donnees |
	session := self modifiee.
	self assert: session sauvegarderAutomatiquement.
	self assert: session copie parent equals: dossier.
	self assert: (session copie basename beginsWith: 'biotech.secours-').
	self assert: ((EbiosRMFichier sur: session copie format: self format) lire valeurs size) equals: 1.
	donnees := (dossier / 'donnees' / 'reprise') files.
	self assert: (donnees collect: [ :each | each extension ]) asArray equals: #( 'json' ).
	self deny: (donnees first contents includesSubstring: 'Recherche').
	session fermer.
	self assert: self copies isEmpty
]

{ #category : 'tests - backup' }
EbiosRMSessionTest >> testCopieDansUnAutreDossier [
	"The present backup moves; the choice is kept for the study, and follows « Enregistrer sous »."

	| session autre f |
	autre := (dossier / 'coffre') ensureCreateDirectory; yourself.
	session := self modifiee.
	session sauvegarderAutomatiquement.
	session dossierCopie: autre.
	self assert: session copie parent equals: autre.
	self assert: self copies size equals: 1.
	EbiosRMPreferences oublier.
	self assert: session dossierCopie equals: autre.
	f := dossier / 'autre nom.ebiosrm'.
	session enregistrerSous: f.
	self assert: session dossierCopie equals: autre.
	session dossierCopie: nil.
	self assert: session dossierCopie equals: dossier.
	self assert: (EbiosRMPreferences courantes dossierCopiePour: dossier / 'biotech.ebiosrm') equals: autre
]

{ #category : 'tests - backup' }
EbiosRMSessionTest >> testCopieGardeLesDroits [
	"A study that only its owner can read: its backup too."

	| session |
	OSPlatform current isWindows ifTrue: [ ^ self skip ].
	session := self modifiee.
	self droits: session fichier mettre: 8r600.
	session sauvegarderAutomatiquement.
	self assert: ((File posixPermissions: session copie fullName) bitAnd: 8r777) equals: 8r600
]

{ #category : 'tests - backup' }
EbiosRMSessionTest >> testCopieImpossible [
	"The folder refuses the backup: none elsewhere, and the user is told (decision of the user, J58). It works again with another folder."

	| session absent |
	session := self modifiee.
	absent := dossier / 'absent'.
	self should: [ session dossierCopie: absent ] raise: EbiosRMEcritureImpossible.
	self assert: session dossierCopie equals: dossier.
	EbiosRMPreferences courantes dossierCopie: absent pour: session fichier.
	self deny: session sauvegarderAutomatiquement.
	self assert: session erreurAuto equals: 'écriture impossible dans « ' , absent fullName , ' »'.
	self assert: self copies isEmpty.
	session dossierCopie: nil.
	self assert: session erreurAuto isNil.
	self assert: self copies size equals: 1
]

{ #category : 'tests - backup' }
EbiosRMSessionTest >> testJamaisEnregistreePasDeCopie [
	"No folder was chosen: no backup, and no trace of the study."

	| session |
	session := self nouvelle.
	self ajouter: 'Recherche' dans: session.
	self deny: session sauvegarderAutomatiquement.
	self assert: session erreurAuto isNil.
	self assert: self copies isEmpty.
	self assert: EbiosRMReprise toutes isEmpty
]

{ #category : 'tests - backup' }
EbiosRMSessionTest >> testRepriseDossierInaccessible [
	"The backup is on a disk that is not plugged: the study is still offered, then resumed once the disk is back."

	| session cle ailleurs reprise |
	cle := (dossier / 'cle') ensureCreateDirectory; yourself.
	session := self modifiee.
	session dossierCopie: cle.
	session sauvegarderAutomatiquement.
	self abandonner: session.
	ailleurs := dossier / 'debranchee'.
	cle renameTo: ailleurs basename.
	reprise := EbiosRMReprise abandonnees first.
	self assert: (reprise libelle includesSubstring: 'dossier de la copie inaccessible').
	self should: [ reprise reprendreAvec: self format ] raise: EbiosRMFichierIllisible.
	(dossier / 'debranchee') renameTo: 'cle'.
	reprise := sessions add: (EbiosRMReprise abandonnees first reprendreAvec: self format).
	self assert: reprise etude valeurs size equals: 1.
	self assert: self copies equals: { reprise copie basename }
]

{ #category : 'tests - backup' }
EbiosRMSessionTest >> testRepriseSansPouvoirEcrire [
	"The folder has become read-only: the resumed study keeps the backup it came from."

	| session ancienne reprise |
	session := self modifiee.
	session sauvegarderAutomatiquement.
	ancienne := session copie.
	self abandonner: session.
	EbiosRMPreferences courantes dossierCopie: dossier / 'absent' pour: dossier / 'biotech.ebiosrm'.
	reprise := sessions add: (EbiosRMReprise abandonnees first reprendreAvec: self format).
	self assert: reprise copie equals: ancienne.
	self assert: reprise erreurAuto notNil.
	self assert: EbiosRMReprise abandonnees isEmpty.
	self abandonner: reprise.
	self assert: EbiosRMReprise abandonnees size equals: 1.
	self assert: EbiosRMReprise abandonnees first supprimer.
	self assert: self copies isEmpty
]
